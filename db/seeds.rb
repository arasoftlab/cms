# 관리자 계정 생성
admin = Admin.find_or_create_by!(email: "admin@example.com") do |a|
  a.name = "관리자"
  a.password = "password123"
  a.password_confirmation = "password123"
  a.role = "super_admin"
end
puts "Admin created: #{admin.email}"

# 역할 생성
Role.find_or_create_by!(name: "admin") do |r|
  r.description = "시스템 관리자 - 모든 권한"
end

Role.find_or_create_by!(name: "manager") do |r|
  r.description = "매니저 - 컨텐츠 관리 권한"
end

Role.find_or_create_by!(name: "user") do |r|
  r.description = "일반 사용자"
end

Role.find_or_create_by!(name: "guest") do |r|
  r.description = "게스트 - 읽기 전용"
end
puts "Roles created"

# 샘플 사용자 생성
sample_user = User.find_or_create_by!(email: "user@example.com") do |u|
  u.name = "홍길동"
  u.password = "password123"
  u.password_confirmation = "password123"
  u.department = "개발팀"
  u.position = "대리"
  u.active = true
end
sample_user.roles << Role.find_by(name: "user") unless sample_user.roles.exists?(name: "user")
sample_user.create_intranet_permission(can_access: true) unless sample_user.intranet_permission
puts "Sample user created: #{sample_user.email}"

# 메인 메뉴 생성
main_menu = Menu.find_or_create_by!(identifier: "main_menu") do |m|
  m.name = "메인 메뉴"
end
puts "Main menu created"

# 홈 페이지 생성
home_page = Page.find_or_create_by!(slug: "home") do |p|
  p.title = "홈"
  p.content = <<~HTML
    <div class="text-center py-8">
      <h2 class="text-3xl font-bold mb-4">Ruby on Rails CMS에 오신 것을 환영합니다</h2>
      <p class="text-gray-600 text-lg max-w-2xl mx-auto">
        이 CMS를 통해 웹사이트의 모든 컨텐츠를 쉽게 관리할 수 있습니다.
        페이지, 메뉴, 컨텐츠 블록, 미디어 파일을 자유롭게 관리해보세요.
      </p>
    </div>
    
    <div class="grid md:grid-cols-3 gap-8 mt-12">
      <div class="text-center p-6 bg-blue-50 rounded-lg">
        <div class="w-16 h-16 bg-blue-100 rounded-full flex items-center justify-center mx-auto mb-4">
          <svg class="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
          </svg>
        </div>
        <h3 class="text-xl font-semibold mb-2">페이지 관리</h3>
        <p class="text-gray-600">무제한 페이지 생성 및 관리</p>
      </div>
      
      <div class="text-center p-6 bg-green-50 rounded-lg">
        <div class="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
          <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 5a1 1 0 011-1h14a1 1 0 011 1v2a1 1 0 01-1 1H5a1 1 0 01-1-1V5z"></path>
          </svg>
        </div>
        <h3 class="text-xl font-semibold mb-2">컨텐츠 블록</h3>
        <p class="text-gray-600">재사용 가능한 컨텐츠 관리</p>
      </div>
      
      <div class="text-center p-6 bg-purple-50 rounded-lg">
        <div class="w-16 h-16 bg-purple-100 rounded-full flex items-center justify-center mx-auto mb-4">
          <svg class="w-8 h-8 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
          </svg>
        </div>
        <h3 class="text-xl font-semibold mb-2">미디어 관리</h3>
        <p class="text-gray-600">이미지 및 파일 업로드</p>
      </div>
    </div>
  HTML
  p.status = :published
  p.published_at = Time.current
end
puts "Home page created"

# 샘플 페이지 생성
about_page = Page.find_or_create_by!(slug: "about") do |p|
  p.title = "회사 소개"
  p.content = <<~HTML
    <h2 class="text-2xl font-bold mb-4">회사 소개</h2>
    <p class="text-gray-600 mb-4">
      우리 회사는 최고의 서비스를 제공하기 위해 노력하고 있습니다.
    </p>
    <p class="text-gray-600">
      더 자세한 내용은 관리자 페이지에서 수정할 수 있습니다.
    </p>
  HTML
  p.status = :published
  p.published_at = Time.current
  p.meta_title = "회사 소개 - CMS"
  p.meta_description = "우리 회사에 대해 알아보세요."
end
puts "About page created"

