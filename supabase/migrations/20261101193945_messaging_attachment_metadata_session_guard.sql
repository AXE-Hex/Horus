CREATE OR REPLACE FUNCTION public.get_chat_message_attachments(p_message_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.chat_live_session();
 PERFORM private.require_accessible_message(p_message_id,p_created_at);
 RETURN (SELECT coalesce(jsonb_agg(to_jsonb(a)-'object_path'-'owner_id'-'sha256' ORDER BY a.created_at,a.id),'[]'::jsonb)
 FROM private.chat_attachments a WHERE a.message_id=p_message_id AND a.message_created_at=p_created_at AND a.state='linked');
END;
$$;
NOTIFY pgrst,'reload schema';
