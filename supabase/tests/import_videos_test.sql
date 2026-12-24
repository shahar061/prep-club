-- Run with scripts/test_db.sh, on the same database as the other tests.
\set ON_ERROR_STOP on
\o /dev/null

set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a3', false);
insert into storage.objects (bucket_id, name) values ('import-videos', '00000000-0000-0000-0000-0000000000a3/1.mp4');
do $$ begin
  assert (select count(*) from storage.objects) = 1, 'you see your own video';
  begin
    insert into storage.objects (bucket_id, name) values ('import-videos', '00000000-0000-0000-0000-0000000000b3/1.mp4');
    raise exception 'wrote to someone else''s folder';
  exception when insufficient_privilege then
  end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000b3', false);
delete from storage.objects;
do $$ begin
  assert (select count(*) from storage.objects) = 0, 'others see nothing';
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000a3', false);
do $$ begin
  assert (select count(*) from storage.objects) = 1, 'and can''t delete it';
end $$;
delete from storage.objects;
do $$ begin
  assert (select count(*) from storage.objects) = 0, 'you can delete your own';
end $$;
reset role;

\o
\echo 'import_videos_test: all checks passed'
