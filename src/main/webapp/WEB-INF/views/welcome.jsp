<%@ page contentType="text/html; charset=UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags"%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>BookMarket — 메인</title>
  <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;600;800&display=swap" rel="stylesheet"/>

  <style>
    :root{
      --primary:#1a237e;   /* 브랜드 메인 */
      --accent:#4caf50;
      --ink:#222;
      --muted:#6b7280;
      --card:#ffffff;
      --shadow:0 10px 30px rgba(0,0,0,.18);
    }

    *{box-sizing:border-box;margin:0;padding:0}
    html,body{height:100%}
    body{
      font-family:'Noto Sans KR',system-ui,-apple-system,Segoe UI,Roboto,sans-serif;
      color:var(--ink);
      background:#0f1220;
      background-image:
        linear-gradient(to bottom right, rgba(10,12,30,.55), rgba(10,12,30,.7)),
        url('<c:url value="/resources/images/book-bg.jpg"/>');
      background-size:cover;
      background-position:center;
      display:flex; align-items:center; justify-content:center;
      padding:32px;
    }

    /* 투명 로고 헤더 - 로그인 페이지와 동일 */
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

    /* 중앙 카드 */
    .card{
      width:100%;
      max-width:560px;
      background:var(--card);
      border-radius:16px;
      box-shadow:var(--shadow);
      padding:30px 26px;
      text-align:center;
    }
    .title{font-size:28px; font-weight:800; color:var(--primary); margin-bottom:6px}
    .subtitle{color:var(--muted); font-size:14px; margin-bottom:18px}

    /* 버튼 */
    .actions{display:flex; flex-wrap:wrap; gap:10px; justify-content:center; margin-top:16px}
    .btn{
      display:inline-flex; align-items:center; justify-content:center;
      gap:8px; border:0; cursor:pointer; text-decoration:none; font-weight:800;
      padding:12px 16px; border-radius:12px; font-size:15px; transition:filter .2s;
    }
    .btn-primary{background:var(--primary); color:#fff}
    .btn-primary:hover{filter:brightness(1.06)}
    .btn-light{background:#f3f4f6; color:#111827}
    .btn-outline{
      background:#fff; color:var(--primary); border:2px solid rgba(26,35,126,.2)
    }
    .btn-outline:hover{filter:brightness(1.03)}

    .row{display:flex; gap:10px; justify-content:center; align-items:center}
    .row form{margin:0} /* 폼 간격 초기화 */

    /* 환영 아바타 느낌 */
    .chip{
      display:inline-flex; align-items:center; gap:8px;
      padding:8px 12px; border-radius:999px; background:#f3f4f6; color:#111827;
      font-weight:700; font-size:13px; margin-bottom:10px
    }
  </style>
</head>
<body>

  <header>
    <a class="logo" href="${pageContext.request.contextPath}/bookstore/books">BookMarket</a>
  </header>

  <main class="card" role="main">
    <div class="chip">
      <span>📚</span>
      <c:choose>
        <c:when test="${not empty sessionScope.loginId}">
          <span>${sessionScope.loginId}님, 환영합니다!</span>
        </c:when>
        <c:otherwise>
          <span>방문자님, 북마켓에 오신 걸 환영해요</span>
        </c:otherwise>
      </c:choose>
    </div>

    <h1 class="title">Welcome to BookMarket</h1>
    <p class="subtitle">좋아하는 책을 빠르게 찾고, 관심 도서를 저장하고, 주문 내역을 한 곳에서 확인하세요.</p>

    <!-- 로그인 상태별 CTA -->
    <c:choose>
      <c:when test="${not empty sessionScope.loginId}">
        <div class="actions">
          <a class="btn btn-primary" href="${pageContext.request.contextPath}/bookstore/books">📖 책 둘러보기</a>
          <a class="btn btn-light"   href="${pageContext.request.contextPath}/bookstore/mypage">🙍‍♂️ 마이페이지</a>
          <form action="${pageContext.request.contextPath}/logout" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <button type="submit" class="btn btn-outline">로그아웃</button>
          </form>
        </div>
      </c:when>
      <c:otherwise>
        <div class="actions">
          <a class="btn btn-primary" href="${pageContext.request.contextPath}/loginForm">로그인</a>
          <a class="btn btn-light"   href="${pageContext.request.contextPath}/register">회원가입</a>
          <a class="btn btn-outline" href="${pageContext.request.contextPath}/bookstore/books">책 둘러보기</a>
        </div>
      </c:otherwise>
    </c:choose>
  </main>

</body>
</html>
