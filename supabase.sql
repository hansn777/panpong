-- 팬퐁 기록. 한 사람에 한 줄, 본인만 읽고 쓴다
create table if not exists public.panpong_saves (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null default '{}'::jsonb check (jsonb_typeof(data) = 'object' and pg_column_size(data) < 32768),
  updated_at timestamptz not null default now()
);
alter table public.panpong_saves enable row level security;
revoke all on public.panpong_saves from anon, authenticated;
grant select, insert, update on public.panpong_saves to authenticated;
create policy "panpong own select" on public.panpong_saves for select to authenticated using ((select auth.uid()) = user_id);
create policy "panpong own insert" on public.panpong_saves for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "panpong own update" on public.panpong_saves for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create or replace function public.panpong_touch() returns trigger language plpgsql set search_path to '' as $$ begin new.updated_at := now(); return new; end $$;
create or replace trigger panpong_touch before update on public.panpong_saves for each row execute function public.panpong_touch();
revoke execute on function public.panpong_touch() from public, anon, authenticated;
-- 탈퇴: 로그인한 본인의 계정을 지운다. 기록도 함께 지워진다
create or replace function public.panpong_leave() returns void language sql security definer set search_path to '' as $$ delete from auth.users where id = (select auth.uid()); $$;
revoke execute on function public.panpong_leave() from public, anon;
grant execute on function public.panpong_leave() to authenticated;
