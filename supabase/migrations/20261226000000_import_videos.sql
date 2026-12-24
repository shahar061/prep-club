-- Videos shared from the phone, on their way to the import server. It reads
-- them with the user's own token and deletes them when the import is done.
-- Everyone has a folder named after their user id, which only they can use.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('import-videos', 'import-videos', false, 45000000, array['video/mp4']);

create policy "read your own import videos" on storage.objects for select to authenticated
  using (bucket_id = 'import-videos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "add your own import videos" on storage.objects for insert to authenticated
  with check (bucket_id = 'import-videos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "delete your own import videos" on storage.objects for delete to authenticated
  using (bucket_id = 'import-videos' and (storage.foldername(name))[1] = (select auth.uid())::text);
