-- 빈 Postgres에 extensions.pgcrypto와 anon 역할을 만들고 web/server.sql을 넣은 뒤 돌린다
\set ON_ERROR_STOP on
set role anon;
do $$
declare a jsonb; b jsonb; t text; i integer;
begin
  perform set_config('request.headers', '{"cf-connecting-ip":"1.1.1.1"}', false);
  foreach t in array array['a', '가', '가나다라마바사', '가a', 'ㄱㄴ', '가 나', ''] loop assert jjys_join(t, '1234')->>'why' = 'name', t; end loop;
  foreach t in array array['123', '12345', 'abcd', '', '１２３４'] loop assert jjys_join('홍길동', t)->>'why' = 'pin', t; end loop;
  a := jjys_join('홍길동', '1234'); assert (a->>'ok')::bool and a->>'code' = '' and not (a->>'admin')::bool, a::text;
  assert jjys_join('홍길동', '9999')->>'why' = 'taken';
  assert jjys_join(normalize('홍길동', NFD), '9999')->>'why' = 'taken';
  assert (jjys_login('홍길동', '1234')->>'ok')::bool;
  assert jjys_login('홍길동', '0000')->>'why' = 'wrong' and jjys_login('없는사람', '0000')->>'why' = 'wrong';
  t := a->>'token';
  b := jjys_save(t, 0, 'page-one', 'DESSERT1.x', '{"lv":3}'); assert (b->>'rev')::int = 1, b::text;
  assert (jjys_save(t, 0, 'page-one', 'DESSERT1.y', '{}')->>'rev')::int = 2, '답을 못 받은 같은 화면';
  assert jjys_save(t, 0, 'page-two', 'DESSERT1.z', '{}')->>'why' = 'newer', '낡은 화면은 막는다';
  assert jjys_load(t)->>'code' = 'DESSERT1.y';
  assert jjys_save(t, 2, 'page-two', 'junk', '{}')->>'why' = 'bad' and jjys_save('no', 2, 'page-two', 'DESSERT1.z', '{}')->>'why' = 'out';
  assert jjys_players(t)->>'why' = 'no' and jjys_players('x')->>'why' = 'out' and jjys_players(null)->>'why' = 'out';
  for i in 1..4 loop assert jjys_login('홍길동', '0000')->>'why' = 'wrong', i::text; end loop;
  assert jjys_login('홍길동', '1234')->>'why' = 'locked', '다섯 번 틀리면 잠긴다';
  perform set_config('request.headers', '{"cf-connecting-ip":"2.2.2.2"}', false);
  assert (jjys_login('홍길동', '1234')->>'ok')::bool, '다른 곳의 주인은 들어간다';
  perform jjys_logout(t); assert jjys_load(t)->>'why' = 'out';
  begin perform 1 from jjys.player; raise exception 'open'; exception when insufficient_privilege then null; end;
  begin perform jjys.who('x'); raise exception 'open'; exception when insufficient_privilege then null; end;
end $$;
reset role;
update jjys.player set admin = true where name = '홍길동';
set role anon;
do $$ declare a jsonb; begin
  a := jjys_login('홍길동', '1234'); assert (a->>'admin')::bool;
  a := jjys_players(a->>'token'); assert jsonb_array_length(a->'list') = 1 and a::text !~ 'pin|token', a::text;
end $$;
select '계정 검사 통과';