contact_page = Page.find_or_create_by!(slug: "contact") do |p|
  p.title = "문의하기"
  p.content = <<~HTML
    <h2 class="text-2xl font-bold mb-4">문의하기</h2>
    <p class="text-gray-600 mb-4">
      궁금한 점이 있으시면 언제든지 연락주세요.
    </p>
    <div class="bg-gray-100 p-6 rounded-lg">
      <p class="mb-2"><strong>이메일:</strong> contact@example.com</p>
      <p class="mb-2"><strong>전화:</strong> 02-1234-5678</p>
      <p><strong>주소:</strong> 서울시 강남구</p>
    </div>
  HTML
  p.status = :published
  p.published_at = Time.current
end
puts "Contact page created"

# 메뉴 항목 생성
MenuItem.find_or_create_by!(menu: main_menu, title: "홈") do |item|
  item.page = home_page
  item.position = 1
end

MenuItem.find_or_create_by!(menu: main_menu, title: "회사 소개") do |item|
  item.page = about_page
  item.position = 2
end

MenuItem.find_or_create_by!(menu: main_menu, title: "문의하기") do |item|
  item.page = contact_page
  item.position = 3
end

# 게시판 메뉴 추가는 게시판 생성 후에 추가
puts "Menu items created"

# 컨텐츠 블록 생성
ContentBlock.find_or_create_by!(identifier: "header_logo") do |block|
  block.name = "헤더 로고"
  block.block_type = "header"
  block.content = <<~HTML
    <a href="/" class="text-xl font-bold text-gray-900">CMS</a>
  HTML
end
puts "Header logo block created"

ContentBlock.find_or_create_by!(identifier: "hero_banner") do |block|
  block.name = "히어로 배너"
  block.block_type = "hero"
  block.content = <<~HTML
    <div class="text-center">
      <h1 class="text-4xl md:text-5xl font-bold mb-4">환영합니다</h1>
      <p class="text-xl opacity-90 mb-8">최고의 서비스를 경험해보세요</p>
      <a href="/about" class="inline-block bg-white text-blue-600 px-8 py-3 rounded-lg font-semibold hover:bg-gray-100 transition-colors">더 알아보기</a>
    </div>
  HTML
end
puts "Hero banner block created"

ContentBlock.find_or_create_by!(identifier: "footer") do |block|
  block.name = "푸터"
  block.block_type = "footer"
  block.content = <<~HTML
    <div class="text-center">
      <p class="mb-2">Ruby on Rails CMS</p>
      <p class="text-gray-400 text-sm">관리자 페이지에서 모든 컨텐츠를 관리할 수 있습니다.</p>
    </div>
  HTML
end
puts "Footer block created"

# 페이지 템플릿 생성
PageTemplate.find_or_create_by!(identifier: "blog_post") do |t|
  t.name = "블로그 포스트"
  t.description = "블로그 글에 적합한 템플릿입니다. 제목, 발행일, 대표 이미지가 상단에 표시됩니다."
  t.position = 1
  t.active = true
  t.css_classes = "blog-post-template"
  t.html_structure = <<~HTML
    <article class="max-w-4xl mx-auto">
      <!-- 헤더 -->
      <header class="py-12 bg-gradient-to-r from-blue-600 to-indigo-700 text-white">
        <div class="container mx-auto px-4 text-center">
          <h1 class="text-4xl md:text-5xl font-bold mb-4">{{title}}</h1>
          <p class="text-blue-100">{{published_at}}</p>
        </div>
      </header>
      
      <!-- 대표 이미지 -->
      <div class="relative -mt-8 mx-4 md:mx-auto max-w-3xl">
        <div class="bg-white rounded-lg shadow-xl overflow-hidden">
          {{featured_image}}
        </div>
      </div>
      
      <!-- 본문 -->
      <div class="container mx-auto px-4 py-12">
        <div class="prose lg:prose-xl max-w-3xl mx-auto">
          {{content}}
        </div>
      </div>
    </article>
  HTML
end
puts "Blog post template created"

