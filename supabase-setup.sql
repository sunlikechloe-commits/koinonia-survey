-- Supabase > SQL Editor 에 통째로 붙여넣고 Run
-- 이름/닉네임/개별 답변은 저장하지 않고, 유형(A~E)과 시각만 저장합니다.
create table if not exists public.submissions (
  id bigint generated always as identity primary key,
  type text not null check (type in ('A','B','C','D','E')),
  created_at timestamptz not null default now()
);

alter table public.submissions enable row level security;
revoke all on public.submissions from anon, authenticated;  -- 테이블 직접 접근 차단

create or replace function public.submit_result(t text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if t not in ('A','B','C','D','E') then raise exception 'invalid type'; end if;
  insert into public.submissions(type) values (t);
end $$;

create or replace function public.get_stats() returns table(type text, n bigint)
language sql security definer set search_path = public as $$
  select type, count(*) from public.submissions group by type;
$$;

grant execute on function public.submit_result(text) to anon;
grant execute on function public.get_stats() to anon;

-- 행사 전 테스트 데이터 비우기:  truncate public.submissions;
-- 행사 후 완전 삭제:            drop table public.submissions;
