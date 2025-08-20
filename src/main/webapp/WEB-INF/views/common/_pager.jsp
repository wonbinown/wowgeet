<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%-- baseUrl은 include할 때 param으로 넘어오거나, 상위에서 내려온 값을 그대로 사용 --%>
<c:set var="baseUrl" value="${not empty param.baseUrl ? param.baseUrl : baseUrl}" />

<%-- 상위 모델에서 내려온 페이징 값 사용 --%>
<c:set var="page"       value="${page}" />
<c:set var="size"       value="${size}" />
<c:set var="totalPages" value="${totalPages}" />
<c:set var="hasPrev"    value="${hasPrev}" />
<c:set var="hasNext"    value="${hasNext}" />

<%-- 표시 범위 계산 --%>
<c:set var="beginPage" value="${page-2 < 1 ? 1 : page-2}" />
<c:set var="endPage"   value="${page+2 > totalPages ? totalPages : page+2}" />

<nav class="pager" aria-label="페이지 네비게이션">
  <a class="${page == 1 ? 'disabled' : ''}"
     href="${baseUrl}?page=1&size=${size}">« 처음</a>

  <a class="${!hasPrev ? 'disabled' : ''}"
     href="${baseUrl}?page=${page-1 < 1 ? 1 : page-1}&size=${size}">‹ 이전</a>

  <c:forEach var="p" begin="${beginPage}" end="${endPage}">
    <c:choose>
      <c:when test="${p == page}">
        <span class="active" aria-current="page">${p}</span>
      </c:when>
      <c:otherwise>
        <a href="${baseUrl}?page=${p}&size=${size}">${p}</a>
      </c:otherwise>
    </c:choose>
  </c:forEach>

  <a class="${!hasNext ? 'disabled' : ''}"
     href="${baseUrl}?page=${page+1 > totalPages ? totalPages : page+1}&size=${size}">다음 ›</a>

  <a class="${page == totalPages || totalPages == 0 ? 'disabled' : ''}"
     href="${baseUrl}?page=${totalPages}&size=${size}">마지막 »</a>
</nav>
