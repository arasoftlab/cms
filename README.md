# Ruby on Rails CMS

Ruby on Rails 8.1로 구축된 강력한 컨텐츠 관리 시스템(CMS)입니다.

## 주요 기능

### 콘텐츠 관리
- **페이지 관리**: 무제한 페이지 생성, 수정, 삭제
- **페이지 템플릿**: 재사용 가능한 페이지 템플릿 (실시간 미리보기 지원)
- **컨텐츠 블록**: 재사용 가능한 컨텐츠 섹션 관리
- **미디어 파일**: 이미지 및 파일 업로드/관리

### 게시판 시스템
- **다양한 게시판 유형**: 일반, 갤러리, FAQ, Q&A
- **엑셀 업로드/다운로드**: 게시글 일괄 관리
- **파일 첨부**: 이미지 및 파일 첨부 지원
- **인쇄 기능**: 게시글 인쇄 레이아웃

### 인트라넷
- **별도 인트라넷 영역**: 사내용 페이지 및 게시판
- **통계 대시보드**: Chart.js 기반 통계 차트
- **접근 권한 관리**: 사용자별 접근 제어

### 사용자 및 권한
- **사용자 관리**: 사용자 등록/수정/삭제
- **역할 관리**: admin, manager, user, guest
- **게시판별 권한**: 열람, 글쓰기, 수정, 삭제, 인쇄, 엑셀 기능
- **인트라넷 접근 권한**: 사용자별 인트라넷 접근 제어

### 메뉴 관리
- **드롭다운 메뉴**: 부모-자식 관계 지원
- **게시판/페이지 연결**: 메뉴와 콘텐츠 자동 연결
- **SEO 설정**: 페이지별 메타 태그 설정

## 기술 스택

- Ruby 3.4.8
- Rails 8.1.2
- SQLite3 (기본) / PostgreSQL, MySQL 지원
- Tailwind CSS
- Hotwire (Turbo + Stimulus)
- Chart.js (통계 차트)
- Devise (인증)
- Kaminari (페이지네이션)
- FriendlyId (URL 슬러그)
- Active Storage (파일 업로드)
- caxlsx / roo (엑셀 처리)

---

## 빠른 시작

### 요구 사항

- Ruby 3.4.0 이상
- Node.js 18 이상
- SQLite3 또는 PostgreSQL/MySQL

### 설치

```bash
# 저장소 클론
git clone <repository-url>
cd cms

# 의존성 설치
bundle install

# 데이터베이스 설정
bin/rails db:prepare

# 서버 실행
bin/dev
```

### 기본 계정

| 구분 | URL | 이메일 | 비밀번호 |
|------|-----|--------|----------|
| 관리자 | /admin/login | admin@example.com | password123 |
| 사용자 | /users/sign_in | user@example.com | password123 |

### 주요 URL

| 페이지 | URL |
|--------|-----|
| 메인 사이트 | http://localhost:3000 |
| 관리자 | http://localhost:3000/admin |
| 인트라넷 | http://localhost:3000/intranet |

---

## 프로덕션 배포

### 방법 1: Docker 배포 (권장)

#### 1. Docker 이미지 빌드

```bash
docker build -t cms .
```

#### 2. 환경 변수 설정

```bash
# .env 파일 생성
cat > .env << 'EOF'
RAILS_ENV=production
RAILS_MASTER_KEY=<config/master.key 내용>
DATABASE_URL=sqlite3:///rails/storage/production.sqlite3
RAILS_SERVE_STATIC_FILES=true
EOF
```

#### 3. Docker 실행

```bash
# 볼륨과 함께 실행
docker run -d \
  --name cms \
  -p 80:80 \
  -v cms_storage:/rails/storage \
  --env-file .env \
  cms

# 데이터베이스 초기화 (최초 1회)
docker exec cms bin/rails db:prepare
docker exec cms bin/rails db:seed
```

### 방법 2: Docker Compose 배포

`docker-compose.yml` 파일 생성:

```yaml
version: '3.8'

services:
  web:
    build: .
    ports:
      - "80:80"
    environment:
      - RAILS_ENV=production
      - RAILS_MASTER_KEY=${RAILS_MASTER_KEY}
      - RAILS_SERVE_STATIC_FILES=true
    volumes:
      - storage:/rails/storage
    restart: unless-stopped

volumes:
  storage:
```

실행:

```bash
# master.key 설정
export RAILS_MASTER_KEY=$(cat config/master.key)

# 실행
docker-compose up -d

# 초기화 (최초 1회)
docker-compose exec web bin/rails db:prepare
docker-compose exec web bin/rails db:seed
```

### 방법 3: Kamal 배포 (Rails 8 기본)

#### 1. Kamal 설정

`config/deploy.yml` 수정:

```yaml
service: cms

image: your-registry/cms

servers:
  web:
    - 192.168.1.100  # 서버 IP
  
registry:
  server: ghcr.io  # 또는 Docker Hub
  username: your-username
  password:
    - KAMAL_REGISTRY_PASSWORD

env:
  secret:
    - RAILS_MASTER_KEY

volumes:
  - "cms_storage:/rails/storage"

traefik:
  options:
    publish:
      - "443:443"
    volume:
      - "/letsencrypt/acme.json:/letsencrypt/acme.json"
```

#### 2. 배포 실행

```bash
# 첫 배포
kamal setup

# 이후 배포
kamal deploy
```

### 방법 4: 서버 직접 배포

#### 1. 서버 요구사항

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install -y ruby-full build-essential libsqlite3-dev nodejs npm nginx

