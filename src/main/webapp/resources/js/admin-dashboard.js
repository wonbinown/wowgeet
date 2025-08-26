/* admin-dashboard.js
 * - 탭 전환
 * - 테이블 정렬
 * - CSV 내보내기
 * - 라이트/다크 모드 토글 (localStorage 유지)
 * - Chart.js 차트 렌더링 (HTML 테이블에서 데이터 파싱)
 */
(() => {
  "use strict";

  // ---------- DOM 유틸 ----------
  const $  = (sel, root=document) => root.querySelector(sel);
  const $$ = (sel, root=document) => Array.from(root.querySelectorAll(sel));

  // ---------- 모드 전환 ----------
  function applyTheme(theme){
    document.documentElement.setAttribute("data-theme", theme);
    const btn = $("#modeToggle");
    if(btn) btn.setAttribute("aria-pressed", theme === "dark" ? "true" : "false");
  }
  function initTheme(){
    const saved = localStorage.getItem("bm-theme") || "light";
    applyTheme(saved);
    const btn = $("#modeToggle");
    if(btn){
      btn.addEventListener("click", () => {
        const cur = document.documentElement.getAttribute("data-theme") || "light";
        const next = (cur === "light") ? "dark" : "light";
        applyTheme(next);
        localStorage.setItem("bm-theme", next);
      });
    }
  }

  // ---------- 탭 전환 ----------
  function initTabs(){
    const tabs = $$(".tab-btn");
    const panels = $$(".panel");
    function activate(target){
      tabs.forEach(t => t.setAttribute("aria-selected", String(t.dataset.tabTarget === target)));
      panels.forEach(p => p.setAttribute("aria-hidden", String(p.id !== `tab-${target}`)));
    }
    tabs.forEach(btn => {
      btn.addEventListener("click", () => activate(btn.dataset.tabTarget));
    });
  }

  // ---------- 테이블 정렬 ----------
  function cmp(a,b,type){
    if(type === "number"){
      const na = parseFloat(String(a).replace(/[^\d.-]/g,"")) || 0;
      const nb = parseFloat(String(b).replace(/[^\d.-]/g,"")) || 0;
      return na - nb;
    }
    if(type === "date"){
      const da = new Date(a), db = new Date(b);
      return da - db;
    }
    // string (기본)
    return String(a).localeCompare(String(b), "ko", { sensitivity:"base", numeric:true });
  }
  function initSortables(){
    $$("table[data-sortable='true']").forEach(table => {
      const thead = table.tHead;
      if(!thead) return;
      const headers = Array.from(thead.rows[0].cells);
      headers.forEach((th, idx) => {
        const type = th.dataset.sort || "string";
        th.addEventListener("click", () => {
          const tbody = table.tBodies[0];
          if(!tbody) return;
          const rows = Array.from(tbody.rows);
          const asc = !(th.dataset.order === "asc");
          // 현재 컬럼 기준 정렬
          rows.sort((r1, r2) => {
            const v1 = (r1.cells[idx] && r1.cells[idx].textContent) 
                        ? r1.cells[idx].textContent.trim() : "";
            const v2 = (r2.cells[idx] && r2.cells[idx].textContent) 
                        ? r2.cells[idx].textContent.trim() : "";
            const res = cmp(v1, v2, type);
            return asc ? res : -res;
          });
          // 적용
          tbody.append(...rows);
          // 헤더 상태 업데이트
          headers.forEach(h => h.removeAttribute("data-order"));
          th.dataset.order = asc ? "asc" : "desc";
        });
      });
    });
  }

  // ---------- CSV 내보내기 ----------
  function toCSV(table){
    const esc = s => `"${String(s).replace(/"/g,'""')}"`;
    const rows = [];
    const take = tr => Array.from(tr.cells).map(td => esc(td.textContent.trim())).join(",");
    if(table.tHead) rows.push(take(table.tHead.rows[0]));
    Array.from(table.tBodies).forEach(tb => {
      Array.from(tb.rows).forEach(tr => rows.push(take(tr)));
    });
    return rows.join("\r\n");
  }
  function initCSVExport(){
    $$("[data-csv]").forEach(btn => {
      btn.addEventListener("click", () => {
        const targetSel = btn.getAttribute("data-csv");
        const table = $(targetSel);
        if(!table){ alert("대상 테이블을 찾을 수 없습니다."); return; }
        const csv = toCSV(table);
        const blob = new Blob([csv], {type:"text/csv;charset=utf-8;"});
        const a = document.createElement("a");
        const url = URL.createObjectURL(blob);
        a.href = url;
        const stamp = new Date().toISOString().slice(0,19).replace(/[:T]/g,"-");
        a.download = (table.id || "export") + "-" + stamp + ".csv";
        document.body.appendChild(a);
        a.click();
        a.remove();
        URL.revokeObjectURL(url);
      });
    });
  }

  // ---------- 차트: HTML 테이블 → Chart.js 데이터 변환 ----------
  function tableToSeries(table){
    const labels = [];
    const values = [];
    const bodyRows = table.tBodies[0] ? Array.from(table.tBodies[0].rows) : [];
    bodyRows.forEach(tr => {
      const [labelCell, valueCell] = Array.from(tr.cells);
      labels.push(labelCell ? labelCell.textContent.trim() : "");
      const num = parseFloat((valueCell ? valueCell.textContent : "0").replace(/[^\d.-]/g,"")) || 0;
      values.push(num);
    });
    return { labels, values };
  }

  function renderChart(canvasSel){
    const canvas = $(canvasSel);
    if(!canvas) return;
    const sourceSel = canvas.getAttribute("data-chart-source");
    const table = sourceSel ? $(sourceSel) : null;
    if(!table) return;

    const kind = (table.getAttribute("data-chart") || "line").toLowerCase();
    const { labels, values } = tableToSeries(table);

    const cfg = {
      type: (kind === "doughnut" ? "doughnut" : kind),
      data: {
        labels,
        datasets: [{
          label: canvas.id || "data",
          data: values,
          borderWidth: 2,
          tension: 0.3
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { position: "bottom" },
          tooltip: {
            callbacks: {
              label: (ctx) => {
                const v = ctx.parsed;
                return new Intl.NumberFormat("ko-KR").format(v);
              }
            }
          }
        },
        scales: (kind === "doughnut") ? {} : {
          y: { ticks: { callback: v => new Intl.NumberFormat("ko-KR").format(v) } }
        }
      }
    };

    if(!canvas.style.height) canvas.style.height = (kind === "doughnut" ? "320px" : "360px");

    if(typeof window.Chart === "undefined"){
      console.warn("Chart.js가 로드되지 않았습니다. CDN 스크립트를 확인하세요.");
      return;
    }
    new window.Chart(canvas, cfg);
  }

  function initCharts(){
    ["#salesChart", "#statusChart"].forEach(renderChart);
  }

  // ---------- 초기화 ----------
  document.addEventListener("DOMContentLoaded", () => {
    initTheme();
    initTabs();
    initSortables();
    initCSVExport();
    initCharts();
  });
})();