PageTemplate.find_or_create_by!(identifier: "landing_page") do |t|
  t.name = "랜딩 페이지"
  t.description = "제품이나 서비스 홍보를 위한 랜딩 페이지 템플릿입니다."
  t.position = 2
  t.active = true
  t.css_classes = "landing-page-template"
  t.html_structure = <<~HTML
    <div class="landing-page">
      <!-- 히어로 섹션 -->
      <section class="bg-gradient-to-br from-purple-600 via-blue-600 to-blue-800 text-white py-24">
        <div class="container mx-auto px-4 text-center">
          <h1 class="text-5xl md:text-6xl font-extrabold mb-6 leading-tight">{{title}}</h1>
        </div>
      </section>
      
      <!-- 대표 이미지 섹션 -->
      <section class="py-12 bg-gray-50">
        <div class="container mx-auto px-4">
          <div class="max-w-4xl mx-auto rounded-2xl overflow-hidden shadow-2xl">
            {{featured_image}}
          </div>
        </div>
      </section>
      
      <!-- 컨텐츠 섹션 -->
      <section class="py-16">
        <div class="container mx-auto px-4">
          <div class="max-w-4xl mx-auto prose lg:prose-lg">
            {{content}}
          </div>
        </div>
      </section>
    </div>
  HTML
end
puts "Landing page template created"

PageTemplate.find_or_create_by!(identifier: "sidebar_layout") do |t|
  t.name = "사이드바 레이아웃"
  t.description = "왼쪽에 컨텐츠, 오른쪽에 사이드바가 있는 레이아웃입니다."
  t.position = 3
  t.active = true
  t.css_classes = "sidebar-layout-template"
  t.html_structure = <<~HTML
    <div class="container mx-auto px-4 py-12">
      <!-- 페이지 제목 -->
      <header class="mb-8 pb-8 border-b">
        <h1 class="text-4xl font-bold text-gray-900">{{title}}</h1>
        <p class="text-gray-500 mt-2">{{published_at}}</p>
      </header>
      
      <div class="flex flex-col lg:flex-row gap-12">
        <!-- 메인 컨텐츠 -->
        <main class="lg:w-2/3">
          <div class="prose lg:prose-lg max-w-none">
            {{content}}
          </div>
        </main>
        
        <!-- 사이드바 -->
        <aside class="lg:w-1/3">
          <div class="sticky top-8 space-y-6">
            <!-- 대표 이미지 -->
            <div class="bg-white rounded-lg shadow overflow-hidden">
              {{featured_image}}
            </div>
            
            <!-- 페이지 정보 -->
            <div class="bg-gray-100 rounded-lg p-6">
              <h3 class="font-bold text-lg mb-4">페이지 정보</h3>
              <dl class="space-y-2 text-sm">
                <div>
                  <dt class="text-gray-500">발행일</dt>
                  <dd class="font-medium">{{published_at}}</dd>
                </div>
              </dl>
            </div>
          </div>
        </aside>
      </div>
    </div>
  HTML
end
puts "Sidebar layout template created"

PageTemplate.find_or_create_by!(identifier: "full_width") do |t|
  t.name = "전체 너비"
  t.description = "전체 화면 너비를 사용하는 심플한 레이아웃입니다."
  t.position = 4
  t.active = true
  t.css_classes = "full-width-template"
  t.html_structure = <<~HTML
    <div class="full-width-page">
      <!-- 대표 이미지를 배경으로 -->
      <div class="relative h-96 bg-gray-900">
        <div class="absolute inset-0 opacity-60">
          {{featured_image}}
        </div>
        <div class="absolute inset-0 flex items-center justify-center">
          <h1 class="text-5xl md:text-6xl font-bold text-white text-center px-4 drop-shadow-lg">{{title}}</h1>
        </div>
      </div>
      
      <!-- 컨텐츠 -->
      <div class="py-16">
        <div class="container mx-auto px-4">
          <div class="prose lg:prose-xl max-w-none">
            {{content}}
          </div>
        </div>
      </div>
    </div>
  HTML
end
puts "Full width template created"

PageTemplate.find_or_create_by!(identifier: "minimal") do |t|
  t.name = "미니멀"
  t.description = "깔끔하고 단순한 텍스트 중심의 레이아웃입니다."
  t.position = 5
  t.active = true
  t.css_classes = "minimal-template"
  t.html_structure = <<~HTML
    <div class="min-h-screen flex items-center justify-center py-16">
      <article class="max-w-2xl mx-auto px-4">
        <header class="text-center mb-12">
          <h1 class="text-3xl md:text-4xl font-light text-gray-900 mb-4">{{title}}</h1>
          <div class="w-16 h-1 bg-gray-300 mx-auto"></div>
          <p class="text-gray-400 mt-4 text-sm">{{published_at}}</p>
        </header>
        
        <div class="prose prose-lg mx-auto">
          {{content}}
        </div>
      </article>
    </div>
  HTML
