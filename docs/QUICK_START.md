# CMS 빠른 시작 가이드

5분 안에 CMS를 로컬에서 실행해보세요.

## 1. 요구사항 확인

```bash
ruby -v    # 3.4.0 이상
node -v    # 18.0 이상
sqlite3 --version
```

## 2. 설치

```bash
# 저장소 클론
git clone <repository-url>
cd cms

# 의존성 설치
bundle install

# 데이터베이스 설정
bin/rails db:prepare
bin/rails db:seed
```

## 3. 서버 실행

```bash
bin/dev
```

또는:

```bash
bin/rails server
```

## 4. 접속

| 페이지 | URL |
|--------|-----|
| 메인 사이트 | http://localhost:3000 |
| 관리자 | http://localhost:3000/admin |
| 인트라넷 | http://localhost:3000/intranet |
| 사용자 로그인 | http://localhost:3000/users/sign_in |

## 5. 로그인 정보

### 관리자
- 이메일: `admin@example.com`
- 비밀번호: `password123`

### 사용자
- 이메일: `user@example.com`
- 비밀번호: `password123`

## 6. 주요 기능

### 관리자 메뉴

- **페이지 관리**: 웹사이트 페이지 생성/편집
- **템플릿 관리**: 페이지 템플릿 생성 (실시간 미리보기)
- **게시판 관리**: 게시판 생성 및 설정
- **메뉴 관리**: 네비게이션 메뉴 구성
- **사용자 관리**: 사용자 및 권한 관리
- **인트라넷**: 사내용 페이지 관리

### 게시판 기능

- 게시글 작성/수정/삭제 (비밀번호 보호)
- 파일 첨부
- 엑셀 업로드/다운로드
- 인쇄 기능

## 7. 다음 단계

- [배포 가이드](DEPLOYMENT.md) - 프로덕션 배포
- [README](../README.md) - 상세 문서

## 문제 해결

### 서버가 시작되지 않음

```bash
# 포트 충돌 확인
lsof -i :3000

# 다른 포트로 실행
bin/rails server -p 3001
```

### 데이터베이스 오류

```bash
# 데이터베이스 리셋
bin/rails db:reset
```

### 에셋 오류

```bash
# 에셋 재컴파일
bin/rails assets:precompile
```
