-- ============================================================================
-- RSVPs FROM INVITED GUESTS ONLY, WITHIN THEIR SEATS.  Run in the Supabase SQL Editor
-- (safe to run again: if you ran the earlier version, run this one to add the seat limit).
-- A reply is accepted (and sent to Telegram) only when it carries the id of a
-- guest on this wedding's guest list, which is what a personal link contains.
-- Replies from the general link, or sent straight to the API, are rejected
-- before they are saved, so they never reach the Telegram bot.
-- ============================================================================
alter table rsvps add column if not exists guest_id uuid;

create or replace function public.rsvp_guests_only() returns trigger language plpgsql security definer set search_path = public as
$$ declare s int;
begin
  if coalesce(auth.jwt() ->> 'role', '') = 'authenticated' then return new; end if;   -- signed-in admins are not restricted
  select g.seats into s from guests g where g.id = new.guest_id and g.event_id = new.event_id;
  if new.guest_id is null or not found then
    raise exception 'Please use your personal invitation link to reply.';
  end if;
  if new.attending <> 'no' and new.number_of_guests > coalesce(s, 1) then
    raise exception 'Your invitation is for % guest(s) at most.', coalesce(s, 1);   -- seats cannot be raised by editing the link
  end if;
  return new;
end $$;
revoke all on function public.rsvp_guests_only() from public, anon, authenticated;
drop trigger if exists rsvp_guests_only on public.rsvps;
create trigger rsvp_guests_only before insert on public.rsvps for each row execute function public.rsvp_guests_only();
