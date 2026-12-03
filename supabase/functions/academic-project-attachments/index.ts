import { createProjectAttachmentsHandler } from "./server.ts";

Deno.serve(createProjectAttachmentsHandler({
  url: Deno.env.get("SUPABASE_URL") ?? "",
  publicKey: Deno.env.get("SUPABASE_ANON_KEY") ?? "",
  serviceKey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
  cleanupToken: Deno.env.get("HORUS_ACADEMIC_PROJECT_CLEANUP_TOKEN"),
}));
