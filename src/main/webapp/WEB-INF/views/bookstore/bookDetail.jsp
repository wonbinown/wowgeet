<%@ page contentType="text/html;charset=UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title><c:out value="${book.title}"/> - 상세보기</title>
<style>
  :root{
    --primary: #4a47c6;
    --primary-hover: #3c39b0;
    --primary-ghost-bg: #eef0ff;
    --border: #d9dcff;
    --text-1:#111; --text-2:#444; --text-3:#777;
    --card:#fff; --soft:#f9f9fb; --line:#e9e9ef;
    --star:#ff9800;
  }
  body { font-family: 'Noto Sans KR', sans-serif; margin:0; padding:0; background:var(--soft); color:var(--text-1);}
  .container { max-width: 900px; margin: 50px auto; background: var(--card); padding: 30px; border-radius: 12px; box-shadow: 0 0 10px rgba(0,0,0,0.08); }
  .book-header { display: flex; gap: 30px; }
  .cover { width: 260px; height: 360px; background-size: cover; background-position: center; background-repeat: no-repeat; border-radius: 10px; border: 1px solid #ddd; flex-shrink: 0; }
  .book-info h1 { margin:0 0 6px 0; font-size: 1.6rem; }
  .price { font-size: 1.2rem; font-weight: bold; color: #d9534f; }
  .stock { color: #2f9d27; }
  .out { color:#dc3545; font-weight:600; }
  .btn-area { margin-top: 18px; display:flex; gap:12px; align-items:center; flex-wrap: wrap;}
  .btn { display:inline-flex; align-items:center; justify-content:center; padding: 12px 18px; border-radius: 10px; font-size: 15px; cursor: pointer; border:1px solid transparent; text-decoration:none; }
  .btn-solid { background: var(--primary); color: #fff; border-color: var(--primary); }
  .btn-solid:hover { background: var(--primary-hover); }
  .btn-outline { background: var(--primary-ghost-bg); color: var(--primary); border-color: var(--border); }
  .btn-outline:hover { filter: brightness(0.97); }
  .btn[disabled] { opacity:.5; cursor:not-allowed; }
  .qty { display:flex; align-items:center; gap:8px; }
  .qty input { width:90px; padding:10px 10px; border:1px solid #ddd; border-radius:10px; font-size:15px; }
  .book-description { margin-top: 30px; line-height:1.7; color:var(--text-2); }

  /* ===== 리뷰 스타일 ===== */
  .review-section{ margin:50px auto 0; }
  .review-title{ margin:0 0 16px; font-size:1.5rem; font-weight:700; }
  .summary-card{ background:#f3f4ff; border:1px solid var(--border); border-radius:12px; padding:20px; margin-bottom:20px; }
  .summary-top{ font-size:1.05rem; margin-bottom:12px; color:var(--text-2); }
  .summary-top b{ font-size:1.25rem; color:var(--star); }
  .dist-row{ display:flex; align-items:center; gap:10px; margin:6px 0; }
  .dist-label{ width:50px; color:var(--text-2); }
  .dist-bar{ flex:1; height:8px; background:#e9ebff; border-radius:999px; overflow:hidden; }
  .dist-bar > span{ display:block; height:100%; width:0; background:var(--primary); opacity:.35; }
  .dist-count{ width:46px; text-align:right; color:var(--primary); font-weight:600; }
  .write-card{ background:#fafafa; border:1px solid #e7e7ee; border-radius:12px; padding:20px; margin-bottom:20px; }
  .write-card select, .write-card textarea{
    border:1px solid #d8d8e0; border-radius:8px; padding:8px 10px; font-size:0.95rem;
  }
  .review-card{ border:1px solid var(--line); border-radius:12px; padding:16px; margin-bottom:14px; background:#fff; }
  .review-head{ display:flex; align-items:center; justify-content:space-between; margin-bottom:8px; }
  .review-user{ font-weight:600; color:var(--text-1); }
  .review-date{ font-size:.85rem; color:var(--text-3); }
  .review-body{ margin:0; white-space:pre-line; color:var(--text-2); line-height:1.55; }
  .review-actions{ margin-top:10px; display:flex; gap:8px; }
  .chip{ display:inline-block; background:#fff; border:1px solid #ececf5; border-radius:999px; padding:5px 10px; font-size:.9rem; color:#4a47c6; }
</style>
</head>
<body>
  <div class="container">
    <div class="book-header">
      <div class="cover" style="background-image:url('<c:out value="${book.coverImage}"/>');"></div>

      <div class="book-info">
        <h1><c:out value="${book.title}"/></h1>
        <p>저자: <c:out value="${book.author}"/></p>
        <p class="price"><c:out value="${book.price}"/>원</p>

        <c:choose>
          <c:when test="${book.stock gt 0}">
            <p class="stock">재고: <c:out value="${book.stock}"/>권</p>

            <!-- 버튼/수량 -->
            <div class="btn-area">
              <div class="qty">
                <label for="qty">수량</label>
                <input id="qty" type="number" min="1" value="1" max="${book.stock > 0 ? book.stock : 1}">
              </div>

              <!-- 장바구니(외곽선) -->
              <button type="button" class="btn btn-outline" onclick="addToCart(${book.bookId}, getQty())">
                장바구니
              </button>

              <!-- 바로구매(진한 보라) -->
              <form id="buyNowForm" method="get"
                    action="${pageContext.request.contextPath}/bookstore/checkoutForm"
                    style="display:inline">
                <input type="hidden" name="bookId" value="${book.bookId}">
                <input type="hidden" name="qty" id="buyNowQty" value="1">
                <button type="submit" class="btn btn-solid">바로구매</button>
              </form>

              <a href="${pageContext.request.contextPath}/bookstore/cart" class="btn btn-outline">장바구니 보기</a>
              <a href="${pageContext.request.contextPath}/bookstore/books" class="btn btn-outline">목록으로</a>
            </div>
          </c:when>

          <c:otherwise>
            <p class="out">품절</p>
            <div class="btn-area">
              <button class="btn btn-outline" disabled>장바구니</button>
              <button class="btn btn-solid" disabled>바로구매</button>
              <a href="${pageContext.request.contextPath}/bookstore/books" class="btn btn-outline">목록으로</a>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <hr style="border:none;border-top:1px solid var(--line); margin:28px 0;">

    <div class="book-description">
      <h2>책 소개</h2>
      <p><c:out value="${book.description}"/></p>
    </div>
  </div>

  <!-- ===== 리뷰 영역 ===== -->
  <div class="container review-section">
    <h2 class="review-title">리뷰</h2>

    <!-- 요약: 평균/개수 + 분포 -->
    <div class="summary-card">
      <c:set var="avgRating" value="${empty reviewSummary.avgRating ? 0 : reviewSummary.avgRating}"/>
      <c:set var="totalReviews" value="${empty reviewSummary.totalReviews ? 0 : reviewSummary.totalReviews}"/>

      <div class="summary-top">
        평균 ★ <b><fmt:formatNumber value="${avgRating}" minFractionDigits="1" maxFractionDigits="1"/></b> / 5점
        <span style="color:var(--text-3);">(총 <b>${totalReviews}</b>개)</span>
      </div>

      <!-- 분포(PILL + 은은한 바)  ※ B 방식: 대문자 키 사용 -->
      <c:forEach var="dist" items="${ratingDistribution}">
        <c:set var="cnt" value="${dist.COUNT}"/>
        <c:set var="pct" value="${totalReviews gt 0 ? (cnt * 100.0 / totalReviews) : 0}"/>
        <div class="dist-row">
          <div class="dist-label"><c:out value="${dist.RATING}"/>점</div>
          <div class="dist-bar"><span style="width: <fmt:formatNumber value='${pct}' maxFractionDigits='0'/>%;"></span></div>
          <div class="dist-count"><c:out value="${cnt}"/>개</div>
        </div>
      </c:forEach>

      <c:if test="${empty ratingDistribution}">
        <div style="color:var(--text-3);">아직 별점 분포가 없습니다.</div>
      </c:if>
    </div>

    <!-- 리뷰 작성 폼: 구매자 & 미작성자만 -->
    <c:if test="${(empty hasReviewed || hasReviewed == false) && (empty canWriteReview || canWriteReview == true)}">
      <form action="${pageContext.request.contextPath}/reviews/add" method="post">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
        <input type="hidden" name="bookId" value="<c:out value='${book.bookId}'/>" />
        

        <label style="font-weight:600; color:var(--text-2);">
          별점
          <select name="rating" style="margin-left:8px;">
            <c:forEach var="i" begin="1" end="5">
              <option value="${i}">${i}</option>
            </c:forEach>
          </select>
        </label>

        <textarea name="content" placeholder="따뜻한 한마디 남겨주세요 :)" rows="4"
                  style="width:100%; margin-top:12px;"></textarea>

        <div style="margin-top:12px; display:flex; gap:8px; align-items:center;">
          <button type="submit" class="btn btn-solid">등록</button>
          <span class="chip">구매자 후기만 등록됩니다</span>
        </div>
      </form>
    </c:if>
    <c:if test="${hasReviewed == true}">
      <p style="margin:8px 0; color:var(--text-3);">이미 이 도서에 대한 리뷰를 작성하셨습니다.</p>
    </c:if>
    <c:if test="${canWriteReview == false}">
      <p style="margin:8px 0; color:var(--text-3);">구매자만 리뷰를 작성할 수 있습니다.</p>
    </c:if>

    <!-- 리뷰 목록 -->
    <c:forEach var="r" items="${reviews}">
      <div class="review-card">
        <div class="review-head">
          <div class="review-user">
            <c:out value="${r.loginId}"/> ·
            <span style="color:var(--star);"><c:out value="${r.rating}"/> ★</span>
          </div>
          <div class="review-date">
            <fmt:formatDate value="${r.createdAt}" pattern="yyyy.MM.dd HH:mm"/>
          </div>
        </div>

        <p class="review-body"><c:out value="${r.content}"/></p>

        <div class="review-actions">
          <button type="button" class="btn btn-outline">👍 <c:out value="${r.likeCount}"/></button>
          <button type="button" class="btn btn-outline">👎 <c:out value="${r.dislikeCount}"/></button>
        </div>
      </div>
    </c:forEach>

    <c:if test="${empty reviews}">
      <p style="color:var(--text-3);">아직 등록된 리뷰가 없습니다. 첫 리뷰의 주인공이 되어보세요!</p>
    </c:if>
  </div>

<script>
  // 재고 한도
  const MAX_STOCK = ${book.stock != null ? book.stock : 0};

  function clampQty(q, max){
    q = parseInt(q || '1', 10);
    if (isNaN(q)) q = 1;
    q = Math.max(1, q);
    if (typeof max === 'number' && max > 0) q = Math.min(max, q);
    return q;
  }

  function getQty(){
    const input = document.getElementById('qty');
    const q = clampQty(input.value, MAX_STOCK);
    input.value = q;
    const hidden = document.getElementById('buyNowQty');
    if (hidden) hidden.value = q;
    return q;
  }

  // v2(Base64) cart cookie
  function readCart(){
    const m = document.cookie.match(/(?:^|;\s*)cart=([^;]+)/);
    if(!m) return { i: [] };
    try {
      return JSON.parse(decodeURIComponent(atob(m[1])));
    } catch(e){
      try { return JSON.parse(decodeURIComponent(m[1])); } catch(e2){ return { i: [] }; }
    }
  }
  function writeCart(cart){
    const v = btoa(encodeURIComponent(JSON.stringify(cart)));
    const maxAge = 60*60*24*14;
    document.cookie = 'cart=; Path=/; Max-Age=0; SameSite=Lax';
    document.cookie = 'cart=' + v + '; Path=/bookstore; Max-Age=' + maxAge + '; SameSite=Lax';
  }
  function addToCart(id, qty){
    const c = readCart();
    const hit = c.i.find(x => x.id === id);
    const q = clampQty(qty, MAX_STOCK);
    if(hit) hit.q = Math.min(99, hit.q + q);
    else c.i.push({ id, q: Math.min(99, q) });
    writeCart(c);
    alert('장바구니에 담았습니다!');
  }
  const qtyEl = document.getElementById('qty');
  if (qtyEl) {
    qtyEl.addEventListener('input', getQty);
    qtyEl.addEventListener('change', getQty);
  }
</script>
</body>
</html>