end
puts "Minimal template created"

# 게시판 생성
notice_board = Board.find_or_create_by!(identifier: "notice") do |b|
  b.name = "공지사항"
  b.description = "중요한 공지사항을 확인하세요."
  b.board_type = :general
  b.posts_per_page = 20
  b.allow_comments = false
  b.use_category = false
  b.active = true
  b.position = 1
end
puts "Notice board created"

free_board = Board.find_or_create_by!(identifier: "free") do |b|
  b.name = "자유게시판"
  b.description = "자유롭게 글을 작성해보세요."
  b.board_type = :general
  b.posts_per_page = 20
  b.allow_comments = true
  b.use_category = false
  b.active = true
  b.position = 2
end
puts "Free board created"

faq_board = Board.find_or_create_by!(identifier: "faq") do |b|
  b.name = "자주 묻는 질문"
  b.description = "자주 묻는 질문과 답변입니다."
  b.board_type = :faq
  b.posts_per_page = 20
  b.allow_comments = false
  b.use_category = true
  b.active = true
  b.position = 3
end
puts "FAQ board created"

# 샘플 게시글 생성
Post.find_or_create_by!(board: notice_board, title: "환영합니다!") do |p|
  p.content = "<p>Ruby on Rails CMS에 오신 것을 환영합니다.</p><p>이 게시판에서 중요한 공지사항을 확인하실 수 있습니다.</p>"
  p.author_name = "관리자"
  p.author_email = "admin@example.com"
  p.is_notice = true
  p.status = :published
  p.published_at = Time.current
end

Post.find_or_create_by!(board: notice_board, title: "시스템 점검 안내") do |p|
  p.content = "<p>정기 시스템 점검이 예정되어 있습니다.</p><p>점검 시간: 매주 일요일 새벽 2시 ~ 4시</p>"
  p.author_name = "관리자"
  p.author_email = "admin@example.com"
  p.is_notice = false
  p.status = :published
  p.published_at = Time.current
end

Post.find_or_create_by!(board: free_board, title: "첫 번째 게시글입니다") do |p|
  p.content = "<p>자유게시판의 첫 번째 게시글입니다.</p><p>자유롭게 의견을 나눠보세요!</p>"
  p.author_name = "홍길동"
  p.author_email = "hong@example.com"
  p.status = :published
  p.published_at = Time.current
end

Post.find_or_create_by!(board: faq_board, title: "회원가입은 어떻게 하나요?") do |p|
  p.content = "<p><strong>Q: 회원가입은 어떻게 하나요?</strong></p><p>A: 현재 회원가입 기능은 준비 중입니다. 관리자에게 문의해주세요.</p>"
  p.author_name = "관리자"
  p.author_email = "admin@example.com"
  p.category = "회원"
  p.status = :published
  p.published_at = Time.current
end
puts "Sample posts created"

# 게시판 메뉴 항목 추가
main_menu = Menu.find_by_identifier("main_menu")
if main_menu
  MenuItem.find_or_create_by!(menu: main_menu, title: "공지사항") do |item|
    item.board = notice_board
    item.position = 4
  end

  MenuItem.find_or_create_by!(menu: main_menu, title: "자유게시판") do |item|
    item.board = free_board
    item.position = 5
  end

  MenuItem.find_or_create_by!(menu: main_menu, title: "자주묻는질문") do |item|
    item.board = faq_board
    item.position = 6
  end
  puts "Board menu items created"
end

# 인트라넷 페이지 생성
IntranetPage.find_or_create_by!(slug: "company-info") do |p|
  p.title = "회사 정보"
  p.icon = "🏢"
  p.content = <<~HTML
    <h2 class="text-xl font-bold mb-4">회사 개요</h2>
    <p class="mb-4">우리 회사는 2020년에 설립되어 지속적인 성장을 이어오고 있습니다.</p>
    
    <h3 class="text-lg font-semibold mb-2 mt-6">비전</h3>
    <p class="mb-4">고객에게 최고의 가치를 제공하는 기업이 되는 것입니다.</p>
    
    <h3 class="text-lg font-semibold mb-2 mt-6">조직도</h3>
    <div class="bg-gray-100 p-4 rounded-lg">
      <p>경영지원팀 / 개발팀 / 영업팀 / 마케팅팀</p>
    </div>
  HTML
  p.status = :published
  p.position = 1
  p.show_in_sidebar = true
  p.meta_description = "회사 정보 및 조직 구조"
