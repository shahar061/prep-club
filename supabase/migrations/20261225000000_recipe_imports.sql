-- Phase 4: turning reels, TikToks and saved videos into draft recipes.
--
-- An import belongs to the person who started it. The worker follows the link
-- and fills in the draft, using that person's own access token, so it can do
-- no more here than they can. Saving the draft adds a normal row to recipes.

create table public.recipe_imports (
  id uuid primary key default gen_random_uuid(),
  requested_by uuid not null references auth.users (id) on delete cascade,
  -- Null when a video file was shared instead of a link.
  source_url text check (source_url ~ '^https?://' and char_length(source_url) <= 2000),
  source text not null check (source in ('reel', 'tiktok', 'manual')),
  language text not null check (language in ('en', 'he')),
  status text not null default 'fetching' check (status in ('fetching', 'watching', 'ready', 'failed')),
  -- The recipe, in the shape of the recipes columns of the same names.
  draft jsonb check (jsonb_typeof(draft) = 'object' and pg_column_size(draft) <= 131072),
  -- Why it failed: unavailable, not_a_recipe, no_credit or failed.
  error text check (char_length(error) <= 40),
  -- Set once the draft is saved or thrown away, so the app stops showing it.
  closed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index recipe_imports_user_created on public.recipe_imports (requested_by, created_at desc);

create function public.touch_recipe_import() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
create trigger recipe_imports_touch before update on public.recipe_imports
  for each row execute function public.touch_recipe_import();

alter table public.recipe_imports enable row level security;

create policy "see your own imports" on public.recipe_imports for select to authenticated
  using (requested_by = (select auth.uid()));

create policy "change your own imports" on public.recipe_imports for update to authenticated
  using (requested_by = (select auth.uid()))
  with check (requested_by = (select auth.uid()));

-- No insert or delete: rows come from start_import, which counts them.
revoke all on public.recipe_imports from anon, authenticated;
grant select on public.recipe_imports to authenticated;
grant update (status, draft, error, closed_at) on public.recipe_imports to authenticated;

-- Starts an import and returns its id. Each one costs a little money, so a
-- person gets 30 a day.
create function public.start_import(link text, link_source text, recipe_language text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  new_id uuid;
begin
  if me is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if public.my_kitchen_id() is null then
    raise exception 'no_kitchen' using errcode = 'P0001';
  end if;

  -- One at a time per person, so parallel calls can't slip past the count.
  perform pg_advisory_xact_lock(hashtextextended('start_import:' || me::text, 0));
  if (select count(*) from public.recipe_imports
      where requested_by = me and created_at > now() - interval '1 day') >= 30 then
    raise exception 'too_many_imports' using errcode = 'P0001';
  end if;

  -- Old drafts have served their purpose.
  delete from public.recipe_imports where requested_by = me and created_at < now() - interval '30 days';

  insert into public.recipe_imports (requested_by, source_url, source, language)
  values (me, link, link_source, recipe_language)
  returning id into new_id;
  return new_id;
end;
$$;

revoke execute on function public.touch_recipe_import(), public.start_import(text, text, text) from public, anon;
grant execute on function public.start_import(text, text, text) to authenticated;
