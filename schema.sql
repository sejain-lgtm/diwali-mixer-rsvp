-- RSVP storage. Row Level Security means the public (anon) key can only
-- INSERT an RSVP; only signed-in organizers can read the list.

create table if not exists public.rsvps (
  id          bigint generated always as identity primary key,
  created_at  timestamptz not null default now(),
  name        text not null check (char_length(btrim(name)) between 1 and 120),
  email       text not null check (char_length(email) <= 254 and email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  dietary     text not null check (dietary in ('Jain', 'Vegetarian', 'Vegan'))
);

-- One RSVP per email address.
create unique index if not exists rsvps_email_unique on public.rsvps (lower(email));

-- Organizers are invited by an admin; public sign-ups are disabled.
create table if not exists public.organizers (
  user_id uuid primary key references auth.users (id) on delete cascade
);

create or replace function public.is_organizer()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.organizers where user_id = auth.uid());
$$;

alter table public.rsvps enable row level security;
alter table public.organizers enable row level security;

revoke all on public.rsvps from anon, authenticated;
revoke all on public.organizers from anon, authenticated;
grant insert (name, email, dietary) on public.rsvps to anon, authenticated;
grant select on public.rsvps to authenticated;

drop policy if exists "anyone can rsvp" on public.rsvps;
create policy "anyone can rsvp" on public.rsvps
  for insert to anon, authenticated with check (true);

drop policy if exists "organizers can read" on public.rsvps;
create policy "organizers can read" on public.rsvps
  for select to authenticated using (public.is_organizer());
