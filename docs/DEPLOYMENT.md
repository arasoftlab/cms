# CMS 배포 가이드

이 문서는 CMS 애플리케이션을 프로덕션 환경에 배포하는 방법을 설명합니다.

## 목차

1. [사전 준비](#사전-준비)
2. [Docker 배포](#docker-배포)
3. [서버 직접 배포](#서버-직접-배포)
4. [SSL 인증서 설정](#ssl-인증서-설정)
5. [백업 및 복원](#백업-및-복원)
6. [모니터링](#모니터링)
7. [문제 해결](#문제-해결)

---

## 사전 준비

### 시스템 요구사항

| 항목 | 최소 사양 | 권장 사양 |
|------|----------|----------|
| CPU | 1 vCPU | 2+ vCPU |
| RAM | 1GB | 2GB+ |
| 디스크 | 10GB | 20GB+ SSD |
| OS | Ubuntu 20.04+ | Ubuntu 22.04 LTS |

### 필수 파일

배포 전 다음 파일이 준비되어 있어야 합니다:

1. **config/master.key** - Rails 암호화 키
   ```bash
   # 새로 생성하는 경우
   EDITOR="cat" bin/rails credentials:edit
   ```

2. **소스 코드** - Git 또는 압축 파일

---

## Docker 배포

### 방법 1: Docker Compose (권장)

가장 간단한 배포 방법입니다.

#### 1단계: 서버 준비

```bash
# Docker 설치 (Ubuntu)
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# Docker Compose 설치
sudo apt install docker-compose-plugin
```

#### 2단계: 애플리케이션 배포

```bash
# 소스 코드 다운로드
git clone <repository-url> /opt/cms
cd /opt/cms

# 환경 변수 설정
cp .env.example .env
nano .env  # RAILS_MASTER_KEY 설정

# 컨테이너 시작
docker compose up -d

# 데이터베이스 초기화 (최초 1회)
docker compose exec web bin/rails db:prepare
docker compose exec web bin/rails db:seed
```

#### 3단계: 확인

```bash
# 상태 확인
docker compose ps

# 로그 확인
docker compose logs -f web

# 웹사이트 접속
curl http://localhost
```

### 방법 2: Docker 단독 실행

```bash
# 이미지 빌드
docker build -t cms:latest .

# 볼륨 생성
docker volume create cms_storage

# 컨테이너 실행
docker run -d \
  --name cms \
  --restart unless-stopped \
  -p 80:80 \
  -v cms_storage:/rails/storage \
  -e RAILS_MASTER_KEY=$(cat config/master.key) \
  -e RAILS_SERVE_STATIC_FILES=true \
  cms:latest

# 초기화
docker exec cms bin/rails db:prepare
docker exec cms bin/rails db:seed
```

---

## 서버 직접 배포

Docker 없이 서버에 직접 배포하는 방법입니다.

### 1단계: 시스템 패키지 설치

```bash
# 시스템 업데이트
sudo apt update && sudo apt upgrade -y

# 필수 패키지
sudo apt install -y \
  build-essential \
  curl \
  git \
  libsqlite3-dev \
  libvips \
  nginx \
  nodejs \
  npm

# Ruby 설치 (rbenv 사용)
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init -)"' >> ~/.bashrc
source ~/.bashrc

git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
rbenv install 3.4.8
rbenv global 3.4.8

# Bundler 설치
gem install bundler
```

### 2단계: 애플리케이션 설치

```bash
# 디렉토리 생성
sudo mkdir -p /var/www/cms
sudo chown $USER:$USER /var/www/cms

# 소스 코드 다운로드
git clone <repository-url> /var/www/cms
cd /var/www/cms

# 초기 설정 실행
bin/setup-production
```

### 3단계: Systemd 서비스 설정

```bash
# 서비스 파일 복사
sudo cp config/deploy/systemd.service.example /etc/systemd/system/cms.service

# master.key 설정
sudo nano /etc/systemd/system/cms.service
# Environment=RAILS_MASTER_KEY=<your-key> 수정

# 서비스 시작
sudo systemctl daemon-reload
sudo systemctl enable cms
sudo systemctl start cms

# 상태 확인
sudo systemctl status cms
```

### 4단계: Nginx 설정

```bash
# 설정 파일 복사
sudo cp config/deploy/nginx.conf.example /etc/nginx/sites-available/cms

# 도메인 수정
sudo nano /etc/nginx/sites-available/cms
# server_name your-domain.com 수정

# 심볼릭 링크 생성
sudo ln -s /etc/nginx/sites-available/cms /etc/nginx/sites-enabled/

# 기본 사이트 비활성화
sudo rm /etc/nginx/sites-enabled/default

# 설정 테스트 및 재시작
sudo nginx -t
sudo systemctl restart nginx
```

---

## SSL 인증서 설정

### Let's Encrypt (무료)

```bash
# Certbot 설치
sudo apt install certbot python3-certbot-nginx

# 인증서 발급
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# 자동 갱신 테스트
sudo certbot renew --dry-run
```

인증서는 90일마다 자동으로 갱신됩니다.

---

## 백업 및 복원

### 자동 백업 설정

```bash
# 백업 디렉토리 생성
sudo mkdir -p /var/backups/cms
sudo chown $USER:$USER /var/backups/cms

# 크론탭 설정
crontab -e
```

크론탭에 다음 추가:

```cron
# 매일 새벽 3시 백업
0 3 * * * /var/www/cms/bin/backup /var/backups/cms >> /var/log/cms_backup.log 2>&1
```

### 수동 백업

```bash
cd /var/www/cms
bin/backup /var/backups/cms
```

### 복원

```bash
# 백업 파일 압축 해제
cd /var/backups/cms
tar xzf cms_backup_20260122_030000.tar.gz

# 데이터베이스 복원
cp cms_backup_20260122_030000/production.sqlite3 /var/www/cms/storage/

# 업로드 파일 복원
cp -r cms_backup_20260122_030000/storage/* /var/www/cms/storage/

# 서비스 재시작
sudo systemctl restart cms
```

---

## 모니터링

### 로그 확인

```bash
# Rails 로그
tail -f /var/www/cms/log/production.log

# Systemd 로그
sudo journalctl -u cms -f

# Nginx 로그
sudo tail -f /var/log/nginx/cms_access.log
sudo tail -f /var/log/nginx/cms_error.log
```

### 헬스 체크

```bash
# 애플리케이션 상태
curl -I http://localhost/up

# 서비스 상태
sudo systemctl status cms
sudo systemctl status nginx
```

### 디스크 사용량

```bash
# 전체 디스크
df -h

# 애플리케이션 디렉토리
du -sh /var/www/cms/storage/*
```

---

## 문제 해결

### 서비스가 시작되지 않음

```bash
# 로그 확인
sudo journalctl -u cms -n 50 --no-pager

# 수동 실행 테스트
cd /var/www/cms
RAILS_ENV=production bin/rails server

# 권한 확인
ls -la storage/
sudo chown -R www-data:www-data storage/ log/ tmp/
```

### 502 Bad Gateway

```bash
# Puma 실행 확인
ps aux | grep puma

# 포트 확인
sudo netstat -tlnp | grep 3000

# Nginx 설정 확인
sudo nginx -t
```

### 에셋 로드 실패

```bash
# 에셋 재컴파일
cd /var/www/cms
RAILS_ENV=production bin/rails assets:precompile

# Nginx 재시작
sudo systemctl restart nginx
```

### 데이터베이스 오류

```bash
# 마이그레이션 상태
cd /var/www/cms
RAILS_ENV=production bin/rails db:migrate:status

# 마이그레이션 실행
RAILS_ENV=production bin/rails db:migrate

# 데이터베이스 권한
chmod 644 storage/production.sqlite3
```

### 메모리 부족

```bash
# 메모리 확인
free -h

# Puma 워커 수 조정 (config/puma.rb)
workers ENV.fetch("WEB_CONCURRENCY") { 1 }  # 줄이기

# 서비스 재시작
sudo systemctl restart cms
```

---

## 업데이트 절차

```bash
cd /var/www/cms

# 코드 업데이트
git pull origin main

# 의존성 업데이트
bundle install

# 마이그레이션
RAILS_ENV=production bin/rails db:migrate

# 에셋 재컴파일
RAILS_ENV=production bin/rails assets:precompile

# 캐시 정리
RAILS_ENV=production bin/rails tmp:clear

# 서비스 재시작
sudo systemctl restart cms
```

---

## 체크리스트

배포 전 확인사항:

- [ ] `config/master.key` 파일 준비
- [ ] 서버 방화벽 80/443 포트 열림
- [ ] 도메인 DNS 설정 완료
- [ ] 충분한 디스크 공간

배포 후 확인사항:

- [ ] 웹사이트 접속 확인
- [ ] 관리자 로그인 확인
- [ ] 파일 업로드 테스트
- [ ] SSL 인증서 확인 (HTTPS)
- [ ] 백업 스크립트 설정
- [ ] 관리자 비밀번호 변경!
