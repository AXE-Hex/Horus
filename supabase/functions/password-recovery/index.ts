// Public recovery endpoint. All account access uses server-only credentials.
// No OTP, password, identity fields or recovery tokens are written to logs.
const encoder = new TextEncoder();
const url = Deno.env.get('SUPABASE_URL') ?? '';
const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
const hmacSecret = Deno.env.get('RECOVERY_HMAC_SECRET') ?? '';
const testMode = Deno.env.get('RECOVERY_SMS_TEST_MODE') === 'true' &&
  /^https?:\/\/(127\.0\.0\.1|localhost|kong)(:\d+)?\/?$/.test(url);
const testCode = Deno.env.get('RECOVERY_SMS_TEST_CODE') ?? '';
const testSmsFailure = testMode && Deno.env.get('RECOVERY_SMS_TEST_FAIL') === 'true';
const twilioSid = Deno.env.get('TWILIO_ACCOUNT_SID') ?? '';
const twilioToken = Deno.env.get('TWILIO_AUTH_TOKEN') ?? '';
const twilioFrom = Deno.env.get('TWILIO_FROM_NUMBER') ?? '';
const smsReady = testMode
  ? /^\d{6}$/.test(testCode)
  : Boolean(twilioSid && twilioToken && twilioFrom);

function reply(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store',
      'access-control-allow-origin': '*',
      'access-control-allow-headers': 'authorization, x-client-info, apikey, content-type',
      'access-control-allow-methods': 'POST, OPTIONS' },
  });
}
async function pendingReply(startedAt: number): Promise<Response> {
  // Bound provider timing so a public caller cannot distinguish a matched
  // request by how long the SMS API took in the normal case.
  const remaining = 6000 - (Date.now() - startedAt);
  if (remaining > 0) await new Promise((resolve) => setTimeout(resolve, remaining));
  return reply(200, { status: 'pending' });
}
function randomHex(bytes = 32): string {
  return Array.from(crypto.getRandomValues(new Uint8Array(bytes)),
    (n) => n.toString(16).padStart(2, '0')).join('');
}
async function digest(value: string): Promise<string> {
  const key = await crypto.subtle.importKey('raw', encoder.encode(hmacSecret),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const signature = await crypto.subtle.sign('HMAC', key, encoder.encode(value));
  return Array.from(new Uint8Array(signature), (n) => n.toString(16).padStart(2, '0')).join('');
}
async function rpc(name: string, body: Record<string, unknown>): Promise<unknown> {
  const response = await fetch(`${url}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: serviceKey, authorization: `Bearer ${serviceKey}`,
      'content-type': 'application/json' },
    body: JSON.stringify(body),
  });
  if (!response.ok) {
    // PostgREST reports SQL-raised rate limits as 400/P0001, not HTTP 429.
    // Match only the fixed server error code; never log or return DB details.
    if (response.status === 400) {
      try {
        const failure = await response.json();
        if (failure?.code === 'P0001' &&
            failure?.message === 'recovery_rate_limited') {
          throw new Error('rate_limited');
        }
      } catch (error) {
        if (error instanceof Error && error.message === 'rate_limited') throw error;
      }
    }
    // Only status is logged: database errors can contain private parameters.
    console.error('Recovery database operation failed', name, response.status);
    throw new Error(response.status === 429 ? 'rate_limited' : 'database_unavailable');
  }
  const payload = await response.text();
  return payload ? JSON.parse(payload) : null;
}
async function sendSms(phone: string, code: string): Promise<boolean> {
  if (testMode) return !testSmsFailure; // Isolated test controls are configured out of band.
  const form = new URLSearchParams({ To: phone, From: twilioFrom,
    Body: `Horus recovery code: ${code}. Expires in 5 minutes.` });
  const response = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${encodeURIComponent(twilioSid)}/Messages.json`, {
      method: 'POST',
      signal: AbortSignal.timeout(5000),
      headers: { authorization: `Basic ${btoa(`${twilioSid}:${twilioToken}`)}`,
        'content-type': 'application/x-www-form-urlencoded' },
      body: form,
    });
  if (!response.ok) console.error('Recovery SMS provider failed', response.status);
  return response.ok;
}
function validImage(mime: string, bytes: Uint8Array): boolean {
  if (bytes.length < 32 || bytes.length > 5 * 1024 * 1024) return false;
  if (mime === 'image/jpeg') return bytes[0] === 0xff && bytes[1] === 0xd8 &&
    bytes[2] === 0xff && bytes.at(-2) === 0xff && bytes.at(-1) === 0xd9;
  if (mime === 'image/png') return [137, 80, 78, 71, 13, 10, 26, 10]
    .every((n, i) => bytes[i] === n);
  if (mime === 'image/webp') return String.fromCharCode(...bytes.slice(0, 4)) === 'RIFF' &&
    String.fromCharCode(...bytes.slice(8, 12)) === 'WEBP';
  return false;
}
function validPassword(value: string): boolean {
  return encoder.encode(value).length >= 12 && /[a-z]/.test(value) &&
    /[A-Z]/.test(value) && /[0-9]/.test(value) &&
    /[!@#$%^&*()_+\-=\[\]{};'\\:"|<>?,./`~]/.test(value);
}
function validTicket(value: unknown): value is string {
  return typeof value === 'string' && /^[a-f0-9]{64}$/.test(value);
}
function validId(value: unknown): value is string {
  return typeof value === 'string' &&
    /^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/.test(value);
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return reply(200, {});
  if (request.method !== 'POST') return reply(405, { error: 'method_not_allowed' });
  if (!url || !serviceKey || hmacSecret.length < 32 || !smsReady) {
    return reply(503, { error: 'recovery_unavailable' });
  }
  if (Number(request.headers.get('content-length') ?? 0) > 7_000_000) {
    return reply(413, { error: 'invalid_image' });
  }
  let input: Record<string, unknown>;
  try {
    const reader = request.body?.getReader();
    if (!reader) return reply(400, { error: 'invalid_request' });
    const chunks: Uint8Array[] = [];
    let total = 0;
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.length;
      if (total > 7_000_000) {
        await reader.cancel();
        return reply(413, { error: 'invalid_image' });
      }
      chunks.push(value);
    }
    const bytes = new Uint8Array(total);
    let offset = 0;
    for (const chunk of chunks) {
      bytes.set(chunk, offset);
      offset += chunk.length;
    }
    input = JSON.parse(new TextDecoder().decode(bytes));
    if (!input || typeof input !== 'object' || Array.isArray(input)) {
      return reply(400, { error: 'invalid_request' });
    }
  } catch { return reply(400, { error: 'invalid_request' }); }
  try {
    if (input.action === 'start') {
      const email = String(input.email ?? '').trim().toLowerCase();
      const phone = String(input.phone ?? '').trim();
      const studentId = String(input.studentId ?? '').trim();
      if (email.length > 254 || !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email) ||
          !/^\+[1-9]\d{7,14}$/.test(phone) || !studentId || studentId.length > 64) {
        return reply(400, { error: 'invalid_identity' });
      }
      const ticket = randomHex();
      // Identifier limits cover account targeting even if client IP changes.
      // Caller-supplied forwarding headers are not an authenticated IP source.
      // The SQL identifier and aggregate limits are the enforcement boundary.
      const actor = email;
      const id = await rpc('recovery_begin', {
        p_email: email, p_phone: phone, p_student_id: studentId,
        p_request_hash: await digest(`request:${ticket}`),
        p_actor_hash: await digest(`actor:${actor}`),
        p_identifier_hash: await digest(`identity:${email}`),
      });
      return reply(200, { id, ticket });
    }
    if (!validId(input.id) || !validTicket(input.ticket)) {
      return reply(400, { error: 'invalid_request' });
    }
    const requestHash = await digest(`request:${input.ticket}`);
    if (input.action === 'upload') {
      const startedAt = Date.now();
      const mime = String(input.mime ?? '');
      const encoded = String(input.image ?? '');
      if (encoded.length > 7_000_000 || !/^[A-Za-z0-9+/]*={0,2}$/.test(encoded)) {
        return reply(400, { error: 'invalid_image' });
      }
      let bytes: Uint8Array;
      try { bytes = Uint8Array.from(atob(encoded), (c) => c.charCodeAt(0)); }
      catch { return reply(400, { error: 'invalid_image' }); }
      if (!validImage(mime, bytes)) return reply(400, { error: 'invalid_image' });
      const stored = await rpc('recovery_put_image', {
        p_id: input.id, p_request_hash: requestHash,
        p_mime: mime, p_image_base64: encoded,
      });
      if (stored !== true) return reply(400, { error: 'recovery_expired' });
      const code = testMode ? testCode : String(crypto.getRandomValues(new Uint32Array(1))[0] % 1_000_000).padStart(6, '0');
      const phone = await rpc('recovery_issue_code', {
        p_id: input.id, p_request_hash: requestHash,
        p_otp_hash: await digest(`otp:${input.id}:${code}`),
      });
      if (typeof phone === 'string') {
        let delivered = false;
        try { delivered = await sendSms(phone, code); } catch {
          console.error('Recovery SMS provider unavailable');
        }
        await rpc('recovery_mark_sms', {
          p_id: input.id, p_request_hash: requestHash, p_delivered: delivered,
        });
        // A provider failure must not reveal that the supplied identity matched.
        // The request remains retryable and no OTP can be verified.
      }
      // The same response is returned for unknown, unverified and matched accounts.
      return pendingReply(startedAt);
    }
    if (input.action === 'resend') {
      const startedAt = Date.now();
      const code = testMode ? testCode : String(crypto.getRandomValues(new Uint32Array(1))[0] % 1_000_000).padStart(6, '0');
      const phone = await rpc('recovery_issue_code', {
        p_id: input.id, p_request_hash: requestHash,
        p_otp_hash: await digest(`otp:${input.id}:${code}`),
      });
      if (typeof phone === 'string') {
        let delivered = false;
        try { delivered = await sendSms(phone, code); } catch {
          console.error('Recovery SMS provider unavailable');
        }
        await rpc('recovery_mark_sms', {
          p_id: input.id, p_request_hash: requestHash, p_delivered: delivered,
        });
        // Keep the response identical for matched and unmatched requests.
      }
      return pendingReply(startedAt);
    }
    if (input.action === 'verify') {
      const code = String(input.code ?? '');
      if (!/^\d{6}$/.test(code)) return reply(400, { error: 'invalid_code' });
      const resetTicket = randomHex();
      const success = await rpc('recovery_verify_code', {
        p_id: input.id, p_request_hash: requestHash,
        p_otp_hash: await digest(`otp:${input.id}:${code}`),
        p_reset_hash: await digest(`reset:${resetTicket}`),
      });
      return success === true
        ? reply(200, { resetTicket }) : reply(400, { error: 'invalid_or_expired_code' });
    }
    if (input.action === 'reset') {
      const password = String(input.password ?? '');
      if (!validTicket(input.resetTicket) || !validPassword(password)) {
        return reply(400, { error: 'invalid_password' });
      }
      const account = await rpc('recovery_consume_reset', {
        p_id: input.id, p_request_hash: requestHash,
        p_reset_hash: await digest(`reset:${input.resetTicket}`),
      });
      if (typeof account !== 'string') return reply(403, { error: 'unauthorized_reset' });
      const updated = await fetch(`${url}/auth/v1/admin/users/${encodeURIComponent(account)}`, {
        method: 'PUT', headers: { apikey: serviceKey,
          authorization: `Bearer ${serviceKey}`, 'content-type': 'application/json' },
        body: JSON.stringify({ password }),
      });
      if (!updated.ok) {
        console.error('Recovery password update failed', updated.status);
        return reply(503, { error: 'reset_failed' });
      }
      return reply(200, { status: 'complete' });
    }
    return reply(400, { error: 'invalid_action' });
  } catch (error) {
    if (error instanceof Error && error.message === 'rate_limited') {
      return reply(429, { error: 'rate_limited' });
    }
    return reply(503, { error: 'recovery_unavailable' });
  }
});
