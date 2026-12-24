-- Run with scripts/test_db.sh, on the same database as the other tests.
\set ON_ERROR_STOP on
\o /dev/null

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a2', 'a2@example.com'),
  ('00000000-0000-0000-0000-0000000000b2', 'b2@example.com');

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

set role authenticated;

-- Without a kitchen there is no pool to import into.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
select pg_temp.expect_error($$select public.start_import('https://www.tiktok.com/@x/video/1', 'tiktok', 'en')$$, 'no_kitchen');
select public.create_kitchen('Imports');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000b2');
select public.create_kitchen('Own');

-- A2 imports a link; the worker, as A2, moves it along; A2 closes it.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
select public.start_import('https://www.tiktok.com/@x/video/1', 'tiktok', 'he');
do $$ begin
  assert (select status = 'fetching' and draft is null and language = 'he' from public.recipe_imports);
end $$;
update public.recipe_imports set status = 'ready', draft = '{"title": "Orzo"}';
do $$ begin
  assert (select status = 'ready' and draft ->> 'title' = 'Orzo' from public.recipe_imports);
end $$;
select pg_temp.expect_error($$update public.recipe_imports set draft = '[]'$$, '23514');
select pg_temp.expect_error($$update public.recipe_imports set status = 'eaten'$$, '23514');
select pg_temp.expect_error($$select public.start_import('javascript:alert(1)', 'reel', 'en')$$, '23514');

-- The count can't be dodged.
select pg_temp.expect_error($$update public.recipe_imports set created_at = '2020-01-01'$$, '42501');
select pg_temp.expect_error($$delete from public.recipe_imports$$, '42501');
select pg_temp.expect_error($$insert into public.recipe_imports (requested_by, source, language)
  values ('00000000-0000-0000-0000-0000000000a2', 'reel', 'en')$$, '42501');

-- B2 can't see or change A2's.
select pg_temp.act_as('00000000-0000-0000-0000-0000000000b2');
do $$ begin
  assert (select count(*) from public.recipe_imports) = 0, 'B2 sees nothing';
end $$;
update public.recipe_imports set draft = null, closed_at = now();
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2');
do $$ begin
  assert (select draft is not null and closed_at is null from public.recipe_imports), 'untouched by B2';
end $$;

-- 30 a day (a video has no link), then no more until tomorrow. Leaving the
-- kitchen doesn't reset it.
do $$ begin
  for i in 1..29 loop
    perform public.start_import(null, 'manual', 'en');
  end loop;
end $$;
select pg_temp.expect_error($$select public.start_import(null, 'manual', 'en')$$, 'too_many_imports');
select public.leave_kitchen();
select public.create_kitchen('Fresh start');
select pg_temp.expect_error($$select public.start_import(null, 'manual', 'en')$$, 'too_many_imports');
reset role;
update public.recipe_imports set created_at = now() - interval '25 hours';
update public.recipe_imports set created_at = now() - interval '31 days' where source = 'tiktok';
set role authenticated;
select public.start_import(null, 'manual', 'en');
do $$ begin
  assert (select count(*) from public.recipe_imports) = 30, 'the month-old one is gone';
end $$;
reset role;

set role anon;
select pg_temp.expect_error($$select * from public.recipe_imports$$, '42501');
select pg_temp.expect_error($$select public.start_import(null, 'manual', 'en')$$, '42501');
reset role;

\o
\echo 'recipe_imports_test: all checks passed'
