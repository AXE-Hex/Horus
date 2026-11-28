import { timingSafeEqual } from "node:crypto";

export const cleanupTokenHeader = "x-horus-cleanup-token";
const tokenPattern = /^[0-9a-f]{64}$/;
const encoder = new TextEncoder();

type CleanupAuthority = {
  publicKey: string;
  serviceKey: string;
  cleanupToken?: string;
};

export function canRunVideoCleanup(
  headers: Headers,
  authority: CleanupAuthority,
): boolean {
  const bearer = headers.get("authorization");
  if (bearer === `Bearer ${authority.serviceKey}`) return true;
  if (bearer !== `Bearer ${authority.publicKey}`) return false;

  const secret = authority.cleanupToken ?? "";
  const presented = headers.get(cleanupTokenHeader) ?? "";
  return tokenPattern.test(secret) && tokenPattern.test(presented) &&
    timingSafeEqual(encoder.encode(presented), encoder.encode(secret));
}
