<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<style>
/* ── MyPage Password (scoped) ─────────────────────────────────── */
:root{ --brand:#6366f1; --muted:#667085; --radius:12px; --radius-lg:14px; }

.mypage-password .card{
  width:100%; max-width:600px; margin:12px 0 48px; padding:20px 22px;
  background:#fff; border:1px solid #e9edf5; border-radius:var(--radius-lg);
  box-shadow:0 8px 24px rgba(17,23,52,.08);
}
.mypage-password h2{ margin:0 0 10px; font-size:20px; font-weight:700; }
.mypage-password .err{
  margin:6px 0 12px; padding:10px 12px; border-radius:10px;
  background:#fff5f5; color:#b91c1c; border:1px solid #fecaca; font-size:14px;
}

.mypage-password .fld{ margin:12px 0; position:relative; }
.mypage-password .fld label{ display:block; font-size:13px; color:var(--muted); margin-bottom:6px; }
.mypage-password .input{
  width:100%; height:46px; padding:10px 40px 10px 12px;
  border-radius:var(--radius); border:1px solid #e6e8ef; background:#fff;
  transition:border .2s, box-shadow .2s, background .2s;
}
.mypage-password .input:hover{ background:#fcfcfd; }
.mypage-password .input:focus{ outline:0; border-color:var(--brand); box-shadow:0 0 0 3px rgba(99,102,241,.18); }
.mypage-password .input:disabled{ opacity:.6; cursor:not-allowed; }

.mypage-password .eye{
  position:absolute; right:10px; top:34px; width:32px; height:32px;
  display:inline-flex; align-items:center; justify-content:center;
  border:0; background:#f3f4f6; border-radius:8px; color:#475569; cursor:pointer;
}
.mypage-password .eye:hover{ background:#eaeefb; color:#3f51f5; }

.mypage-password .pw-policy{ font-size:12px; color:var(--muted); margin-top:6px; }
.mypage-password .strength{ height:8px; border-radius:6px; background:#eef2ff; overflow:hidden; margin-top:8px; }
.mypage-password .strength > span{ display:block; height:100%; width:0; background:linear-gradient(90deg,#f97316,#22c55e); transition:width .2s; }
.mypage-password .strength-text{ font-size:12px; color:var(--muted); margin-top:6px; }

.mypage-password .match{ font-size:12px; margin-top:6px; }
.mypage-password .match.ok{ color:#10b981; }
.mypage-password .match.bad{ color:#ef4444; }

/* 에러 하이라이트 */
.mypage-password .fld.error .input{ border-color:#ef4444; }
.mypage-password .fld.error .pw-policy{ color:#ef4444; }

/* 버튼 */
.mypage-password .btnrow{ display:flex; justify-content:flex-end; gap:8px; margin-top:16px; }
.mypage-password .btn{
  min-height:44px; padding:10px 16px; border-radius:var(--radius);
  border:1px solid #e6e8ef; background:#fff; font-weight:600; cursor:pointer;
}
.mypage-password .btn.primary{
  background:linear-gradient(90deg,#5965ff,#8a94ff); color:#fff; border:0;
  box-shadow:0 6px 14px rgba(99,102,241,.22);
}
.mypage-password .btn.primary[disabled]{ opacity:.7; cursor:not-allowed; }
.mypage-password .spinner{
  display:inline-block; width:14px; height:14px; margin-right:6px;
  border:2px solid #fff; border-top-color:transparent; border-radius:50%;
  vertical-align:-2px; animation:spin .9s linear infinite;
}
@keyframes spin{ to{ transform:rotate(360deg); } }

@media (max-width:520px){
  .mypage-password .card{ padding:16px; border-radius:10px; }
  .mypage-password .input{ height:44px; }
}
</style>

<section class="mypage-password">
  <div class="card">
    <h2>비밀번호 변경</h2>

    <c:if test="${not empty error}">
      <div class="err"><c:out value="${error}"/></div>
    </c:if>

    <form id="pwdForm" method="post" action="${pageContext.request.contextPath}/bookstore/mypage/password" novalidate>
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

      <div class="fld" id="fld-cur">
        <label for="currentPassword">현재 비밀번호</label>
        <input id="currentPassword" class="input" type="password" name="currentPassword"
               autocomplete="current-password" required>
        <button class="eye" type="button" data-eye-for="currentPassword" aria-pressed="false" title="보기/숨기기">👁️</button>
      </div>

      <div class="fld" id="fld-new">
        <label for="newPassword">새 비밀번호</label>
        <input id="newPassword" class="input" type="password" name="newPassword"
               autocomplete="new-password" required>
        <button class="eye" type="button" data-eye-for="newPassword" aria-pressed="false" title="보기/숨기기">👁️</button>
        <div class="pw-policy" id="pwPolicy">8자 이상, 대문자·소문자·숫자·특수문자 포함, 공백 불가</div>
        <div class="strength"><span id="pwBar"></span></div>
        <div class="strength-text" id="pwStrengthText">강도: 측정 중</div>
      </div>

      <div class="fld" id="fld-cfm">
        <label for="confirmPassword">새 비밀번호 확인</label>
        <input id="confirmPassword" class="input" type="password" name="confirmPassword" required>
        <button class="eye" type="button" data-eye-for="confirmPassword" aria-pressed="false" title="보기/숨기기">👁️</button>
        <div class="match" id="pwMatch"></div>
      </div>

      <div class="btnrow">
        <button type="submit" class="btn primary" id="btnSubmit">변경</button>
        <a class="btn" href="${pageContext.request.contextPath}/bookstore/mypage/profile">취소</a>
      </div>
    </form>
  </div>
</section>

<script>
(function(){
  const $ = s => document.querySelector(s);
  const form = $('#pwdForm');
  const cur  = $('#currentPassword');
  const npw  = $('#newPassword');
  const cfm  = $('#confirmPassword');
  const bar  = $('#pwBar');
  const txt  = $('#pwStrengthText');
  const pol  = $('#pwPolicy');
  const fldN = $('#fld-new');
  const fldC = $('#fld-cfm');
  const btn  = $('#btnSubmit');

  if(!form) return;

  // 보기/숨기기
  document.querySelectorAll('[data-eye-for]').forEach(btn=>{
    btn.addEventListener('click', ()=>{
      const target = document.getElementById(btn.dataset.eyeFor);
      if(!target) return;
      target.type = (target.type === 'password') ? 'text' : 'password';
      btn.setAttribute('aria-pressed', target.type !== 'password');
    });
  });

  // 강도 스코어: 0~4
  const score = (v)=>{
    let s = 0;
    if (v.length >= 8) s++;
    if (/[A-Z]/.test(v) && /[a-z]/.test(v)) s++;
    if (/\d/.test(v)) s++;
    if (/[^\w\s]/.test(v)) s++; // 특수문자
    return s;
  };

  const updateStrength = (v)=>{
    const s = score(v);
    if (bar) bar.style.width = (s*25) + '%';
    if (txt) txt.textContent = '강도: ' + ['매우 약함','약함','보통','좋음','매우 좋음'][s];
  };

  // 정책 검증
  function validateNew(){
    const v = (npw.value || '');
    const problems = [];
    if (/\s/.test(v)) problems.push('공백 금지');
    if (v.length < 8) problems.push('8자 이상');
    if (!/[A-Z]/.test(v)) problems.push('대문자 1자 이상');
    if (!/[a-z]/.test(v)) problems.push('소문자 1자 이상');
    if (!/\d/.test(v))   problems.push('숫자 1자 이상');
    if (!/[^\w\s]/.test(v)) problems.push('특수문자 1자 이상');
    if (cur && v && cur.value && v === cur.value) problems.push('현재 비밀번호와 달라야 함');

    if (problems.length){
      fldN.classList.add('error');
      if (pol) pol.textContent = '요건 미충족: ' + problems.join(' · ');
      return false;
    }else{
      fldN.classList.remove('error');
      if (pol) pol.textContent = '8자 이상, 대문자·소문자·숫자·특수문자 포함, 공백 불가';
      return true;
    }
  }

  // 일치 검사
  function validateMatch(){
    const ok = (npw.value && cfm.value && npw.value === cfm.value);
    const msg = $('#pwMatch');
    if (!cfm.value){ msg.textContent=''; msg.className='match'; return false; }
    msg.textContent = ok ? '새 비밀번호가 일치합니다.' : '비밀번호가 일치하지 않습니다.';
    msg.className = 'match ' + (ok ? 'ok' : 'bad');
    if (ok) fldC.classList.remove('error'); else fldC.classList.add('error');
    return ok;
  }

  // 이벤트 바인딩
  npw && npw.addEventListener('input', (e)=>{ updateStrength(e.target.value); validateNew(); validateMatch(); });
  cfm && cfm.addEventListener('input', validateMatch);
  updateStrength(npw ? npw.value : '');

  // 제출: 검증 + 중복 제출 방지
  form.addEventListener('submit', (e)=>{
    const okNew = validateNew();
    const okMat = validateMatch();
    if (!(okNew && okMat)){
      e.preventDefault();
      ( !okNew ? npw : cfm ).focus();
      return;
    }
    if (btn){
      btn.disabled = true;
      const sp = document.createElement('span');
      sp.className = 'spinner';
      btn.prepend(sp);
    }
  });
})();
</script>