# Ruby 버전 확인
ruby -v  # 3.4.0 이상
```

#### 2. 애플리케이션 설치

```bash
# 애플리케이션 디렉토리
sudo mkdir -p /var/www/cms
sudo chown $USER:$USER /var/www/cms

# 코드 복사
git clone <repository-url> /var/www/cms
cd /var/www/cms

# 의존성 설치
bundle config set --local deployment 'true'
bundle config set --local without 'development test'
bundle install

# 환경 변수 설정
export RAILS_ENV=production
export RAILS_MASTER_KEY=$(cat config/master.key)

# 에셋 컴파일
bin/rails assets:precompile

# 데이터베이스 설정
bin/rails db:prepare
bin/rails db:seed
```

#### 3. Systemd 서비스 설정

`/etc/systemd/system/cms.service` 생성:

```ini
[Unit]
Description=CMS Rails Application
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/var/www/cms
Environment=RAILS_ENV=production
Environment=RAILS_MASTER_KEY=<your-master-key>
ExecStart=/usr/local/bin/bundle exec puma -C config/puma.rb
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
```

서비스 시작:

```bash
sudo systemctl daemon-reload
sudo systemctl enable cms
sudo systemctl start cms
```

#### 4. Nginx 설정

`/etc/nginx/sites-available/cms` 생성:

```nginx
upstream cms {
    server 127.0.0.1:3000;
}

server {
    listen 80;
    server_name your-domain.com;

    root /var/www/cms/public;

    location / {
        try_files $uri @cms;
    }

    location @cms {
        proxy_pass http://cms;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires max;
        add_header Cache-Control public;
    }
}
```

활성화:

```bash
sudo ln -s /etc/nginx/sites-available/cms /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

---

## 환경 변수

| 변수명 | 설명 | 기본값 |
|--------|------|--------|
| `RAILS_ENV` | 실행 환경 | development |
| `RAILS_MASTER_KEY` | 암호화 키 (필수) | - |
| `DATABASE_URL` | 데이터베이스 URL | SQLite |
| `RAILS_SERVE_STATIC_FILES` | 정적 파일 서빙 | false |
| `RAILS_LOG_TO_STDOUT` | 로그 출력 | false |
| `RAILS_MAX_THREADS` | Puma 스레드 수 | 5 |

---

## PostgreSQL 사용 (선택)

### 1. Gemfile 수정

```ruby
# gem "sqlite3"  # 주석 처리
gem "pg"
```

### 2. database.yml 수정

```yaml
production:
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  url: <%= ENV['DATABASE_URL'] %>
```

### 3. 환경 변수

```bash
DATABASE_URL=postgresql://user:password@localhost/cms_production
```

---

## 백업 및 복원

### SQLite 백업

```bash
# 백업
cp storage/production.sqlite3 backup/production_$(date +%Y%m%d).sqlite3

# 복원
cp backup/production_20260122.sqlite3 storage/production.sqlite3
```

### Docker 볼륨 백업

```bash
# 백업
docker run --rm -v cms_storage:/data -v $(pwd):/backup alpine \
  tar czf /backup/cms_backup_$(date +%Y%m%d).tar.gz -C /data .

# 복원
docker run --rm -v cms_storage:/data -v $(pwd):/backup alpine \
  tar xzf /backup/cms_backup_20260122.tar.gz -C /data
```

### 업로드 파일 백업

```bash
# Active Storage 파일
tar czf storage_backup.tar.gz storage/
```

---

## 관리자 기능 가이드

### 페이지 관리 (`/admin/pages`)
- 새 페이지 생성/편집
- 발행 상태: 초안/발행/보관
- SEO 메타 태그 설정
- 페이지 템플릿 적용

### 페이지 템플릿 (`/admin/page_templates`)
- HTML/CSS 템플릿 작성
- 변수 사용: `{{title}}`, `{{content}}`, `{{meta_title}}`
- 실시간 미리보기

### 게시판 관리 (`/admin/boards`)
- 게시판 생성/설정
- 권한 설정: 글쓰기, 수정, 삭제, 인쇄
- 엑셀 업로드/다운로드 설정
- 로그인 필수 여부

### 사용자 관리 (`/admin/users`)
- 사용자 등록/수정
- 역할 할당
- 게시판별 권한 설정
- 인트라넷 접근 권한

### 인트라넷 페이지 (`/admin/intranet_pages`)
- 사내용 페이지 관리
- 사이드바 표시 설정
- 아이콘 설정

---

## 문제 해결

### 서버가 시작되지 않음

```bash
# 로그 확인
tail -f log/production.log

# 프로세스 확인
ps aux | grep puma

# 포트 확인
netstat -tlnp | grep 3000
```

### 에셋이 로드되지 않음

```bash
# 에셋 재컴파일
RAILS_ENV=production bin/rails assets:precompile
```

### 데이터베이스 오류

```bash
# 마이그레이션 상태 확인
bin/rails db:migrate:status

# 마이그레이션 실행
bin/rails db:migrate
```

### 권한 오류

```bash
# storage 폴더 권한
chmod -R 755 storage/
chown -R www-data:www-data storage/
```

---

## 업데이트

```bash
# 코드 업데이트
git pull origin main

# 의존성 업데이트
bundle install

# 데이터베이스 마이그레이션
bin/rails db:migrate

# 에셋 재컴파일
bin/rails assets:precompile

# 서비스 재시작
sudo systemctl restart cms
```

---

## 라이선스

MIT License
