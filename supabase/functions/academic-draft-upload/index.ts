import { createAcademicDraftUploadHandler } from "./server.ts";

Deno.serve(createAcademicDraftUploadHandler({
  url: Deno.env.get("SUPABASE_URL") ?? "",
  publicKey: Deno.env.get("SUPABASE_ANON_KEY") ?? "",
  serviceKey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
  cleanupToken: Deno.env.get("HORUS_ACADEMIC_VIDEO_CLEANUP_TOKEN"),
}));
