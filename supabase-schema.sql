-- Quantum Academy RP database setup (Supabase)
-- Run this entire file in Supabase SQL Editor after creating a project.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text,
 role text not null default 'viewer' check (role in ('owner','editor','viewer')),
 created_at timestamptz not null default now()
);
create or replace function public.is_archive_editor()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role in ('owner','editor')) $$;
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$ begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name',split_part(new.email,'@',1))) on conflict(id) do nothing; return new; end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
create table if not exists public.entries(
 id uuid primary key default gen_random_uuid(),
 type text not null check(type in ('characters','rpg','gallery','world','families','equipment','stories')),
 title text not null,
 subtitle text default '',
 description text default '',
 data jsonb not null default '{}'::jsonb,
 created_by uuid references auth.users(id),
 updated_by uuid references auth.users(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.entries enable row level security;
drop policy if exists "Public can read entries" on public.entries;
create policy "Public can read entries" on public.entries for select using (true);
drop policy if exists "Editors can insert entries" on public.entries;
create policy "Editors can insert entries" on public.entries for insert with check (public.is_archive_editor() and created_by=auth.uid());
drop policy if exists "Editors can update entries" on public.entries;
create policy "Editors can update entries" on public.entries for update using (public.is_archive_editor()) with check (public.is_archive_editor());
drop policy if exists "Editors can delete entries" on public.entries;
create policy "Editors can delete entries" on public.entries for delete using (public.is_archive_editor());
drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile" on public.profiles for select using (id=auth.uid() or public.is_archive_editor());
drop policy if exists "Users can update own display name" on public.profiles;
create policy "Users can update own display name" on public.profiles for update using (id=auth.uid()) with check (id=auth.uid());
revoke update on public.profiles from authenticated;
grant update(display_name) on public.profiles to authenticated;
-- Artwork bucket: public viewing, editor-only uploads/deletes.
insert into storage.buckets(id,name,public) values('archive-art','archive-art',true) on conflict(id) do nothing;
drop policy if exists "Public can view archive art" on storage.objects;
create policy "Public can view archive art" on storage.objects for select using(bucket_id='archive-art');
drop policy if exists "Editors can upload archive art" on storage.objects;
create policy "Editors can upload archive art" on storage.objects for insert with check(bucket_id='archive-art' and public.is_archive_editor());
drop policy if exists "Editors can update archive art" on storage.objects;
create policy "Editors can update archive art" on storage.objects for update using(bucket_id='archive-art' and public.is_archive_editor()) with check(bucket_id='archive-art' and public.is_archive_editor());
drop policy if exists "Editors can delete archive art" on storage.objects;
create policy "Editors can delete archive art" on storage.objects for delete using(bucket_id='archive-art' and public.is_archive_editor());
-- OWNER SETUP:
-- 1) Invite your own email in Supabase Authentication > Users > Invite user.
-- 2) After accepting and signing in once, run:
-- update public.profiles set role='owner' where id=(select id from auth.users where email='YOUR_EMAIL');
-- 3) Invite members in Authentication > Users. To authorize editing, run:
-- update public.profiles set role='editor' where id=(select id from auth.users where email='MEMBER_EMAIL');
-- Keep public sign-ups disabled. Never expose a service_role key in website files.

insert into public.entries(type,title,subtitle,description,data) select 'characters','Gaien','Woodkind · Fox · Evoker · Stellaris','A nine-tailed fox with gravity and healing magic. Likes Stellaris members, Serafina and hugs; dislikes needless violence.','{"stats":{"offense":0,"defense":3,"speed":4,"healing":5,"support":5,"utility":4}}'::jsonb where not exists(select 1 from public.entries where type='characters' and title='Gaien');
insert into public.entries(type,title,subtitle,description,data) select 'characters','Serafina','Moon Fairy · Princess','An ethereal Moon Fairy princess with long pink hair, pale blue eyes, translucent nebula wings and a celestial moon bow.','{}'::jsonb where not exists(select 1 from public.entries where type='characters' and title='Serafina');
insert into public.entries(type,title,subtitle,description,data) select 'characters','Verdant','Spiritborne · Evoker','A spiritborne evoker connected to the forest and fruits. Dislikes the Quantum Realm, Gaien and Ryker.','{"stats":{"offense":4,"defense":2,"speed":2,"healing":0,"support":3,"utility":5}}'::jsonb where not exists(select 1 from public.entries where type='characters' and title='Verdant');