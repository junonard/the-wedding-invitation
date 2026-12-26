-- ============================================================================
-- DELETED GUESTS LOSE THEIR LINK.  Run ONCE in the Supabase SQL Editor.
-- Lets the invitation page ask "is this guest still on the list?" for a given
-- personal link. It returns only true or false and exposes no guest details.
-- Until this is run, personal links keep working as before.
-- ============================================================================
create or replace function public.guest_active(eid uuid, gid uuid) returns boolean language sql stable security definer set search_path = public as
$$ select exists (select 1 from guests where id = gid and event_id = eid) $$;
revoke all on function public.guest_active(uuid, uuid) from public;
grant execute on function public.guest_active(uuid, uuid) to anon, authenticated;
