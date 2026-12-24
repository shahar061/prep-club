-- Run with scripts/test_db.sh. Each block acts as one signed-in user and
-- raises on any unexpected result.
\set ON_ERROR_STOP on
\o /dev/null

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-00000000000a', 'shahar@example.com', '{"full_name": "Shahar"}'),
  ('00000000-0000-0000-0000-00000000000b', 'partner@example.com', '{}'),
  ('00000000-0000-0000-0000-00000000000c', 'stranger@example.com', '{}');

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

-- Profiles are created from the sign-up metadata.
do $$ begin
  assert (select display_name from public.profiles where id = '00000000-0000-0000-0000-00000000000a') = 'Shahar';
  assert (select display_name from public.profiles where id = '00000000-0000-0000-0000-00000000000b') = 'partner';
end $$;

set role authenticated;

-- A creates a kitchen.
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a');
insert into t select 'code', invite_code from public.create_kitchen('  Our kitchen  ');
do $$ begin
  assert (select value from t where key = 'code') ~ '^PREP-[A-HJKMNP-Z2-9]{6}$', 'code format';
  assert (select name from public.kitchens) = 'Our kitchen';
  assert (select count(*) from public.kitchen_members) = 1;
end $$;
select pg_temp.expect_error($$select public.create_kitchen('Second')$$, 'already_in_kitchen');
-- Clients can't write members or codes directly.
select pg_temp.expect_error($$insert into public.kitchen_members values (gen_random_uuid(), auth.uid())$$, '42501');
select pg_temp.expect_error($$update public.kitchens set invite_code = 'PREP-AAAAAA'$$, '42501');
update public.kitchens set name = 'The Saturday crew';

-- B sees nothing yet, then joins with a sloppily typed code.
select pg_temp.act_as('00000000-0000-0000-0000-00000000000b');
do $$ begin
  assert (select count(*) from public.kitchens) = 0, 'B sees no kitchen before joining';
  assert (select count(*) from public.profiles) = 1, 'B sees only own profile';
end $$;
do $$ begin
  assert public.join_kitchen('PREP-ZZZZZZ') is null, 'unknown code';
end $$;
select public.join_kitchen(lower(replace((select value from t where key = 'code'), '-', ' ')));
do $$ begin
  assert (select name from public.kitchens) = 'The Saturday crew';
  assert (select count(*) from public.kitchen_members) = 2;
  assert (select count(*) from public.profiles) = 2, 'B sees A''s profile';
end $$;
-- Joining again is harmless.
select public.join_kitchen((select value from t where key = 'code'));
update public.profiles set display_name = 'Partner';
update public.profiles set display_name = 'hacked' where id = '00000000-0000-0000-0000-00000000000a';

-- C is outside and sees nothing of theirs; repeated bad guesses get blocked.
select pg_temp.act_as('00000000-0000-0000-0000-00000000000c');
do $$ begin
  assert (select count(*) from public.kitchens) = 0;
  assert (select count(*) from public.kitchen_members) = 0;
  assert (select count(*) from public.profiles) = 1;
end $$;
select public.join_kitchen('nope') from generate_series(1, 10);
select pg_temp.expect_error($$select public.join_kitchen((select value from t where key = 'code'))$$, 'too_many_attempts');

-- C makes their own kitchen, then moves into A's (their empty one is removed).
reset role;
delete from public.join_attempts;
set role authenticated;
select public.create_kitchen('Solo');
select public.join_kitchen((select value from t where key = 'code'));
do $$ begin
  assert (select count(*) from public.kitchen_members) = 3;
end $$;
reset role;
do $$ begin
  assert (select count(*) from public.kitchens) = 1, 'empty kitchen deleted';
  assert (select display_name from public.profiles where id = '00000000-0000-0000-0000-00000000000a') = 'Shahar', 'A''s name untouched';
end $$;
set role authenticated;

-- Rotating the code kills the old one.
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a');
insert into t select 'new', public.rotate_invite_code();
do $$ begin
  assert (select value from t where key = 'new') <> (select value from t where key = 'code');
end $$;

-- C leaves; B deletes their account.
select pg_temp.act_as('00000000-0000-0000-0000-00000000000c');
select public.leave_kitchen();
select pg_temp.act_as('00000000-0000-0000-0000-00000000000b');
select public.delete_my_account();
reset role;
do $$ begin
  assert (select count(*) from public.kitchen_members) = 1;
  assert not exists (select 1 from auth.users where id = '00000000-0000-0000-0000-00000000000b');
  assert not exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-00000000000b');
end $$;

-- The anon role can't call anything.
set role anon;
select pg_temp.expect_error($$select public.create_kitchen('x')$$, '42501');
reset role;

\o
\echo 'kitchens_test: all checks passed'
