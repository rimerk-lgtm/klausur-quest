-- Klausur-Quest: einmal im Supabase-Dashboard unter "SQL Editor" ausführen.

-- 1) Fortschritt (eine Zeile pro Person)
create table if not exists public.progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.progress enable row level security;
drop policy if exists "eigener Fortschritt" on public.progress;
create policy "eigener Fortschritt" on public.progress
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 2) Privater Speicher für die Modul-Dateien
insert into storage.buckets (id, name, public)
values ('modules', 'modules', false)
on conflict (id) do update set public = false;

drop policy if exists "Module lesen" on storage.objects;
drop policy if exists "Module schreiben" on storage.objects;
drop policy if exists "Module ändern" on storage.objects;
create policy "Module lesen" on storage.objects for select to authenticated using (bucket_id = 'modules');
create policy "Module schreiben" on storage.objects for insert to authenticated with check (bucket_id = 'modules');
create policy "Module ändern" on storage.objects for update to authenticated using (bucket_id = 'modules');
