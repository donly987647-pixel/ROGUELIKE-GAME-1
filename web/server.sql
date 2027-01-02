-- 줍줍용사 계정과 저장 (Supabase). 표는 바깥에서 닿지 않는 jjys 스키마에 두고, public.jjys_* 함수로만 드나든다.
-- 관리자 지정은 여기 적지 않는다: update jjys.player set admin = true where name = '…'
create schema if not exists jjys;
revoke all on schema jjys from public, anon, authenticated;

create table if not exists jjys.player (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (name ~ '^[가-힣]{2,6}$'),
  pin text not null,
  admin boolean not null default false,
  rev integer not null default 0,
  last_by text not null default '',
  code text not null default '' check (length(code) <= 1500000),
  sum jsonb not null default '{}'::jsonb,
  made timestamptz not null default now(),
  seen timestamptz not null default now(),
  saved timestamptz
);
create table if not exists jjys.session (
  token text primary key, -- sha256만 둔다
  player uuid not null references jjys.player on delete cascade,
  until timestamptz not null
);
create index if not exists session_player on jjys.session (player);
create table if not exists jjys.tries ( -- 비밀번호가 짧으니 여러 번 틀리면 막는다
  k text primary key, n integer not null, since timestamptz not null
);
alter table jjys.player enable row level security;
alter table jjys.session enable row level security;
alter table jjys.tries enable row level security;
revoke all on all tables in schema jjys from public, anon, authenticated;

create or replace function jjys.ip() returns text language sql stable set search_path = '' as $$
  select coalesce(h->>'cf-connecting-ip', split_part(h->>'x-forwarded-for', ',', 1), '?')
  from (select coalesce(nullif(current_setting('request.headers', true), ''), '{}')::json as h) q $$;

-- 한 번 세고, 한도를 넘으면 false. wide 동안의 횟수가 lim을 넘으면 그 기간이 끝날 때까지 막힌다
create or replace function jjys.count_up(key text, lim integer, wide interval) returns boolean language plpgsql set search_path = '' as $$
declare c integer;
begin
  insert into jjys.tries as t (k, n, since) values (key, 1, now())
  on conflict (k) do update set n = case when t.since < now() - wide then 1 else t.n + 1 end, since = case when t.since < now() - wide then now() else t.since end
  returning n into c;
  return c <= lim;
end $$;

create or replace function jjys.open(pl jjys.player) returns jsonb language plpgsql set search_path = '' as $$
declare t text := encode(extensions.gen_random_bytes(32), 'hex');
begin
  delete from jjys.session where until < now();
  delete from jjys.tries where since < now() - interval '2 days';
  insert into jjys.session values (encode(extensions.digest(t, 'sha256'), 'hex'), pl.id, now() + interval '90 days');
  delete from jjys.session where token in (select token from jjys.session where player = pl.id order by until desc offset 10);
  return jsonb_build_object('ok', true, 'token', t, 'id', pl.id, 'name', pl.name, 'admin', pl.admin, 'rev', pl.rev, 'by', pl.last_by, 'code', pl.code);
end $$;

create or replace function jjys.who(t text) returns jjys.player language sql stable set search_path = '' as $$
  select p from jjys.session s join jjys.player p on p.id = s.player
  where s.token = encode(extensions.digest(coalesce(t, ''), 'sha256'), 'hex') and s.until > now() $$;

create or replace function public.jjys_join(p_name text, p_pin text) returns jsonb language plpgsql security definer set search_path = '' as $$
declare nm text := normalize(coalesce(p_name, ''), NFC); pl jjys.player;
begin
  if nm !~ '^[가-힣]{2,6}$' then return '{"ok":false,"why":"name"}'; end if;
  if coalesce(p_pin, '') !~ '^[0-9]{4}$' then return '{"ok":false,"why":"pin"}'; end if;
  if exists (select 1 from jjys.player where name = nm) then return '{"ok":false,"why":"taken"}'; end if;
  if not jjys.count_up('join:' || jjys.ip(), 10, interval '1 hour') then return '{"ok":false,"why":"slow"}'; end if;
  if not jjys.count_up('join', 500, interval '1 day') then return '{"ok":false,"why":"slow"}'; end if;
  insert into jjys.player (name, pin) values (nm, extensions.crypt(p_pin, extensions.gen_salt('bf', 8))) on conflict (name) do nothing returning * into pl;
  if pl.id is null then return '{"ok":false,"why":"taken"}'; end if;
  return jjys.open(pl);
end $$;

