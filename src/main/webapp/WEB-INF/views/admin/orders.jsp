<%@ page contentType="text/html; charset=UTF-8"%>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions"%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>주문 내역 관리</title>

  <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;600;700&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chartjs-plugin-datalabels@2.2.0"></script>
  <!-- CSRF 메타 -->
  <meta name="_csrf"           content="${_csrf.token}"/>
  <meta name="_csrf_header"    content="${_csrf.headerName}"/>
  <meta name="_csrf_parameter" content="${_csrf.parameterName}"/>

  <style>
    :root{
      --bg:#fafbfc; --card:#ffffff; --line:#e9edf3; --ink:#0f172a; --muted:#667085;
      --brand:#5562ee; --brand-soft:#f1f3ff;
      --ok:#10b981; --warn:#f59e0b; --bad:#ef4444; --info:#3b82f6; --neutral:#94a3b8;
      --radius:12px; --shadow:0 8px 18px rgba(2,6,23,.05);
    }
    *{box-sizing:border-box}
    body{font-family:'Noto Sans KR',system-ui,-apple-system,Segoe UI,Roboto,sans-serif;background:var(--bg);margin:0}
    .wrap{max-width:1200px;margin:0 auto;padding:20px}

    .page-head{display:flex;align-items:flex-end;justify-content:space-between;margin-bottom:12px}
    .page-head h1{font-size:20px;margin:0;color:var(--ink)}
    .actions{display:flex;gap:8px}
    .btn{border:1px solid var(--line);background:var(--card);padding:8px 12px;border-radius:10px;cursor:pointer}
    .btn.primary{background:var(--brand);color:#fff;border-color:var(--brand)}
    .btn:disabled{opacity:.6;cursor:not-allowed}

    .kpis{display:grid;grid-template-columns:repeat(4,1fr);gap:10px;margin-bottom:10px}
    .kpi{background:var(--card);border:1px solid var(--line);border-radius:var(--radius);box-shadow:var(--shadow);padding:12px}
    .kpi .label{font-size:12px;color:var(--muted);margin-bottom:6px}
    .kpi .value{font-size:20px;font-weight:700;color:var(--ink)}
    .kpi .sub{font-size:12px;color:var(--muted)}

    .filters{display:flex;gap:8px;align-items:center;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);padding:8px 10px;margin-bottom:12px}
    .filters label{font-size:12px;color:var(--muted)}
    .filters select,.filters input{border:1px solid var(--line);border-radius:8px;padding:6px 10px;background:#fff}
    .pill{border:1px solid var(--line);background:var(--card);padding:6px 10px;border-radius:999px;cursor:pointer;font-size:12px}
    .pill[aria-pressed="true"]{background:var(--brand-soft);border-color:var(--brand);color:#3542cc}
    .spacer{flex:1}

    .charts { grid-template-columns: 1fr 1fr; }canvas { max-height: 280px; }

    .card{background:var(--card);border:1px solid var(--line);border-radius:var(--radius);box-shadow:var(--shadow);padding:12px}
    .card h3{margin:0 0 8px 0;font-size:14px;color:var(--ink)}

    table{width:100%;border-collapse:collapse;background:#fff;box-shadow:0 2px 6px rgba(0,0,0,.06)}
    th,td{padding:10px 12px;border:1px solid #e8ecf3;text-align:left}
    thead{background:#f6f8fb}
    tbody tr:nth-child(even){background:#fbfcfe}
    .badge{padding:2px 8px;border-radius:6px;font-size:12px;font-weight:700;color:#fff}
    .b-pending{background:var(--warn)} .b-paid{background:var(--info)} .b-shipped{background:var(--ok)}
    .b-delivered{background:#6366f1} .b-cancelled{background:var(--bad)} .b-expired{background:var(--neutral)}

    .tools{display:flex;gap:8px;justify-content:flex-end;margin-top:10px}
    @media (max-width:960px){ .kpis{grid-template-columns:repeat(2,1fr)} .charts{grid-template-columns:1fr} }

    .charts {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 16px;
      margin-bottom: 16px;
    }
    .charts canvas {
      max-height: 220px !important;
      margin: 0 auto;
    }

    .btn.success {
      background: var(--ok);
      color: #fff;
      border-color: var(--ok);
    }
    .btn.success:hover {
      background: #0ea968;
    }
  </style>
</head>
<body>
<div class="wrap">

  <div class="page-head">
    <h1>주문 내역 관리</h1>
    <div class="actions">
      <button class="btn" id="exportCsv">CSV 내보내기</button>
      <button class="btn success" id="goDashboard">대시보드로</button>
    </div>
  </div>

  <!-- KPI -->
  <div class="kpis">
    <div class="kpi">
      <div class="label">오늘 유효 주문</div>
      <div class="value"><c:out value="${kpi.todayValidOrders}" default="0"/></div>
      <div class="sub">상태: PAID 이상</div>
    </div>
    <div class="kpi">
      <div class="label">오늘 매출</div>
      <div class="value">₩ <fmt:formatNumber value="${kpi.todayRevenue}" type="number"/></div>
      <div class="sub">VAT 포함</div>
    </div>
    <div class="kpi">
      <div class="label">오늘 취소/환불</div>
      <div class="value"><c:out value="${kpi.todayCancels}" default="0"/></div>
      <div class="sub">CANCELLED</div>
    </div>
    <div class="kpi">
      <div class="label">오늘 신규 회원</div>
      <div class="value"><c:out value="${kpi.todayNewUsers}" default="0"/></div>
      <div class="sub">금일 가입</div>
    </div>
  </div>

  <!-- FILTER BAR -->
  <div class="filters">
    <div style="display:flex;align-items:center;gap:6px">
      <span class="pill" id="pillToday" aria-pressed="false">오늘</span>
      <span class="pill" id="pillWeek" aria-pressed="false">이번 주</span>
      <span class="pill" id="pillMonth" aria-pressed="false">이번 달</span>
    </div>
    <label for="statusFilter" style="margin-left:10px">상태</label>
    <select id="statusFilter">
      <option value="">전체</option>
      <option value="PENDING">대기</option>
      <option value="PAID">결제완료</option>
      <option value="SHIPPED">출고</option>
      <option value="DELIVERED">배송완료</option>
      <option value="CANCELLED">취소</option>
      <option value="EXPIRED">만료</option>
    </select>
    <label for="searchInput" style="margin-left:8px">검색</label>
    <input id="searchInput" placeholder="회원명/상품명/주문ID…" />
    <div class="spacer"></div>
    <button class="btn" id="clearFilter">필터 초기화</button>
  </div>

  <!-- CHARTS -->
  <div class="charts">
    <div class="card">
      <h3>주문 상태 분포(오늘)</h3>
      <canvas id="orderStatus"></canvas>
    </div>
    <div class="card">
      <h3>회원별 주문 횟수 TOP5</h3>
      <canvas id="memberTop5"></canvas>
    </div>
  </div>

  <!-- TABLE -->
  <table id="ordersTable">
    <thead>
      <tr>
        <th>주문 ID</th>
        <th>회원명</th>
        <th>상품명</th>
        <th>수량</th>
        <th>총액</th>
        <th>주문일</th>
        <th>상태</th>
      </tr>
    </thead>
    <tbody>
      <c:forEach var="o" items="${orders}">
        <tr data-status="${fn:toUpperCase(o.status)}" data-order-id="${o.orderId}">
          <td>${o.orderId}</td>
          <td>${o.userName}</td>
          <td>${o.bookTitle}</td>
          <td>${o.quantity}</td>
          <td><fmt:formatNumber value="${o.totalAmount}" type="number"/></td>
          <td><fmt:formatDate value="${o.orderDate}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
          <td>
            <c:choose>
              <c:when test="${o.status eq 'PENDING'}"><span class="badge b-pending">대기</span></c:when>
              <c:when test="${o.status eq 'PAID'}"><span class="badge b-paid">결제완료</span></c:when>
              <c:when test="${o.status eq 'SHIPPED'}"><span class="badge b-shipped">출고</span></c:when>
              <c:when test="${o.status eq 'DELIVERED'}"><span class="badge b-delivered">배송완료</span></c:when>
              <c:when test="${o.status eq 'CANCELLED'}"><span class="badge b-cancelled">취소</span></c:when>
              <c:otherwise><span class="badge b-expired">만료</span></c:otherwise>
            </c:choose>
          </td>
        </tr>
      </c:forEach>
    </tbody>
  </table>

  <div class="tools">
    <button class="btn" id="onlyToday">오늘 주문만 보기</button>
    <button class="btn" id="resetView">원래대로</button>
  </div>

</div>

<script>
"use strict";
// === 공통 DOM 유틸 ===
const $  = (s,r=document)=>r.querySelector(s);
const $$ = (s,r=document)=>Array.from(r.querySelectorAll(s));

const ctxPath = '${ctx}';
const base = (ctxPath || '').replace(/\/$/,'');

// ===== 대시보드 버튼 =====
document.getElementById('goDashboard')
  ?.addEventListener('click', () => {
    location.href = base + '/bookstore/admin/dashboard';
  });

// ===== 출고 버튼 =====
(function(){
  const token=$('meta[name="_csrf"]')?.getAttribute('content');
  const header=$('meta[name="_csrf_header"]')?.getAttribute('content');
  const param=$('meta[name="_csrf_parameter"]')?.getAttribute('content');

  $$('#ordersTable tbody tr').forEach(tr=>{
    const status=(tr.getAttribute('data-status')||'').toUpperCase(),
          orderId=tr.getAttribute('data-order-id');
    if(status!=='PAID'||!orderId) return;

    const td=tr.cells[6], btn=document.createElement('button');
    btn.type='button'; btn.className='btn'; btn.textContent='출고 처리';
    btn.addEventListener('click',()=>{
      const courier=prompt('택배사 입력:'); if(!courier) return;
      const trackingNo=prompt('송장번호 입력:'); if(!trackingNo) return;

      const url = base + "/bookstore/admin/" + encodeURIComponent(orderId) + "/ship";
      const body=new URLSearchParams();
      body.set('courier',courier);
      body.set('trackingNo',trackingNo);

      const headers={'Content-Type':'application/x-www-form-urlencoded'};
      if(token&&header) headers[header]=token;
      else if(token&&param) body.set(param,token);

      fetch(url,{ method:'POST', headers, body, credentials:'same-origin' })
        .then(r=>r.text())
        .then(t=>{
          const msg=t.trim();
          if(msg==='OK'){
            alert('출고 처리 완료!');
            location.reload();
          }else{
            alert('실패: '+msg);
          }
        })
        .catch(e=>alert('네트워크 오류: '+e));
    });
    td.appendChild(document.createElement('div')).appendChild(btn);
  });
})();

// ===== 차트 1 (주문 상태 분포) =====
(function(){
  const el = $('#orderStatus'); if(!el) return;
  const statusCounts = [
    <c:forEach var="s" items="${statusCounts}" varStatus="vs">
      { status: '${fn:toUpperCase(s.status)}', count: ${s.count} }<c:if test="${!vs.last}">,</c:if>
    </c:forEach>
  ];
  const statusLabel = {
    'PENDING':'대기', 'PAID':'결제완료', 'SHIPPED':'출고',
    'DELIVERED':'배송완료', 'CANCELLED':'취소', 'EXPIRED':'만료'
  };
  const labels = statusCounts.map(s=>statusLabel[s.status]||s.status);
  const data   = statusCounts.map(s=>s.count);
  new Chart(el.getContext('2d'), {
    type:'doughnut',
    data:{ labels, datasets:[{ data, backgroundColor:['#f59e0b','#3b82f6','#10b981','#6366f1','#ef4444','#94a3b8'] }] },
    options:{ responsive:true, plugins:{ legend:{ position:'bottom' } }, cutout:'55%' }
  });
})();

// ===== 차트 2 (회원별 주문 TOP5) =====
(function(){
  const el = $('#memberTop5'); if(!el) return;
  const freq = new Map();
  $$('#ordersTable tbody tr').forEach(tr=>{
    const name = tr.cells[1]?.textContent.trim();
    if(name) freq.set(name,(freq.get(name)||0)+1);
  });
  const arr = Array.from(freq.entries()).sort((a,b)=>b[1]-a[1]).slice(0,5);
  new Chart(el.getContext('2d'), {
    type:'bar',
    data:{ labels:arr.map(a=>a[0]), datasets:[{ label:'주문 횟수', data:arr.map(a=>a[1]) }] },
    options:{ responsive:true, plugins:{ legend:{ display:false } },
              scales:{ y:{ beginAtZero:true, precision:0 } } }
  });
})();
//===== 필터 =====
function parseDate(str){
  const m=/^(\d{4})-(\d{2})-(\d{2})\s+(\d{2}):(\d{2})(?::(\d{2}))?$/.exec(str.trim());
  return m? new Date(+m[1],+m[2]-1,+m[3],+m[4],+m[5],+(m[6]||0)) : null;
}

let currentRange=''; // 기본 전체보기
function inRange(d,r){
  if(!d) return false;
  const now=new Date(), start=new Date(now.getFullYear(),now.getMonth(),now.getDate());
  if(r==='today'){const e=new Date(start);e.setDate(e.getDate()+1);return d>=start&&d<e;}
  if(r==='week'){const day=(start.getDay()+6)%7;const ws=new Date(start);ws.setDate(start.getDate()-day);const we=new Date(ws);we.setDate(ws.getDate()+7);return d>=ws&&d<we;}
  if(r==='month'){const ms=new Date(now.getFullYear(),now.getMonth(),1);const me=new Date(now.getFullYear(),now.getMonth()+1,1);return d>=ms&&d<me;}
  return true;
}

function applyFilters(){
  const q=($('#searchInput').value||'').toLowerCase();
  const st=($('#statusFilter').value||'').toUpperCase();
  $$('#ordersTable tbody tr').forEach(tr=>{
    const id=tr.cells[0].textContent.toLowerCase(),
          name=tr.cells[1].textContent.toLowerCase(),
          title=tr.cells[2].textContent.toLowerCase();
    const date=parseDate(tr.cells[5].textContent.trim());
    const rowSt=(tr.getAttribute('data-status')||'').toUpperCase();
    let show=true;
    if(q && !(id.includes(q)||name.includes(q)||title.includes(q))) show=false;
    if(st && rowSt!==st) show=false;
    if(currentRange && !inRange(date,currentRange)) show=false;
    tr.style.display=show?'':'none';
  });
}

function selectRange(r){
  currentRange=r;
  ['pillToday','pillWeek','pillMonth'].forEach(id=>$('#'+id).setAttribute('aria-pressed','false'));
  if(r) $('#pill'+(r.charAt(0).toUpperCase()+r.slice(1))).setAttribute('aria-pressed','true');
  applyFilters();
}

$('#statusFilter').addEventListener('change',applyFilters);
$('#searchInput').addEventListener('input',applyFilters);
$('#clearFilter').addEventListener('click',()=>{ $('#statusFilter').value=''; $('#searchInput').value=''; selectRange(''); });
$('#onlyToday').addEventListener('click',()=>selectRange('today'));
$('#resetView').addEventListener('click',()=>{ $('#statusFilter').value=''; $('#searchInput').value=''; selectRange(''); });

// 최초 적용
applyFilters();

</script>

</body>
</html>
