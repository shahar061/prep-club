-- Phase 3: the kitchen's shared recipe pool.
--
-- Members read and write their own kitchen's recipes directly; row-level
-- security and column grants decide what they can touch.

create table public.recipes (
  id uuid primary key default gen_random_uuid(),
  kitchen_id uuid not null references public.kitchens (id) on delete cascade,
  added_by uuid default auth.uid() references auth.users (id) on delete set null,
  title text not null check (char_length(btrim(title)) between 1 and 200),
  source text not null default 'manual' check (source in ('reel', 'tiktok', 'manual')),
  source_url text check (source_url ~ '^https?://' and char_length(source_url) <= 2000),
  minutes int not null check (minutes between 0 and 10080),
  -- Portions the ingredient amounts are written for.
  portions int not null check (portions between 1 and 100),
  difficulty text not null default 'easy' check (difficulty in ('easy', 'medium', 'hard')),
  vegetarian boolean not null default false,
  freezes boolean not null default false,
  main_tag text check (char_length(main_tag) <= 40),
  color text not null check (color ~ '^#[0-9A-F]{6}$'),
  -- [{"name": "Rice", "quantity": 300, "unit": "g", "aisle": "pantry", "guessed": false}, ...]
  ingredients jsonb not null default '[]' check (jsonb_typeof(ingredients) = 'array' and pg_column_size(ingredients) <= 65536),
  -- ["Cook the rice.", ...]
  steps jsonb not null default '[]' check (jsonb_typeof(steps) = 'array' and pg_column_size(steps) <= 65536),
  loved boolean not null default false,
  times_cooked int not null default 0 check (times_cooked >= 0),
  -- Removing a recipe sets this instead of deleting the row. It allows undo,
  -- and it reaches the partner's phone: Realtime sends an update through the
  -- kitchen filter and row-level security, which it can't do for a delete.
  removed_at timestamptz,
  created_at timestamptz not null default now()
);
create index recipes_kitchen_created on public.recipes (kitchen_id, created_at desc);

alter table public.recipes enable row level security;

-- Removed recipes stay readable, or the partner would never hear of a removal.
create policy "see your kitchen's recipes" on public.recipes for select to authenticated
  using (kitchen_id = (select public.my_kitchen_id()));

create policy "add recipes to your kitchen" on public.recipes for insert to authenticated
  with check (kitchen_id = (select public.my_kitchen_id()));

create policy "change your kitchen's recipes" on public.recipes for update to authenticated
  using (kitchen_id = (select public.my_kitchen_id()))
  with check (kitchen_id = (select public.my_kitchen_id()));

-- added_by, times_cooked and the timestamps are not the client's to choose.
revoke all on public.recipes from anon, authenticated;
grant select on public.recipes to authenticated;
grant insert (
  kitchen_id, title, source, source_url, minutes, portions, difficulty, vegetarian, freezes, main_tag, color,
  ingredients, steps
) on public.recipes to authenticated;
grant update (loved, removed_at) on public.recipes to authenticated;

-- Counts one more time cooked. A function, so two phones tapping at once
-- count twice instead of overwriting each other.
create function public.mark_recipe_cooked(recipe uuid) returns void
language sql security definer set search_path = '' as $$
  update public.recipes set times_cooked = times_cooked + 1
  where id = recipe and kitchen_id = public.my_kitchen_id() and removed_at is null
$$;
revoke execute on function public.mark_recipe_cooked(uuid) from public, anon;
grant execute on function public.mark_recipe_cooked(uuid) to authenticated;

alter publication supabase_realtime add table public.recipes;
