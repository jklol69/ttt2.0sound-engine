-- Combined V2 + V3 migration. Safe to repeat; does not change or delete clips.
grant delete on public.voice_studio_clips to service_role;
grant update (name) on public.voice_studio_clips to service_role;
create index if not exists voice_studio_source_idx on public.voice_studio_clips(source_id);
notify pgrst, 'reload schema';
