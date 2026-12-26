-- Supabase > SQL Editor 에 통째로 붙여넣고 Run
-- 이름/닉네임/개별 답변은 저장하지 않고, 유형(A~E)과 시각만 저장합니다.
create table if not exists public.submissions (
  id bigint generated always as identity primary key,
  type text not null check (type in ('A','B','C','D','E')),
  created_at timestamptz not null default now()
);

alter table public.submissions enable row level security;
revoke all on public.submissions from anon, authenticated;  -- 테이블 직접 접근 차단

-- 팀(A~D)당 최대 8명, 팀 간 차이는 최대 1명 (참여 20명 이상이면 팀당 최소 5명). 등록되면 true, 마감이면 false.
drop function if exists public.submit_result(text);
create function public.submit_result(t text) returns boolean
language plpgsql security definer set search_path = public as $$
declare mine int; lowest int;
begin
  if t is null or t not in ('A','B','C','D') then raise exception 'invalid type'; end if;
  perform pg_advisory_xact_lock(hashtext('koinonia_submit'));  -- 동시 제출을 한 줄로 세움
  select min(c.n) into lowest from (
    select count(x.id) as n from unnest(array['A','B','C','D']) as k
    left join public.submissions x on x.type = k group by k) c;
  select count(*) into mine from public.submissions s where s.type = t;
  if mine >= 8 or mine - lowest >= 1 then return false; end if;
  insert into public.submissions(type) values (t);
  return true;
end $$;

create or replace function public.get_stats() returns table(type text, n bigint)
language sql security definer set search_path = public as $$
  select type, count(*) from public.submissions group by type;
$$;

grant execute on function public.submit_result(text) to anon;
grant execute on function public.get_stats() to anon;

-- 행사 전 테스트 데이터 비우기:  truncate public.submissions;
-- 행사 후 완전 삭제:            drop table public.submissions;
