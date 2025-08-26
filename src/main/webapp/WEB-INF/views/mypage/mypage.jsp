<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>BookMarket · 마이페이지</title>
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;500;700&display=swap" rel="stylesheet">
<style>
:root{
  /* Design tokens */
  --brand:#5965ff; --accent:#22c55e; --danger:#ef4444; --ink:#0f172a; --muted:#667085;
  --bg:#f6f7fb; --card:#fff; --line:#e8ebf4; --shadow:0 10px 30px rgba(17,23,52,.08);
  --radius:12px; --radius-lg:14px;
  --anim:200ms cubic-bezier(.2,.8,.2,1);

  /* Layout */
  --header-h:56px;
  --sb-collapsed:64px;
  --sb-expanded:264px;
  --sb-w:var(--sb-expanded); /* 데스크톱 첫 방문 = 펼침 기본 */
}

/* base */
*{box-sizing:border-box} html,body{height:100%}
body{margin:0;font-family:'Noto Sans KR',sans-serif;background:var(--bg);color:var(--ink);line-height:1.55}

/* skip */
.skip{position:absolute;left:-9999px}
.skip:focus{position:fixed;left:16px;top:12px;background:#111;color:#fff;padding:10px 12px;border-radius:10px;z-index:10000}

/* header */
header{position:sticky;top:0;z-index:1000;height:var(--header-h);background:var(--card);
  border-bottom:1px solid var(--line);display:flex;align-items:center;gap:14px;padding:0 14px}
.logo{font-weight:700;font-size:22px;color:var(--brand);text-decoration:none;letter-spacing:-.2px;display:flex;align-items:center;gap:10px}
.icon-btn{width:40px;height:40px;border:1px solid var(--line);border-radius:12px;background:#fff;
  display:flex;align-items:center;justify-content:center;color:#374151;text-decoration:none}
.icon-btn:hover{background:#eef2ff;color:var(--brand)}
.badge{min-width:18px;height:18px;border-radius:9px;background:#ff6b6b;color:#fff;font-size:11px;
  display:inline-flex;align-items:center;justify-content:center;padding:0 5px;margin-left:6px}

/* breadcrumb */
.breadcrumb{flex:1;display:flex;align-items:center;gap:8px;color:#374151}
.bc a{color:inherit;text-decoration:none}
.bc-sep{opacity:.5}

/* grid layout */
.layout{display:grid;grid-template-columns:var(--sb-w) minmax(0,1fr);column-gap:16px}

/* sidebar */
.sidebar{position:sticky;top:var(--header-h);height:calc(100vh - var(--header-h));
  background:var(--card);border-right:1px solid var(--line);overflow:auto;padding:10px;transition:width var(--anim)}
.sb-head{display:flex;align-items:center;justify-content:space-between;padding:6px}
.sb-title{font-size:13px;color:var(--muted);font-weight:700;letter-spacing:.2px}
.group{margin:10px 8px 6px;font-size:12px;color:var(--muted);font-weight:700}
nav a.item{display:flex;align-items:center;gap:10px;padding:10px;margin:4px 6px;border-radius:var(--radius);
  text-decoration:none;color:#2b3246;border:1px solid transparent}
nav a.item .ico{width:28px;height:28px;border-radius:8px;display:flex;align-items:center;justify-content:center;
  background:#f2f5ff;color:#4b57e9;border:1px solid #e3e8ff;font-size:16px}
nav a.item:hover{background:#f8fafc;border-color:#eef1f7}
nav a.item.active{background:#eef7ff;border-color:#dfe6ff;color:#3946d7;font-weight:700}
.label{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}

/* content */
main{min-width:0;padding:18px 18px 40px}
.container{margin:0 auto;max-width:clamp(840px, 88vw, 960px)} /* 가독폭 840–960 */
.pagehead{margin:6px 0 16px}
.pagehead h1{margin:0 0 6px;font-weight:700;font-size:20px}
.pagehead .hint{color:var(--muted)}

.card{background:var(--card);border:1px solid var(--line);border-radius:var(--radius-lg);box-shadow:var(--shadow);padding:22px}
h2.card-title{margin:0 0 14px;font-size:22px;font-weight:800}
.fld{margin:12px 0}
.fld label{display:block;font-size:13px;color:var(--muted);margin-bottom:6px}
.input{width:100%;padding:12px 14px;border-radius:var(--radius);border:1px solid var(--line);background:#fff}
.input:focus{outline:0;border-color:#cfd6ff;box-shadow:0 0 0 4px rgba(89,101,255,.18)}
.input-row{position:relative}
.eye{position:absolute;right:10px;top:50%;transform:translateY(-50%);border:0;background:transparent;cursor:pointer;font-size:16px;color:#6b7280}
.hint-row{display:flex;justify-content:space-between;align-items:center;margin-top:6px}
.pw-policy{font-size:12px;color:#6b7280}
.strength{height:8px;border-radius:6px;background:#eef2ff;overflow:hidden}
.strength > span{display:block;height:100%;width:0;background:linear-gradient(90deg,#f97316,#22c55e);transition:width var(--anim)}
.match{font-size:12px;margin-top:6px}
.match.ok{color:#10b981}.match.bad{color:var(--danger)}

.btnrow{display:flex;gap:10px;margin-top:14px}
.btn{min-height:44px;padding:10px 16px;border-radius:var(--radius);border:1px solid var(--line);background:#fff;cursor:pointer}
.btn.primary{background:linear-gradient(90deg,#5965ff,#8a94ff);color:#fff;border:0}
.btn[disabled]{opacity:.6;cursor:not-allowed}
.spinner{display:inline-block;width:14px;height:14px;border:2px solid #fff;border-top-color:transparent;border-radius:50%;margin-right:6px;vertical-align:-2px;animation:spin .9s linear infinite}
@keyframes spin{to{transform:rotate(360deg)}}

/* responsive: 모바일에서 사이드바 오버레이 + 접힘기본 */
@media (max-width:980px){
  .layout{grid-template-columns:1fr}
  .sidebar{position:fixed;left:0;top:var(--header-h);width:var(--sb-expanded);height:calc(100vh - var(--header-h));
    transform:translateX(-110%);transition:transform var(--anim);z-index:1200;box-shadow:var(--shadow)}
  body.sb-open .sidebar{transform:translateX(0)}
  body.sb-open::after{content:"";position:fixed;inset:var(--header-h) 0 0 0;background:rgba(0,0,0,.25);z-index:1100}
}

/* focus ring (접근성) */
:focus-visible{outline:3px solid rgba(89,101,255,.45);outline-offset:2px}
</style>
</head>
<body class="sb-open"><%-- 데스크톱 첫 방문: 펼침 기본 --%>

<a href="#main" class="skip">본문으로 건너뛰기</a>

<header>
  <button id="toggle" class="icon-btn" aria-label="사이드바 열기/닫기" title="메뉴">☰</button>
  <a class="logo" href="${pageContext.request.contextPath}/bookstore">BookMarket</a>

  <!-- Breadcrumb -->
  <nav class="breadcrumb bc" aria-label="breadcrumb">
    <a href="${pageContext.request.contextPath}/bookstore" class="bc">홈</a>
    <span class="bc-sep">›</span>
    <a href="${pageContext.request.contextPath}/bookstore/mypage" class="bc">마이페이지</a>
    <span class="bc-sep">›</span>
    <c:set var="pageKey" value="${empty pageContent ? 'profile' :
        (fn:contains(pageContent,'password') ? 'password' :
         (fn:contains(pageContent,'edit') ? 'edit' : 'other'))}"/>
    <c:choose>
      <c:when test="${pageKey=='password'}">비밀번호 변경</c:when>
      <c:when test="${pageKey=='edit'}">내 정보 수정</c:when>
      <c:otherwise>프로필</c:otherwise>
    </c:choose>
  </nav>

  <div style="display:flex;align-items:center;gap:8px">
    <a class="icon-btn" href="${pageContext.request.contextPath}/bookstore/mypage" aria-label="내 정보" title="내 정보">👤</a>
    <a class="icon-btn" href="${pageContext.request.contextPath}/bookstore/cart" aria-label="장바구니" title="장바구니">
      🛒
      <span class="badge">
        <c:out value="${empty cartCount ? 0 : cartCount}"/>
      </span>
    </a>
    <a class="icon-btn" href="${pageContext.request.contextPath}/bookstore/orders" aria-label="배송중" title="배송중">
      📦
      <span class="badge" style="background:#10b981">
        <c:out value="${empty inTransitCount ? 0 : inTransitCount}"/>
      </span>
    </a>
  </div>
</header>

<div class="layout">
  <!-- Sidebar -->
  <aside class="sidebar" aria-label="마이페이지 메뉴">
    <div class="sb-head">
      <div class="sb-title">MY PAGE</div>
      <button id="pin" class="icon-btn" title="사이드바 고정/해제" aria-pressed="true">📌</button>
    </div>

    <div class="group">내 정보</div>
    <nav>
      <a class="item ${pageKey=='profile' ? 'active' : ''}" href="${pageContext.request.contextPath}/bookstore/mypage" aria-current="${pageKey=='profile' ? 'page':'false'}" title="프로필 조회">
        <span class="ico">👤</span><span class="label">프로필 조회</span>
      </a>
      <a class="item ${pageKey=='edit' ? 'active' : ''}" href="${pageContext.request.contextPath}/bookstore/mypage/edit" title="내 정보 수정">
        <span class="ico">✏️</span><span class="label">내 정보 수정</span>
      </a>
      <a class="item ${pageKey=='password' ? 'active' : ''}" href="${pageContext.request.contextPath}/bookstore/mypage/password" title="비밀번호 변경">
        <span class="ico">🔒</span><span class="label">비밀번호 변경</span>
      </a>
    </nav>

    <div class="group">주문/구매</div>
    <nav>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/orders" title="주문 현황"><span class="ico">🧾</span><span class="label">주문 현황</span></a>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/purchases" title="구매한 책"><span class="ico">📚</span><span class="label">구매한 책</span></a>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/orderDetail" title="주문 상세 내역"><span class="ico">🗂️</span><span class="label">주문 상세 내역</span></a>
    </nav>

    <div class="group">리뷰/관심</div>
    <nav>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/reviews" title="내 리뷰"><span class="ico">⭐</span><span class="label">내 리뷰</span></a>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/wishlist" title="찜한 책"><span class="ico">💖</span><span class="label">찜한 책</span></a>
    </nav>

    <div class="group">계정</div>
    <nav>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/coupons" title="쿠폰/포인트"><span class="ico">🎟️</span><span class="label">쿠폰/포인트</span></a>
      <a class="item" href="${pageContext.request.contextPath}/bookstore/mypage/delete" title="회원 탈퇴(주의)"><span class="ico">⚠️</span><span class="label">회원 탈퇴</span></a>
    </nav>
  </aside>

  <!-- Content -->
  <main id="main">
    <div class="container">
      <div class="pagehead">
        <h1>마이페이지</h1>
        <p class="hint"><strong><c:out value="${member.name}"/></strong>님, 주문·관심·정보를 한곳에서 관리하세요.</p>
      </div>

      <c:choose>
        <c:when test="${not empty pageContent}">
          <jsp:include page="${pageContent}"/>
        </c:when>
        <c:otherwise>
          <!-- 디폴트: 프로필 요약 + 최근 주문 1줄 + 알림 1줄 -->
          <div class="card">
            <h2 class="card-title">프로필 요약</h2>
            <p style="margin:0 0 10px;color:var(--muted)">
              <strong><c:out value="${member.name}"/></strong> · <c:out value="${member.email}"/> /
              <c:out value="${empty member.hp ? '연락처 없음' : member.hp}"/>
            </p>
            <div style="display:flex;gap:14px;flex-wrap:wrap">
              <div style="flex:1;min-width:260px">
                <div style="font-size:13px;color:#475569;margin-bottom:6px">최근 주문</div>
                <div style="padding:12px;border:1px solid var(--line);border-radius:var(--radius);background:#fbfdff">
                  <c:choose>
                    <c:when test="${not empty lastOrder}">
                      <c:out value="${lastOrder.summary}"/> · <c:out value="${lastOrder.status}"/> · <c:out value="${lastOrder.date}"/>
                    </c:when>
                    <c:otherwise>최근 주문이 없습니다.</c:otherwise>
                  </c:choose>
                </div>
              </div>
              <div style="flex:1;min-width:260px">
                <div style="font-size:13px;color:#475569;margin-bottom:6px">알림</div>
                <div style="padding:12px;border:1px solid var(--line);border-radius:var(--radius);background:#f6fff9">
                  <c:out value="${empty notice ? '새 알림이 없습니다.' : notice}"/>
                </div>
              </div>
            </div>
          </div>
        </c:otherwise>
      </c:choose>

      <!-- 비밀번호 페이지에 공통으로 쓰이는 보조 UI(JS가 존재하면 자동 동작) -->
      <c:if test="${pageKey=='password'}">
        <script>
          // 패스워드 보기/숨기기 + 규칙/강도 + 일치검사 + 중복제출방지(PRG 전)
          (function(){
            const $ = s => document.querySelector(s);
            const cur = $('#currentPassword') || $('[name="currentPassword"]');
            const npw = $('#newPassword') || $('[name="newPassword"]');
            const cfm = $('#confirmPassword') || $('[name="confirmPassword"]');
            const form = document.querySelector('form#pwdForm') || npw?.closest('form');

            // 보기/숨기기
            document.querySelectorAll('[data-eye-for]').forEach(btn=>{
              btn.addEventListener('click',()=>{
                const target = document.getElementById(btn.dataset.eyeFor);
                if(!target) return;
                target.type = (target.type === 'password') ? 'text' : 'password';
                btn.setAttribute('aria-pressed', target.type!=='password');
              });
            });

            // 강도 측정
            const bar = $('#pwBar'), txt = $('#pwStrengthText');
            const score = v=>{
              let s = 0;
              if(v.length >= 8) s++;
              if(/[A-Z]/.test(v) && /[a-z]/.test(v)) s++;
              if(/\d/.test(v)) s++;
              if(/[^\w\s]/.test(v)) s++;
              return s; // 0~4
            };
            const updateStrength = v=>{
              if(!bar||!txt) return;
              const s = score(v);
              bar.style.width = (s*25)+'%';
              txt.textContent = ['매우 약함','약함','보통','좋음','매우 좋음'][s];
            };
            npw?.addEventListener('input',e=>updateStrength(e.target.value));
            updateStrength(npw?.value||'');

            // 일치 체크
            const match = $('#pwMatch');
            const checkMatch = ()=> {
              if(!npw||!cfm||!match) return;
              if(!cfm.value){ match.textContent=''; match.className='match'; return;}
              const ok = (npw.value === cfm.value);
              match.textContent = ok ? '새 비밀번호가 일치합니다.' : '비밀번호가 일치하지 않습니다.';
              match.className = 'match ' + (ok ? 'ok' : 'bad');
            };
            npw?.addEventListener('input',checkMatch);
            cfm?.addEventListener('input',checkMatch);

            // 제출(중복방지 + 로딩)
            if(form){
              let submitting=false;
              form.addEventListener('submit', (e)=>{
                if(submitting){ e.preventDefault(); return; }
                const submitBtn = form.querySelector('button[type="submit"]');
                if(submitBtn){
                  submitting=true;
                  submitBtn.disabled=true;
                  const icon = document.createElement('span');
                  icon.className='spinner';
                  submitBtn.prepend(icon);
                }
              });
            }
          })();
        </script>
      </c:if>
    </div>
  </main>
</div>

<script>
/* 사이드바 토글 & 핀 상태 저장(데스크톱만) */
(function(){
  const body=document.body, toggle=document.getElementById('toggle'), pin=document.getElementById('pin');
  const KEY='sbPinned';
  const isDesktop = ()=>window.matchMedia('(min-width:981px)').matches;

  const applyPinned = pinned=>{
    if(isDesktop()){
      body.classList.toggle('sb-open', pinned);
      document.documentElement.style.setProperty('--sb-w', pinned ? 'var(--sb-expanded)' : 'var(--sb-collapsed)');
      pin.setAttribute('aria-pressed', pinned);
      try{ localStorage.setItem(KEY, pinned?'1':'0'); }catch(e){}
    }
  };

  // 초기화: 데스크톱 첫 방문은 펼침(기본), 저장값 있으면 반영
  const saved = (()=>{
    try{ return localStorage.getItem(KEY); }catch(e){ return null; }
  })();
  if(saved!==null) applyPinned(saved==='1'); else applyPinned(true);

  // 토글 버튼(모바일=오버레이 열기/닫기, 데스크톱=핀 토글)
  toggle.addEventListener('click', ()=>{
    if(isDesktop()){
      applyPinned(!body.classList.contains('sb-open'));
    }else{
      body.classList.toggle('sb-open');
    }
  });
  pin.addEventListener('click', ()=>applyPinned(!body.classList.contains('sb-open')));

  // 리사이즈 모드 전환 시 상태 수복
  window.addEventListener('resize', ()=>{
    if(isDesktop()){
      const v = (saved!==null ? saved==='1' : true);
      applyPinned(v);
    }else{
      // 모바일 내려오면 오버레이만 사용(기본 닫힘)
      body.classList.remove('sb-open');
    }
  });
})();
</script>
</body>
</html>
