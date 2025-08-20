<%@ page contentType="text/html;charset=UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>장바구니</title>

<style>
  body { font-family:'Noto Sans KR', sans-serif; margin:0; background:#f6f7fb; }

  .wrap { max-width:1100px; margin:40px auto; padding:0 16px; }
  .cart-header { display:flex; align-items:center; gap:10px; margin-bottom:18px; }
  .step { font-size:14px; color:#8b90a0; }
  .step b { color:#3b3e59; }

  /* 2열 레이아웃 */
  .cart-layout { display:grid; grid-template-columns: 1fr 320px; gap:18px; }
  @media (max-width: 960px){
    .cart-layout { grid-template-columns: 1fr; }
  }

  /* 좌측: 목록 카드 */
  .panel { background:#fff; border-radius:12px; box-shadow:0 4px 14px rgba(20,30,60,.06); }
  .panel .inner { padding:18px 18px 8px; }

  table { width:100%; border-collapse:collapse; table-layout:fixed; }
  thead { display:none; }
  th, td { padding:0; }

  /* 행을 카드처럼 */
  .cart-row { display:flex; align-items:center; gap:14px; padding:14px; border-bottom:1px solid #eef1f6; }
  .cart-row:last-child { border-bottom:0; }
  .thumb { width:64px; height:86px; flex:0 0 64px; border-radius:8px; background:#e9edf7; background-size:cover; background-position:center; }
  .title { font-weight:700; color:#1f2430; line-height:1.35; margin-bottom:4px; word-break:break-all; }
  .meta { font-size:12px; color:#8b90a0; }
  .price { margin-left:auto; text-align:right; min-width:140px; }
  .price .won { font-weight:700; color:#3b3e59; font-size:15px; }

  .qty-wrap { display:flex; align-items:center; gap:8px; margin-top:6px; }
  .qty { width:72px; padding:6px 8px; border:1px solid #d7dbea; border-radius:8px; }
  .btn-del { margin-left:8px; background:none; border:0; color:#a2a7b7; cursor:pointer; }
  .btn-del:hover { color:#ea4d4d; }

  /* 우측: 합계 패널 */
  .summary { position:sticky; top:16px; padding:18px; }
  .sum-line { display:flex; justify-content:space-between; align-items:center; margin:8px 0; color:#3b3e59; }
  .sum-line.total { font-size:18px; font-weight:800; padding-top:8px; border-top:1px dashed #e6e9f2; margin-top:10px; }
  #grandTotal::after { content:'원'; margin-left:2px; font-weight:600; }

  .btn-primary { width:100%; margin-top:14px; padding:12px 16px; border:0; border-radius:10px;
                 background:#4a55d6; color:#fff; font-weight:800; cursor:pointer; }
  .btn-primary[disabled] { opacity:.45; cursor:not-allowed; }

  .empty { padding:40px 16px; text-align:center; color:#8b90a0; }
</style>

<c:if test="${not empty _csrf}">
  <meta name="_csrf_header" content="${_csrf.headerName}" />
  <meta name="_csrf" content="${_csrf.token}" />
</c:if>
</head>
<body>

<div class="wrap">
  <div class="cart-header">
    <h2 style="margin:0">장바구니</h2>
    <div class="step">· <b>장바구니</b> → 결제 → 완료</div>
  </div>

  <div id="empty" class="panel"><div class="inner empty">장바구니가 비어 있습니다.</div></div>

  <div class="cart-layout" style="display:none" id="cartLayout">
    <!-- 좌측 리스트 -->
    <div class="panel">
      <div class="inner">
        <table id="cartTable">
          <tbody id="cartBody"></tbody>
        </table>
      </div>
    </div>

    <!-- 우측 요약 -->
    <aside class="panel summary">
      <div class="sum-line"><span>상품 금액</span><strong id="grandTotal">0</strong></div>
      <div class="sum-line"><span>배송비</span><span>+ 0원</span></div>
      <div class="sum-line total"><span>결제 예정 금액</span><strong id="grandTotalCopy"></strong></div>

      <!-- 결제 버튼 (기존 id 유지) -->
      <form id="goCheckoutForm" method="get" action="${pageContext.request.contextPath}/bookstore/checkoutForm">
        <button id="checkoutBtn" type="submit" class="btn-primary" disabled>결제하기</button>
      </form>
    </aside>
  </div>
</div>

<!-- 서버 URL은 JSTL로만 생성 -->
<c:url var="resolveUrl" value="/bookstore/cart/resolve"/>

<script>
// ===== 쿠키: Base64 + Path=/bookstore (읽기만 필요) =====
function readCartCookie(){
  const all = document.cookie.split(';').map(s=>s.trim()).filter(s=>s.startsWith('cart='));
  if(all.length === 0) return { i: [] };
  const raw = all[all.length - 1].slice('cart='.length);
  try { return JSON.parse(decodeURIComponent(atob(raw))); }
  catch(e){ try { return JSON.parse(decodeURIComponent(raw)); } catch(e2){ return { i: [] }; } }
}
function formatWon(n){ return (Number(n)||0).toLocaleString('ko-KR'); }
function csrfHeaders(){
  const h = document.querySelector('meta[name="_csrf_header"]')?.content;
  const t = document.querySelector('meta[name="_csrf"]')?.content;
  return (h && t) ? { [h]: t } : {};
}
//레이아웃 보이기/숨기기
function showLayout(hasItems){
  document.getElementById('cartLayout').style.display = hasItems ? 'grid' : 'none';
  document.getElementById('empty').style.display      = hasItems ? 'none' : 'block';
}

// 우측 패널의 결제예정금액 텍스트 세팅
function setTotalCopy(totalNumber){
  // totalNumber는 숫자(원 단위)
  const copy = document.getElementById('grandTotalCopy');
  if (copy) copy.textContent = (Number(totalNumber)||0).toLocaleString('ko-KR') + '원';
}

// 서버 해석
async function resolveCart(){
  const payload = readCartCookie();  // { i:[{id,q}] }
  const res = await fetch("${resolveUrl}", {
    method: 'POST',
    headers: Object.assign({ 'Content-Type': 'application/json' }, csrfHeaders()),
    body: JSON.stringify(payload),
    credentials: 'same-origin'
  });
  if (res.redirected) { window.location.href = res.url; return []; }
  const ct = res.headers.get('content-type') || '';
  if (!ct.includes('application/json')) throw new Error('unexpected content-type');
  
  if (!res.ok) {
    const err = await res.text().catch(()=> '');
    throw new Error('resolve 실패: ' + res.status + ' ' + err);
  }
  return res.json(); // [{id,title,price,stock,coverImage,qty}]
}

// DOM
const table = document.getElementById('cartTable');
const empty = document.getElementById('empty');
const body  = document.getElementById('cartBody');
const grand = document.getElementById('grandTotal');
const checkoutBtn = document.getElementById('checkoutBtn');

function safeCover(url){
  if (!url || typeof url !== 'string') return '';
  const u = url.trim();
  const lower = u.toLowerCase();
  if (lower.startsWith('javascript:')) return '';
  if (lower.startsWith('data:') && !lower.startsWith('data:image/')) return '';
  return u.replace(/'/g, "\\'").replace(/[\n\r]/g, '');
}

function updateCheckoutState(hasItems){
  // 아이템이 하나라도 있으면 결제 가능, 없으면 비활성
  checkoutBtn.disabled = !hasItems;
}

function render(items){
	  const hasItems = Array.isArray(items) && items.length > 0;

	  if (!hasItems){
	    body.innerHTML = '';
	    grand.textContent = '0';
	    setTotalCopy(0);            // ← 우측 패널 0원 표시
	    updateCheckoutState(false);
	    showLayout(false);          // ← 빈 레이아웃 노출
	    return;
	  }

	  showLayout(true);             // ← 레이아웃 보여주기
	  body.innerHTML = '';
	  let total = 0;

	  for (const it of items){
	    const price = Number(it.price)||0;
	    const qty   = Math.max(1, Number(it.qty)||1);
	    const sub   = price * qty;
	    total += sub;

	    const tr = document.createElement('tr');
	    tr.className = 'cart-row';  // ← 행을 카드처럼 보이게(CSS 연결)

	    tr.innerHTML =
	      '<td>' +
	        '<div style="display:flex; gap:12px; align-items:center;">' +
	          '<div class="thumb" style="background-image:url(\'' + safeCover(it.coverImage) + '\')"></div>' +
	          '<div>' +
	            '<div class="title">' + (it.title ? String(it.title) : '') + '</div>' +
	            '<div class="meta">재고: ' + (Number(it.stock)||0) + '</div>' +
	          '</div>' +
	        '</div>' +
	      '</td>' +
	      '<td class="price"><span class="won">' + formatWon(price) + '</span></td>' +
	      '<td>' +
	        '<input class="qty" type="number" min="1" max="' + (Number(it.stock)||1) + '" value="' + qty + '" data-id="' + Number(it.id) + '">' +
	      '</td>' +
	      '<td class="right"><span class="sub">' + formatWon(sub) + '</span>원</td>' +
	      '<td><button class="btn-del" data-del="' + Number(it.id) + '">삭제</button></td>';

	    body.appendChild(tr);
	  }

	  grand.textContent = formatWon(total); // 좌측 합계
	  setTotalCopy(total);                  // 우측 "결제 예정 금액"
	  updateCheckoutState(true);
	}

// 수량 변경/삭제 시 서버 재해석 → 버튼 상태도 자동 반영
body.addEventListener('change', (e)=>{
  if (!e.target.classList.contains('qty')) return;
  const id  = Number(e.target.dataset.id);
  let qty   = Number(e.target.value || 1);
  const max = Number(e.target.getAttribute('max') || 99);
  if (qty < 1) qty = 1;
  if (qty > max) qty = max;
  e.target.value = qty;

  // 쿠키 업데이트 (Base64 포맷 + Path=/bookstore) — 장바구니 페이지에서는 읽기만, 업데이트는 서버쪽 설계에 맞게
  const c = readCartCookie();
  const list = (c.i || []).map(x => x.id === id ? ({ id, q: qty }) : x);
  // 간단히 클라이언트에서 재저장
  const encoded = btoa(encodeURIComponent(JSON.stringify({ i: list })));
  document.cookie = 'cart=' + encoded + '; Path=/bookstore; Max-Age=' + (60*60*24*14) + '; SameSite=Lax';

  boot();
});
body.addEventListener('click', (e)=>{
  const id = e.target.getAttribute('data-del');
  if (!id) return;
  const c = readCartCookie();
  const list = (c.i || []).filter(x => x.id !== Number(id));
  const encoded = btoa(encodeURIComponent(JSON.stringify({ i: list })));
  document.cookie = 'cart=' + encoded + '; Path=/bookstore; Max-Age=' + (60*60*24*14) + '; SameSite=Lax';
  boot();
},{capture:true});

// 시작
async function boot(){
  try{
    // 과거 Path=/ 쿠키가 남아있을 수 있으니 제거
    document.cookie = 'cart=; Path=/; Max-Age=0; SameSite=Lax';
    const items = await resolveCart();
    render(items);
  }catch(e){
    console.error(e);
    empty.textContent = '장바구니 로딩 오류';
    empty.style.display = 'block';
    document.getElementById('cartTable').style.display = 'none';
    updateCheckoutState(false);
  }
}
boot();
</script>
</body>
</html>