end

IntranetPage.find_or_create_by!(slug: "hr-guide") do |p|
  p.title = "인사 가이드"
  p.icon = "👥"
  p.content = <<~HTML
    <h2 class="text-xl font-bold mb-4">인사 규정</h2>
    
    <h3 class="text-lg font-semibold mb-2">근무 시간</h3>
    <ul class="list-disc list-inside mb-4">
      <li>정규 근무: 09:00 - 18:00</li>
      <li>점심 시간: 12:00 - 13:00</li>
      <li>유연 근무제 시행</li>
    </ul>
    
    <h3 class="text-lg font-semibold mb-2 mt-6">휴가 제도</h3>
    <ul class="list-disc list-inside mb-4">
      <li>연차 휴가: 근속 연수에 따라 15-25일</li>
      <li>경조사 휴가: 규정에 따름</li>
      <li>병가: 연 60일 (유급)</li>
    </ul>
  HTML
  p.status = :published
  p.position = 2
  p.show_in_sidebar = true
  p.meta_description = "인사 규정 및 가이드"
end

IntranetPage.find_or_create_by!(slug: "it-support") do |p|
  p.title = "IT 지원"
  p.icon = "💻"
  p.content = <<~HTML
    <h2 class="text-xl font-bold mb-4">IT 지원 안내</h2>
    
    <div class="bg-blue-50 p-4 rounded-lg mb-6">
      <h3 class="font-semibold text-blue-800">IT 헬프데스크</h3>
      <p class="text-blue-600">내선: 1234 | 이메일: it@company.com</p>
    </div>
    
    <h3 class="text-lg font-semibold mb-2">자주 묻는 질문</h3>
    <div class="space-y-4">
      <div class="border-b pb-4">
        <p class="font-medium">Q. 비밀번호를 잊어버렸어요</p>
        <p class="text-gray-600 mt-1">A. IT 헬프데스크로 연락해주세요. 본인 확인 후 재설정해드립니다.</p>
      </div>
      <div class="border-b pb-4">
        <p class="font-medium">Q. 새 소프트웨어 설치가 필요해요</p>
        <p class="text-gray-600 mt-1">A. IT 지원 요청 양식을 작성해주세요.</p>
      </div>
    </div>
  HTML
  p.status = :published
  p.position = 3
  p.show_in_sidebar = true
  p.meta_description = "IT 지원 및 헬프데스크 안내"
end

IntranetPage.find_or_create_by!(slug: "forms") do |p|
  p.title = "양식 다운로드"
  p.icon = "📋"
  p.content = <<~HTML
    <h2 class="text-xl font-bold mb-4">사내 양식</h2>
    
    <div class="grid gap-4">
      <div class="bg-white border rounded-lg p-4 flex items-center justify-between">
        <div>
          <h3 class="font-medium">휴가 신청서</h3>
          <p class="text-sm text-gray-500">연차, 경조사 등 휴가 신청 시 사용</p>
        </div>
        <span class="text-blue-600">PDF</span>
      </div>
      
      <div class="bg-white border rounded-lg p-4 flex items-center justify-between">
        <div>
          <h3 class="font-medium">출장 보고서</h3>
          <p class="text-sm text-gray-500">출장 후 결과 보고 시 사용</p>
        </div>
        <span class="text-blue-600">DOCX</span>
      </div>
      
      <div class="bg-white border rounded-lg p-4 flex items-center justify-between">
        <div>
          <h3 class="font-medium">경비 청구서</h3>
          <p class="text-sm text-gray-500">경비 정산 신청 시 사용</p>
        </div>
        <span class="text-blue-600">XLSX</span>
      </div>
    </div>
  HTML
  p.status = :published
  p.position = 4
  p.show_in_sidebar = true
  p.meta_description = "사내 양식 다운로드"
end
puts "Intranet pages created"

puts "\n=========================================="
puts "Seed 데이터 생성 완료!"
puts "=========================================="
puts "관리자 로그인 정보:"
puts "  이메일: admin@example.com"
puts "  비밀번호: password123"
puts "  URL: http://localhost:3000/admin/login"
puts ""
puts "인트라넷:"
puts "  URL: http://localhost:3000/intranet"
puts "=========================================="