create or replace function public.jjys_login(p_name text, p_pin text) returns jsonb language plpgsql security definer set search_path = '' as $$
declare nm text := normalize(coalesce(p_name, ''), NFC); pl jjys.player; a text; b text;
begin
  if nm !~ '^[가-힣]{2,6}$' or coalesce(p_pin, '') !~ '^[0-9]{4}$' then return '{"ok":false,"why":"wrong"}'; end if;
  select * into pl from jjys.player where name = nm for update; -- 한꺼번에 여러 번 찔러도 차례로 센다
  a := 'login:' || nm || ':' || jjys.ip(); b := 'login:' || nm;
  -- 먼저 세고, 맞으면 되돌린다. 같은 곳에서 10분에 5번, 한 아이디에 하루 40번, 한 곳에서 1시간에 60번
  if not jjys.count_up(a, 5, interval '10 minutes') then return '{"ok":false,"why":"locked"}'; end if;
  if not jjys.count_up('ip:' || jjys.ip(), 60, interval '1 hour') then return '{"ok":false,"why":"locked"}'; end if;
  if not jjys.count_up(b, 40, interval '1 day') then return '{"ok":false,"why":"locked"}'; end if;
  if pl.id is null or pl.pin <> extensions.crypt(p_pin, pl.pin) then return '{"ok":false,"why":"wrong"}'; end if;
  delete from jjys.tries where k = a;
  update jjys.tries set n = greatest(0, n - 1) where k in (b, 'ip:' || jjys.ip());
  update jjys.player set seen = now() where id = pl.id;
  return jjys.open(pl);
end $$;

create or replace function public.jjys_load(p_token text) returns jsonb language plpgsql security definer set search_path = '' as $$
declare pl jjys.player := jjys.who(p_token);
begin
  if pl.id is null then return '{"ok":false,"why":"out"}'; end if;
  update jjys.player set seen = now() where id = pl.id;
  update jjys.session set until = now() + interval '90 days' where token = encode(extensions.digest(p_token, 'sha256'), 'hex');
  return jsonb_build_object('ok', true, 'id', pl.id, 'name', pl.name, 'admin', pl.admin, 'rev', pl.rev, 'by', pl.last_by, 'code', pl.code);
end $$;

-- 다른 기기가 먼저 저장했으면 덮지 않는다. 같은 화면(p_by)이 답을 못 받고 다시 보낸 것은 받는다
create or replace function public.jjys_save(p_token text, p_rev integer, p_by text, p_code text, p_sum jsonb) returns jsonb language plpgsql security definer set search_path = '' as $$
declare pl jjys.player := jjys.who(p_token); r integer;
begin
  if pl.id is null then return '{"ok":false,"why":"out"}'; end if;
  if p_code is null or length(p_code) > 1500000 or p_code !~ '^DESSERT1\.' or length(coalesce(p_by, '')) not between 8 and 64 or length(p_sum::text) > 20000 then return '{"ok":false,"why":"bad"}'; end if;
  update jjys.player set code = p_code, sum = coalesce(p_sum, '{}'::jsonb), rev = rev + 1, last_by = p_by, saved = now(), seen = now()
  where id = pl.id and (rev = p_rev or last_by = p_by) returning rev into r;
  if r is null then return '{"ok":false,"why":"newer"}'; end if;
  return jsonb_build_object('ok', true, 'rev', r);
end $$;

create or replace function public.jjys_logout(p_token text) returns jsonb language plpgsql security definer set search_path = '' as $$
begin
  delete from jjys.session where token = encode(extensions.digest(coalesce(p_token, ''), 'sha256'), 'hex');
  return '{"ok":true}';
end $$;

create or replace function public.jjys_players(p_token text) returns jsonb language plpgsql security definer set search_path = '' as $$
declare pl jjys.player := jjys.who(p_token);
begin
  if pl.id is null then return '{"ok":false,"why":"out"}'; end if;
  if not pl.admin then return '{"ok":false,"why":"no"}'; end if;
  return jsonb_build_object('ok', true, 'now', now(), 'list', (select coalesce(jsonb_agg(jsonb_build_object('name', name, 'made', made, 'seen', seen, 'saved', saved, 'sum', sum) order by seen desc), '[]'::jsonb)
    from (select * from jjys.player order by seen desc limit 500) q));
end $$;

revoke all on all functions in schema jjys from public, anon, authenticated;
revoke all on function public.jjys_join(text, text), public.jjys_login(text, text), public.jjys_load(text), public.jjys_save(text, integer, text, text, jsonb), public.jjys_logout(text), public.jjys_players(text) from public, authenticated;
grant execute on function public.jjys_join(text, text), public.jjys_login(text, text), public.jjys_load(text), public.jjys_save(text, integer, text, text, jsonb), public.jjys_logout(text), public.jjys_players(text) to anon;
