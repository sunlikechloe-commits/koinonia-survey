# 코이노니아 1주년 문진표 — 배포 가이드

파일: `index.html`(앱), `config.js`(서버 연결 정보), `supabase-setup.sql`(DB 설정)

## 1. Supabase 프로젝트 만들기 (무료)
1. https://supabase.com 가입 → New project (리전: Northeast Asia/Seoul)
2. 왼쪽 **SQL Editor** → `supabase-setup.sql` 내용 붙여넣고 Run

## 2. 키 복사
**Project Settings → API**에서 `Project URL`과 `anon public` 키를 `config.js`에 입력.
(service_role 키는 절대 넣지 마세요.)

## 3. 로컬 테스트
```bash
cd koinonia-moonjinpyo && python3 -m http.server 8000
```
http://localhost:8000 → 결과 등록 → Supabase **Table Editor > submissions**에 행이 생기면 성공.
테스트 후 SQL Editor에서 `truncate public.submissions;`

## 4. 웹 배포 (Netlify)
https://app.netlify.com/drop 에 `koinonia-moonjinpyo` 폴더를 드래그 → URL 발급 → 그 URL로 QR 코드 생성.

## 정책
- 이름/닉네임은 서버로 전송·저장되지 않고, 유형별 건수만 공개됩니다.
- 한 휴대폰에서 두 번째 제출 시 확인창이 뜹니다(공용 태블릿은 '확인'으로 계속 가능).
- 행사 후 `drop table public.submissions;` 로 삭제하세요.
- 팀은 A~D 4개, 질문 12개. 팀당 최대 8명(총 32명), 팀 간 차이 최대 1명 → 20명 이상 참여하면 모든 팀이 5명 이상. 테스트 등록도 자리를 차지하므로 행사 직전에 `truncate public.submissions;` 실행.
- 문항은 둘 중 하나 고르기 12개. 팀마다 6번씩 나오며, 고른 쪽 팀에 1점.
