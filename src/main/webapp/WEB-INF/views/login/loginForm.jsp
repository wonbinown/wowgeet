<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8"/>
  <title>BookMarket — 로그인</title>
  <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;600;700;800&display=swap" rel="stylesheet"/>

  <style>
    /* ── Design Tokens ── */
    :root{
      --primary:#1e40af;   /* 메인 파란색 (indigo-800 계열) */
      --accent:#3b82f6;    /* 포인트 블루 (blue-500) */
      --ink:#0f172a;       /* 본문색 네이비블루 */
      --muted:#64748b;     /* 보조 텍스트 블루그레이 */
      --card:#ffffff;      /* 카드 배경 */
      --shadow:0 10px 30px rgba(0,0,0,.15);
      --error:#ef4444;     /* 빨강 */
      --success:#22c55e;   /* 초록 */
    }

    /* ── Reset ── */
    *{box-sizing:border-box;margin:0;padding:0}
    html,body{height:100%}
    body{
      font-family:'Noto Sans KR',system-ui,-apple-system,Segoe UI,Roboto,sans-serif;
      color:var(--ink);
      line-height:1.45;
      background:#0f1220;

      /* 👉 배경 이미지 (도서관 일러스트) + 오버레이 */
      background-image:
        linear-gradient(to bottom right, rgba(15,23,42,.55), rgba(15,23,42,.72)),
        url('<c:url value="/resources/images/bookstore-bg3.png"/>' );
      background-size:cover;
      background-position:center;
      display:flex; align-items:center; justify-content:center;
      padding:32px;
    }

    /* ── 로고 ── */
    header{
      position:fixed; top:18px; left:24px; right:24px; z-index:10;
      display:flex; align-items:center; justify-content:space-between;
      pointer-events:none;
    }
    .logo{
      pointer-events:auto;
      text-decoration:none; font-weight:800; letter-spacing:.2px;
      color:#fff; font-size:22px; padding:8px 12px; border-radius:10px;
      background:rgba(255,255,255,.08); backdrop-filter: blur(4px);
    }

    /* ── 레이아웃 ── */
    .wrap{
      width:100%;
      max-width:980px;
      display:grid;
      grid-template-columns: 1.05fr .95fr;
      gap:28px;
    }
    @media (max-width: 820px){
      .wrap{grid-template-columns:1fr}
    }

    /* ── 왼쪽: 카피 ── */
    .hero{
      color:#fff;
      display:flex; flex-direction:column; justify-content:center;
      padding:24px 10px;
    }
    .hero h2{
      font-size:40px; line-height:1.15; margin-bottom:10px; font-weight:800;
    }
    .hero p{
      color:#e5e7eb; max-width:520px; margin-top:4px; font-size:15px;
    }
    .badges{display:flex; gap:10px; margin-top:16px; flex-wrap:wrap}
    .badge{
      display:inline-flex; align-items:center; gap:8px;
      color:#e5e7eb; font-weight:700; font-size:12px;
      padding:8px 10px; border-radius:999px;
      background:rgba(255,255,255,.1); border:1px solid rgba(255,255,255,.14);
    }

    /* ── 로그인 카드 ── */
    .card{
      background:var(--card);
      border-radius:16px;
      box-shadow:var(--shadow);
      padding:28px;
    }
    .card h2{
      font-size:22px; color:var(--primary); text-align:center; margin-bottom:8px; font-weight:800;
    }
    .card .hint{
      text-align:center; color:var(--muted); font-size:13px; margin-bottom:18px;
    }

    /* 알림 */
    .alert{
      border-radius:10px; padding:12px 14px; font-size:14px; color:#fff; margin-bottom:12px;
    }
    .alert.error{background:var(--error)}
    .alert.success{background:var(--success)}

    /* 폼 */
    .form-group{margin-bottom:14px}
    .label{display:block; font-weight:800; font-size:13px; margin-bottom:6px; color:#111827}
    .input{
      width:100%; border:1px solid #d1d5db; border-radius:10px; outline:0;
      padding:12px 14px; font-size:15px; transition:.2s border-color,.2s box-shadow;
      background:#fff;
    }
    .input:focus{
      border-color:var(--accent);
      box-shadow:0 0 0 4px rgba(59,130,246,.25);
    }

    /* CTA 버튼 */
    .btn{
      width:100%; display:inline-flex; align-items:center; justify-content:center;
      gap:8px; border:0; border-radius:12px; cursor:pointer; font-weight:800;
      padding:13px 16px; font-size:15px; transition:transform .02s ease, filter .2s ease;
    }
    .btn:active{ transform: translateY(1px); }
    .btn-primary{ background:var(--primary); color:#fff; }
    .btn-primary:hover{ filter:brightness(1.06); }

    /* 구분선 */
    .sep{display:flex; align-items:center; gap:12px; margin:16px 0}
    .sep hr{flex:1; border:none; height:1px; background:#e5e7eb}
    .sep span{color:#9ca3af; font-size:12px; font-weight:800; letter-spacing:.08em}

    /* 보조 링크 */
    .links{
      display:flex; justify-content:space-between; gap:10px; margin-top:10px; font-size:13px;
    }
    .link{color:var(--accent); text-decoration:none; font-weight:800}
    .link:hover{text-decoration:underline}

    /* 소셜 로그인 */
    .sso{display:grid; gap:10px; margin-bottom:12px}
    .btn-google{
      background:#fff; border:1px solid #d1d5db; color:#111827; border-radius:12px;
      padding:12px 16px; font-weight:800; cursor:pointer;
    }
    .btn-google:hover{filter:brightness(0.98)}
    .btn-naver{
      background:#03C75A; color:#fff; border:none; border-radius:12px;
      padding:12px 16px; font-weight:800; cursor:pointer;
    }
    .btn-naver:hover{filter:brightness(1.03)}
  </style>
</head>
<body>

  <!-- 로고 -->
  <header>
    <a class="logo" href="${pageContext.request.contextPath}/bookstore/books">BookMarket</a>
  </header>

  <main class="wrap">
    <!-- 왼쪽: 카피 -->
    <section class="hero" aria-label="intro">
      <h2>“당신만의 도서관” BookMarket</h2>
      <p>읽고 싶은 책을 쉽게 찾고, 마음에 드는 책을 간직하세요.</p>
      <div class="badges">
        <span class="badge">간편 로그인</span>
        <span class="badge">안전한 보안</span>
        <span class="badge">개인 맞춤 추천</span>
      </div>
    </section>

    <!-- 오른쪽: 로그인 카드 -->
    <section class="card" aria-label="login">
      <h2>로그인</h2>
      <p class="hint">BookMarket 계정으로 계속하세요</p>

      <!-- 알림 -->
      <c:if test="${not empty errorMsg}">
        <div class="alert error">${errorMsg}</div>
      </c:if>
      <c:if test="${not empty msg}">
        <div class="alert success">${msg}</div>
      </c:if>

      <!-- 소셜 로그인 -->
      <div class="sso">
        <button type="button" class="btn-google">Google 계정으로 계속</button>
        <button type="button" class="btn-naver">네이버 계정으로 계속</button>
      </div>

      <div class="sep"><hr><span>또는 이메일로 로그인</span><hr></div>

      <!-- 일반 로그인 폼 -->
      <form action="<c:url value='/login'/>" method="post" autocomplete="on">
        <sec:csrfInput/>

        <div class="form-group">
          <label class="label" for="username">아이디</label>
          <input class="input" type="text" id="username" name="username"
                 value="${param.username}" required />
        </div>

        <div class="form-group">
          <label class="label" for="password">비밀번호</label>
          <input class="input" type="password" id="password" name="password" required />
        </div>

        <button type="submit" class="btn btn-primary">로그인</button>

        <div class="links">
          <a class="link" href="<c:url value='/register'/>">회원가입</a>
          <a class="link" href="<c:url value='/forgotPassword'/>">비밀번호 찾기</a>
        </div>
      </form>
    </section>
  </main>

</body>
</html>
