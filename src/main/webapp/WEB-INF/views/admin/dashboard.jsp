<%@ page contentType="text/html; charset=UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="ko" data-theme="light">
<head>
<meta charset="UTF-8" />
<title>Admin Dashboard · weonbin</title>
<meta name="viewport" content="width=device-width, initial-scale=1" />

<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined" rel="stylesheet" />
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>

<style>
:root{
  --brand:#5965ff; --brand-soft:#eef2ff;
  --ink:#0f172a; --muted:#667085;
  --bg:#f6f7fb; --card:#ffffff; --line:#e6e9f3;
  --radius:10px; --shadow:0 4px 12px rgba(17,23,52,.05);
  --sidebar-w:232px;
  --success:#22c55e; --warn:#f59e0b; --danger:#ef4444;
}
html[data-theme="dark"]{
  --ink:#e5e7eb; --muted:#a1a1aa; --bg:#0b1220;
  --card:#0f172a; --line:#1f2937; --shadow:0 4px 12px rgba(0,0,0,.4);
  --brand-soft:#171a2b;
}

*{ box-sizing:border-box }
body{ margin:0; background:var(--bg); color:var(--ink);
      font-family:'Noto Sans KR', system-ui, -apple-system, Segoe UI, Roboto, sans-serif }

.layout{ display:grid; grid-template-columns:var(--sidebar-w) 1fr; min-height:100dvh; }
.sidebar{ position:sticky; top:0; height:100dvh; padding:16px 12px;
          background:linear-gradient(180deg,#111827 0%,#1f2937 100%); color:#e5e7eb; border-right:1px solid var(--line) }
.sb-head{ display:flex; align-items:center; gap:10px; padding:8px 10px 16px }
.logo{ width:26px; height:26px; border-radius:8px; background:var(--brand); box-shadow:0 0 0 6px rgba(89,101,255,.12) }
.sb-title{ font-weight:800 }
.sb-nav{ display:flex; flex-direction:column; gap:6px; margin-top:8px }
.sb-a{ display:flex; gap:12px; align-items:center; padding:10px 12px; border-radius:10px; font-weight:600; color:#cbd5e1; border:1px solid transparent }
.sb-a:hover{ background:#1b2240 }
.sb-a.active{ background:#293255; border-color:#3b47a6; color:#fff }
.sb-ico{ width:22px; display:inline-grid; place-items:center; opacity:.95 }
.sb-footer{ margin-top:auto; padding:10px 12px; color:#94a3b8; font-size:12px }

.header{ position:sticky; top:0; z-index:5; background:rgba(246,247,251,.85);
         backdrop-filter:saturate(180%) blur(8px); border-bottom:1px solid var(--line) }
html[data-theme="dark"] .header{ background:rgba(15,23,42,.7) }
.header-inner{ display:flex; align-items:center; justify-content:space-between; gap:10px; padding:10px 16px }
.search{ display:flex; align-items:center; gap:8px; background:var(--card); border:1px solid var(--line); border-radius:10px; padding:6px 10px; min-width:280px }
.search input{ border:0; outline:none; background:transparent; width:100%; color:var(--ink) }
.btn,.tag{ border:1px solid var(--line); background:var(--card); border-radius:10px; padding:6px 10px; font-weight:600; cursor:pointer; box-shadow:0 2px 6px rgba(17,23,52,.05) }
.tag{ font-size:12px; color:var(--muted) }

.page{ max-width:1360px; margin:0 auto; padding:18px 24px }
h1{ margin:6px 0 12px; font-size:24px }

.dash{
  display:grid; gap:16px; align-items:start;
  grid-template-columns:repeat(4,1fr) 320px;
  grid-template-areas:
    "kpi kpi kpi kpi panel"
    "c1  c1  c2  c2  panel"
    "t1  t1  t2  t2  panel";
}
.kpis{ grid-area:kpi }
.chart1{ grid-area:c1 }
.chart2{ grid-area:c2 }
.table1{ grid-area:t1 }
.table2{ grid-area:t2 }
.panel{ grid-area:panel }
.card{ background:var(--card); border:1px solid var(--line); border-radius:var(--radius); box-shadow:var(--shadow) }

.kpi-grid{ display:grid; grid-template-columns:repeat(4,1fr); gap:16px }
.kpi{ padding:14px; display:flex; gap:12px; align-items:center; border-radius:var(--radius);
      border:1px solid var(--line); background:var(--card); box-shadow:var(--shadow) }
.kpi-icon{ font-family:'Material Symbols Outlined'; font-size:26px; color:var(--brand); flex-shrink:0 }
.kpi-content h3{ margin:0 0 4px; font-size:12px; font-weight:600; color:var(--muted); display:flex; align-items:center; gap:6px }
.kpi .ctx{ padding:1px 6px; border-radius:999px; border:1px solid var(--line); color:var(--muted); background:transparent; font-weight:600 }
.kpi-value{ font-size:22px; font-weight:700; line-height:1.2; font-variant-numeric:tabular-nums }
.kpi-value .unit{ font-size:.62em; color:var(--muted); margin-left:4px; font-weight:700 }
.kpi-delta{ display:inline-block; padding:6px 10px; border-radius:999px; font-weight:700; font-size:12px; margin-top:4px }
.kpi-delta.up{color:#065F46; background:rgba(16,185,129,.12)}
.kpi-delta.down{color:#991B1B; background:rgba(239,68,68,.12)}
.kpi-delta.flat{color:#475569; background:rgba(148,163,184,.14)}

.section{ padding:16px }
.section h3{ margin:0 0 12px; font-size:16px; display:flex; gap:8px; align-items:center }
.section h3::before{ content:""; width:8px; height:8px; border-radius:50%; background:var(--brand); box-shadow:0 0 0 4px rgba(89,101,255,.12) }

.chart-box{ height:320px; display:flex; flex-direction:column }
.chart-box canvas{ flex:1; min-height:0 }

.tbl{ width:100%; border-collapse:collapse }
.tbl th,.tbl td{ padding:10px 12px; border-top:1px solid var(--line); text-align:left }
.tbl thead th{ font-weight:600; background:rgba(89,101,255,.06) }
.tbl tbody tr:nth-child(even){ background:rgba(89,101,255,.04) }
.tbl tbody tr:hover{ background:rgba(89,101,255,.08) }
.badge{ display:inline-block; padding:2px 10px; border-radius:999px; font-size:12px; font-weight:700; color:#fff }
.b-danger{ background:var(--danger) } .b-warn{ background:var(--warn) }

/* 알림 패널 */
.panel-wrap{ display:flex; flex-direction:column; height:100% }
.panel-head{ position:sticky; top:0; display:flex; align-items:center; justify-content:space-between; padding:12px 16px; border-bottom:1px solid var(--line) }
.panel-body{ padding:8px 12px 14px; overflow:auto; max-height:960px }
.notif{ border-radius:12px; margin:8px; border:1px solid var(--line); padding:12px; display:flex; gap:10px; background:linear-gradient(180deg,var(--card),rgba(89,101,255,.03)) }
.sev{ min-width:64px; text-align:center; padding:4px 8px; border-radius:999px; font-size:12px; font-weight:800 }
.sev.H{ background:#fee2e2; color:#991b1b } .sev.M{ background:#ffedd5; color:#9a3412 } .sev.L{ background:#ecfccb; color:#365314 }
.muted{ color:var(--muted); font-size:12px }

/* 반응형 */
@media (max-width:1200px){
  .dash{ grid-template-columns:1fr 1fr; grid-template-areas:"kpi kpi" "c1 c2" "t1 t2" "panel panel"; }
}
@media (max-width:900px){
  .kpi-grid{ grid-template-columns:repeat(2,1fr) }
  .search{ min-width:200px }
}
@media (max-width:640px){
  .kpi-grid{ grid-template-columns:1fr }
  .dash{ grid-template-columns:1fr }
}

/* ===== 최근 가입자 표 깨짐 방지 ===== */
.table2 .tbl{ table-layout: fixed; }
.table2 .tbl th, .table2 .tbl td{ white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.table2 .tbl th:nth-child(1), .table2 .tbl td:nth-child(1){ width:22%; }
.table2 .tbl th:nth-child(2), .table2 .tbl td:nth-child(2){ width:40%; }
.table2 .tbl th:nth-child(3), .table2 .tbl td:nth-child(3){ width:18%; }
.table2 .tbl th:nth-child(4), .table2 .tbl td:nth-child(4){ width:20%; }
.table2 .tbl td.email{ white-space: normal; word-break: break-all; }
.badge-chip{ display:inline-flex; align-items:center; justify-content:center; min-width:44px; height:24px; padding:0 10px; border-radius:999px; font-size:12px; font-weight:700; color:#fff; line-height:1; }
.table2.card.section{ overflow-x:auto; }

/* Modern table look */
.tbl.tbl--modern{ border-collapse: separate; border-spacing: 0 8px; table-layout: fixed; background: transparent; }
.tbl.tbl--modern thead th{ position: sticky; top: 0; z-index: 1; background: rgba(255,255,255,.85); backdrop-filter: blur(4px); border: 0; }
html[data-theme="dark"] .tbl.tbl--modern thead th{ background: rgba(15,23,42,.7); }
.tbl.tbl--modern th, .tbl.tbl--modern td{ border: 0; padding: 12px 14px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tbl.tbl--modern tbody tr{ background: var(--card); border: 1px solid var(--line); box-shadow: var(--shadow); transition: transform .12s ease, box-shadow .12s ease, background .12s ease; }
.tbl.tbl--modern tbody tr:hover{ transform: translateY(-1px); box-shadow: 0 8px 20px rgba(17,23,52,.12); }
.tbl.tbl--modern .id-col{ font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; letter-spacing: .2px; }
.tbl.tbl--modern .email{ white-space: normal; word-break: break-all; }
.tbl.tbl--modern .date-col{ text-align: right; font-variant-numeric: tabular-nums; color: var(--muted); }
.tbl.tbl--modern .first-col{ text-align: right; }
.pill{ display:inline-flex; align-items:center; justify-content:center; min-width: 44px; height: 24px; padding: 0 10px; border-radius: 999px; font-size: 12px; font-weight: 700; color:#fff; line-height:1; }
.pill--yes{ background: var(--success); } .pill--no{ background: #64748B; }
.table2.card.section{ overflow: auto; max-height: 420px; }

/* ===== Hover 일괄 통일 ===== */
:root{ --hover-lift-y: -2px; --hover-shadow: 0 10px 24px rgba(17,23,52,.16); }
.kpi, .card, .tbl.tbl--modern tbody tr, .sb-a, .btn{
  transition: transform .15s ease, box-shadow .15s ease, background-color .15s ease, border-color .15s ease;
}
.kpi:hover, .card:hover, .tbl.tbl--modern tbody tr:hover, .sb-a:hover, .btn:hover{
  transform: translateY(var(--hover-lift-y)); box-shadow: var(--hover-shadow);
}
.kpi[data-href], .card[data-href], .tbl.tbl--modern tbody tr[data-href], .sb-a, .btn{ cursor: pointer; }
</style>
</head>

<body>
<div class="layout">
  <!-- ===== Sidebar ===== -->
  <aside class="sidebar" aria-label="주 내비게이션">
    <div class="sb-head"><div class="logo" aria-hidden="true"></div><div class="sb-title">Admin</div></div>
    <nav class="sb-nav">
      <a class="sb-a active" href="${ctx}/bookstore/admin/dashboard"><span class="sb-ico">🏠</span><span class="sb-text">Dashboard</span></a>
      <a class="sb-a" href="${ctx}/bookstore/admin/orders"><span class="sb-ico">📦</span><span class="sb-text">Orders</span></a>
      <a class="sb-a" href="${ctx}/bookstore/admin/books"><span class="sb-ico">📚</span><span class="sb-text">Books</span></a>
      <a class="sb-a" href="${ctx}/bookstore/admin/users"><span class="sb-ico">👥</span><span class="sb-text">Users</span></a>
      <a class="sb-a" href="${ctx}/bookstore/admin/reviews"><span class="sb-ico">📝</span><span class="sb-text">Reviews</span></a>
      <a class="sb-a" href="${ctx}/bookstore/admin/settings"><span class="sb-ico">⚙️</span><span class="sb-text">Settings</span></a>
    </nav>
    <div class="sb-footer">v0.5 · Hybrid</div>
  </aside>

  <!-- ===== Main ===== -->
  <div>
    <header class="header" role="banner">
      <div class="header-inner">
        <div class="search" role="search" aria-label="전역 검색 (Ctrl+K)">🔎 <input type="text" placeholder="전역 검색 (Ctrl+K)" /></div>
        <h1>Bookstore</h1>
        <div style="display:flex; align-items:center; gap:8px">
          <span class="tag" title="자동 새로고침 간격">⟳ 60s</span>
          <button class="btn" onclick="toggleTheme()">🌗 테마</button>
        </div>
      </div>
    </header>

    <main class="page" role="main">
      <section class="dash" aria-label="대시보드">

        <!-- ===== KPI ===== -->
        <div class="kpis">
          <div class="kpi-grid">
            <!-- 오늘 주문 -->
            <div class="kpi" role="button" tabindex="0" data-href="${ctx}/bookstore/admin/orders?period=today">
              <span class="kpi-icon">shopping_cart</span>
              <div class="kpi-content">
                <h3>오늘 주문 <span class="ctx">오늘</span></h3>
                <div class="kpi-value">
                  <c:out value="${todayOrders}" default="0"/><span class="unit">건</span>
                </div>
                <c:set var="ordersDir" value="${todayVsYesterday.ORDERS_DIFF gt 0 ? 'up' : (todayVsYesterday.ORDERS_DIFF lt 0 ? 'down' : 'flat')}"/>
                <div class="kpi-delta ${ordersDir}">
                  <c:choose>
                    <c:when test="${todayVsYesterday.ORDERS_DIFF gt 0}">
                      ▲ <fmt:formatNumber value="${todayVsYesterday.ORDERS_DIFF_PCT}" maxFractionDigits="1"/>%
                      <small>(+<fmt:formatNumber value="${todayVsYesterday.ORDERS_DIFF}" type="number"/>건)</small>
                    </c:when>
                    <c:when test="${todayVsYesterday.ORDERS_DIFF lt 0}">
                      ▼ <fmt:formatNumber value="${-todayVsYesterday.ORDERS_DIFF_PCT}" maxFractionDigits="1"/>%
                      <small>(-<fmt:formatNumber value="${-todayVsYesterday.ORDERS_DIFF}" type="number"/>건)</small>
                    </c:when>
                    <c:otherwise>0.0%</c:otherwise>
                  </c:choose>
                </div>
              </div>
            </div>

            <!-- 오늘 매출 -->
            <div class="kpi" role="button" tabindex="0" data-href="${ctx}/bookstore/admin/reports/revenue?range=today">
              <span class="kpi-icon">payments</span>
              <div class="kpi-content">
                <h3>오늘 매출 <span class="ctx">오늘</span></h3>
                <div class="kpi-value">₩ <fmt:formatNumber value="${todaySales}" type="number"/></div>
                <c:set var="revenueDir" value="${todayVsYesterday.REVENUE_DIFF gt 0 ? 'up' : (todayVsYesterday.REVENUE_DIFF lt 0 ? 'down' : 'flat')}"/>
                <div class="kpi-delta ${revenueDir}">
                  <c:choose>
                    <c:when test="${todayVsYesterday.REVENUE_DIFF gt 0}">
                      ▲ <fmt:formatNumber value="${todayVsYesterday.REVENUE_DIFF_PCT}" maxFractionDigits="1"/>%
                      <small>(+₩<fmt:formatNumber value="${todayVsYesterday.REVENUE_DIFF}" type="number"/>)</small>
                    </c:when>
                    <c:when test="${todayVsYesterday.REVENUE_DIFF lt 0}">
                      ▼ <fmt:formatNumber value="${-todayVsYesterday.REVENUE_DIFF_PCT}" maxFractionDigits="1"/>%
                      <small>(-₩<fmt:formatNumber value="${-todayVsYesterday.REVENUE_DIFF}" type="number"/>)</small>
                    </c:when>
                    <c:otherwise>
                      <c:choose>
                        <c:when test="${todayVsYesterday.YDAY_REVENUE == 0 && todayVsYesterday.TODAY_REVENUE > 0}">
                          신규 매출
                        </c:when>
                        <c:otherwise>0.0%</c:otherwise>
                      </c:choose>
                    </c:otherwise>
                  </c:choose>
                </div>
              </div>
            </div>

            <!-- 품절 임박 (링크만, 값은 아래 재고 테이블/알림에서 표시) -->
            <div class="kpi" role="button" tabindex="0" data-href="${ctx}/bookstore/admin/books?stockThreshold=5">
              <span class="kpi-icon">inventory_2</span>
              <div class="kpi-content">
                <h3>품절 임박 <span class="ctx">임계 5</span></h3>
                <div class="kpi-value">
                  <c:out value="${lowStockCount}" default="0"/><span class="unit">종</span>
                </div>
                <div class="kpi-delta">최근 7일 판매 기준</div>
              </div>
            </div>

            <!-- 신규 가입자 -->
            <c:set var="firstOrderCount" value="0"/>
            <c:forEach var="u" items="${users}">
              <c:if test="${u.firstOrderYn eq 'Y'}">
                <c:set var="firstOrderCount" value="${firstOrderCount + 1}"/>
              </c:if>
            </c:forEach>
            <div class="kpi" role="button" tabindex="0" data-href="${ctx}/bookstore/admin/users?range=7d">
              <span class="kpi-icon">group_add</span>
              <div class="kpi-content">
                <h3>신규 가입자 <span class="ctx">7일</span></h3>
                <div class="kpi-value">
                  <c:out value="${newUserCount}" default="0"/><span class="unit">명</span>
                </div>
                <div class="kpi-delta">첫 주문 <span class="badge-chip" style="background: var(--success)"><c:out value="${firstOrderCount}"/>명</span></div>
              </div>
            </div>

          </div>
        </div>

        <!-- 매출 추이 (DB 값 반영) -->
        <div class="chart1 card section chart-box" role="button" tabindex="0" data-href="${ctx}/bookstore/admin/reports/revenue?range=7d">
          <h3>매출 추이</h3>
          <canvas id="revenueChart"></canvas>
        </div>

        <!-- 주문 상태 도넛 (DB 값 반영) -->
        <div class="chart2 card section chart-box" role="button" tabindex="0" data-href="${ctx}/bookstore/admin/orders?range=7d">
          <h3>주문 상태 분포</h3>
          <canvas id="orderChart"></canvas>
        </div>

        <!-- 재고 위험 (DB 값 반영) -->
        <div class="table1 card section">
          <h3>재고 위험</h3>
          <table class="tbl">
            <thead>
              <tr><th>ID</th><th>제목</th><th>현재고</th><th>7일 판매</th><th>예상 소진</th></tr>
            </thead>
            <tbody>
              <c:choose>
                <c:when test="${not empty lowStockRows}">
                  <c:forEach var="row" items="${lowStockRows}">
                    <tr>
                      <td>${row.bookId}</td>
                      <td>${row.title}</td>
                      <td>${row.stockQty}</td>
						<td>${row.sold7d}</td>
						<td>
						  <c:choose>
						    <c:when test="${row.etaDays lt 2}">
						      <span class="badge b-danger">${row.etaDays}일</span>
						    </c:when>
						    <c:otherwise>
						      <span class="badge b-warn">${row.etaDays}일</span>
						    </c:otherwise>
						  </c:choose>
						</td>
                    </tr>
                  </c:forEach>
                </c:when>
                <c:otherwise>
                  <tr><td colspan="5" style="color:var(--muted)">임계치 이하 재고가 없습니다.</td></tr>
                </c:otherwise>
              </c:choose>
            </tbody>
          </table>
        </div>

        <!-- 최근 가입자 (그대로 유지, 스타일만 modern) -->
        <div class="table2 card section">
          <h3>최근 가입자</h3>
          <table class="tbl tbl--modern">
            <colgroup>
              <col style="width:22%"><col style="width:40%"><col style="width:18%"><col style="width:20%">
            </colgroup>
            <thead>
              <tr>
                <th class="id-col">아이디</th>
                <th class="email-col">이메일</th>
                <th class="date-col">가입일</th>
                <th class="first-col">첫 주문</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach var="u" items="${users}">
                <tr>
                  <td class="id-col"><c:out value="${u.loginId}"/></td>
                  <td class="email"><c:out value="${u.email}"/></td>
                  <td class="date-col"><fmt:formatDate value="${u.createdAt}" pattern="yyyy-MM-dd"/></td>
                  <td class="first-col">
                    <c:choose>
                      <c:when test="${u.firstOrderYn eq 'Y'}"><span class="pill pill--yes">Yes</span></c:when>
                      <c:otherwise><span class="pill pill--no">No</span></c:otherwise>
                    </c:choose>
                  </td>
                </tr>
              </c:forEach>
            </tbody>
          </table>
        </div>

        <!-- 알림 패널 (DB 값 반영) -->
        <aside class="panel card" aria-label="알림 패널">
          <div class="panel-wrap">
            <div class="panel-head">
              <h3 style="margin:0; display:flex; align-items:center; gap:8px">알림 <span class="badge" style="background: var(--brand)">To-Do</span></h3>
              <button class="btn" onclick="location.reload()">새로고침</button>
            </div>
            <div class="panel-body">
              <div class="notif" tabindex="0">
                <div class="sev H">High</div>
                <div>
                  <div style="font-weight:700">PAID 24h 경과 미출고 <strong>${paidUnshipped24h}</strong>건</div>
                  <div class="muted">주문/지연 · 실시간</div>
                </div>
              </div>
              <div class="notif" tabindex="0">
                <div class="sev M">Medium</div>
                <div>
                  <div style="font-weight:700">재고 임계 임박 <strong>${lowStockCount}</strong>종</div>
                  <div class="muted">상품/재고 · 임계치 5</div>
                </div>
              </div>
              <div class="notif" tabindex="0">
                <div class="sev L">Low</div>
                <div>
                  <div style="font-weight:700">최근 24h 신규 가입 <strong>${newUsers24h}</strong>명</div>
                  <div class="muted">사용자/가입</div>
                </div>
              </div>
            </div>
          </div>
        </aside>

      </section>
    </main>
  </div>
</div>

<script>
  // 카드 클릭 이동
  document.addEventListener('click', (e)=>{
    const t = e.target.closest('[data-href]');
    if(!t) return;
    e.preventDefault();
    const url = t.dataset.href;
    if (url) location.href = url;
  });

  const $ = (id)=>document.getElementById(id);
  function readThemeVars(){
    const cs = getComputedStyle(document.documentElement);
    return {
      gridColor: cs.getPropertyValue('--line').trim(),
      ink: cs.getPropertyValue('--ink').trim(),
      brand: cs.getPropertyValue('--brand').trim()
    };
  }
  const tv = readThemeVars();

  /* ===== 매출 추이: 서버 데이터로 렌더 ===== */
  const revenueLabels = [
    <c:forEach var="d" items="${revenueLast7d}" varStatus="st">
      '<c:out value="${d.day}"/>'<c:if test="${!st.last}">,</c:if>
    </c:forEach>
  ];
  const revenueData = [
    <c:forEach var="d" items="${revenueLast7d}" varStatus="st">
      <c:out value="${d.amount}"/><c:if test="${!st.last}">,</c:if>
    </c:forEach>
  ];

  new Chart($('revenueChart'),{
    type:'line',
    data:{labels: revenueLabels,
          datasets:[{label:'매출',data: revenueData, tension:.25, borderWidth:2, pointRadius:2, borderColor: tv.brand || '#7c6cff'}]},
    options:{maintainAspectRatio:false,
             scales:{x:{ticks:{color:tv.ink}}, y:{grid:{color:tv.gridColor},ticks:{color:tv.ink}}},
             plugins:{legend:{display:false}}}
  });

  /* ===== 주문 상태 분포: 서버 데이터로 렌더 ===== */
  const orderLabels = [
    <c:forEach var="s" items="${statusCounts}" varStatus="st">
      '<c:out value="${s.status}"/>'<c:if test="${!st.last}">,</c:if>
    </c:forEach>
  ];
  const orderData = [
    <c:forEach var="s" items="${statusCounts}" varStatus="st">
      <c:out value="${s.count}"/><c:if test="${!st.last}">,</c:if>
    </c:forEach>
  ];

  new Chart($('orderChart'),{
	  type:'doughnut',
	  data:{
	    labels: orderLabels,
	    datasets:[{
	      data: orderData,
	      backgroundColor:[
	        '#f59e0b', // 취소
	        '#22c55e', // 만료
	        '#ef4444', // 대기
	        '#6366f1', // 결제완료
	        '#9ca3af', // 출고
	        '#3b82f6'  // 배송완료
	      ],
	      borderWidth:0
	    }]
	  },
	  options:{
	    maintainAspectRatio:false,
	    cutout:'60%',
	    plugins:{
	      legend:{
	        position:'bottom',
	        labels:{ boxWidth:12, usePointStyle:true }
	      }
	    }
	  }
	});

  // 테마 토글
  function toggleTheme(){
    const r = document.documentElement;
    const cur = r.dataset.theme || 'light';
    r.dataset.theme =
      cur === 'light'  ? 'dark'   :
      cur === 'dark'   ? 'mz'     :
      cur === 'mz'     ? 'ghibli' :
                         'light';
  }
</script>

</body>
</html>
