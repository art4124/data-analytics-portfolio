(function(){
"use strict";
const copy={
  "en": {
    "executive": "Executive summary",
    "next": "Practical next step",
    "limit": "Important limitation",
    "onPage": "On this page",
    "summaryNav": "Summary",
    "dashboardNav": "Dashboard",
    "findingsNav": "Findings",
    "methodologyNav": "Methodology",
    "interpretationNav": "Interpretation",
    "recordsNav": "Data & Code",
    "fullScreen": "Open full-screen dashboard ↗",
    "screenHelp": "Opens the interactive dashboard in a new tab; recommended on smaller screens.",
    "embedToggle": "Embedded dashboard preview",
    "pharmacyEmbedNote": "Use the dashboard tabs and filters to explore the report. If the embedded view does not load or you are on a small screen, open the full report above.",
    "answersHelp": "Select a research question to read the complete answer.",
    "expandAll": "Expand all answers",
    "collapseAll": "Collapse all answers",
    "patientSummary": "Same-day appointments had a 4.65% no-show rate, compared with 33.00% for bookings more than 30 days ahead. Prior missed appointments were also associated with higher no-show rates.",
    "patientNext": "Pilot shorter booking intervals and supportive reminder and rescheduling workflows, then measure attendance and wait times.",
    "patientLimit": "Historical, observational records cannot establish causation or present-day clinic performance.",
    "attritionSummary": "Employees working overtime had 30.53% observed attrition, compared with 10.44% without overtime. Lower-income employees working overtime had 43.07% attrition.",
    "attritionNext": "Review overtime allocation, compensation and early-tenure support using actual workforce data and employee feedback.",
    "attritionLimit": "The fictional dataset has no defined observation period or reasons for departure. The results are not annual turnover rates or evidence of causation.",
    "pharmacySummary": "From 2016 to 2022, gross prescription spending rose 53.5% and prescription volume rose 54.5%, while average cost per fill stayed broadly stable. The top 20 product IDs accounted for 40.32% of gross spending.",
    "pharmacyNext": "Review high-spending products, utilization and net costs using validated claims and a drug reference before selecting cost-management options.",
    "pharmacyLimit": "CMS synthetic data describe a simulated population and cannot establish actual savings, medication access or clinical need."
  },
  "es": {
    "executive": "Resumen ejecutivo",
    "next": "Próximo paso práctico",
    "limit": "Limitación importante",
    "onPage": "En esta página",
    "summaryNav": "Resumen",
    "dashboardNav": "Panel interactivo",
    "findingsNav": "Hallazgos",
    "methodologyNav": "Metodología",
    "interpretationNav": "Interpretación",
    "recordsNav": "Datos y código",
    "fullScreen": "Abrir panel a pantalla completa ↗",
    "screenHelp": "Abre el panel interactivo en una nueva pestaña; se recomienda en pantallas pequeñas.",
    "embedToggle": "Vista previa del panel integrado",
    "pharmacyEmbedNote": "Utiliza las pestañas y los filtros del panel para explorar el informe. Si la vista integrada no se carga o usas una pantalla pequeña, abre el informe completo arriba.",
    "answersHelp": "Selecciona una pregunta de investigación para leer la respuesta completa.",
    "expandAll": "Mostrar todas las respuestas",
    "collapseAll": "Ocultar todas las respuestas",
    "patientSummary": "Las citas del mismo día registraron una tasa de inasistencia del 4,65 %, frente al 33,00 % de las citas reservadas con más de 30 días de antelación. Las inasistencias anteriores también se asociaron con tasas más altas.",
    "patientNext": "Probar intervalos de reserva más cortos y procesos de recordatorio y reprogramación que faciliten la asistencia; después, medir la asistencia y los tiempos de espera.",
    "patientLimit": "Los registros históricos y observacionales no permiten establecer causalidad ni el rendimiento actual de una clínica.",
    "attritionSummary": "Los empleados que trabajaban horas extra registraron una rotación observada del 30,53 %, frente al 10,44 % de quienes no las trabajaban. Entre los empleados de menores ingresos que trabajaban horas extra, la proporción fue del 43,07 %.",
    "attritionNext": "Revisar la asignación de horas extra, la remuneración y el apoyo durante las primeras etapas de empleo con datos reales de la plantilla y opiniones de los empleados.",
    "attritionLimit": "El conjunto de datos ficticio no tiene un período de observación definido ni motivos de salida. Los resultados no son tasas anuales de rotación ni evidencia de causalidad.",
    "pharmacySummary": "De 2016 a 2022, el gasto bruto en medicamentos recetados creció un 53,5 % y el volumen de recetas dispensadas un 54,5 %, mientras que el costo medio por dispensación se mantuvo relativamente estable. Los 20 principales identificadores de productos representaron el 40,32 % del gasto bruto.",
    "pharmacyNext": "Revisar los productos de mayor gasto, la utilización y los costos netos mediante reclamaciones validadas y una referencia de medicamentos antes de elegir opciones de gestión de costos.",
    "pharmacyLimit": "Los datos sintéticos de CMS describen una población simulada y no permiten determinar ahorros reales, acceso a medicamentos ni necesidad clínica."
  },
  "ko": {
    "executive": "핵심 요약",
    "next": "실무적 다음 단계",
    "limit": "중요한 한계",
    "onPage": "이 페이지의 내용",
    "summaryNav": "요약",
    "dashboardNav": "대시보드",
    "findingsNav": "주요 결과",
    "methodologyNav": "분석 방법",
    "interpretationNav": "해석",
    "recordsNav": "데이터 및 코드",
    "fullScreen": "대시보드 전체 화면으로 열기 ↗",
    "screenHelp": "대화형 대시보드를 새 탭에서 엽니다. 작은 화면에서는 이 방법을 권장합니다.",
    "embedToggle": "내장 대시보드 미리보기",
    "pharmacyEmbedNote": "대시보드의 탭과 필터로 보고서를 탐색하세요. 내장 화면이 로드되지 않거나 작은 화면을 사용하는 경우 위에서 전체 보고서를 열어 보세요.",
    "answersHelp": "연구 질문을 선택하여 전체 답변을 확인하세요.",
    "expandAll": "모든 답변 펼치기",
    "collapseAll": "모든 답변 접기",
    "patientSummary": "당일 예약의 불참률은 4.65%인 반면, 30일을 초과해 미리 예약한 경우에는 33.00%였습니다. 이전 예약 불참 기록도 더 높은 불참률과 관련이 있었습니다.",
    "patientNext": "예약 대기 기간을 단축하고 환자를 지원하는 알림 및 일정 변경 절차를 시범 운영한 뒤 참석률과 대기 시간을 측정합니다.",
    "patientLimit": "과거 관찰 자료만으로는 인과관계나 현재 의료기관의 운영 성과를 확인할 수 없습니다.",
    "attritionSummary": "초과 근무를 한 직원의 관찰 이직률은 30.53%로, 초과 근무를 하지 않은 직원의 10.44%보다 높았습니다. 저소득 초과 근무 직원의 이직률은 43.07%였습니다.",
    "attritionNext": "실제 인력 데이터와 직원 의견을 바탕으로 초과 근무 배분, 보상, 초기 근속 단계의 지원 방안을 검토합니다.",
    "attritionLimit": "가상 데이터에는 정해진 관찰 기간이나 퇴사 사유가 없습니다. 결과는 연간 이직률이나 인과관계의 증거가 아닙니다.",
    "pharmacySummary": "2016년부터 2022년까지 총 처방약 지출은 53.5%, 처방 조제 건수는 54.5% 증가했으며 조제 건당 평균 비용은 대체로 안정적이었습니다. 지출 상위 20개 제품 ID가 총 지출의 40.32%를 차지했습니다.",
    "pharmacyNext": "비용 관리 방안을 선택하기 전에 검증된 청구 자료와 의약품 참조 정보를 사용해 지출 상위 제품, 이용 현황 및 순비용을 검토합니다.",
    "pharmacyLimit": "CMS 합성 데이터는 모의 모집단을 나타내며 실제 절감 가능성, 의약품 접근성 또는 임상적 필요성을 확인할 수 없습니다."
  }
};
let disclosures=[],toggle,embed,mobile;
function lang(){return copy[document.documentElement.lang]||copy.en}
function updateToggle(){if(!toggle)return;const expanded=disclosures.length>0&&disclosures.every(d=>d.open);const k=expanded?"collapseAll":"expandAll";toggle.dataset.caseUx=k;toggle.textContent=lang()[k]}
function applyCopy(){
 const words=lang();
 document.querySelectorAll("[data-case-ux]").forEach(el=>{const value=words[el.dataset.caseUx];if(value!==undefined&&el.textContent!==value)el.textContent=value});
 document.querySelectorAll("[data-case-ux-aria]").forEach(el=>{const value=words[el.dataset.caseUxAria];if(value!==undefined)el.setAttribute("aria-label",value)});
 updateToggle();
}
function init(){
 disclosures=[...document.querySelectorAll(".research-answer")];
 toggle=document.querySelector(".case-all-answers");
 if(toggle&&disclosures.length){toggle.hidden=false;toggle.addEventListener("click",()=>{const next=!disclosures.every(d=>d.open);disclosures.forEach(d=>{d.open=next});updateToggle()});disclosures.forEach(d=>d.addEventListener("toggle",updateToggle))}
 embed=document.querySelector(".case-embed");
 if(embed&&window.matchMedia){mobile=window.matchMedia("(max-width: 750px)");const updateLayout=()=>{embed.open=!mobile.matches};updateLayout();if(mobile.addEventListener)mobile.addEventListener("change",updateLayout);else if(mobile.addListener)mobile.addListener(updateLayout)}
 applyCopy();
 document.addEventListener("portfolio:language",applyCopy);
}
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",init,{once:true});else init();
})();