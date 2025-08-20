<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>주문 완료</title>
  <style>
    :root{
      --primary:#5b6cff;     /* 브랜드 기본색 */
      --accent:#9b6cff;      /* 보조 색상 */
      --ink:#1f2330;
      --muted:#6b7385;
      --ring:#7aa2ff;
    }
    *{box-sizing:border-box}
    body{
      margin:0;
      font-family:'Noto Sans KR',system-ui,-apple-system,Segoe UI,Roboto,sans-serif;
      color:var(--ink);
      background:
        radial-gradient(1200px 600px at 10% -10%, rgba(155,108,255,.18), transparent 60%),
        radial-gradient(1000px 600px at 110% 10%, rgba(91,108,255,.18), transparent 60%),
        #f6f7fb;
      min-height:100vh;
    }
    .wrap{
      position:relative;
      max-width:760px;
      margin:80px auto;
      padding:32px 28px;
      border-radius:16px;
      background:rgba(255,255,255,.9);
      box-shadow:0 20px 50px rgba(31,35,48,.12);
      backdrop-filter: blur(8px);
      border:1px solid rgba(91,108,255,.15);
      overflow:hidden;
    }
    /* 테두리 그라데이션 */
    .wrap::before{
      content:"";
      position:absolute; inset:-2px;
      border-radius:18px;
      background:linear-gradient(120deg,rgba(91,108,255,.45),rgba(155,108,255,.45),rgba(91,108,255,.45));
      z-index:-1;
      filter:blur(12px);
      opacity:.6;
    }

    /* 상단 체크 아이콘 */
    .checkwrap{
      width:72px; height:72px; margin:0 auto 18px; position:relative;
      display:grid; place-items:center;
      border-radius:50%;
      background:linear-gradient(135deg,var(--primary),var(--accent));
      box-shadow:0 10px 24px rgba(91,108,255,.35);
      animation:pop .5s ease-out both;
    }
    @keyframes pop{0%{transform:scale(.6);opacity:.2} 100%{transform:scale(1);opacity:1}}
    .checkwrap svg{width:40px;height:40px;display:block}
    .tick{
      fill:none; stroke:#fff; stroke-width:5; stroke-linecap:round; stroke-linejoin:round;
      stroke-dasharray: 60; stroke-dashoffset:60;
      animation:draw 900ms 200ms ease forwards;
    }
    @keyframes draw{to{stroke-dashoffset:0}}

    /* 제목: 무지개 애니메이션 */
    h1{
      margin:0 0 12px; text-align:center; font-size:28px; line-height:1.25;
      background:linear-gradient(90deg, #ff512f, #dd2476, #24c6dc, #514a9d, #ff512f);
      -webkit-background-clip:text; background-clip:text; color:transparent;
      background-size: 300% auto;
      animation: shine 5s linear infinite;
    }
    @keyframes shine { to { background-position: 300% center; } }

    .subtitle{
      text-align:center; color:var(--muted); margin:0 0 20px; font-size:15px;
    }
    .highlight{
      display:inline-block; padding:4px 10px; border-radius:999px;
      background:rgba(91,108,255,.1); color:#3b46b8; font-weight:600; font-size:13px;
    }

    /* 카드/요약 */
    .card{
      margin-top:18px; border:1px solid rgba(31,35,48,.08); border-radius:14px; padding:18px 16px;
      background:#fff;
    }
    .meta{
      display:grid; grid-template-columns:120px 1fr; gap:10px 14px; font-size:14px;
    }
    .label{color:#7a8195}
    .label-books::before{content:"📚"; margin-right:6px}
    .value{color:#2a2f3d; font-weight:600}

    /* 칩: 긴 제목 말줄임 + 키보드 포커스 */
    .chips{display:flex;flex-wrap:wrap;gap:8px}
    .chip{
      max-width:220px; /* 말줄임 한계폭 */
      padding:6px 10px;border-radius:999px;font-weight:600;font-size:13px;
      background:rgba(91,108,255,.08);border:1px solid rgba(91,108,255,.25);
      white-space:nowrap; overflow:hidden; text-overflow:ellipsis;
      outline: none;
    }
    .chip.more{background:rgba(31,35,48,.06);border-color:rgba(31,35,48,.12)}
    .chip:focus-visible{box-shadow:0 0 0 3px var(--ring)}

    .actions{
      margin-top:24px; display:flex; flex-wrap:wrap; gap:10px; justify-content:center
    }
    a.btn{
      display:inline-block; padding:11px 16px; border-radius:10px; text-decoration:none;
      transition:.2s transform ease, .25s box-shadow ease, .25s background ease;
      font-weight:700; font-size:14px; outline:none;
    }
    .btn-primary{
      background:linear-gradient(135deg,var(--primary),var(--accent));
      color:#fff; box-shadow:0 10px 20px rgba(91,108,255,.28);
    }
    .btn-primary:hover{transform:translateY(-2px); box-shadow:0 16px 26px rgba(91,108,255,.35)}
    .btn-ghost{
      background:#fff; color:var(--ink); border:1px solid rgba(31,35,48,.1)
    }
    .btn-ghost:hover{transform:translateY(-2px); box-shadow:0 8px 18px rgba(31,35,48,.08)}
    .btn-outline{
      background:transparent; color:#3b46b8; border:1px solid rgba(91,108,255,.45)
    }
    .btn-outline:hover{transform:translateY(-2px); background:rgba(91,108,255,.06)}
    .btn:focus-visible{box-shadow:0 0 0 3px var(--ring)}

    /* 컨페티 */
    .confetti{ pointer-events:none; position:absolute; inset:0; overflow:hidden; }
    .confetti span{
      position:absolute; top:-20px;
      width:8px; height:12px; border-radius:2px;
      background: hsl(calc(var(--i)*28), 80%, 60%);
      left: calc(var(--i)*6%);
      transform: rotate(calc(var(--i)*18deg));
      opacity:.9; animation:fall linear infinite;
      animation-duration: calc(2200ms + var(--i)*80ms);
      animation-delay: calc(var(--i)*40ms);
    }
    @keyframes fall{ to{ transform: translate3d(0,120vh,0) rotate(360deg); } }

    /* 모션 최소화 사용자 설정 존중 */
    @media (prefers-reduced-motion: reduce){
      .confetti{display:none}
      .checkwrap, .tick, h1{animation:none}
    }

    /* 인쇄 시 효과 줄이기 */
    @media print{
      .confetti, .btn-outline, .btn-ghost{ display:none }
      body{ background:#fff }
      .wrap{ box-shadow:none; border:none }
    }
  </style>
</head>
<body>
  <div class="wrap" aria-live="polite">
    <!-- 컨페티 16개 -->
    <div class="confetti" aria-hidden="true">
      <span style="--i:1"></span><span style="--i:2"></span><span style="--i:3"></span><span style="--i:4"></span>
      <span style="--i:5"></span><span style="--i:6"></span><span style="--i:7"></span><span style="--i:8"></span>
      <span style="--i:9"></span><span style="--i:10"></span><span style="--i:11"></span><span style="--i:12"></span>
      <span style="--i:13"></span><span style="--i:14"></span><span style="--i:15"></span><span style="--i:16"></span>
    </div>

    <div class="checkwrap" aria-hidden="true">
      <svg viewBox="0 0 48 48">
        <path class="tick" d="M14 24l7 7 13-14"/>
      </svg>
    </div>

    <h1>📖 주문이 완료되었습니다 🎉</h1>
    <p class="subtitle">
      <span class="highlight">구매해 주셔서 감사합니다!</span>
      주문 내역은 ‘내 주문’에서 확인할 수 있어요.
    </p>

    <!-- 구매 도서: items 후보를 한 번 정리 -->
    <c:choose>
      <c:when test="${not empty orderItems}">
        <c:set var="items" value="${orderItems}"/>
      </c:when>
      <c:when test="${not empty order.itemList}">
        <c:set var="items" value="${order.itemList}"/>
      </c:when>
      <c:when test="${not empty order.items}">
        <c:set var="items" value="${order.items}"/>
      </c:when>
      <c:otherwise>
        <c:set var="items" value="${items}"/>
      </c:otherwise>
    </c:choose>

    <!-- 구매 도서 칩 -->
    <c:if test="${not empty items}">
      <div class="card" role="region" aria-label="주문 요약">
        <div class="meta">
          <div class="label label-books">구매 도서</div>
          <div class="value">
            <div class="chips">
              <!-- 최대 3권까지 제목 표시 -->
              <c:forEach var="it" items="${items}" varStatus="s">
                <c:if test="${s.index < 3}">
                  <span class="chip" title="<c:out value='${not empty it.book && not empty it.book.title ? it.book.title : (not empty it.title ? it.title : it.bookTitle)}'/>" tabindex="0">
                    <c:choose>
                      <c:when test="${not empty it.book and not empty it.book.title}">
                        ${it.book.title}
                      </c:when>
                      <c:when test="${not empty it.title}">
                        ${it.title}
                      </c:when>
                      <c:otherwise>
                        ${it.bookTitle}
                      </c:otherwise>
                    </c:choose>
                  </span>
                </c:if>
              </c:forEach>
              <!-- 4권 이상이면 ‘+N권’ 표시 -->
              <c:if test="${fn:length(items) > 3}">
                <span class="chip more" tabindex="0">+${fn:length(items)-3}권</span>
              </c:if>
            </div>
          </div>

          <!-- 결제금액 -->
          <c:if test="${not empty totalAmount or (not empty order and not empty order.totalAmount)}">
            <div class="label">결제금액</div>
            <div class="value">
              ₩<fmt:formatNumber value="${not empty totalAmount ? totalAmount : order.totalAmount}" pattern="#,###"/>
            </div>
          </c:if>

          <!-- 결제수단 -->
          <c:if test="${not empty paymentMethod}">
            <div class="label">결제수단</div>
            <div class="value">${paymentMethod}</div>
          </c:if>

          <!-- 영수증 이메일 -->
          <c:if test="${not empty email}">
            <div class="label">영수증</div>
            <div class="value"><a href="mailto:${email}">${email}</a> 로 발송</div>
          </c:if>

          <%-- 필요하면 주문번호를 아래처럼 부활시켜도 됩니다.
          <c:if test="${not empty oid}">
            <div class="label">주문번호</div><div class="value">#${oid}</div>
          </c:if>
          --%>
        </div>
      </div>
    </c:if>

    <div class="actions">
      <a class="btn btn-primary" href="${pageContext.request.contextPath}/bookstore/books">계속 쇼핑하기</a>
      <a class="btn btn-ghost" href="${pageContext.request.contextPath}/bookstore/mypage/orders">내 주문 보기</a>
      <a class="btn btn-outline" href="javascript:window.print()">영수증 인쇄</a>
    </div>
  </div>

  <script>
    // 보조: 혹시 남아 있을 수 있는 cart 쿠키들을 JS로 한 번 더 제거
    document.cookie = 'cart=; Path=/bookstore; Max-Age=0; SameSite=Lax';
    document.cookie = 'cart=; Path=/; Max-Age=0; SameSite=Lax'; // 과거 레거시 경로 대응
  </script>
</body>
</html>
