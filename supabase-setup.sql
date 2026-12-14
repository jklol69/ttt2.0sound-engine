-- Separate, private development library. Does not modify game tables.
create table if not exists public.voice_studio_clips (
  id uuid primary key,
  kind text not null check (kind in ('source','variant')),
  operator text not null,
  reaction text not null check (reaction in ('win','lose')),
  name text not null,
  author text not null,
  source_id uuid references public.voice_studio_clips(id),
  filename text not null,
  bytes integer not null check (bytes > 0 and bytes <= 6291456),
  duration double precision not null check (duration > 0 and duration <= 31),
  processing jsonb,
  context jsonb,
  created_at timestamptz not null default now(),
  check ((kind = 'source' and source_id is null) or (kind = 'variant' and source_id is not null))
);
create index if not exists voice_studio_created_idx on public.voice_studio_clips(created_at desc, id);
alter table public.voice_studio_clips enable row level security;
revoke all on public.voice_studio_clips from public, anon, authenticated;
grant select, insert, delete on public.voice_studio_clips to service_role;
grant update (name) on public.voice_studio_clips to service_role;
insert into storage.buckets (id, name, public, file_size_limit)
values ('grid-duel-voice-studio', 'grid-duel-voice-studio', false, 6291456)
on conflict (id) do update set public=false, file_size_limit=6291456;
-- Restrict this bucket even if the existing project has broader Storage policies.
-- Other buckets are unaffected by this restrictive policy.
drop policy if exists voice_studio_private_only on storage.objects;
create policy voice_studio_private_only on storage.objects
  as restrictive for all to anon, authenticated
  using (bucket_id <> 'grid-duel-voice-studio')
  with check (bucket_id <> 'grid-duel-voice-studio');
-- Server accesses this bucket with service_role only.
notify pgrst, 'reload schema';
