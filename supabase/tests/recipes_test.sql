-- Run with scripts/test_db.sh, after kitchens_test.sql on the same database.
\set ON_ERROR_STOP on
\o /dev/null

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'a1@example.com'),
  ('00000000-0000-0000-0000-0000000000b1', 'b1@example.com'),
  ('00000000-0000-0000-0000-0000000000c1', 'c1@example.com');

create function pg_temp.act_as(who text) returns void language sql as $$
  select set_config('request.jwt.claim.sub', who, false);
$$;
create function pg_temp.expect_error(stmt text, expected text) returns void language plpgsql as $$
declare
  got text;
begin
  begin
    execute stmt;
  exception when others then
    if sqlerrm = expected or sqlstate = expected then
      return;
    end if;
    got := sqlerrm || ' (' || sqlstate || ')';
  end;
  raise exception 'expected % but got % from: %', expected, coalesce(got, 'no error'), stmt;
end;
$$;
grant execute on all functions in schema pg_temp to authenticated;
create temp table t (key text primary key, value text);
grant all on t to authenticated;

set role authenticated;

-- A1 and B1 share a kitchen; C1 has their own.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
insert into t select 'kitchen', k.id::text from public.create_kitchen('Shared') k;
insert into t select 'code', invite_code from public.kitchens;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000b1');
select public.join_kitchen((select value from t where key = 'code'));
select pg_temp.act_as('00000000-0000-0000-0000-0000000000c1');
select public.create_kitchen('Elsewhere');

-- A1 adds a recipe; the server fills in who and when.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
with r as (
  insert into public.recipes (kitchen_id, title, minutes, portions, color, ingredients, steps)
  values ((select value from t where key = 'kitchen')::uuid, 'Orzo', 40, 6, '#FFD24A',
          '[{"name": "Orzo", "quantity": 400, "unit": "g", "aisle": "pantry"}]', '["Bake."]')
  returning id
)
insert into t select 'recipe', id::text from r;
do $$ begin
  assert (select added_by from public.recipes) = '00000000-0000-0000-0000-0000000000a1';
  assert (select times_cooked from public.recipes) = 0;
end $$;
select pg_temp.expect_error($$insert into public.recipes (kitchen_id, title, minutes, portions, color)
  values ((select value from t where key = 'kitchen')::uuid, '  ', 1, 1, '#FFFFFF')$$, '23514');
select pg_temp.expect_error($$insert into public.recipes (kitchen_id, title, minutes, portions, color, source_url)
  values ((select value from t where key = 'kitchen')::uuid, 'x', 1, 1, '#FFFFFF', 'javascript:alert(1)')$$, '23514');

-- B1 sees it, loves it, cooks it twice, removes it and brings it back.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000b1');
update public.recipes set loved = true;
select public.mark_recipe_cooked((select value from t where key = 'recipe')::uuid);
select public.mark_recipe_cooked((select value from t where key = 'recipe')::uuid);
do $$ begin
  assert (select loved and times_cooked = 2 from public.recipes), 'B1 can love and cook';
end $$;
update public.recipes set removed_at = now();
select public.mark_recipe_cooked((select value from t where key = 'recipe')::uuid);
do $$ begin
  assert (select removed_at is not null and times_cooked = 2 from public.recipes), 'removed: readable, not cookable';
end $$;
update public.recipes set removed_at = null;
-- The rest is off limits, even inside the kitchen.
select pg_temp.expect_error($$update public.recipes set times_cooked = 99$$, '42501');
select pg_temp.expect_error($$update public.recipes set kitchen_id = gen_random_uuid()$$, '42501');
select pg_temp.expect_error($$delete from public.recipes$$, '42501');

-- C1 can't see, change, cook or add to it.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000c1');
do $$ begin
  assert (select count(*) from public.recipes) = 0, 'C1 sees nothing';
end $$;
update public.recipes set loved = false;
select public.mark_recipe_cooked((select value from t where key = 'recipe')::uuid);
select pg_temp.expect_error($$insert into public.recipes (kitchen_id, title, minutes, portions, color)
  values ((select value from t where key = 'kitchen')::uuid, 'Spam', 1, 1, '#FFFFFF')$$, '42501');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000b1');
do $$ begin
  assert (select loved and times_cooked = 2 from public.recipes), 'untouched by C1';
end $$;

-- A1 deletes their account: the recipe stays for B1. When B1 leaves too, the
-- kitchen goes and takes its recipes along.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select public.delete_my_account();
select pg_temp.act_as('00000000-0000-0000-0000-0000000000b1');
do $$ begin
  assert (select added_by is null from public.recipes), 'recipe outlives who added it';
end $$;
select public.leave_kitchen();
reset role;
do $$ begin
  assert (select count(*) from public.recipes) = 0, 'recipes go with the kitchen';
end $$;

set role anon;
select pg_temp.expect_error($$select * from public.recipes$$, '42501');
reset role;

\o
\echo 'recipes_test: all checks passed'
