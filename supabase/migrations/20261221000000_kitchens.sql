-- Phase 2: profiles, shared kitchens and invite codes.
--
-- Clients never write these tables directly. Reads go through row-level
-- security (you see your own kitchen and its members), and every change goes
-- through the security-definer functions at the bottom, which check the
-- caller with auth.uid().

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 40),
  created_at timestamptz not null default now()
);

create table public.kitchens (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 40),
  invite_code text not null unique,
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);

-- One kitchen per person: user_id is unique.
create table public.kitchen_members (
  kitchen_id uuid not null references public.kitchens (id) on delete cascade,
  user_id uuid not null unique references auth.users (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (kitchen_id, user_id)
);

-- Failed invite-code guesses, for rate limiting join_kitchen.
create table public.join_attempts (
  user_id uuid not null references auth.users (id) on delete cascade,
  attempted_at timestamptz not null default now()
);
create index join_attempts_user_time on public.join_attempts (user_id, attempted_at);

-- ---------------------------------------------------------------------------
-- New users get a profile, named from their Google name or email.
-- ---------------------------------------------------------------------------

create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    left(coalesce(
      nullif(new.raw_user_meta_data ->> 'full_name', ''),
      nullif(new.raw_user_meta_data ->> 'name', ''),
      split_part(coalesce(new.email, ''), '@', 1)
    ), 40)
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------

-- The caller's kitchen. Security definer so policies can use it without
-- recursing into kitchen_members' own policy.
create function public.my_kitchen_id() returns uuid
language sql stable security definer set search_path = '' as $$
  select kitchen_id from public.kitchen_members where user_id = auth.uid()
$$;

alter table public.profiles enable row level security;
alter table public.kitchens enable row level security;
alter table public.kitchen_members enable row level security;
alter table public.join_attempts enable row level security;

create policy "see yourself and your kitchen mates" on public.profiles for select to authenticated
  using (
    id = (select auth.uid())
    or id in (select user_id from public.kitchen_members where kitchen_id = (select public.my_kitchen_id()))
  );

create policy "edit your own profile" on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy "see your kitchen" on public.kitchens for select to authenticated
  using (id = (select public.my_kitchen_id()));

create policy "rename your kitchen" on public.kitchens for update to authenticated
  using (id = (select public.my_kitchen_id()))
  with check (id = (select public.my_kitchen_id()));

create policy "see your kitchen's members" on public.kitchen_members for select to authenticated
  using (kitchen_id = (select public.my_kitchen_id()));

-- join_attempts has no policies: only the functions below touch it.

-- Narrow what the client roles can do at all; policies narrow it further.
revoke all on public.profiles, public.kitchens, public.kitchen_members, public.join_attempts from anon, authenticated;
grant select on public.profiles, public.kitchens, public.kitchen_members to authenticated;
grant update (display_name) on public.profiles to authenticated;
grant update (name) on public.kitchens to authenticated;

-- ---------------------------------------------------------------------------
-- Functions the app calls
-- ---------------------------------------------------------------------------

-- 'PREP-' plus 6 characters without look-alikes (no 0/O, 1/I/L).
create function public.new_invite_code() returns text
language plpgsql volatile set search_path = '' as $$
declare
  alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  bytes bytea := uuid_send(gen_random_uuid());
  code text := 'PREP-';
begin
  for i in 0..5 loop
    code := code || substr(alphabet, (get_byte(bytes, i) % length(alphabet)) + 1, 1);
  end loop;
  return code;
end;
$$;

-- Removes the caller from their kitchen; an empty kitchen is deleted.
create function public.leave_kitchen() returns void
language plpgsql security definer set search_path = '' as $$
declare
  k uuid;
begin
  delete from public.kitchen_members where user_id = auth.uid() returning kitchen_id into k;
  if k is not null and not exists (select 1 from public.kitchen_members where kitchen_id = k) then
    delete from public.kitchens where id = k;
  end if;
end;
$$;

create function public.create_kitchen(kitchen_name text) returns public.kitchens
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  k public.kitchens;
begin
  if me is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if exists (select 1 from public.kitchen_members where user_id = me) then
    raise exception 'already_in_kitchen' using errcode = 'P0001';
  end if;

  loop
    begin
      insert into public.kitchens (name, invite_code, created_by)
      values (left(btrim(kitchen_name), 40), public.new_invite_code(), me)
      returning * into k;
      exit;
    exception when unique_violation then
      -- Code collision: draw another.
    end;
  end loop;

  insert into public.kitchen_members (kitchen_id, user_id) values (k.id, me);
  return k;
end;
$$;

-- Joins the kitchen with this invite code and returns it, or returns null
-- when no kitchen has that code. (Null rather than an error, because an error
-- would roll back the attempt that the rate limit counts.) Someone already in
-- another kitchen leaves it first; the app asks before doing that.
create function public.join_kitchen(code text) returns public.kitchens
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  normalized text;
  k public.kitchens;
  max_members constant int := 6;
begin
  if me is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;

  if (select count(*) from public.join_attempts
      where user_id = me and attempted_at > now() - interval '1 hour') >= 10 then
    raise exception 'too_many_attempts' using errcode = 'P0001';
  end if;

  -- Accept "prep-ab3k9x", "AB3K9X", "PREP AB3 K9X" and so on.
  normalized := regexp_replace(upper(coalesce(code, '')), '[^A-Z0-9]', '', 'g');
  if left(normalized, 4) = 'PREP' and length(normalized) = 10 then
    normalized := substr(normalized, 5);
  end if;

  select * into k from public.kitchens where invite_code = 'PREP-' || normalized;
  if not found then
    insert into public.join_attempts (user_id) values (me);
    return null;
  end if;

  if exists (select 1 from public.kitchen_members where user_id = me and kitchen_id = k.id) then
    return k;
  end if;

  -- Lock the kitchen row so two joins can't both squeeze past the cap.
  perform 1 from public.kitchens where id = k.id for update;
  if (select count(*) from public.kitchen_members where kitchen_id = k.id) >= max_members then
    raise exception 'kitchen_full' using errcode = 'P0001';
  end if;

  perform public.leave_kitchen();
  insert into public.kitchen_members (kitchen_id, user_id) values (k.id, me);
  return k;
end;
$$;

-- Gives the caller's kitchen a fresh code, so an old shared code stops working.
create function public.rotate_invite_code() returns text
language plpgsql security definer set search_path = '' as $$
declare
  k uuid := public.my_kitchen_id();
  code text;
begin
  if k is null then
    raise exception 'no_kitchen' using errcode = 'P0001';
  end if;
  loop
    begin
      update public.kitchens set invite_code = public.new_invite_code() where id = k returning invite_code into code;
      return code;
    exception when unique_violation then
    end;
  end loop;
end;
$$;

-- Deletes the caller's account and everything that is only theirs.
create function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  perform public.leave_kitchen();
  delete from auth.users where id = auth.uid();
end;
$$;

revoke execute on function
  public.handle_new_user(), public.my_kitchen_id(), public.new_invite_code(), public.leave_kitchen(),
  public.create_kitchen(text), public.join_kitchen(text), public.rotate_invite_code(), public.delete_my_account()
  from public, anon;
grant execute on function
  public.my_kitchen_id(), public.leave_kitchen(), public.create_kitchen(text), public.join_kitchen(text),
  public.rotate_invite_code(), public.delete_my_account()
  to authenticated;

-- ---------------------------------------------------------------------------
-- Realtime: the kitchen screen updates the moment a partner joins.
-- ---------------------------------------------------------------------------

alter publication supabase_realtime add table public.kitchen_members, public.kitchens;
