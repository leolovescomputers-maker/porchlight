-- Porchlight's database. Run once in a new Supabase project, then turn on
-- "Allow anonymous sign-ins" and put the project's URL and publishable key in index.html (SB).
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table public.members (
  id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (name ~ '^[A-Za-z0-9_]([A-Za-z0-9_ ]{1,14})[A-Za-z0-9_]$' and name !~ '  '
    and lower(name) not in ('porchlight','someone','rhubarbqueen','dialtonedan','gull_watcher','velvet_toad','the lamplighter')),
  town text not null default '' check (char_length(town) <= 30),
  about text not null default '' check (char_length(about) <= 160),
  lamp text not null default '#ffe39a' check (lamp ~ '^#[0-9a-f]{6}$'),
  joined timestamptz not null default now()
);
create unique index members_name_key on public.members (lower(name));

create table public.messages (
  id bigint generated always as identity primary key,
  member uuid not null default auth.uid() references public.members(id) on delete cascade,
  room text not null check (room in ('The Front Steps','Night Owls','Trading Post')),
  body text not null check (char_length(btrim(body)) between 1 and 200),
  created_at timestamptz not null default now()
);
create index messages_room_idx on public.messages (room, id desc);
create index messages_member_idx on public.messages (member, created_at desc);

alter table public.members enable row level security;
alter table public.messages enable row level security;

revoke all on public.members, public.messages from anon, authenticated;
grant select on public.members, public.messages to anon, authenticated;
grant insert (name, town, about, lamp), update (name, town, about, lamp), delete on public.members to authenticated;
grant insert (room, body), delete on public.messages to authenticated;

create policy "anyone reads members" on public.members for select to anon, authenticated using (true);
create policy "sign up as yourself" on public.members for insert to authenticated with check (id = (select auth.uid()));
create policy "edit yourself" on public.members for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));
create policy "close your own account" on public.members for delete to authenticated using (id = (select auth.uid()));
create policy "anyone reads messages" on public.messages for select to anon, authenticated using (true);
create policy "talk as yourself" on public.messages for insert to authenticated with check (member = (select auth.uid()));
create policy "delete your own messages" on public.messages for delete to authenticated using (member = (select auth.uid()));

-- At most 10 messages a minute each; each parlor keeps its newest 500.
create function private.message_limit() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.messages m where m.member = new.member and m.created_at > now() - interval '1 minute') >= 10 then
    raise exception 'Slow down a little' using errcode = 'P0001';
  end if;
  return new;
end $$;
create function private.message_prune() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  delete from public.messages where room = new.room and id <= (select id from public.messages where room = new.room order by id desc offset 500 limit 1);
  return null;
end $$;
revoke all on function private.message_limit(), private.message_prune() from public, anon, authenticated;
create trigger message_limit before insert on public.messages for each row execute function private.message_limit();
create trigger message_prune after insert on public.messages for each row execute function private.message_prune();

alter publication supabase_realtime add table public.members, public.messages;

-- Reports: people can send them but never read them. Read them in the Supabase table editor.
create table public.reports (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  reason text not null check (reason in ('Mean or threatening','Spam','Sexual or gross','Sharing private info','Something else')),
  member uuid not null,
  member_name text not null,
  message_id bigint,
  evidence text not null,
  reporter uuid not null default auth.uid(),
  unique nulls not distinct (reporter, member, message_id)
);
alter table public.reports enable row level security;
revoke all on public.reports from anon, authenticated;
grant insert (reason, member, message_id) on public.reports to authenticated;
create policy "members report others" on public.reports for insert to authenticated
  with check (reporter = (select auth.uid()) and member <> (select auth.uid()) and exists (select 1 from public.members m where m.id = (select auth.uid())));

-- The name and evidence are copied by the database, so a reporter cannot make them up.
create function private.report_fill() returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.reports r where r.reporter = new.reporter and r.created_at > now() - interval '1 hour') >= 10 then
    raise exception 'Too many reports' using errcode = 'P0001';
  end if;
  select m.name, 'Profile: ' || m.name || ' / ' || m.town || ' / ' || m.about into new.member_name, new.evidence from public.members m where m.id = new.member;
  if not found then raise exception 'Already gone' using errcode = 'P0002'; end if;
  if new.message_id is not null then
    select g.room || ': ' || g.body into new.evidence from public.messages g where g.id = new.message_id and g.member = new.member;
    if not found then raise exception 'Already gone' using errcode = 'P0002'; end if;
  end if;
  return new;
end $$;
revoke all on function private.report_fill() from public, anon, authenticated;
create trigger report_fill before insert on public.reports for each row execute function private.report_fill();
