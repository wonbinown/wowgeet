<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>결제</title>
  <style>
    body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Arial; margin: 24px; }
    h1 { font-size: 24px; margin-bottom: 16px; }
    .layout { display: grid; grid-template-columns: 1fr 320px; gap: 24px; align-items: start; }
    .card { border: 1px solid #e5e7eb; border-radius: 12px; padding: 16px; background: #fff; }
    .section-title { font-weight: 700; margin-bottom: 12px; }
    .muted { color: #6b7280; font-size: 13px; }
    table { width: 100%; border-collapse: collapse; }
    th, td { padding: 10px; border-bottom: 1px solid #f1f5f9; text-align: left; }
    th { background: #f8fafc; font-weight: 600; }
    .right { text-align: right; }
    .total { font-size: 18px; font-weight: 700; }
    .btn { padding: 12px 14px; border-radius: 10px; border: 0; cursor: pointer; }
    .btn-primary { background:#2563eb; color:#fff; width: 100%; font-weight: 700; }
    .btn-primary:disabled { opacity: .5; cursor: not-allowed; }
    .badge { display:inline-block; padding:2px 8px; border-radius:999px; background:#eef2ff; color:#3730a3; font-size:12px; }
    .row { display:flex; justify-content: space-between; margin: 8px 0; }
    .error { color:#dc2626; margin-bottom:10px; }
  </style>
</head>
<body>

<h1>결제</h1>

<c:if test="${not empty param.error}">
  <p class="error"><c:out value="${param.error}"/></p>
</c:if>

<div class="layout">

  <!-- 좌측: 주문/상품 정보 -->
  <div class="card">
    <div class="section-title">배송지 정보</div>
    <div class="row"><span class="muted">수령인</span><span>${order.name}</span></div>
    <div class="row"><span class="muted">주소</span><span><c:out value="${order.address}"/></span></div>
    <div class="row"><span class="muted">우편번호</span><span><c:out value="${order.postcode}"/></span></div>
    <div class="row"><span class="muted">주문번호</span><span class="badge">#${order.orderId}</span></div>

    <div class="section-title" style="margin-top:18px;">주문 상품</div>
    <table>
      <thead>
        <tr>
          <th>상품명</th>
          <th class="right">수량</th>
          <th class="right">단가</th>
          <th class="right">소계</th>
        </tr>
      </thead>
      <tbody>
      <c:set var="sum" value="0"/>
      <c:forEach var="it" items="${items}">
        <c:set var="subtotal" value="${it.unitPrice * it.quantity}"/>
        <tr>
          <td><c:out value="${it.title}"/></td>
          <td class="right"><c:out value="${it.quantity}"/></td>
          <td class="right"><fmt:formatNumber value="${it.unitPrice}" type="number"/></td>
          <td class="right"><fmt:formatNumber value="${subtotal}" type="number"/></td>
        </tr>
        <c:set var="sum" value="${sum + subtotal}"/>
      </c:forEach>
      </tbody>
      <tfoot>
        <tr>
          <th colspan="3" class="right">합계(아이템 합)</th>
          <th class="right"><fmt:formatNumber value="${sum}" type="number"/></th>
        </tr>
        <tr>
          <th colspan="3" class="right">서버 계산 총액(검증용)</th>
          <th class="right total"><fmt:formatNumber value="${order.totalAmount}" type="number"/></th>
        </tr>
      </tfoot>
    </table>
    <p class="muted" style="margin-top:8px;">
      * 합계와 서버 계산 총액이 다르면 결제가 거절됩니다.
    </p>
  </div>

  <!-- 우측: 결제 옵션/버튼 -->
  <div class="card">
    <div class="section-title">결제</div>

    <form id="payForm" method="post" action="<c:url value='/bookstore/checkout/pay'/>">
      <!-- CSRF -->
      <c:if test="${not empty _csrf}">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      </c:if>

      <!-- 필수 파라미터: 컨트롤러와 매칭 -->
      <input type="hidden" name="orderId"  value="${order.orderId}"/>
      <input type="hidden" name="payToken" value="${payToken}"/>

      <label class="muted">결제수단</label>
      <select name="method" style="width:100%; padding:10px; border:1px solid #e5e7eb; border-radius:8px; margin:6px 0 14px;">
        <option value="CARD">카드</option>
        <option value="BANK">계좌이체</option>
        <option value="VBANK">가상계좌</option>
        <option value="POINT">포인트</option>
      </select>

      <div class="row">
        <span class="muted">총 결제 금액</span>
        <span class="total"><fmt:formatNumber value="${order.totalAmount}" type="number"/>원</span>
      </div>

      <button id="payBtn" type="submit" class="btn btn-primary">결제하기</button>
    </form>

    <c:if test="${not empty payToken}">
      <p class="muted" style="margin-top:12px;">(* 중복 결제 방지 토큰이 세션에 저장되어 있습니다)</p>
    </c:if>
  </div>

</div>

<script>
  // 이중 클릭 방지
  document.getElementById('payForm').addEventListener('submit', function (e) {
    var btn = document.getElementById('payBtn');
    btn.disabled = true;
    btn.textContent = '결제 요청 중...';
  });
</script>

</body>
</html>
