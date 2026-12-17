<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<!DOCTYPE html>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%
  // ===== Codigo do usuario logado (CODUSU) via reflexao =====
  // Usa reflexao para nao depender de referencia estatica de classe (compila em qualquer versao).
  Object usuarioLogado = session.getAttribute("usuarioLogado");
  if (usuarioLogado != null) {
    try {
      java.lang.reflect.Method getUserIdMethod = usuarioLogado.getClass().getMethod("getUserID");
      Object userId = getUserIdMethod.invoke(usuarioLogado);
      pageContext.setAttribute("codUsuLogado", userId);
    } catch (Exception e) {
      pageContext.setAttribute("codUsuLogado", "0");
    }
  } else {
    pageContext.setAttribute("codUsuLogado", "0");
  }
%>

<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Gestao de Frota - Manutencoes e Multas</title>
<snk:load/>
<script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.js"></script>
<style>
  :root {
    --bg: #f4f3f0; --surface: #ffffff; --surface2: #f9f8f5;
    --border: rgba(0,0,0,0.10); --border2: rgba(0,0,0,0.18);
    --text: #1a1a18; --text2: #5f5e5a; --text3: #888780;
    --teal: #1D9E75; --teal-light: #E1F5EE; --teal-dark: #0F6E56;
    --amber: #BA7517; --amber-light: #FAEEDA;
    --red: #A32D2D; --red-light: #FCEBEB;
    --blue: #185FA5; --blue-light: #E6F1FB;
    --purple: #6B4C9A; --purple-light: #EEE8F6;
    --radius: 10px; --radius-sm: 6px;
  }
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  body { font-family: 'Segoe UI', system-ui, sans-serif; background: var(--bg); color: var(--text); font-size: 14px; line-height: 1.5; }

  /* ===== HEADER ===== */
  header { background: var(--surface); border-bottom: 1px solid var(--border2); padding: 12px 24px; display: flex; align-items: center; justify-content: space-between; position: sticky; top: 0; z-index: 100; }
  .logo { display: flex; align-items: center; gap: 10px; }
  .logo-box { width: 34px; height: 34px; background: var(--teal); border-radius: var(--radius-sm); display: flex; align-items: center; justify-content: center; font-size: 18px; }
  .logo-text { font-size: 15px; font-weight: 600; letter-spacing: -0.3px; }
  .logo-sub { font-size: 12px; color: var(--text2); }
  .head-status { font-size: 12px; color: var(--text3); }

  /* ===== NAV PRINCIPAL (Dashboard / Manutencoes / Multas) ===== */
  .mainnav { display: flex; gap: 4px; background: var(--surface); padding: 0 24px; border-bottom: 1px solid var(--border); position: sticky; top: 58px; z-index: 90; }
  .mainnav .navitem { padding: 12px 18px; font-size: 13px; font-weight: 500; cursor: pointer; color: var(--text2); border-bottom: 2px solid transparent; margin-bottom: -1px; display: flex; align-items: center; gap: 7px; transition: color .15s; }
  .mainnav .navitem:hover { color: var(--text); }
  .mainnav .navitem.act { color: var(--teal-dark); border-bottom-color: var(--teal); }

  main { padding: 22px 24px; display: flex; flex-direction: column; gap: 20px; max-width: 1500px; margin: 0 auto; width: 100%; }

  /* ===== PAGES ===== */
  .page { display: none; flex-direction: column; gap: 20px; }
  .page.act { display: flex; }

  /* ===== CARDS METRICAS ===== */
  .metrics { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 12px; }
  .metric-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); padding: 15px 16px; position: relative; overflow: hidden; }
  .metric-card::before { content:''; position:absolute; left:0; top:0; bottom:0; width:3px; background: var(--teal); }
  .metric-card.amber::before { background: var(--amber); }
  .metric-card.red::before { background: var(--red); }
  .metric-card.blue::before { background: var(--blue); }
  .metric-card.purple::before { background: var(--purple); }
  .metric-label { font-size: 11px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.6px; margin-bottom: 7px; }
  .metric-value { font-size: 23px; font-weight: 600; letter-spacing: -0.5px; }
  .metric-sub { font-size: 11px; color: var(--text2); margin-top: 3px; }

  /* ===== CHARTS ===== */
  .charts { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
  .chart-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); padding: 16px 18px; }
  .chart-card.full { grid-column: 1 / -1; }
  .card-title { font-size: 13px; font-weight: 600; margin-bottom: 14px; display: flex; align-items: center; justify-content: space-between; }

  /* ===== SUBNAV (Consultar / Cadastrar) ===== */
  .subnav { display: inline-flex; background: var(--surface2); border: 1px solid var(--border2); border-radius: 8px; padding: 3px; gap: 3px; }
  .subnav button { padding: 7px 16px; border: none; background: transparent; border-radius: 6px; font-size: 13px; font-weight: 500; color: var(--text2); cursor: pointer; display:flex; align-items:center; gap:6px; }
  .subnav button.act { background: var(--surface); color: var(--teal-dark); box-shadow: 0 1px 3px rgba(0,0,0,0.08); }
  .submode { display: none; }
  .submode.act { display: block; }

  /* ===== FORMULARIO ===== */
  .form-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow: hidden; }
  .form-head { padding: 15px 20px; border-bottom: 1px solid var(--border); display:flex; align-items:center; gap:10px; }
  .form-head .fh-icon { width:32px; height:32px; border-radius:8px; background:var(--teal-light); display:flex; align-items:center; justify-content:center; font-size:16px; }
  .form-head h3 { font-size: 15px; font-weight: 600; }
  .form-head p { font-size: 12px; color: var(--text2); }
  .form-body { padding: 20px; }
  .form-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); gap: 16px; }
  .field { display: flex; flex-direction: column; gap: 5px; }
  .field.col-2 { grid-column: span 2; }
  .field label { font-size: 12px; color: var(--text2); font-weight: 500; }
  .field label .req { color: var(--red); margin-left: 2px; }
  input[type=text], input[type=date], input[type=number], input[type=datetime-local], select, textarea {
    width: 100%; padding: 8px 11px; border: 1px solid var(--border2);
    border-radius: var(--radius-sm); background: var(--surface2);
    color: var(--text); font-size: 13px; outline: none; font-family: inherit;
  }
  input:focus, select:focus, textarea:focus { border-color: var(--teal); background: #fff; }
  textarea { resize: vertical; min-height: 62px; }
  .form-actions { padding: 16px 20px; border-top: 1px solid var(--border); display: flex; justify-content: flex-end; gap: 10px; background: var(--surface2); }

  .btn { padding: 9px 18px; border-radius: var(--radius-sm); font-size: 13px; font-weight: 500; cursor: pointer; border: none; transition: opacity 0.15s; display:inline-flex; align-items:center; gap:7px; }
  .btn:hover { opacity: .9; }
  .btn-primary { background: var(--teal); color: #fff; }
  .btn-ghost { background: transparent; color: var(--text2); border: 1px solid var(--border2); }
  .btn-ghost:hover { background: var(--surface2); opacity:1; }
  .btn:disabled { opacity: .5; cursor: not-allowed; }

  /* ===== AUTOCOMPLETE ===== */
  .ac-wrap { position: relative; }
  .ac-list { position: absolute; top: 100%; left: 0; right: 0; background: var(--surface); border: 1px solid var(--border2); border-radius: 0 0 var(--radius-sm) var(--radius-sm); max-height: 230px; overflow-y: auto; z-index: 999; box-shadow: 0 4px 12px rgba(0,0,0,0.12); }
  .ac-item { padding: 8px 11px; cursor: pointer; font-size: 12px; border-bottom: 1px solid var(--border); display: flex; gap: 8px; }
  .ac-item:hover { background: var(--teal-light); }
  .ac-cod { font-weight: 600; color: var(--teal-dark); min-width: 42px; }
  .ac-nome { color: var(--text2); }
  .ac-selected { background: var(--teal-light); border: 1px solid var(--teal); border-radius: var(--radius-sm); padding: 8px 11px; font-size: 12px; color: var(--teal-dark); font-weight: 500; display: flex; align-items: center; justify-content: space-between; }
  .ac-selected button { background: none; border: none; cursor: pointer; color: var(--teal-dark); font-size: 15px; padding: 0; line-height:1; }

  /* ===== TABELA ===== */
  .table-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow: hidden; }
  .table-header { padding: 14px 18px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; }
  .table-header .th-title { font-size: 13px; font-weight: 600; display:flex; align-items:center; gap:8px; }
  .th-count { font-size: 11px; color: var(--text3); font-weight:400; }
  .search-wrap { position: relative; }
  .search-wrap input { padding: 7px 10px 7px 30px; width: 260px; font-size: 12px; }
  .search-icon { position: absolute; left: 9px; top: 50%; transform: translateY(-50%); color: var(--text3); font-size: 13px; pointer-events: none; }
  .table-wrap { overflow-x: auto; }
  table { width: 100%; border-collapse: collapse; font-size: 12px; }
  thead th { padding: 10px 12px; text-align: left; font-size: 10px; font-weight: 600; color: var(--text3); text-transform: uppercase; letter-spacing: 0.5px; background: var(--surface2); border-bottom: 1px solid var(--border); white-space: nowrap; cursor: pointer; user-select: none; }
  thead th:hover { color: var(--text); }
  tbody tr { border-bottom: 1px solid var(--border); }
  tbody tr:hover { background: var(--surface2); }
  tbody tr:last-child { border-bottom: none; }
  tbody td { padding: 9px 12px; white-space: nowrap; }
  .badge { display: inline-block; padding: 2px 9px; border-radius: 20px; font-size: 10px; font-weight: 600; white-space:nowrap; }
  .b-oleo { background: var(--amber-light); color: var(--amber); }
  .b-rev  { background: var(--blue-light); color: var(--blue); }
  .b-prev { background: var(--teal-light); color: var(--teal-dark); }
  .b-corr { background: var(--red-light); color: var(--red); }
  .b-peca { background: var(--purple-light); color: var(--purple); }
  .b-out  { background: var(--surface2); color: var(--text3); border:1px solid var(--border2); }
  .b-sim  { background: var(--teal-light); color: var(--teal-dark); }
  .b-nao  { background: var(--red-light); color: var(--red); }
  .val { font-weight: 600; }
  .no-data, .loading { text-align: center; padding: 40px; color: var(--text3); font-style: italic; }
  tbody tr.row-click { cursor: pointer; }
  .btn-edit { background: var(--surface2); border: 1px solid var(--border2); border-radius: var(--radius-sm); padding: 4px 8px; cursor: pointer; font-size: 12px; line-height: 1; }
  .btn-edit:hover { background: var(--teal-light); border-color: var(--teal); }
  .btn-mini { background: var(--teal-light); border: 1px solid var(--teal); color: var(--teal-dark); border-radius: var(--radius-sm); padding: 4px 8px; cursor: pointer; font-size: 11px; font-weight: 600; line-height: 1; }
  .btn-mini:hover { background: var(--teal); color: #fff; }
  .btn-anexo { background: var(--blue-light); border: 1px solid var(--blue); color: var(--blue); border-radius: var(--radius-sm); padding: 4px 8px; cursor: pointer; font-size: 12px; line-height: 1; }
  .btn-anexo:hover { background: var(--blue); color: #fff; }

  .btn-ok { background: var(--teal-light); border: 1px solid var(--teal); color: var(--teal-dark);
            border-radius: var(--radius-sm); padding: 4px 8px; cursor: pointer;
            font-size: 12px; font-weight: 700; line-height: 1; }
  .btn-ok:hover { background: var(--teal); color: #fff; }

  /* ===== CAIXA DE MARCAR (Pendente) ===== */
  .chk-box { display:flex; align-items:center; gap:9px; padding:9px 12px;
             border:1px solid var(--border2); border-radius:var(--radius-sm);
             background:var(--surface2); cursor:pointer; user-select:none; }
  .chk-box:hover { border-color:var(--amber); }
  .chk-box input { width:17px; height:17px; accent-color:var(--amber); cursor:pointer; margin:0; }
  .chk-box span { font-size:13px; font-weight:500; }

  /* ===== MODAL ANEXOS ===== */
  .modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.45); z-index: 1500; display: flex; align-items: center; justify-content: center; padding: 20px; }
  .modal-box { background: var(--surface); border-radius: var(--radius); width: 100%; max-width: 600px; max-height: 88vh; display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 12px 40px rgba(0,0,0,0.3); }
  .modal-head { padding: 15px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
  .modal-head h3 { font-size: 15px; font-weight: 600; }
  .modal-x { background: none; border: none; font-size: 22px; color: var(--text3); cursor: pointer; line-height: 1; }
  .modal-x:hover { color: var(--text); }
  .modal-body { padding: 18px 20px; overflow-y: auto; }
  .anexo-lista { border: 1px solid var(--border); border-radius: var(--radius-sm); margin-bottom: 16px; max-height: 240px; overflow-y: auto; }
  .anexo-row { display: flex; align-items: center; gap: 10px; padding: 10px 12px; border-bottom: 1px solid var(--border); font-size: 12px; }
  .anexo-row:last-child { border-bottom: none; }
  .anexo-row .ax-ic { font-size: 16px; }
  .anexo-row .ax-nome { font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .anexo-row .ax-meta { color: var(--text2); font-size: 11px; margin-top: 2px; }
  .anexo-vazio { padding: 20px; text-align: center; color: var(--text3); font-style: italic; font-size: 12px; }

  /* ===== ALERTAS ===== */
  .alert-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow:hidden; }
  .alert-row { display:flex; align-items:center; gap:12px; padding:12px 18px; border-bottom:1px solid var(--border); }
  .alert-row:last-child { border-bottom:none; }
  .alert-ic { width:34px; height:34px; border-radius:8px; display:flex; align-items:center; justify-content:center; font-size:16px; flex-shrink:0; }
  .alert-ic.crit { background:var(--red-light); }
  .alert-ic.warn { background:var(--amber-light); }
  .alert-ic.att  { background:#FDE7D3; }
  .alert-ic.info { background:var(--blue-light); }
  .alert-ic.ok   { background:var(--teal-light); }
  .at-tag { display:inline-block; padding:1px 7px; border-radius:20px; font-size:9px; font-weight:700; letter-spacing:.5px; vertical-align:middle; margin-right:4px; }
  .at-tag.crit { background:var(--red-light); color:var(--red); }
  .at-tag.att  { background:#FDE7D3; color:#B5540A; }
  .at-tag.warn { background:var(--amber-light); color:var(--amber); }
  .at-tag.info { background:var(--blue-light); color:var(--blue); }
  .alert-tx { flex:1; }
  .alert-tx .at-main { font-size:13px; font-weight:600; }
  .alert-tx .at-sub { font-size:11px; color:var(--text2); }
  .alert-km { font-size:12px; font-weight:600; }
  .alert-km.crit { color:var(--red); }
  .alert-km.warn { color:var(--amber); }
  .alert-km.att  { color:#B5540A; }
  .alert-km.info { color:var(--blue); }

  /* ===== TOAST ===== */
  #toast { position: fixed; bottom: 24px; right: 24px; z-index: 2000; display:flex; flex-direction:column; gap:8px; }
  .toast-item { background: var(--text); color:#fff; padding: 12px 18px; border-radius: 8px; font-size: 13px; box-shadow: 0 6px 18px rgba(0,0,0,0.25); display:flex; align-items:center; gap:10px; animation: slidein .25s ease; max-width: 340px; }
  .toast-item.ok { background: var(--teal-dark); }
  .toast-item.err { background: var(--red); }
  @keyframes slidein { from { transform: translateX(30px); opacity:0; } to { transform:none; opacity:1; } }

  .filters-inline { display:flex; gap:12px; flex-wrap:wrap; align-items:flex-end; }
  .filters-inline .field { min-width: 150px; }
  .hint { font-size: 11px; color: var(--text3); margin-top: 4px; }
  @media (max-width: 780px){ .charts { grid-template-columns: 1fr; } .field.col-2 { grid-column: span 1; } }

  /* ===== AJUSTE: USAR A LARGURA TOTAL DA TELA (sem rolagem lateral) ===== */
  /* Bloco aditivo: apenas sobrescreve o layout, nao mexe em nenhuma logica. */
  main { max-width: none; padding: 16px 20px; }
  header, .mainnav { padding-left: 20px; padding-right: 20px; }
  /* filtros do topo das tabelas quebram de linha em vez de estourar a largura */
  .table-header > div:last-child { flex-wrap: wrap; justify-content: flex-end; }
  /* celulas de texto podem quebrar linha; valores/acoes/badges continuam em uma linha */
  tbody td { white-space: normal; word-break: break-word; padding: 9px 8px; }
  thead th { padding: 10px 8px; white-space: normal; }
  tbody td.val, tbody td:last-child, tbody td .badge { white-space: nowrap; word-break: normal; }
  table { table-layout: auto; }
  .search-wrap input { width: 220px; }

  /* ===== EXCLUSAO COM CONFIRMACAO ===== */
  .btn-del { background: var(--red-light); border: 1px solid var(--red); color: var(--red); border-radius: var(--radius-sm); padding: 4px 8px; cursor: pointer; font-size: 12px; line-height: 1; }
  .btn-del:hover { background: var(--red); color: #fff; }
  .btn-danger { background: var(--red); color: #fff; border: 1px solid var(--red); }
  .btn-danger:hover { filter: brightness(.92); }
  .btn-danger:disabled { opacity: .6; cursor: wait; }
  .del-box { max-width: 440px; }
  .del-ic { width: 44px; height: 44px; border-radius: 50%; background: var(--red-light); display: flex; align-items: center; justify-content: center; font-size: 22px; margin: 0 auto 12px; }
  .del-txt { text-align: center; font-size: 14px; line-height: 1.5; }
  .del-det { margin-top: 10px; padding: 10px 12px; background: var(--surface2); border: 1px solid var(--border); border-radius: var(--radius-sm); font-size: 12px; color: var(--text2); text-align: center; }
  .del-aviso { margin-top: 10px; font-size: 11px; color: var(--text3); text-align: center; }
</style>
</head>
<body>

<header>
  <div class="logo">
    <div class="logo-box">&#x1F69B;</div>
    <div>
      <div class="logo-text">Gestao de Frota</div>
      <div class="logo-sub">Logistica &middot; Manutencoes &amp; Multas</div>
    </div>
  </div>
  <span class="head-status" id="upd"></span>
</header>

<nav class="mainnav">
  <div class="navitem act" data-page="dashboard" onclick="irPara('dashboard', this)">&#x1F4CA; Painel</div>
  <div class="navitem" data-page="manut" onclick="irPara('manut', this)">&#x1F527; Manutencoes</div>
  <div class="navitem" data-page="multa" onclick="irPara('multa', this)">&#x1F6A8; Multas</div>
  <div class="navitem" data-page="taco" onclick="irPara('taco', this); carregarTacografos();">&#x23F1;&#xFE0F; Tacografo</div>
  <div class="navitem" data-page="abast" onclick="irPara('abast', this); carregarAbastecimentos();">&#x26FD; Abastecimento</div>
  <div class="navitem" data-page="comprov" onclick="irPara('comprov', this); carregarComprovantes();">&#x1F4CE; Comprovantes</div>
</nav>

<main>

  <!-- =================================================================== -->
  <!-- PAGINA: PAINEL / DASHBOARD                                          -->
  <!-- =================================================================== -->
  <section id="page-dashboard" class="page act">

    <div class="metrics">
      <div class="metric-card">
        <div class="metric-label">Gasto em Manutencoes</div>
        <div class="metric-value" id="mGastoManut">-</div>
        <div class="metric-sub" id="mGastoManutSub">no periodo</div>
      </div>
      <div class="metric-card blue">
        <div class="metric-label">Manutencoes Registradas</div>
        <div class="metric-value" id="mQtdManut">-</div>
        <div class="metric-sub">lancamentos no periodo</div>
      </div>
      <div class="metric-card red">
        <div class="metric-label">Total em Multas</div>
        <div class="metric-value" id="mValMulta">-</div>
        <div class="metric-sub" id="mValMultaSub">no periodo</div>
      </div>
      <div class="metric-card amber">
        <div class="metric-label">Multas Registradas</div>
        <div class="metric-value" id="mQtdMulta">-</div>
        <div class="metric-sub" id="mQtdMultaSub">- em aberto</div>
      </div>
      <div class="metric-card amber">
        <div class="metric-label">Gasto em Abastecimento</div>
        <div class="metric-value" id="mGastoAbast">-</div>
        <div class="metric-sub" id="mGastoAbastSub">no periodo</div>
      </div>
      <div class="metric-card purple">
        <div class="metric-label">Veiculos com Movimento</div>
        <div class="metric-value" id="mVeic">-</div>
        <div class="metric-sub">manut. + multas + abast.</div>
      </div>
    </div>

    <div class="chart-card">
      <div class="card-title">
        <span>Periodo de Analise</span>
      </div>
      <div class="filters-inline">
        <div class="field"><label>Data inicial</label><input type="date" id="dashIni"></div>
        <div class="field"><label>Data final</label><input type="date" id="dashFin"></div>
        <div class="field" style="min-width:230px;">
          <label>Veiculo</label>
          <select id="dashVeic" onchange="carregarDashboard()">
            <option value="">Todos os veiculos</option>
          </select>
        </div>
        <button class="btn btn-primary" onclick="carregarDashboard()">&#x1F50D; Atualizar Painel</button>
      </div>
    </div>

    <div class="charts">
      <div class="chart-card">
        <div class="card-title"><span>Gastos por Tipo (Manutencoes + Abastecimento)</span></div>
        <div style="position:relative;height:250px;"><canvas id="cTipoManut"></canvas></div>
      </div>
      <div class="chart-card">
        <div class="card-title"><span>Custo Mensal (Manutencoes x Multas x Abastecimento)</span></div>
        <div style="position:relative;height:250px;"><canvas id="cMensal"></canvas></div>
      </div>
    </div>

    <!-- ===== CHECKLIST COM ITENS RUINS ===== -->
    <div class="chart-card">
      <div class="card-title">
        <span>&#x1F527; Resumo de Checklist - itens marcados como RUIM</span>
        <span class="th-count" id="checkCount"></span>
      </div>
      <div class="alert-card" id="checkBox">
        <div class="loading">Carregando checklists...</div>
      </div>
      <div class="hint">Mostra os checklists dos motoristas que tem pelo menos um item avaliado como Ruim. Use o botao "Abrir manutencao" para ja lancar o servico com o veiculo preenchido.</div>
    </div>

    <!-- ===== PENDENCIAS ===== -->
    <div class="charts">
      <div class="chart-card">
        <div class="card-title">
          <span>&#x23F3; Manutencoes Pendentes</span>
          <span class="th-count" id="pendManutCount"></span>
        </div>
        <div class="alert-card" id="pendManutBox">
          <div class="loading">Carregando...</div>
        </div>
      </div>
      <div class="chart-card">
        <div class="card-title">
          <span>&#x23F3; Multas Pendentes</span>
          <span class="th-count" id="pendMultaCount"></span>
        </div>
        <div class="alert-card" id="pendMultaBox">
          <div class="loading">Carregando...</div>
        </div>
      </div>
    </div>

    <div class="chart-card">
      <div class="card-title">
        <span>&#x26A0;&#xFE0F; Alertas de Manutencao e Tacografo</span>
        <span class="th-count" id="alertCount"></span>
      </div>
      <div class="alert-card" id="alertBox">
        <div class="loading">Carregando alertas...</div>
      </div>
      <div class="hint">Duas origens: (1) MANUTENCAO - compara a Quilometragem Prevista da ultima manutencao de cada veiculo/tipo com o KM Final do checklist do motorista; faixas de 500 / 250 / 50 km. (2) TACOGRAFO - compara a data de vencimento com a data de hoje; faixas de 30 / 15 / 5 dias. Ajuste em ALERTA_KM_1/2/3 e ALERTA_TACO_1/2/3 no topo do script.</div>
    </div>

  </section>

  <!-- =================================================================== -->
  <!-- PAGINA: MANUTENCOES                                                 -->
  <!-- =================================================================== -->
  <section id="page-manut" class="page">

    <div class="subnav">
      <button class="act" id="manut-btn-consultar" onclick="subModo('manut','consultar')">&#x1F4CB; Consultar</button>
      <button id="manut-btn-cadastrar" onclick="novoManut()">&#x2795; Nova Manutencao</button>
    </div>

    <!-- ---- CONSULTAR MANUTENCOES ---- -->
    <div class="submode act" id="manut-consultar">
      <div class="table-card">
        <div class="table-header">
          <div class="th-title">Manutencoes <span class="th-count" id="manutCount"></span></div>
          <div style="display:flex;gap:8px;align-items:center;">
            <div class="field" style="min-width:130px;"><input type="date" id="manutFiltIni" title="Data inicial"></div>
            <div class="field" style="min-width:130px;"><input type="date" id="manutFiltFin" title="Data final"></div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="carregarManutencoes()">Filtrar</button>
            <select id="manutFiltVeic" onchange="renderManut()" title="Filtrar por veiculo" style="width:auto;padding:7px 10px;font-size:12px;max-width:200px;">
              <option value="">Todos os veiculos</option>
            </select>
            <select id="manutFiltTipo" onchange="renderManut()" title="Filtrar por tipo de servico" style="width:auto;padding:7px 10px;font-size:12px;">
              <option value="">Todos os tipos</option>
              <option value="1">Troca de Oleo</option>
              <option value="2">Pneus</option>
              <option value="3">Manutencoes Preventivas</option>
              <option value="4">Manutencoes Corretivas</option>
              <option value="5">Freios</option>
              <option value="6">Outros Servicos Realizados</option>
            </select>
            <div class="search-wrap">
              <span class="search-icon">&#x1F50D;</span>
              <input type="text" id="manutSrch" placeholder="Buscar veiculo, servico, fornecedor..." oninput="renderManut()">
            </div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="exportarManutCSV()">&#x2B07; CSV</button>
          </div>
        </div>
        <div class="table-wrap">
          <table>
            <thead><tr>
              <th onclick="srtManut('NUMANU')">N Manut</th>
              <th onclick="srtManut('VEICULO')">Veiculo</th>
              <th onclick="srtManut('DTMAN')">Data</th>
              <th onclick="srtManut('TIPSERV')">Tipo</th>
              <th onclick="srtManut('QUILOM')" style="text-align:right">Km Atual</th>
              <th onclick="srtManut('DESCSERV')">Servico</th>
              <th onclick="srtManut('FORNECEDOR')">Fornecedor</th>
              <th onclick="srtManut('VLRGASTO')" style="text-align:right">Vlr Gasto</th>
              <th onclick="srtManut('DTPROXMANU')">Prox. Manut</th>
              <th onclick="srtManut('QUILOPREV')" style="text-align:right">Km Prev.</th>
              <th onclick="srtManut('PENDENTE')" style="text-align:center">Pendente</th>
              <th style="text-align:center;cursor:default">Acoes</th>
            </tr></thead>
            <tbody id="manutBody"><tr><td colspan="12" class="loading">Clique em Filtrar para carregar.</td></tr></tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- ---- CADASTRAR MANUTENCAO ---- -->
    <div class="submode" id="manut-cadastrar">
      <div class="form-card">
        <div class="form-head">
          <div class="fh-icon">&#x1F527;</div>
          <div><h3>Nova Manutencao</h3><p>Registre trocas de oleo, revisoes, manutencoes e trocas de pecas.</p></div>
        </div>
        <div class="form-body">
          <div class="form-grid">

            <div class="field col-2">
              <label>Veiculo <span class="req">*</span></label>
              <div class="ac-wrap">
                <input type="text" id="mVeicBusca" placeholder="Digite placa ou codigo..." autocomplete="off" oninput="buscarVeiculo(this.value,'m')">
                <input type="hidden" id="mVeic" value="">
                <div id="mVeicList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="mVeicSel" style="display:none;margin-top:5px;"></div>
            </div>

            <div class="field">
              <label>Data da Manutencao <span class="req">*</span></label>
              <input type="date" id="mData">
            </div>

            <div class="field">
              <label>Tipo de Servico <span class="req">*</span></label>
              <select id="mTipo">
                <option value="">Selecione...</option>
                <option value="1">Troca de Oleo</option>
                <option value="2">Pneus</option>
                <option value="3">Manutencoes Preventivas</option>
                <option value="4">Manutencoes Corretivas</option>
                <option value="5">Freios</option>
                <option value="6">Outros Servicos Realizados</option>
              </select>
            </div>

            <div class="field">
              <label>Quilometragem Atual <span class="req">*</span></label>
              <input type="number" id="mKm" placeholder="Ex: 82000">
            </div>

            <div class="field">
              <label>Quilometragem Antiga</label>
              <input type="number" id="mKmAnt" placeholder="Km da manut. anterior">
            </div>

            <div class="field">
              <label>Valor Gasto (R$) <span class="req">*</span></label>
              <input type="number" step="0.01" id="mVlr" placeholder="0,00">
            </div>

            <div class="field col-2">
              <label>Fornecedor / Prestador</label>
              <div class="ac-wrap">
                <input type="text" id="mForBusca" placeholder="Digite nome ou codigo do parceiro..." autocomplete="off" oninput="buscarParceiro(this.value,'mFor')">
                <input type="hidden" id="mFor" value="">
                <div id="mForList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="mForSel" style="display:none;margin-top:5px;"></div>
            </div>

            <div class="field">
              <label>Proxima Manutencao Prevista</label>
              <input type="date" id="mProxData">
            </div>

            <div class="field">
              <label>Quilometragem Prevista</label>
              <input type="number" id="mKmPrev" placeholder="Ex: 92000">
            </div>

            <div class="field">
              <label>Parcelas</label>
              <select id="mParcela">
                <option value="1">1x</option><option value="2">2x</option>
                <option value="3">3x</option><option value="4">4x</option>
                <option value="5">5x</option><option value="6">6x</option>
                <option value="7">7x</option><option value="8">8x</option>
                <option value="9">9x</option><option value="10">10x</option>
                <option value="11">11x</option><option value="12">12x</option>
              </select>
            </div>

            <div class="field">
              <label>Valor da Parcela (R$)</label>
              <input type="number" step="0.01" id="mVlrParc" placeholder="Auto se vazio">
            </div>

            <div class="field col-2">
              <label>Descricao do Servico Realizado</label>
              <textarea id="mDesc" placeholder="Descreva o que foi feito..."></textarea>
            </div>

            <div class="field">
              <label>Situacao</label>
              <label class="chk-box" for="mPendente">
                <input type="checkbox" id="mPendente">
                <span>&#x23F3; Pendente</span>
              </label>
              <div class="hint">Marque enquanto o servico nao foi concluido.</div>
            </div>

            <div class="field col-2">
              <label>Observacoes</label>
              <textarea id="mObs" placeholder="Observacoes adicionais..."></textarea>
            </div>

          </div>
        </div>
        <div class="form-actions">
          <button class="btn btn-ghost" onclick="limparFormManut()">Limpar</button>
          <button class="btn btn-primary" id="btnSalvarManut" onclick="salvarManutencao()">&#x1F4BE; Salvar Manutencao</button>
        </div>
      </div>
    </div>

  </section>

  <!-- =================================================================== -->
  <!-- PAGINA: MULTAS                                                      -->
  <!-- =================================================================== -->
  <section id="page-multa" class="page">

    <div class="subnav">
      <button class="act" id="multa-btn-consultar" onclick="subModo('multa','consultar')">&#x1F4CB; Consultar</button>
      <button id="multa-btn-cadastrar" onclick="novoMulta()">&#x2795; Nova Multa</button>
    </div>

    <!-- ---- CONSULTAR MULTAS ---- -->
    <div class="submode act" id="multa-consultar">
      <div class="table-card">
        <div class="table-header">
          <div class="th-title">Multas <span class="th-count" id="multaCount"></span></div>
          <div style="display:flex;gap:8px;align-items:center;">
            <div class="field" style="min-width:130px;"><input type="date" id="multaFiltIni" title="Data inicial"></div>
            <div class="field" style="min-width:130px;"><input type="date" id="multaFiltFin" title="Data final"></div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="carregarMultas()">Filtrar</button>
            <select id="multaFiltInfra" onchange="renderMultas()" title="Filtrar por tipo de infracao" style="width:auto;padding:7px 10px;font-size:12px;max-width:230px;">
              <option value="">Todas as infracoes</option>
            </select>
            <div class="search-wrap">
              <span class="search-icon">&#x1F50D;</span>
              <input type="text" id="multaSrch" placeholder="Buscar veiculo, motorista, infracao..." oninput="renderMultas()">
            </div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="exportarMultasCSV()">&#x2B07; CSV</button>
          </div>
        </div>
        <div class="table-wrap">
          <table>
            <thead><tr>
              <th onclick="srtMulta('NUMULTA')">N Multa</th>
              <th onclick="srtMulta('VEICULO')">Veiculo</th>
              <th onclick="srtMulta('DTMULTA')">Data</th>
              <th onclick="srtMulta('MOTORISTA')">Motorista</th>
              <th onclick="srtMulta('INFRACAO')">Infracao</th>
              <th onclick="srtMulta('LOCAL')">Local</th>
              <th onclick="srtMulta('VALOR')" style="text-align:right">Valor</th>
              <th onclick="srtMulta('CONDUIND')">Cond. Ident.</th>
              <th onclick="srtMulta('MULTPAG')">Paga?</th>
              <th onclick="srtMulta('PENDENTE')" style="text-align:center">Pendente</th>
              <th style="text-align:center;cursor:default">Acoes</th>
            </tr></thead>
            <tbody id="multaBody"><tr><td colspan="11" class="loading">Clique em Filtrar para carregar.</td></tr></tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- ---- CADASTRAR MULTA ---- -->
    <div class="submode" id="multa-cadastrar">
      <div class="form-card">
        <div class="form-head">
          <div class="fh-icon" style="background:var(--red-light);">&#x1F6A8;</div>
          <div><h3>Nova Multa</h3><p>Registre infracoes de transito vinculadas aos veiculos da frota.</p></div>
        </div>
        <div class="form-body">
          <div class="form-grid">

            <div class="field col-2">
              <label>Veiculo <span class="req">*</span></label>
              <div class="ac-wrap">
                <input type="text" id="muVeicBusca" placeholder="Digite placa ou codigo..." autocomplete="off" oninput="buscarVeiculo(this.value,'mu')">
                <input type="hidden" id="muVeic" value="">
                <div id="muVeicList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="muVeicSel" style="display:none;margin-top:5px;"></div>
            </div>

            <div class="field">
              <label>Data da Multa <span class="req">*</span></label>
              <input type="date" id="muData">
            </div>

            <div class="field">
              <label>Valor (R$) <span class="req">*</span></label>
              <input type="number" step="0.01" id="muValor" placeholder="0,00">
            </div>

            <div class="field col-2">
              <label>Motorista Responsavel</label>
              <div class="ac-wrap">
                <input type="text" id="muMotBusca" placeholder="Digite nome ou codigo do motorista..." autocomplete="off" oninput="buscarMotorista(this.value,'muMot')">
                <input type="hidden" id="muMot" value="">
                <div id="muMotList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="muMotSel" style="display:none;margin-top:5px;"></div>
            </div>

            <div class="field col-2">
              <label>Tipo de Infracao</label>
              <select id="muInfra">
                <option value="">Selecione...</option>
                <option value="1">Condutor estar segurando ou manuseando telefone celular</option>
                <option value="2">Deixar de efetuar o registro de veiculo no prazo de trinta dias</option>
                <option value="3">Dirigir com a CNH vencida (+30 dias)</option>
                <option value="4">Dirigir sem atencao ou sem os cuidados indispensaveis a seguranca</option>
                <option value="5">Dirigir sob a influencia de alcool</option>
                <option value="6">Estacionar o veiculo em locais proibidos</option>
                <option value="7">Nao identificacao do condutor infrator</option>
                <option value="8">Transitar com o veiculo com excesso de peso</option>
                <option value="9">Transitar em velocidade superior a maxima permitida em ate 20%</option>
                <option value="10">Transitar em velocidade superior a maxima permitida em 20% ate 50%</option>
                <option value="11">Transitar em velocidade superior a 50% da maxima permitida</option>
                <option value="12">Transitar pela contramao em via de mao dupla, salvo ultrapassagem</option>
                <option value="13">Avancar o sinal vermelho do semaforo ou o de parada obrigatoria</option>
              </select>
            </div>

            <div class="field col-2">
              <label>Local</label>
              <input type="text" id="muLocal" placeholder="Ex: BR-381, km 32 - Ipatinga/MG">
            </div>

            <div class="field">
              <label>RENAINF</label>
              <input type="text" id="muRenainf" placeholder="Nro do RENAINF">
            </div>

            <div class="field">
              <label>Auto de Infracao (AIT)</label>
              <input type="text" id="muAit" placeholder="Nro do AIT">
            </div>

            <div class="field">
              <label>Orgao Autuador</label>
              <input type="text" id="muOrgAut" placeholder="Ex: DER-MG, PRF, PM...">
            </div>

            <div class="field">
              <label>Condutor Identificado?</label>
              <select id="muCondInd">
                <option value="N">Nao</option>
                <option value="S">Sim</option>
              </select>
            </div>

            <div class="field">
              <label>Multa Paga?</label>
              <select id="muPaga">
                <option value="N">Nao</option>
                <option value="S">Sim</option>
              </select>
            </div>

            <div class="field">
              <label>Situacao</label>
              <label class="chk-box" for="muPendente">
                <input type="checkbox" id="muPendente">
                <span>&#x23F3; Pendente</span>
              </label>
              <div class="hint">Marque enquanto a multa nao foi tratada.</div>
            </div>

            <div class="field col-2">
              <label>Observacao</label>
              <textarea id="muObs" placeholder="Observacoes adicionais..."></textarea>
            </div>

          </div>
        </div>
        <div class="form-actions">
          <button class="btn btn-ghost" onclick="limparFormMulta()">Limpar</button>
          <button class="btn btn-primary" id="btnSalvarMulta" onclick="salvarMulta()">&#x1F4BE; Salvar Multa</button>
        </div>
      </div>
    </div>

  </section>

  <!-- =================================================================== -->
  <!-- PAGINA: TACOGRAFO                                                   -->
  <!-- =================================================================== -->
  <section id="page-taco" class="page">

    <div class="subnav">
      <button class="act" id="taco-btn-consultar" onclick="subModo('taco','consultar')">&#x1F4CB; Consultar</button>
      <button id="taco-btn-cadastrar" onclick="novoTaco()">&#x2795; Novo Registro</button>
    </div>

    <!-- ---- CONSULTAR ---- -->
    <div class="submode act" id="taco-consultar">
      <div class="table-card">
        <div class="table-header">
          <div class="th-title">Tacografos <span class="th-count" id="tacoCount"></span></div>
          <div style="display:flex;gap:8px;align-items:center;">
            <select id="tacoSit" onchange="renderTacos()" style="width:auto;padding:7px 10px;font-size:12px;">
              <option value="">Todas as situacoes</option>
              <option value="venc">Somente vencidos</option>
              <option value="prox">Vencendo em ate 30 dias</option>
              <option value="ok">Em dia</option>
            </select>
            <div class="search-wrap">
              <span class="search-icon">&#x1F50D;</span>
              <input type="text" id="tacoSrch" placeholder="Buscar veiculo..." oninput="renderTacos()">
            </div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="carregarTacografos()">&#x21BB; Atualizar</button>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="exportarTacosCSV()">&#x2B07; CSV</button>
          </div>
        </div>
        <div class="table-wrap">
          <table>
            <thead><tr>
              <th onclick="srtTaco('NROREGISTRO')">N Registro</th>
              <th onclick="srtTaco('VEICULO')">Veiculo</th>
              <th onclick="srtTaco('DTVENC')">Vencimento</th>
              <th onclick="srtTaco('DIAS')" style="text-align:right">Dias restantes</th>
              <th onclick="srtTaco('SITUACAO')">Situacao</th>
              <th onclick="srtTaco('DTREGISTRO')">Dt Registro</th>
              <th style="text-align:center;cursor:default">Acoes</th>
            </tr></thead>
            <tbody id="tacoBody"><tr><td colspan="7" class="loading">Carregando...</td></tr></tbody>
          </table>
        </div>
      </div>
      <div class="hint">Mostra sempre o registro mais recente de cada veiculo. Os alertas do Painel usam estas datas: 30 dias (aviso azul), 15 dias (aviso ambar), 5 dias (atencao laranja) e vencido (vermelho).</div>
    </div>

    <!-- ---- CADASTRAR ---- -->
    <div class="submode" id="taco-cadastrar">
      <div class="form-card">
        <div class="form-head">
          <div class="fh-icon" style="background:var(--blue-light);">&#x23F1;&#xFE0F;</div>
          <div><h3>Novo Registro de Tacografo</h3><p>Informe o veiculo e a data de vencimento da afericao.</p></div>
        </div>
        <div class="form-body">
          <div class="form-grid">

            <div class="field col-2">
              <label>Veiculo <span class="req">*</span></label>
              <div class="ac-wrap">
                <input type="text" id="tcVeicBusca" placeholder="Digite placa ou codigo..." autocomplete="off" oninput="buscarVeiculo(this.value,'tc')">
                <input type="hidden" id="tcVeic" value="">
                <div id="tcVeicList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="tcVeicSel" style="display:none;margin-top:5px;"></div>
            </div>

            <div class="field">
              <label>Data de Vencimento <span class="req">*</span></label>
              <input type="date" id="tcVenc">
              <div class="hint">Data limite da afericao do tacografo.</div>
            </div>

          </div>
        </div>
        <div class="form-actions">
          <button class="btn btn-ghost" onclick="limparFormTaco()">Limpar</button>
          <button class="btn btn-primary" id="btnSalvarTaco" onclick="salvarTacografo()">&#x1F4BE; Salvar Tacografo</button>
        </div>
      </div>
    </div>

  </section>

  <!-- =================================================================== -->
  <!-- PAGINA: ABASTECIMENTO                                               -->
  <!-- =================================================================== -->
  <section id="page-abast" class="page">

    <div class="subnav">
      <button class="act" id="abast-btn-consultar" onclick="subModo('abast','consultar')">&#x1F4CB; Consultar</button>
      <button id="abast-btn-cadastrar" onclick="novoAbast()">&#x2795; Novo Abastecimento</button>
    </div>

    <!-- ---- CONSULTAR ---- -->
    <div class="submode act" id="abast-consultar">
      <div class="table-card">
        <div class="table-header">
          <div class="th-title">Abastecimentos <span class="th-count" id="abastCount"></span></div>
          <div style="display:flex;gap:8px;align-items:center;">
            <div class="field" style="min-width:130px;"><input type="date" id="abastFiltIni" title="Data inicial"></div>
            <div class="field" style="min-width:130px;"><input type="date" id="abastFiltFin" title="Data final"></div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="carregarAbastecimentos()">Filtrar</button>
            <select id="abastFiltVeic" onchange="renderAbast()" title="Filtrar por veiculo" style="width:auto;padding:7px 10px;font-size:12px;max-width:200px;">
              <option value="">Todos os veiculos</option>
            </select>
            <select id="abastFiltTipo" onchange="renderAbast()" title="Filtrar por tipo" style="width:auto;padding:7px 10px;font-size:12px;">
              <option value="">Todos os tipos</option>
              <option value="1">Agua desmineralizada</option>
              <option value="2">Arla</option>
              <option value="3">Gasolina</option>
              <option value="4">Diesel</option>
            </select>
            <div class="search-wrap">
              <span class="search-icon">&#x1F50D;</span>
              <input type="text" id="abastSrch" placeholder="Buscar veiculo, motorista, tipo..." oninput="renderAbast()">
            </div>
            <button class="btn btn-ghost" style="padding:7px 12px;" onclick="exportarAbastCSV()">&#x2B07; CSV</button>
          </div>
        </div>
        <div class="table-wrap">
          <table>
            <thead><tr>
              <th onclick="srtAbast('NROREG')">N Registro</th>
              <th onclick="srtAbast('VEICULO')">Veiculo</th>
              <th onclick="srtAbast('NOMEMOTORISTA')">Motorista</th>
              <th onclick="srtAbast('DTABAST')">Data</th>
              <th onclick="srtAbast('TIPO')">Tipo</th>
              <th onclick="srtAbast('VLRABAST')" style="text-align:right">Valor</th>
              <th onclick="srtAbast('VLRDESCON')" style="text-align:right">Vlr c/ Desconto</th>
              <th style="text-align:center;cursor:default">Acoes</th>
            </tr></thead>
            <tbody id="abastBody"><tr><td colspan="8" class="loading">Clique em Filtrar para carregar.</td></tr></tbody>
            <tfoot><tr id="abastTotRow" style="display:none;background:var(--surface2);font-weight:600;">
              <td colspan="5" style="text-align:right">Total do periodo:</td>
              <td style="text-align:right" id="abastTotVlr">-</td>
              <td style="text-align:right" id="abastTotDesc">-</td>
              <td></td>
            </tr></tfoot>
          </table>
        </div>
      </div>
    </div>

    <!-- ---- CADASTRAR ---- -->
    <div class="submode" id="abast-cadastrar">
      <div class="form-card">
        <div class="form-head">
          <div class="fh-icon" style="background:var(--amber-light);">&#x26FD;</div>
          <div><h3>Novo Abastecimento</h3><p>Registre os abastecimentos e os gastos com arla e agua dos veiculos.</p></div>
        </div>
        <div class="form-body">
          <div class="form-grid">

            <div class="field col-2">
              <label>Veiculo <span class="req">*</span></label>
              <div class="ac-wrap">
                <input type="text" id="abVeicBusca" placeholder="Digite placa ou codigo..." autocomplete="off" oninput="buscarVeiculo(this.value,'ab')">
                <input type="hidden" id="abVeic" value="">
                <div id="abVeicList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="abVeicSel" style="display:none;margin-top:5px;"></div>
            </div>

            <div class="field col-2">
              <label>Motorista</label>
              <div class="ac-wrap">
                <input type="text" id="abMotBusca" placeholder="Digite nome ou codigo do motorista..." autocomplete="off" oninput="buscarMotorista(this.value,'abMot')">
                <input type="hidden" id="abMot" value="">
                <div id="abMotList" class="ac-list" style="display:none;"></div>
              </div>
              <div id="abMotSel" style="display:none;margin-top:5px;"></div>
              <div class="hint">Lista apenas os parceiros marcados como motorista no cadastro.</div>
            </div>

            <div class="field">
              <label>Data do Abastecimento <span class="req">*</span></label>
              <input type="date" id="abData">
            </div>

            <div class="field">
              <label>Tipo <span class="req">*</span></label>
              <select id="abTipo">
                <option value="">Selecione...</option>
                <option value="1">Agua desmineralizada</option>
                <option value="2">Arla</option>
                <option value="3">Gasolina</option>
                <option value="4">Diesel</option>
              </select>
            </div>

            <div class="field">
              <label>Valor (R$) <span class="req">*</span></label>
              <input type="number" step="0.01" id="abVlr" placeholder="0,00">
            </div>

            <div class="field">
              <label>Valor com Desconto (R$)</label>
              <input type="number" step="0.01" id="abVlrDesc" placeholder="Deixe vazio se nao houver">
              <div class="hint">Valor efetivamente pago apos o desconto do posto.</div>
            </div>

          </div>
        </div>
        <div class="form-actions">
          <button class="btn btn-ghost" onclick="limparFormAbast()">Limpar</button>
          <button class="btn btn-primary" id="btnSalvarAbast" onclick="salvarAbastecimento()">&#x1F4BE; Salvar Abastecimento</button>
        </div>
      </div>
    </div>

  </section>

  <!-- =================================================================== -->
  <!-- PAGINA: COMPROVANTES (todos os anexos da TSIANX)                    -->
  <!-- =================================================================== -->
  <section id="page-comprov" class="page">
    <div class="table-card">
      <div class="table-header">
        <div class="th-title">Comprovantes anexados <span class="th-count" id="compCount"></span></div>
        <div style="display:flex;gap:8px;align-items:center;">
          <select id="compOrigem" onchange="renderComprovantes()" style="width:auto;padding:7px 10px;font-size:12px;">
            <option value="">Todas as origens</option>
            <option value="AD_MANUTVEIC">Somente Manutencoes</option>
            <option value="AD_MULTASVEIC">Somente Multas</option>
            <option value="AD_TACOGRAFO">Somente Tacografo</option>
            <option value="AD_ABASTECIMENTO">Somente Abastecimento</option>
          </select>
          <div class="search-wrap">
            <span class="search-icon">&#x1F50D;</span>
            <input type="text" id="compSrch" placeholder="Buscar arquivo, descricao, registro..." oninput="renderComprovantes()">
          </div>
          <button class="btn btn-ghost" style="padding:7px 12px;" onclick="carregarComprovantes()">&#x21BB; Atualizar</button>
        </div>
      </div>
      <div class="table-wrap">
        <table>
          <thead><tr>
            <th onclick="srtComp('NUATTACH')">Cod</th>
            <th onclick="srtComp('ORIGEM')">Origem</th>
            <th onclick="srtComp('REGISTRO')">Registro</th>
            <th onclick="srtComp('NOMEARQUIVO')">Arquivo</th>
            <th onclick="srtComp('DESCRICAO')">Descricao</th>
            <th onclick="srtComp('NOMEUSU')">Anexado por</th>
            <th onclick="srtComp('DHCAD')">Data</th>
            <th style="text-align:center;cursor:default">Acoes</th>
          </tr></thead>
          <tbody id="compBody"><tr><td colspan="8" class="loading">Carregando...</td></tr></tbody>
        </table>
      </div>
    </div>
    <div class="hint">Lista os arquivos anexados as Manutencoes, Multas, Tacografos e Abastecimentos (tabela TSIANX). O numero do registro indica a qual Nro Manutencao / Nro Multa / Nro Registro o arquivo pertence.</div>
  </section>


</main>

<div id="toast"></div>

<!-- ===== MODAL DE ANEXOS ===== -->
<div id="anexoOverlay" class="modal-overlay" style="display:none;">
  <div class="modal-box">
    <div class="modal-head">
      <div style="display:flex;align-items:center;gap:10px;">
        <div class="fh-icon">&#x1F4CE;</div>
        <div>
          <h3 id="anexoTitulo">Anexos</h3>
          <p id="anexoSub" style="font-size:12px;color:var(--text2);"></p>
        </div>
      </div>
      <button class="modal-x" onclick="fecharAnexos()">&times;</button>
    </div>
    <div class="modal-body">
      <div id="anexoLista" class="anexo-lista"></div>
      <div style="display:flex;gap:10px;align-items:flex-end;flex-wrap:wrap;">
        <div class="field" style="flex:1;min-width:160px;">
          <label>Descricao <span style="color:var(--text3);font-weight:400;">(ate 20 caracteres)</span></label>
          <input type="text" id="anexoDesc" maxlength="20" placeholder="Ex: Comprovante">
        </div>
        <div class="field" style="flex:2;min-width:200px;">
          <label>Arquivo(s)</label>
          <input type="file" id="anexoArquivo" multiple>
        </div>
      </div>
    </div>
    <div class="form-actions">
      <button class="btn btn-ghost" onclick="fecharAnexos()">Fechar</button>
      <button class="btn btn-primary" id="btnEnviarAnexo" onclick="enviarAnexo()">&#x2B06; Enviar</button>
    </div>
  </div>
</div>

<!-- ===== MODAL DE CONFIRMACAO DE EXCLUSAO ===== -->
<div id="delOverlay" class="modal-overlay" style="display:none;z-index:1600;">
  <div class="modal-box del-box">
    <div class="modal-head">
      <h3>Confirmar exclusao</h3>
      <button class="modal-x" onclick="fecharExclusao()">&times;</button>
    </div>
    <div class="modal-body">
      <div class="del-ic">&#x1F5D1;&#xFE0F;</div>
      <div class="del-txt" id="delTxt"></div>
      <div class="del-det" id="delDet"></div>
      <div class="del-aviso">Esta acao nao pode ser desfeita.</div>
    </div>
    <div class="form-actions">
      <button class="btn btn-ghost" onclick="fecharExclusao()">Cancelar</button>
      <button class="btn btn-danger" id="btnConfirmaDel" onclick="confirmarExclusao()">Sim, excluir</button>
    </div>
  </div>
</div>

<script>
/* ==================================================================== */
/* CONFIGURACAO                                                         */
/* ==================================================================== */
var ENT_MANUT = "AD_MANUTVEIC";   // nome da instancia/entidade da tabela de manutencoes
var ENT_MULTA = "AD_MULTASVEIC";  // nome da instancia/entidade da tabela de multas
var ENT_TACO  = "AD_TACOGRAFO";   // nome da instancia/entidade da tabela de tacografo
var ENT_CHECK = "AD_CHECKLIST";   // nome da instancia/entidade do checklist
var ENT_ABAST = "AD_ABASTECIMENTO"; // nome da instancia/entidade do abastecimento
// Campo da AD_CHECKLIST que marca o checklist como ja resolvido (1 = Sim).
// Crie no Construtor de Telas: Numero Inteiro + Lista de Opcoes com o valor 1.
// Enquanto o campo nao existir, deixe TRATADO_ATIVO = false.
var CAMPO_CHECK_TRATADO = "TRATADO";
var TRATADO_ATIVO = true;

// Faixas de alerta do tacografo (dias restantes ate o vencimento)
var ALERTA_TACO_1 = 30;   // 1 mes  - aviso azul
var ALERTA_TACO_2 = 15;   // 15 dias - aviso ambar
var ALERTA_TACO_3 = 5;    // 5 dias  - atencao laranja
// abaixo de 0 => vencido (vermelho)
// ---- ANEXOS (tabela TSIANX - o mesmo mecanismo do "clipe" nativo) ----
// O vinculo e feito por NOMEINSTANCIA + PKREGISTRO (ex.: 6_AD_MANUTVEIC).
// Envio em 3 etapas: registra sessionkey -> sobe arquivo -> AnexoSistemaSP.salvar
var DEBUG_ANEXO = true;
// Faixas de alerta por quilometragem restante ate a proxima manutencao.
// A km atual do veiculo vem do KMFIN (km final) do checklist do motorista.
var ALERTA_KM_1 = 500;   // 1o aviso  - azul
var ALERTA_KM_2 = 250;   // 2o aviso  - ambar
var ALERTA_KM_3 = 50;    // atencao   - laranja
// abaixo de 0 => vencido (vermelho)
var CODUSU_LOGADO = "${codUsuLogado}"; // usuario logado (preenche USUALTER no salvar/editar)

// Mapa dos tipos de servico (bate com a Lista de Opcoes do campo TIPSERV)
var TIPOS_MANUT = {
  1: {nome:"Troca de Oleo",            cls:"b-oleo"},
  2: {nome:"Pneus",                    cls:"b-rev"},
  3: {nome:"Manutencoes Preventivas",  cls:"b-prev"},
  4: {nome:"Manutencoes Corretivas",   cls:"b-corr"},
  5: {nome:"Freios",                   cls:"b-peca"},
  6: {nome:"Outros Servicos",          cls:"b-out"}
};

// Tipos de infracao (bate com a Lista de Opcoes do campo TIPOINFRA)
var TIPOS_INFRACAO = {
  1   : "Condutor estar segurando ou manuseando telefone celular",
  2   : "Deixar de efetuar o registro de veiculo no prazo de trinta dias",
  3   : "Dirigir com a CNH vencida (+30 dias)",
  4   : "Dirigir sem atencao ou sem os cuidados indispensaveis a seguranca",
  5   : "Dirigir sob a influencia de alcool",
  6   : "Estacionar o veiculo em locais proibidos",
  7   : "Nao identificacao do condutor infrator",
  8   : "Transitar com o veiculo com excesso de peso",
  9   : "Transitar em velocidade superior a maxima permitida em ate 20%",
  10  : "Transitar em velocidade superior a maxima permitida em 20% ate 50%",
  11  : "Transitar em velocidade superior a 50% da maxima permitida",
  12  : "Transitar pela contramao em via de mao dupla, salvo ultrapassagem",
  13  : "Avancar o sinal vermelho do semaforo ou o de parada obrigatoria"
};

// Tipos de abastecimento (bate com a Lista de Opcoes do campo TIPO)
var TIPOS_ABAST = {
  1: {nome:"Agua desmineralizada", cls:"b-rev"},
  2: {nome:"Arla",                 cls:"b-prev"},
  3: {nome:"Gasolina",             cls:"b-oleo"},
  4: {nome:"Diesel",               cls:"b-peca"}
};


/* Estado das grids */
var MANUT_ALL = [], MANUT_FIL = [], manutSortC = 'DTMAN', manutSortD = -1;
var MULTA_ALL = [], MULTA_FIL = [], multaSortC = 'DTMULTA', multaSortD = -1;
var acTimer = null;

/* Estado de edicao: null = inserindo novo; com valor = editando aquele NUMANU/NUMULTA */
var manutEditId = null;
var multaEditId = null;


/* ==================================================================== */
/* TXT() - blindagem de campos de texto livre nas consultas             */
/* Uma quebra de linha crua dentro do texto invalida o JSON que o       */
/* executeQuery devolve (o JSON.parse estoura com "Erro ao ler dados"). */
/* Como DESCSERV, OBSERV, LOCAL etc. sao textarea na tela, o usuario    */
/* pode dar Enter neles. Esta funcao troca CR/LF/TAB por espaco direto  */
/* no SELECT e ainda limita o tamanho, evitando o problema na origem.   */
/* ==================================================================== */
function TXT(coluna, tamanho){
  var n = tamanho || 500;
  return "REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR(" + coluna + ",1," + n + "))," +
         "CHR(13),' '),CHR(10),' '),CHR(9),' ')";
}

/* ==================================================================== */
/* HELPERS GERAIS                                                        */
/* ==================================================================== */
function esc(s){ return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function brl(v){ return 'R$ ' + (parseFloat(v)||0).toLocaleString('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2}); }
function num(v){ return (parseFloat(v)||0).toLocaleString('pt-BR'); }
function fmtDate(d){ if(!d) return ''; var dt=(d instanceof Date)?d:new Date(d); if(isNaN(dt)) return esc(d); return dt.toLocaleDateString('pt-BR'); }
// converte 'yyyy-mm-dd' (input date) para 'dd/mm/yyyy' que o Sankhya espera no save
function dataBR(iso){ if(!iso) return ''; var p=iso.split('-'); return p.length===3 ? (p[2]+'/'+p[1]+'/'+p[0]) : iso; }
// converte o que vem do banco (ISO ou dd/mm/yyyy) para 'yyyy-mm-dd' do input date.
// Extrai por regex quando possivel p/ evitar deslocamento de fuso horario.
function paraInputDate(d){
  if(!d) return '';
  var s = String(d);
  var iso = s.match(/^(\d{4})-(\d{2})-(\d{2})/); if(iso) return iso[1]+'-'+iso[2]+'-'+iso[3];
  var br  = s.match(/^(\d{2})\/(\d{2})\/(\d{4})/); if(br) return br[3]+'-'+br[2]+'-'+br[1];
  var dt = new Date(s);
  if(!isNaN(dt)){
    return dt.getFullYear()+'-'+String(dt.getMonth()+1).padStart(2,'0')+'-'+String(dt.getDate()).padStart(2,'0');
  }
  return '';
}

function toast(msg, tipo){
  var box = document.getElementById('toast');
  var el = document.createElement('div');
  el.className = 'toast-item ' + (tipo||'');
  el.innerHTML = (tipo==='ok'?'&#x2705; ':(tipo==='err'?'&#x26D4; ':'')) + esc(msg);
  box.appendChild(el);
  setTimeout(function(){ el.style.opacity='0'; el.style.transition='opacity .3s'; setTimeout(function(){ el.remove(); },300); }, 3800);
}

/* ==================================================================== */
/* SALVAR (DatasetSP.save)                                               */
/* Segue a convencao da documentacao oficial:                            */
/*  - "fields" comeca com o campo da PK (mesmo no insert), e os valores  */
/*    em "values" sao indexados a partir de 1 (o indice 0, da PK, fica   */
/*    sem valor -> o servidor gera).                                     */
/*  - "pk": {NOME_PK: valor} so no UPDATE. Sem pk => INSERT.             */
/* Com isso o retorno traz a PK gerada em responseBody.result[0][0].     */
/* ==================================================================== */
function salvarRegistro(entityName, pkNome, pkObj, dados, onOk, onErr){
  var fields = [pkNome];          // indice 0 = PK (sem valor em "values")
  var values = {};
  Object.keys(dados).forEach(function(campo, i){
    fields.push(campo);
    values[String(i+1)] = dados[campo];
  });

  var record = { values: values };
  // so inclui "pk" quando ha chave (=> UPDATE). Sem pk => o Sankhya faz INSERT
  // e gera a PK automaticamente (nao precisa de MAX+1).
  if(pkObj && Object.keys(pkObj).length){ record.pk = pkObj; }

  var payload = {
    serviceName: "DatasetSP.save",
    requestBody: {
      entityName: entityName,
      standAlone: false,
      fields: fields,
      records: [ record ]
    }
  };

  fetch("service.sbr?serviceName=DatasetSP.save&outputType=json", {
    method: "POST",
    credentials: "same-origin",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  })
  .then(function(r){ return r.json(); })
  .then(function(res){
    if(res && res.status === "1"){ onOk(res); }
    else { onErr((res && res.statusMessage) ? res.statusMessage : JSON.stringify(res)); }
  })
  .catch(function(e){ onErr(e.message || String(e)); });
}

/* ==================================================================== */
/* ANEXOS via TSIANX (mesmo mecanismo do clipe nativo)                  */
/* Envio em 3 etapas:                                                    */
/*  1) GET  sessionUpload.mge?sessionkey=ANEXO_SISTEMA_<ent>_<pk> ...    */
/*     -> registra a chave na sessao                                     */
/*  2) POST sessionUpload.mge?salvar=S  (multipart, campo "arquivo")     */
/*     -> envia o arquivo fisico                                         */
/*  3) POST service.sbr?serviceName=AnexoSistemaSP.salvar                */
/*     -> cria o registro na TSIANX vinculado ao PKREGISTRO              */
/* ==================================================================== */
var anexoCtx = { entidade:null, pk:null };

/* Download do anexo - mesmo caminho que a janela de Anexos nativa usa.
   Sao DUAS etapas: o chaveArquivo do visualizadorArquivos.mge e uma chave de
   SESSAO gerada na hora (ARQUIVOANEXO<hash>), e NAO a CHAVEARQUIVO da TSIANX
   (para o mesmo arquivo os dois hashes sao diferentes - por isso montar a URL
   direto do banco nunca funciona).
     1) service.sbr?serviceName=AnexoSistemaSP.baixar  -> devolve a chave
     2) visualizadorArquivos.mge?chaveArquivo=<chave>&forcarDownload=S
   A aba e aberta ANTES do fetch: depois da resposta assincrona o navegador
   trataria window.open como pop-up e bloquearia.                            */
function baixarAnexo(nuAttach, chave, nomeArq, entidade, pk){
  if(!nuAttach && !chave){ toast("Anexo sem identificacao.", "err"); return; }

  var win = window.open('', '_blank');   // abre agora, ainda no clique do usuario
  if(!win){ toast("Permita pop-ups neste endereco para baixar o arquivo.", "err"); return; }
  try { win.document.write('Preparando o download...'); } catch(e){}

  var payload = {
    serviceName: "AnexoSistemaSP.baixar",
    requestBody: { paramsDown: {
      keyAttach:  String(chave || ''),
      nameAttach: String(nomeArq || ''),
      nameEntity: String(entidade || ''),
      nuAttach:   String(nuAttach || ''),
      pkEntity:   String(pk || '')
    }}
  };
  if(DEBUG_ANEXO){ try{ console.log("[ANEXO] baixar ->", JSON.stringify(payload)); }catch(e){} }

  fetch("service.sbr?serviceName=AnexoSistemaSP.baixar&outputType=json", {
    method: "POST", credentials: "same-origin",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  })
  .then(function(r){ return r.json(); })
  .then(function(res){
    if(DEBUG_ANEXO){ try{ console.log("[ANEXO] baixar retorno:", JSON.stringify(res)); }catch(e){} }
    if(res && res.status && res.status !== "1"){
      throw new Error(res.statusMessage || "servico retornou status " + res.status);
    }
    var chaveSessao = acharChaveArquivo(res);
    if(!chaveSessao){ throw new Error("o servico nao devolveu a chave do arquivo"); }
    win.location.href = "visualizadorArquivos.mge?chaveArquivo=" +
                        encodeURIComponent(chaveSessao) + "&forcarDownload=S";
  })
  .catch(function(e){
    try { win.close(); } catch(err){}
    toast("Erro ao baixar: " + (e.message || e), "err");
  });
}

/* A chave vem dentro do responseBody; varremos a resposta inteira para nao
   depender do nome exato do campo. */
function acharChaveArquivo(obj){
  if(obj == null) return null;
  if(typeof obj === "string"){
    if(obj.indexOf("ARQUIVOANEXO") === 0) return obj;
    if(/^[A-Za-z0-9_]{24,}$/.test(obj) && obj.indexOf("ARQUIVOANEXO") > -1) return obj;
    return null;
  }
  if(typeof obj === "object"){
    for(var k in obj){
      if(!Object.prototype.hasOwnProperty.call(obj, k)) continue;
      var achou = acharChaveArquivo(obj[k]);
      if(achou) return achou;
    }
  }
  return null;
}

function abrirAnexos(entidade, pk, titulo){
  anexoCtx.entidade = entidade;
  anexoCtx.pk = pk;
  document.getElementById('anexoTitulo').textContent = 'Anexos - ' + titulo;
  document.getElementById('anexoSub').textContent = 'Registro #' + pk + '  (' + pk + '_' + entidade + ')';
  document.getElementById('anexoDesc').value = '';
  document.getElementById('anexoArquivo').value = '';
  document.getElementById('anexoOverlay').style.display = 'flex';
  carregarListaAnexos();
}

function fecharAnexos(){
  document.getElementById('anexoOverlay').style.display = 'none';
}

/* Lista os anexos do registro (TSIANX). */
function carregarListaAnexos(){
  var box = document.getElementById('anexoLista');
  box.innerHTML = '<div class="anexo-vazio">Carregando...</div>';
  var pkReg = anexoCtx.pk + "_" + anexoCtx.entidade;
  var q = "SELECT A.NUATTACH, A.NOMEARQUIVO, A.DESCRICAO, A.DHCAD, A.CHAVEARQUIVO, U.NOMEUSU " +
          "FROM TSIANX A LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU " +
          "WHERE A.NOMEINSTANCIA = ? AND A.PKREGISTRO = ? ORDER BY A.NUATTACH DESC";
  executeQuery(q, [{value:anexoCtx.entidade,type:"S"},{value:pkReg,type:"S"}], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    if(!dados.length){
      box.innerHTML = '<div class="anexo-vazio">Nenhum arquivo anexado neste registro.</div>';
      return;
    }
    box.innerHTML = dados.map(function(a){
      var ch = String(a.CHAVEARQUIVO||'').replace(/'/g,"");
      var nm = String(a.NOMEARQUIVO||'').replace(/'/g,"");
      return '<div class="anexo-row">'+
        '<span class="ax-ic">&#x1F4C4;</span>'+
        '<div style="flex:1;min-width:0;">'+
          '<div class="ax-nome">'+esc(a.NOMEARQUIVO||'arquivo')+'</div>'+
          '<div class="ax-meta">'+esc(a.DESCRICAO||'')+
             (a.NOMEUSU? ' &middot; '+esc(a.NOMEUSU):'')+
             (a.DHCAD? ' &middot; '+fmtDate(a.DHCAD):'')+'</div>'+
        '</div>'+
        '<button class="btn-mini" onclick="baixarAnexo(\''+esc(a.NUATTACH||'')+'\',\''+ch+'\',\''+nm+'\',\''+anexoCtx.entidade+'\',\''+anexoCtx.pk+'\')" title="Baixar">&#x2B07; Baixar</button>'+
      '</div>';
    }).join('');
  }, function(err){
    box.innerHTML = '<div class="anexo-vazio">Erro ao listar: '+esc(err)+'</div>';
  });
}

/* Envia um arquivo e vincula ao registro. */
function enviarAnexo(){
  var input = document.getElementById('anexoArquivo');
  if(!input.files || !input.files.length){ toast("Selecione um arquivo.", "err"); return; }

  var btn = document.getElementById('btnEnviarAnexo');
  btn.disabled = true; btn.innerHTML = 'Enviando...';

  var descBase = document.getElementById('anexoDesc').value || '';
  var arquivos = Array.prototype.slice.call(input.files);
  var entidade = anexoCtx.entidade, pk = anexoCtx.pk;
  var enviados = 0;

  var chain = Promise.resolve();
  arquivos.forEach(function(arq){
    chain = chain.then(function(){
      return enviarUmAnexo(entidade, pk, arq, descBase || arq.name)
             .then(function(){ enviados++; });
    });
  });

  chain.then(function(){
    btn.disabled = false; btn.innerHTML = '&#x2B06; Enviar';
    toast(enviados + " arquivo(s) anexado(s) ao registro #" + pk + "!", "ok");
    document.getElementById('anexoDesc').value = '';
    input.value = '';
    carregarListaAnexos();
    if(COMP_ALL.length) carregarComprovantes();   // mantem a aba Comprovantes em dia
  }).catch(function(e){
    btn.disabled = false; btn.innerHTML = '&#x2B06; Enviar';
    toast("Erro ao anexar: " + (e.message||e), "err");
  });
}

function enviarUmAnexo(entidade, pk, arquivo, descricao){  var sessionkey = "ANEXO_SISTEMA_" + entidade + "_" + pk;
  var urlInit = "sessionUpload.mge?sessionkey=" + encodeURIComponent(sessionkey) +
                "&fitem=S&salvar=S&useCache=N";
  var urlSave = "sessionUpload.mge?salvar=S";

  if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 1) registrando sessionkey:", sessionkey); }catch(e){} }

  return fetch(urlInit, { method:"GET", credentials:"same-origin" })
    .then(function(r){
      if(!r.ok){ throw new Error("registro da chave HTTP " + r.status); }
      return r.text();
    })
    .then(function(){
      var fd = new FormData();
      fd.append("arquivo", arquivo, arquivo.name);
      if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 2) enviando arquivo:", arquivo.name, arquivo.size+" bytes"); }catch(e){} }
      return fetch(urlSave, { method:"POST", credentials:"same-origin", body: fd });
    })
    .then(function(r){
      if(!r.ok){ throw new Error("upload HTTP " + r.status); }
      return r.text();
    })
    .then(function(){
      // Parte 2 (oficial): vincula o anexo ao registro -> cria linha na TSIANX
      var payload = {
        serviceName: "AnexoSistemaSP.salvar",
        requestBody: {
          params: {
            pkEntity:   String(pk),
            keySession: sessionkey,
            nameEntity: entidade,
            description: String(descricao).substring(0,20),  // limite de 20 chars
            keyAttach:  "",
            typeAcess:  "ALL",
            typeApres:  "GLO",
            nuAttach:   "",
            nameAttach: arquivo.name,
            fileSelect: 1,
            oldFile:    ""
          }
        }
      };
      if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 3) AnexoSistemaSP.salvar:", JSON.stringify(payload)); }catch(e){} }
      return fetch("service.sbr?serviceName=AnexoSistemaSP.salvar&outputType=json", {
        method:"POST", credentials:"same-origin",
        headers:{ "Content-Type":"application/json" },
        body: JSON.stringify(payload)
      }).then(function(r){ return r.json(); });
    })
    .then(function(res){
      if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 3) retorno:", JSON.stringify(res)); }catch(e){} }
      if(res && res.status === "1"){ return res; }
      throw new Error((res && res.statusMessage) ? res.statusMessage : JSON.stringify(res));
    });
}
/* ==================================================================== */
/* NAVEGACAO                                                             */
/* ==================================================================== */
function irPara(page, el){
  document.querySelectorAll('.mainnav .navitem').forEach(function(n){ n.classList.remove('act'); });
  el.classList.add('act');
  document.querySelectorAll('.page').forEach(function(p){ p.classList.remove('act'); });
  document.getElementById('page-'+page).classList.add('act');
}

function subModo(page, modo){
  document.getElementById(page+'-btn-consultar').classList.toggle('act', modo==='consultar');
  document.getElementById(page+'-btn-cadastrar').classList.toggle('act', modo==='cadastrar');
  document.getElementById(page+'-consultar').classList.toggle('act', modo==='consultar');
  document.getElementById(page+'-cadastrar').classList.toggle('act', modo==='cadastrar');
}

/* Abre o form em branco (novo registro), garantindo que nao herde uma edicao */
function novoManut(){ limparFormManut(); subModo('manut','cadastrar'); }
function novoMulta(){ limparFormMulta(); subModo('multa','cadastrar'); }

/* ==================================================================== */
/* AUTOCOMPLETE - VEICULO (TGFVEI) e PARCEIRO (TGFPAR)                   */
/* ==================================================================== */
function buscarVeiculo(termo, prefixo){
  clearTimeout(acTimer);
  var list = document.getElementById(prefixo+'VeicList');
  if(!termo || termo.length < 2){ list.style.display='none'; list.innerHTML=''; return; }
  acTimer = setTimeout(function(){
    var like = '%' + termo.toUpperCase() + '%';
    var q = "SELECT CODVEICULO, PLACA, MARCAMODELO FROM TGFVEI " +
            "WHERE (UPPER(PLACA) LIKE ? OR TO_CHAR(CODVEICULO) LIKE ?) " +
            "AND ROWNUM <= 15 ORDER BY PLACA";
    executeQuery(q, [{value:like,type:"S"},{value:like,type:"S"}], function(res){
      var dados = JSON.parse(res);
      if(!dados || dados.length===0){
        list.innerHTML='<div class="ac-item"><span class="ac-nome">Nenhum veiculo encontrado</span></div>';
        list.style.display='block'; return;
      }
      list.innerHTML = dados.map(function(v){
        var placa = (v.PLACA||'').replace(/'/g,"\\'");
        var mm = (v.MARCAMODELO||'').replace(/'/g,"\\'").replace(/"/g,'&quot;');
        return '<div class="ac-item" onclick="selVeiculo(\''+prefixo+'\','+v.CODVEICULO+',\''+placa+'\',\''+mm+'\')">'+
               '<span class="ac-cod">'+v.CODVEICULO+'</span>'+
               '<span class="ac-nome">'+esc(v.PLACA)+' &middot; '+esc(v.MARCAMODELO||'')+'</span></div>';
      }).join('');
      list.style.display='block';
    }, function(err){
      list.innerHTML='<div class="ac-item"><span class="ac-nome">Erro: '+esc(err)+'</span></div>';
      list.style.display='block';
    });
  }, 300);
}

function selVeiculo(prefixo, cod, placa, mm){
  document.getElementById(prefixo+'Veic').value = cod;
  document.getElementById(prefixo+'VeicBusca').value = '';
  document.getElementById(prefixo+'VeicList').style.display='none';
  var sel = document.getElementById(prefixo+'VeicSel');
  sel.style.display='block';
  sel.innerHTML = '<div class="ac-selected"><span>'+cod+' - '+esc(placa)+' ('+esc(mm)+')</span>'+
                  '<button onclick="limpaSelVeic(\''+prefixo+'\')">&times;</button></div>';
}
function limpaSelVeic(prefixo){
  document.getElementById(prefixo+'Veic').value='';
  document.getElementById(prefixo+'VeicSel').style.display='none';
  document.getElementById(prefixo+'VeicSel').innerHTML='';
}

function buscarParceiro(termo, prefixo){
  clearTimeout(acTimer);
  var list = document.getElementById(prefixo+'List');
  if(!termo || termo.length < 2){ list.style.display='none'; list.innerHTML=''; return; }
  acTimer = setTimeout(function(){
    var like = '%' + termo.toUpperCase() + '%';
    var q = "SELECT CODPARC, NOMEPARC FROM TGFPAR " +
            "WHERE (UPPER(NOMEPARC) LIKE ? OR TO_CHAR(CODPARC) LIKE ?) " +
            "AND ATIVO='S' AND ROWNUM <= 15 ORDER BY NOMEPARC";
    executeQuery(q, [{value:like,type:"S"},{value:like,type:"S"}], function(res){
      var dados = JSON.parse(res);
      if(!dados || dados.length===0){
        list.innerHTML='<div class="ac-item"><span class="ac-nome">Nenhum parceiro encontrado</span></div>';
        list.style.display='block'; return;
      }
      list.innerHTML = dados.map(function(p){
        var nome = (p.NOMEPARC||'').replace(/'/g,"\\'").replace(/"/g,'&quot;');
        return '<div class="ac-item" onclick="selParceiro(\''+prefixo+'\','+p.CODPARC+',\''+nome+'\')">'+
               '<span class="ac-cod">'+p.CODPARC+'</span>'+
               '<span class="ac-nome">'+esc(p.NOMEPARC)+'</span></div>';
      }).join('');
      list.style.display='block';
    }, function(err){
      list.innerHTML='<div class="ac-item"><span class="ac-nome">Erro: '+esc(err)+'</span></div>';
      list.style.display='block';
    });
  }, 300);
}
/* Igual a buscarParceiro, mas traz SOMENTE os parceiros marcados como
   motorista na TGFPAR (MOTORISTA = 'S'). Usa o mesmo selParceiro/limpaSelParc. */
function buscarMotorista(termo, prefixo){
  clearTimeout(acTimer);
  var list = document.getElementById(prefixo+'List');
  if(!termo || termo.length < 2){ list.style.display='none'; list.innerHTML=''; return; }
  acTimer = setTimeout(function(){
    var like = '%' + termo.toUpperCase() + '%';
    var q = "SELECT CODPARC, NOMEPARC FROM TGFPAR " +
            "WHERE (UPPER(NOMEPARC) LIKE ? OR TO_CHAR(CODPARC) LIKE ?) " +
            "AND ATIVO='S' AND MOTORISTA='S' AND ROWNUM <= 15 ORDER BY NOMEPARC";
    executeQuery(q, [{value:like,type:"S"},{value:like,type:"S"}], function(res){
      var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
      if(!dados.length){
        list.innerHTML='<div class="ac-item"><span class="ac-nome">Nenhum motorista encontrado</span></div>';
        list.style.display='block'; return;
      }
      list.innerHTML = dados.map(function(p){
        var nome = (p.NOMEPARC||'').replace(/'/g,"\\'").replace(/"/g,'&quot;');
        return '<div class="ac-item" onclick="selParceiro(\''+prefixo+'\','+p.CODPARC+',\''+nome+'\')">'+
               '<span class="ac-cod">'+p.CODPARC+'</span>'+
               '<span class="ac-nome">'+esc(p.NOMEPARC)+'</span></div>';
      }).join('');
      list.style.display='block';
    }, function(err){
      list.innerHTML='<div class="ac-item"><span class="ac-nome">Erro: '+esc(err)+'</span></div>';
      list.style.display='block';
    });
  }, 300);
}

function selParceiro(prefixo, cod, nome){
  document.getElementById(prefixo).value = cod;
  document.getElementById(prefixo+'Busca').value = '';
  document.getElementById(prefixo+'List').style.display='none';
  var sel = document.getElementById(prefixo+'Sel');
  sel.style.display='block';
  sel.innerHTML = '<div class="ac-selected"><span>'+cod+' - '+esc(nome)+'</span>'+
                  '<button onclick="limpaSelParc(\''+prefixo+'\')">&times;</button></div>';
}
function limpaSelParc(prefixo){
  document.getElementById(prefixo).value='';
  document.getElementById(prefixo+'Sel').style.display='none';
  document.getElementById(prefixo+'Sel').innerHTML='';
}

document.addEventListener('click', function(e){
  if(!e.target.closest('.ac-wrap')){
    document.querySelectorAll('.ac-list').forEach(function(l){ l.style.display='none'; });
  }
});

/* ==================================================================== */
/* MANUTENCOES - SALVAR                                                  */
/* ==================================================================== */
function salvarManutencao(){
  var codVeic = document.getElementById('mVeic').value;
  var data    = document.getElementById('mData').value;
  var tipo    = document.getElementById('mTipo').value;
  var km      = document.getElementById('mKm').value;
  var vlr     = document.getElementById('mVlr').value;

  if(!codVeic){ toast("Selecione o veiculo.", "err"); return; }
  if(!data){    toast("Informe a data da manutencao.", "err"); return; }
  if(!tipo){    toast("Selecione o tipo de servico.", "err"); return; }
  if(!km){      toast("Informe a quilometragem atual.", "err"); return; }
  if(!vlr){     toast("Informe o valor gasto.", "err"); return; }

  var btn = document.getElementById('btnSalvarManut');
  btn.disabled = true; btn.innerHTML = 'Salvando...';

  // Monta o registro (campos NAO-PK). Listas de Opcoes recebem o VALOR da lista
  // (TIPSERV: 1..6 ; PARCELA: 1..12). Datas em dd/mm/yyyy.
  function gravar(editando){
    var reg = {
      TGFVEIC:   codVeic,
      DTMAN:     dataBR(data),
      TIPSERV:   tipo,
      QUILOM:    km,
      DESCSERV:  document.getElementById('mDesc').value || '',
      VLRGASTO:  vlr,
      OBSERV:    document.getElementById('mObs').value || '',
      PENDENTE:  document.getElementById('mPendente').checked ? 1 : '',
      USUALTER:  CODUSU_LOGADO       // usuario que fez a modificacao
    };
    if(!editando) reg.DTREGIS = dataBR(new Date().toISOString().split('T')[0]); // so na inclusao

    // Campos opcionais - so envia se preenchidos
    var kmAnt   = document.getElementById('mKmAnt').value;
    var proxD   = document.getElementById('mProxData').value;
    var kmPrev  = document.getElementById('mKmPrev').value;
    var forn    = document.getElementById('mFor').value;
    var parcela = document.getElementById('mParcela').value;
    var vlrParc = document.getElementById('mVlrParc').value;

    if(kmAnt)   reg.QUILOMANT  = kmAnt;
    if(proxD)   reg.DTPROXMANU = dataBR(proxD);
    if(kmPrev)  reg.QUILOPREV  = kmPrev;
    if(forn)    reg.CODPARC    = forn;
    if(parcela) reg.PARCELA    = parcela;
    // se nao informar valor da parcela, calcula pelo total / nro de parcelas
    if(vlrParc) reg.VLRPARC = vlrParc;
    else if(parcela) reg.VLRPARC = (parseFloat(vlr) / parseInt(parcela)).toFixed(2);

    // editando => manda a PK no bloco pk (UPDATE). Novo => pk null (INSERT, PK auto).
    var pkObj = editando ? { NUMANU: manutEditId } : null;
    salvarRegistro(ENT_MANUT, "NUMANU", pkObj, reg, function(){
      btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Manutencao';
      toast("Manutencao " + (editando?("#"+manutEditId+" atualizada"):"salva") + " com sucesso!", "ok");
      limparFormManut();
      subModo('manut','consultar');
      carregarManutencoes();
      carregarPendencias();
    }, function(err){
      btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Manutencao';
      toast("Erro ao salvar: " + err, "err");
    });
  }

  gravar(manutEditId != null);
}

/* Carrega um registro no formulario para edicao */
function editarManut(numanu){
  var r = MANUT_ALL.filter(function(x){ return String(x.NUMANU)===String(numanu); })[0];
  if(!r) return;
  manutEditId = r.NUMANU;

  document.getElementById('mData').value    = paraInputDate(r.DTMAN);
  document.getElementById('mTipo').value    = String(r.TIPSERV||'');
  document.getElementById('mKm').value      = r.QUILOM || '';
  document.getElementById('mKmAnt').value   = r.QUILOMANT || '';
  document.getElementById('mVlr').value     = r.VLRGASTO || '';
  document.getElementById('mProxData').value= paraInputDate(r.DTPROXMANU);
  document.getElementById('mKmPrev').value  = r.QUILOPREV || '';
  document.getElementById('mParcela').value = String(r.PARCELA||'1');
  document.getElementById('mVlrParc').value = r.VLRPARC || '';
  document.getElementById('mDesc').value    = r.DESCSERV || '';
  document.getElementById('mObs').value     = r.OBSERV || '';
  document.getElementById('mPendente').checked = (String(r.PENDENTE)==='1');

  // reconstroi os "selecionados" dos autocompletes
  if(r.TGFVEIC) selVeiculo('m', r.TGFVEIC, r.PLACA||('#'+r.TGFVEIC), r.MARCAMODELO||'');
  else limpaSelVeic('m');
  if(r.CODPARC) selParceiro('mFor', r.CODPARC, r.FORNECEDOR||('#'+r.CODPARC));
  else limpaSelParc('mFor');

  // ajusta cabecalho e botao para modo edicao
  document.querySelector('#manut-cadastrar .form-head h3').textContent = 'Editar Manutencao #' + r.NUMANU;
  document.getElementById('manut-btn-cadastrar').innerHTML = '&#x270F;&#xFE0F; Editando #' + r.NUMANU;
  subModo('manut','cadastrar');
  window.scrollTo({top:0, behavior:'smooth'});
}

function limparFormManut(){
  manutEditId = null;
  ['mData','mTipo','mKm','mKmAnt','mVlr','mProxData','mKmPrev','mVlrParc','mDesc','mObs'].forEach(function(id){
    document.getElementById(id).value='';
  });
  document.getElementById('mParcela').value='1';
  document.getElementById('mPendente').checked = false;
  limpaSelVeic('m'); limpaSelParc('mFor');
  document.querySelector('#manut-cadastrar .form-head h3').textContent = 'Nova Manutencao';
  document.getElementById('manut-btn-cadastrar').innerHTML = '&#x2795; Nova Manutencao';
}

/* ==================================================================== */
/* MANUTENCOES - CONSULTAR                                               */
/* ==================================================================== */
function carregarManutencoes(){
  var ini = document.getElementById('manutFiltIni').value;
  var fin = document.getElementById('manutFiltFin').value;
  if(!ini || !fin){ toast("Informe o periodo (data inicial e final).", "err"); return; }

  document.getElementById('manutBody').innerHTML = '<tr><td colspan="12" class="loading">Buscando...</td></tr>';

  var q =
    "SELECT M.NUMANU, M.TGFVEIC, V.PLACA, V.MARCAMODELO, M.DTMAN, M.TIPSERV, " +
    "  M.QUILOM, M.QUILOMANT, " + TXT("M.DESCSERV") + " AS DESCSERV, " +
    "  M.VLRGASTO, M.DTPROXMANU, M.QUILOPREV, " +
    "  M.CODPARC, " + TXT("P.NOMEPARC",120) + " AS NOMEPARC, M.PARCELA, M.VLRPARC, " +
    "  " + TXT("M.OBSERV") + " AS OBSERV, M.PENDENTE " +
    "FROM AD_MANUTVEIC M " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = M.TGFVEIC " +
    "LEFT JOIN TGFPAR P ON P.CODPARC = M.CODPARC " +
    "WHERE M.DTMAN BETWEEN ? AND ? " +
    "ORDER BY M.DTMAN DESC, M.NUMANU DESC";
  var params = [{value: ini + " 00:00:00", type:"D"}, {value: fin + " 23:59:59", type:"D"}];

  executeQuery(q, params, function(res){
    var dados;
    try { dados = JSON.parse(res) || []; }
    catch(e){
      try{ console.log("[GRID MANUT] retorno que nao pode ser lido:", res); }catch(er){}
      document.getElementById('manutBody').innerHTML =
        '<tr><td colspan="12" class="loading">Erro ao ler dados. Veja o console (F12) para o retorno completo.</td></tr>';
      return;
    }

    MANUT_ALL = dados.map(function(r){
      return {
        NUMANU: r.NUMANU,
        TGFVEIC: r.TGFVEIC, PLACA: r.PLACA||'', MARCAMODELO: r.MARCAMODELO||'',
        VEICULO: (r.PLACA || ('#'+r.TGFVEIC)) + (r.MARCAMODELO ? ' ('+r.MARCAMODELO+')' : ''),
        DTMAN: r.DTMAN, TIPSERV: parseInt(r.TIPSERV)||0,
        QUILOM: parseFloat(r.QUILOM)||0, QUILOMANT: parseFloat(r.QUILOMANT)||0,
        DESCSERV: r.DESCSERV||'', VLRGASTO: parseFloat(r.VLRGASTO)||0,
        DTPROXMANU: r.DTPROXMANU, QUILOPREV: parseFloat(r.QUILOPREV)||0,
        CODPARC: r.CODPARC||'', FORNECEDOR: r.NOMEPARC || (r.CODPARC ? ('#'+r.CODPARC) : '-'),
        PARCELA: r.PARCELA, VLRPARC: parseFloat(r.VLRPARC)||0, OBSERV: r.OBSERV||'',
        PENDENTE: (String(r.PENDENTE)==='1' ? 1 : 0)
      };
    });
    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
    preencherFiltroVeic();
    renderManut();
  }, function(err){
    document.getElementById('manutBody').innerHTML='<tr><td colspan="12" class="loading">Erro: '+esc(err)+'</td></tr>';
  });
}

/* Preenche o select de veiculos com os que aparecem no periodo carregado,
   mantendo a selecao atual se o veiculo continuar na lista. */
function preencherFiltroVeic(){
  var sel = document.getElementById('manutFiltVeic');
  var atual = sel.value;
  var vistos = {}, lista = [];
  MANUT_ALL.forEach(function(r){
    if(r.TGFVEIC == null || vistos[r.TGFVEIC]) return;
    vistos[r.TGFVEIC] = 1;
    lista.push({ cod:r.TGFVEIC, nome:r.VEICULO });
  });
  lista.sort(function(a,b){ return a.nome.localeCompare(b.nome); });
  sel.innerHTML = '<option value="">Todos os veiculos</option>' +
    lista.map(function(v){ return '<option value="'+esc(v.cod)+'">'+esc(v.nome)+'</option>'; }).join('');
  if(atual && vistos[atual]) sel.value = atual;
}

function renderManut(){
  var termo = (document.getElementById('manutSrch').value||'').toLowerCase();
  var fVeic = document.getElementById('manutFiltVeic').value;
  var fTipo = document.getElementById('manutFiltTipo').value;
  MANUT_FIL = MANUT_ALL.filter(function(r){
    if(fVeic && String(r.TGFVEIC) !== String(fVeic)) return false;
    if(fTipo && String(r.TIPSERV) !== String(fTipo)) return false;
    if(!termo) return true;
    var t = TIPOS_MANUT[r.TIPSERV] ? TIPOS_MANUT[r.TIPSERV].nome : '';
    return (r.VEICULO+' '+r.DESCSERV+' '+r.FORNECEDOR+' '+t).toLowerCase().indexOf(termo) >= 0;
  });
  MANUT_FIL.sort(function(a,b){
    var x=a[manutSortC], y=b[manutSortC];
    if(manutSortC==='DTMAN'||manutSortC==='DTPROXMANU'){ x=new Date(x)||0; y=new Date(y)||0; }
    if(typeof x==='string'){ x=x.toLowerCase(); y=(y||'').toLowerCase(); }
    return (x>y?1:x<y?-1:0)*manutSortD;
  });

  var body = document.getElementById('manutBody');
  document.getElementById('manutCount').textContent = MANUT_FIL.length + ' registro(s)';
  if(MANUT_FIL.length===0){ body.innerHTML='<tr><td colspan="12" class="no-data">Nenhuma manutencao no periodo.</td></tr>'; return; }

  body.innerHTML = MANUT_FIL.map(function(r){
    var t = TIPOS_MANUT[r.TIPSERV] || {nome:'-',cls:'b-out'};
    return '<tr class="row-click" ondblclick="editarManut('+r.NUMANU+')">'+
      '<td>'+esc(r.NUMANU)+'</td>'+
      '<td>'+esc(r.VEICULO)+'</td>'+
      '<td>'+fmtDate(r.DTMAN)+'</td>'+
      '<td><span class="badge '+t.cls+'">'+esc(t.nome)+'</span></td>'+
      '<td style="text-align:right">'+num(r.QUILOM)+'</td>'+
      '<td>'+esc(r.DESCSERV.substring(0,40))+(r.DESCSERV.length>40?'...':'')+'</td>'+
      '<td>'+esc(r.FORNECEDOR)+'</td>'+
      '<td style="text-align:right" class="val">'+brl(r.VLRGASTO)+'</td>'+
      '<td>'+fmtDate(r.DTPROXMANU)+'</td>'+
      '<td style="text-align:right">'+(r.QUILOPREV?num(r.QUILOPREV):'-')+'</td>'+
      '<td style="text-align:center">'+(r.PENDENTE?'<span class="badge b-oleo">Pendente</span>':'<span class="badge b-sim">OK</span>')+'</td>'+
      '<td style="text-align:center;white-space:nowrap"><button class="btn-edit" onclick="editarManut('+r.NUMANU+')" title="Editar">&#x270F;&#xFE0F;</button> '+
        '<button class="btn-anexo" onclick="abrirAnexos(ENT_MANUT,'+r.NUMANU+',\''+esc(r.PLACA||('#'+r.TGFVEIC))+'\')" title="Anexos / comprovantes">&#x1F4CE;</button>'+
        (r.PENDENTE ? ' <button class="btn-ok" onclick="marcarManutOK('+r.NUMANU+')" title="Marcar como concluida (tira o Pendente)">&#x2714;</button>' : '')+
        ' <button class="btn-del" onclick="pedirExclusao(\'manut\','+r.NUMANU+')" title="Excluir">&#x1F5D1;&#xFE0F;</button>'+
      '</td>'+
    '</tr>';
  }).join('');
}

function srtManut(c){ if(manutSortC===c) manutSortD*=-1; else { manutSortC=c; manutSortD=1; } renderManut(); }

function exportarManutCSV(){
  if(!MANUT_FIL.length){ toast("Nada para exportar.", "err"); return; }
  var SEP=';';
  var head=['N Manut','Veiculo','Data','Tipo','Km Atual','Km Antiga','Servico','Fornecedor','Vlr Gasto','Prox Manut','Km Prevista','Parcelas','Vlr Parcela','Obs'];
  var linhas = MANUT_FIL.map(function(r){
    var t = TIPOS_MANUT[r.TIPSERV]?TIPOS_MANUT[r.TIPSERV].nome:'-';
    return [r.NUMANU, r.VEICULO, fmtDate(r.DTMAN), t, r.QUILOM, r.QUILOMANT, r.DESCSERV, r.FORNECEDOR,
            String(r.VLRGASTO).replace('.',','), fmtDate(r.DTPROXMANU), r.QUILOPREV, r.PARCELA,
            String(r.VLRPARC).replace('.',','), r.OBSERV]
           .map(function(c){ return '"'+String(c==null?'':c).replace(/"/g,'""')+'"'; }).join(SEP);
  });
  baixarCSV("sep=;\r\n"+head.join(SEP)+"\r\n"+linhas.join("\r\n"), "manutencoes.csv");
}

function baixarCSV(csv, nome){
  var blob = new Blob(["\uFEFF"+csv], {type:'text/csv;charset=utf-8;'});
  var url = URL.createObjectURL(blob);
  var a = document.createElement('a'); a.href=url; a.download=nome; a.style.display='none';
  document.body.appendChild(a); a.click(); document.body.removeChild(a); URL.revokeObjectURL(url);
}

/* ==================================================================== */
/* MULTAS - SALVAR                                                       */
/* ==================================================================== */
function salvarMulta(){
  var codVeic = document.getElementById('muVeic').value;
  var data    = document.getElementById('muData').value;
  var valor   = document.getElementById('muValor').value;

  if(!codVeic){ toast("Selecione o veiculo.", "err"); return; }
  if(!data){    toast("Informe a data da multa.", "err"); return; }
  if(!valor){   toast("Informe o valor da multa.", "err"); return; }

  var btn = document.getElementById('btnSalvarMulta');
  btn.disabled = true; btn.innerHTML = 'Salvando...';

  // MULTPAG e CONDUIND sao Lista de Opcoes texto (S/N). DTREGIS e Data e Hora.
  function gravar(editando){
    var reg = {
      CODVEIC:  codVeic,
      DTMULTA:  dataBR(data),
      VALOR:    valor,
      MULTPAG:  document.getElementById('muPaga').value,
      CONDUIND: document.getElementById('muCondInd').value,
      PENDENTE: document.getElementById('muPendente').checked ? 1 : '',
      USUALTER: CODUSU_LOGADO        // usuario que fez a modificacao
    };
    if(!editando) reg.DTREGIS = dataBR(new Date().toISOString().split('T')[0]) + ' ' + new Date().toTimeString().substring(0,8);

    var mot   = document.getElementById('muMot').value;
    var infra = document.getElementById('muInfra').value;
    var local = document.getElementById('muLocal').value;
    var obs   = document.getElementById('muObs').value;
    var renainf = document.getElementById('muRenainf').value;
    var ait     = document.getElementById('muAit').value;
    var orgaut  = document.getElementById('muOrgAut').value;
    if(mot)   reg.CODMOT    = mot;
    if(infra) reg.TIPOINFRA = infra;   // lista de opcoes: 1..12
    if(local) reg.LOCAL     = local;
    if(obs)   reg.OBSERV    = obs;
    if(renainf) reg.RENAINF = renainf;
    if(ait)     reg.AIT     = ait;
    if(orgaut)  reg.ORGAUT  = orgaut;

    var pkObj = editando ? { NUMULTA: multaEditId } : null;

    salvarRegistro(ENT_MULTA, "NUMULTA", pkObj, reg, function(){
      btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Multa';
      toast("Multa " + (editando?("#"+multaEditId+" atualizada"):"salva") + " com sucesso!", "ok");
      limparFormMulta();
      subModo('multa','consultar');
      carregarMultas();
      carregarPendencias();
    }, function(err){
      btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Multa';
      toast("Erro ao salvar: " + err, "err");
    });
  }

  gravar(multaEditId != null);
}

/* Carrega um registro no formulario para edicao */
function editarMulta(numulta){
  var r = MULTA_ALL.filter(function(x){ return String(x.NUMULTA)===String(numulta); })[0];
  if(!r) return;
  multaEditId = r.NUMULTA;

  document.getElementById('muData').value    = paraInputDate(r.DTMULTA);
  document.getElementById('muValor').value   = r.VALOR || '';
  document.getElementById('muInfra').value   = (r.TIPOINFRA==='-'?'':r.TIPOINFRA) || '';
  document.getElementById('muRenainf').value = r.RENAINF || '';
  document.getElementById('muAit').value     = r.AIT || '';
  document.getElementById('muOrgAut').value  = r.ORGAUT || '';
  document.getElementById('muLocal').value   = (r.LOCAL==='-'?'':r.LOCAL) || '';
  document.getElementById('muObs').value     = r.OBSERV || '';
  document.getElementById('muCondInd').value = r.CONDUIND || 'N';
  document.getElementById('muPaga').value    = r.MULTPAG || 'N';
  document.getElementById('muPendente').checked = (String(r.PENDENTE)==='1');

  if(r.CODVEIC) selVeiculo('mu', r.CODVEIC, r.PLACA||('#'+r.CODVEIC), r.MARCAMODELO||'');
  else limpaSelVeic('mu');
  if(r.CODMOT) selParceiro('muMot', r.CODMOT, r.MOTORISTA||('#'+r.CODMOT));
  else limpaSelParc('muMot');

  document.querySelector('#multa-cadastrar .form-head h3').textContent = 'Editar Multa #' + r.NUMULTA;
  document.getElementById('multa-btn-cadastrar').innerHTML = '&#x270F;&#xFE0F; Editando #' + r.NUMULTA;
  subModo('multa','cadastrar');
  window.scrollTo({top:0, behavior:'smooth'});
}

/* Marca a multa como paga direto da grid (atalho, sem abrir o form) */
function marcarPaga(numulta){
  var r = MULTA_ALL.filter(function(x){ return String(x.NUMULTA)===String(numulta); })[0];
  if(!r) return;
  if(r.MULTPAG==='S'){ toast("Multa #"+numulta+" ja esta paga.", ""); return; }
  // UPDATE: PK no bloco pk; values so com o que muda
  salvarRegistro(ENT_MULTA, "NUMULTA", { NUMULTA: r.NUMULTA }, { MULTPAG: 'S', USUALTER: CODUSU_LOGADO }, function(){
    toast("Multa #"+numulta+" marcada como paga!", "ok");
    carregarMultas();
  }, function(err){ toast("Erro: "+err, "err"); });
}

function limparFormMulta(){
  multaEditId = null;
  ['muData','muValor','muInfra','muLocal','muObs','muRenainf','muAit','muOrgAut']
    .forEach(function(id){ document.getElementById(id).value=''; });
  document.getElementById('muCondInd').value='N';
  document.getElementById('muPaga').value='N';
  document.getElementById('muPendente').checked = false;
  limpaSelVeic('mu'); limpaSelParc('muMot');
  document.querySelector('#multa-cadastrar .form-head h3').textContent = 'Nova Multa';
  document.getElementById('multa-btn-cadastrar').innerHTML = '&#x2795; Nova Multa';
}

/* ==================================================================== */
/* MULTAS - CONSULTAR                                                    */
/* ==================================================================== */
function carregarMultas(){
  var ini = document.getElementById('multaFiltIni').value;
  var fin = document.getElementById('multaFiltFin').value;
  if(!ini || !fin){ toast("Informe o periodo (data inicial e final).", "err"); return; }

  document.getElementById('multaBody').innerHTML = '<tr><td colspan="11" class="loading">Buscando...</td></tr>';

  var q =
    "SELECT M.NUMULTA, M.CODVEIC, V.PLACA, V.MARCAMODELO, M.DTMULTA, M.CODMOT, P.NOMEPARC, " +
    "  M.TIPOINFRA, " + TXT("M.LOCAL",250) + " AS LOCAL, M.VALOR, M.CONDUIND, M.MULTPAG, " +
    "  " + TXT("M.OBSERV") + " AS OBSERV, M.PENDENTE, " +
    "  " + TXT("M.RENAINF",60) + " AS RENAINF, " + TXT("M.AIT",60) + " AS AIT, " +
    "  " + TXT("M.ORGAUT",120) + " AS ORGAUT " +
    "FROM AD_MULTASVEIC M " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = M.CODVEIC " +
    "LEFT JOIN TGFPAR P ON P.CODPARC = M.CODMOT " +
    "WHERE M.DTMULTA BETWEEN ? AND ? " +
    "ORDER BY M.DTMULTA DESC, M.NUMULTA DESC";
  var params = [{value: ini + " 00:00:00", type:"D"}, {value: fin + " 23:59:59", type:"D"}];

  executeQuery(q, params, function(res){
    var dados;
    try { dados = JSON.parse(res) || []; }
    catch(e){
      try{ console.log("[GRID MULTA] retorno que nao pode ser lido:", res); }catch(er){}
      document.getElementById('multaBody').innerHTML =
        '<tr><td colspan="11" class="loading">Erro ao ler dados. Veja o console (F12) para o retorno completo.</td></tr>';
      return;
    }

    MULTA_ALL = dados.map(function(r){
      return {
        NUMULTA: r.NUMULTA, CODVEIC: r.CODVEIC, PLACA: r.PLACA||'', MARCAMODELO: r.MARCAMODELO||'',
        VEICULO: (r.PLACA || ('#'+r.CODVEIC)) + (r.MARCAMODELO ? ' ('+r.MARCAMODELO+')' : ''),
        DTMULTA: r.DTMULTA, CODMOT: r.CODMOT||'',
        MOTORISTA: r.NOMEPARC || (r.CODMOT ? ('#'+r.CODMOT) : '-'),
        TIPOINFRA: r.TIPOINFRA||'',
        INFRACAO: (TIPOS_INFRACAO[parseInt(r.TIPOINFRA)] || (r.TIPOINFRA ? String(r.TIPOINFRA) : '-')),
        RENAINF: r.RENAINF||'', AIT: r.AIT||'', ORGAUT: r.ORGAUT||'',
        LOCAL: r.LOCAL||'-',
        VALOR: parseFloat(r.VALOR)||0, CONDUIND: r.CONDUIND||'N', MULTPAG: r.MULTPAG||'N',
        OBSERV: r.OBSERV||'',
        PENDENTE: (String(r.PENDENTE)==='1' ? 1 : 0)
      };
    });
    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
    preencherFiltroInfra();
    renderMultas();
  }, function(err){
    document.getElementById('multaBody').innerHTML='<tr><td colspan="11" class="loading">Erro: '+esc(err)+'</td></tr>';
  });
}

/* Preenche o select de infracoes com as que aparecem no periodo carregado,
   mantendo a selecao atual se ela continuar na lista. */
function preencherFiltroInfra(){
  var sel = document.getElementById('multaFiltInfra');
  var atual = sel.value;
  var vistos = {}, lista = [];
  MULTA_ALL.forEach(function(r){
    var cod = String(r.TIPOINFRA||'');
    if(!cod || vistos[cod]) return;
    vistos[cod] = 1;
    lista.push({ cod:cod, nome:r.INFRACAO });
  });
  lista.sort(function(a,b){ return a.nome.localeCompare(b.nome); });
  sel.innerHTML = '<option value="">Todas as infracoes</option>' +
    lista.map(function(v){ return '<option value="'+esc(v.cod)+'">'+esc(v.nome)+'</option>'; }).join('');
  if(atual && vistos[atual]) sel.value = atual;
}

function renderMultas(){
  var termo = (document.getElementById('multaSrch').value||'').toLowerCase();
  var fInfra = document.getElementById('multaFiltInfra').value;
  MULTA_FIL = MULTA_ALL.filter(function(r){
    if(fInfra && String(r.TIPOINFRA) !== String(fInfra)) return false;
    if(!termo) return true;
    return (r.VEICULO+' '+r.MOTORISTA+' '+r.INFRACAO+' '+r.LOCAL+' '+
            r.RENAINF+' '+r.AIT+' '+r.ORGAUT).toLowerCase().indexOf(termo) >= 0;
  });
  MULTA_FIL.sort(function(a,b){
    var x=a[multaSortC], y=b[multaSortC];
    if(multaSortC==='DTMULTA'){ x=new Date(x)||0; y=new Date(y)||0; }
    if(typeof x==='string'){ x=x.toLowerCase(); y=(y||'').toLowerCase(); }
    return (x>y?1:x<y?-1:0)*multaSortD;
  });

  var body = document.getElementById('multaBody');
  document.getElementById('multaCount').textContent = MULTA_FIL.length + ' registro(s)';
  if(MULTA_FIL.length===0){ body.innerHTML='<tr><td colspan="11" class="no-data">Nenhuma multa no periodo.</td></tr>'; return; }

  body.innerHTML = MULTA_FIL.map(function(r){
    var pgCls = r.MULTPAG==='S'?'b-sim':'b-nao', pgTx = r.MULTPAG==='S'?'Paga':'Em aberto';
    var ciCls = r.CONDUIND==='S'?'b-sim':'b-nao', ciTx = r.CONDUIND==='S'?'Sim':'Nao';
    var acaoPaga = (r.MULTPAG!=='S')
      ? '<button class="btn-mini" onclick="marcarPaga('+r.NUMULTA+')" title="Marcar como paga">&#x2705; Paga</button>'
      : '';
    return '<tr class="row-click" ondblclick="editarMulta('+r.NUMULTA+')">'+
      '<td>'+esc(r.NUMULTA)+'</td>'+
      '<td>'+esc(r.VEICULO)+'</td>'+
      '<td>'+fmtDate(r.DTMULTA)+'</td>'+
      '<td>'+esc(r.MOTORISTA)+'</td>'+
      '<td title="'+esc(r.INFRACAO)+'">'+esc(r.INFRACAO.substring(0,32))+(r.INFRACAO.length>32?'...':'')+'</td>'+
      '<td>'+esc(r.LOCAL.substring(0,30))+(r.LOCAL.length>30?'...':'')+'</td>'+
      '<td style="text-align:right" class="val">'+brl(r.VALOR)+'</td>'+
      '<td><span class="badge '+ciCls+'">'+ciTx+'</span></td>'+
      '<td><span class="badge '+pgCls+'">'+pgTx+'</span></td>'+
      '<td style="text-align:center">'+(r.PENDENTE?'<span class="badge b-oleo">Pendente</span>':'<span class="badge b-sim">OK</span>')+'</td>'+
      '<td style="text-align:center;white-space:nowrap">'+
        '<button class="btn-edit" onclick="editarMulta('+r.NUMULTA+')" title="Editar">&#x270F;&#xFE0F;</button> '+
        '<button class="btn-anexo" onclick="abrirAnexos(ENT_MULTA,'+r.NUMULTA+',\''+esc(r.PLACA||('#'+r.CODVEIC))+'\')" title="Anexos / comprovantes">&#x1F4CE;</button> '+
        (r.PENDENTE ? '<button class="btn-ok" onclick="marcarMultaOK('+r.NUMULTA+')" title="Marcar como tratada (tira o Pendente)">&#x2714;</button> ' : '')+
        acaoPaga+
        ' <button class="btn-del" onclick="pedirExclusao(\'multa\','+r.NUMULTA+')" title="Excluir">&#x1F5D1;&#xFE0F;</button>'+
      '</td>'+
    '</tr>';
  }).join('');
}

function srtMulta(c){ if(multaSortC===c) multaSortD*=-1; else { multaSortC=c; multaSortD=1; } renderMultas(); }

function exportarMultasCSV(){
  if(!MULTA_FIL.length){ toast("Nada para exportar.", "err"); return; }
  var SEP=';';
  var head=['N Multa','Veiculo','Data','Motorista','Infracao','Local','Valor',
            'Cond. Identificado','Paga','RENAINF','AIT','Orgao Autuador','Obs'];
  var linhas = MULTA_FIL.map(function(r){
    return [r.NUMULTA, r.VEICULO, fmtDate(r.DTMULTA), r.MOTORISTA, r.INFRACAO, r.LOCAL,
            String(r.VALOR).replace('.',','), (r.CONDUIND==='S'?'Sim':'Nao'), (r.MULTPAG==='S'?'Paga':'Em aberto'),
            r.RENAINF, r.AIT, r.ORGAUT, r.OBSERV]
           .map(function(c){ return '"'+String(c==null?'':c).replace(/"/g,'""')+'"'; }).join(SEP);
  });
  baixarCSV("sep=;\r\n"+head.join(SEP)+"\r\n"+linhas.join("\r\n"), "multas.csv");
}

/* ==================================================================== */
/* DASHBOARD                                                            */
/* ==================================================================== */
var chTipo=null, chMensal=null;

function carregarDashboard(){
  var ini = document.getElementById('dashIni').value;
  var fin = document.getElementById('dashFin').value;
  if(!ini || !fin){ toast("Informe o periodo do painel.", "err"); return; }
  document.getElementById('upd').textContent = "Carregando painel...";

  var params = [{value: ini+" 00:00:00", type:"D"}, {value: fin+" 23:59:59", type:"D"}];

  // ---- filtro opcional por veiculo (select ao lado do periodo) ----
  // cond() devolve o pedaco de SQL e pv() acrescenta o parametro na ordem certa.
  var veicSel = document.getElementById('dashVeic') ? document.getElementById('dashVeic').value : '';
  function cond(coluna){ return veicSel ? (" AND " + coluna + " = ? ") : " "; }
  function pv(base){ return veicSel ? base.concat([{value: veicSel, type:"I"}]) : base.concat([]); }
  // para as queries com UNION, cada bloco repete periodo (+ veiculo)
  function pvN(n){ var r=[]; for(var i=0;i<n;i++){ r = r.concat(pv(params)); } return r; }

  var totGastoManut = 0, totGastoAbast = 0;

  // ---- 1) Metricas + grafico de tipos (manutencoes) ----
  var qManut =
    "SELECT M.TIPSERV, COUNT(*) AS QTD, SUM(M.VLRGASTO) AS TOTAL, " +
    "  COUNT(DISTINCT M.TGFVEIC) AS VEIC " +
    "FROM AD_MANUTVEIC M WHERE M.DTMAN BETWEEN ? AND ? " + cond("M.TGFVEIC") +
    "GROUP BY M.TIPSERV";
  executeQuery(qManut, pv(params), function(res){
    var dados = JSON.parse(res)||[];
    var totalGasto=0, totalQtd=0, porTipo={};
    dados.forEach(function(r){
      var q=parseInt(r.QTD)||0, t=parseFloat(r.TOTAL)||0;
      totalGasto+=t; totalQtd+=q; porTipo[parseInt(r.TIPSERV)||0]=t;
    });
    totGastoManut = totalGasto;
    document.getElementById('mGastoManut').textContent = brl(totalGasto);
    document.getElementById('mQtdManut').textContent = totalQtd;
    document.getElementById('mGastoManutSub').textContent = brl(totalQtd?totalGasto/totalQtd:0)+' / manut. (media)';
    desenharTipos(porTipo, totGastoAbast);
  }, function(){ document.getElementById('mGastoManut').textContent='-'; toast("Painel (manutencoes): erro na consulta", "err"); });

  // ---- 2) Metricas de multas ----
  var qMulta =
    "SELECT COUNT(*) AS QTD, SUM(VALOR) AS TOTAL, " +
    "  SUM(CASE WHEN NVL(MULTPAG,'N')='N' THEN 1 ELSE 0 END) AS ABERTAS, " +
    "  COUNT(DISTINCT CODVEIC) AS VEIC " +
    "FROM AD_MULTASVEIC WHERE DTMULTA BETWEEN ? AND ? " + cond("CODVEIC");
  executeQuery(qMulta, pv(params), function(res){
    var d = (JSON.parse(res)||[{}])[0]||{};
    document.getElementById('mValMulta').textContent = brl(d.TOTAL);
    document.getElementById('mQtdMulta').textContent = parseInt(d.QTD)||0;
    document.getElementById('mQtdMultaSub').textContent = (parseInt(d.ABERTAS)||0)+' em aberto';
    document.getElementById('mValMultaSub').textContent = 'no periodo';
  }, function(){ document.getElementById('mValMulta').textContent='-'; });

  // ---- 2b) Metricas de abastecimento ----
  // VLRDESCON e o valor efetivamente pago; quando nao houver, usa o valor cheio.
  var qAbast =
    "SELECT COUNT(*) AS QTD, SUM(A.VLRABAST) AS TOTAL, " +
    "  SUM(NVL(A.VLRDESCON, A.VLRABAST)) AS TOTALPAGO " +
    "FROM AD_ABASTECIMENTO A WHERE A.DTABAST BETWEEN ? AND ? " + cond("A.CODVEIC");
  executeQuery(qAbast, pv(params), function(res){
    var d = (JSON.parse(res)||[{}])[0]||{};
    var qtd = parseInt(d.QTD)||0;
    totGastoAbast = parseFloat(d.TOTALPAGO)||0;
    document.getElementById('mGastoAbast').textContent = brl(totGastoAbast);
    document.getElementById('mGastoAbastSub').textContent = qtd + ' abastecimento(s) no periodo';
    desenharTipos(null, totGastoAbast);   // atualiza a fatia do grafico
  }, function(){ document.getElementById('mGastoAbast').textContent='-'; });

  // ---- 3) Veiculos distintos com movimento ----
  var qVeic =
    "SELECT COUNT(DISTINCT CODV) AS TOTAL FROM ( " +
    "  SELECT TGFVEIC AS CODV FROM AD_MANUTVEIC WHERE DTMAN BETWEEN ? AND ? " + cond("TGFVEIC") +
    "  UNION SELECT CODVEIC AS CODV FROM AD_MULTASVEIC WHERE DTMULTA BETWEEN ? AND ? " + cond("CODVEIC") +
    "  UNION SELECT CODVEIC AS CODV FROM AD_ABASTECIMENTO WHERE DTABAST BETWEEN ? AND ? " + cond("CODVEIC") +
    ") T";
  executeQuery(qVeic, pvN(3), function(res){
    var d=(JSON.parse(res)||[{}])[0]||{};
    document.getElementById('mVeic').textContent = parseInt(d.TOTAL)||0;
  }, function(){ document.getElementById('mVeic').textContent='-'; });

  // ---- 4) Custo mensal (manutencoes x multas x abastecimento) ----
  var qMensal =
    "SELECT MES, SUM(MANUT) AS MANUT, SUM(MULTA) AS MULTA, SUM(ABAST) AS ABAST FROM ( " +
    "  SELECT TO_CHAR(DTMAN,'YYYY-MM') AS MES, SUM(VLRGASTO) AS MANUT, 0 AS MULTA, 0 AS ABAST " +
    "    FROM AD_MANUTVEIC WHERE DTMAN BETWEEN ? AND ? " + cond("TGFVEIC") +
    "    GROUP BY TO_CHAR(DTMAN,'YYYY-MM') " +
    "  UNION ALL " +
    "  SELECT TO_CHAR(DTMULTA,'YYYY-MM') AS MES, 0 AS MANUT, SUM(VALOR) AS MULTA, 0 AS ABAST " +
    "    FROM AD_MULTASVEIC WHERE DTMULTA BETWEEN ? AND ? " + cond("CODVEIC") +
    "    GROUP BY TO_CHAR(DTMULTA,'YYYY-MM') " +
    "  UNION ALL " +
    "  SELECT TO_CHAR(DTABAST,'YYYY-MM') AS MES, 0 AS MANUT, 0 AS MULTA, SUM(NVL(VLRDESCON,VLRABAST)) AS ABAST " +
    "    FROM AD_ABASTECIMENTO WHERE DTABAST BETWEEN ? AND ? " + cond("CODVEIC") +
    "    GROUP BY TO_CHAR(DTABAST,'YYYY-MM') " +
    ") T GROUP BY MES ORDER BY MES";
  executeQuery(qMensal, pvN(3), function(res){
    desenharMensal(JSON.parse(res)||[]);
    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
  }, function(err){ toast("Painel (custo mensal): "+err, "err"); });

  // ---- 5) Alertas, pendencias e checklists com item ruim ----
  // (nao dependem do periodo: mostram a situacao atual da frota)
  carregarAlertas();
  carregarPendencias();
  carregarChecklistRuim();
}

/* Preenche o select de veiculos do painel com os que tem algum movimento. */
function preencherFiltroVeicDash(){
  var sel = document.getElementById('dashVeic');
  if(!sel) return;
  var q =
    "SELECT V.CODVEICULO, V.PLACA, V.MARCAMODELO FROM TGFVEI V " +
    "WHERE V.CODVEICULO IN ( " +
    "  SELECT TGFVEIC FROM AD_MANUTVEIC " +
    "  UNION SELECT CODVEIC FROM AD_MULTASVEIC " +
    "  UNION SELECT CODVEIC FROM AD_ABASTECIMENTO ) " +
    "ORDER BY V.PLACA";
  executeQuery(q, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ return; }
    var atual = sel.value;
    sel.innerHTML = '<option value="">Todos os veiculos</option>' +
      dados.map(function(v){
        var nome = (v.PLACA||('#'+v.CODVEICULO)) + (v.MARCAMODELO?' ('+v.MARCAMODELO+')':'');
        return '<option value="'+esc(v.CODVEICULO)+'">'+esc(nome)+'</option>';
      }).join('');
    if(atual) sel.value = atual;
  }, function(){});
}

/* O grafico de tipos recebe dados de DUAS consultas assincronas (manutencoes
   e abastecimento). Guardamos o ultimo valor de cada uma para que a segunda a
   responder nao apague o que a primeira ja tinha trazido. */
var ULT_PORTIPO = {}, ULT_ABAST = 0;

function desenharTipos(porTipo, totalAbast){
  if(porTipo != null)    ULT_PORTIPO = porTipo;
  if(totalAbast != null) ULT_ABAST   = totalAbast;

  var labels=[], valores=[], cores=[];
  var paleta={1:'#BA7517',2:'#185FA5',3:'#1D9E75',4:'#A32D2D',5:'#6B4C9A',6:'#888780'};
  Object.keys(TIPOS_MANUT).forEach(function(k){
    if(ULT_PORTIPO[k]){ labels.push(TIPOS_MANUT[k].nome); valores.push(ULT_PORTIPO[k]); cores.push(paleta[k]); }
  });
  // fatia do abastecimento (total pago no periodo)
  if(ULT_ABAST > 0){ labels.push('Abastecimento'); valores.push(ULT_ABAST); cores.push('#0F6E56'); }

  if(chTipo) chTipo.destroy();
  var ctx=document.getElementById('cTipoManut');
  if(!labels.length){ if(ctx.getContext){ctx.getContext('2d').clearRect(0,0,ctx.width,ctx.height);} return; }
  chTipo = new Chart(ctx, {
    type:'doughnut',
    data:{ labels:labels, datasets:[{ data:valores, backgroundColor:cores, borderWidth:2, borderColor:'#fff' }] },
    options:{ responsive:true, maintainAspectRatio:false,
      plugins:{ legend:{ position:'right', labels:{ font:{size:11}, boxWidth:12 } },
        tooltip:{ callbacks:{ label:function(c){ return c.label+': '+brl(c.raw); } } } } }
  });
}

function desenharMensal(dados){
  var labels = dados.map(function(r){ return r.MES; });
  var manut  = dados.map(function(r){ return parseFloat(r.MANUT)||0; });
  var multa  = dados.map(function(r){ return parseFloat(r.MULTA)||0; });
  var abast  = dados.map(function(r){ return parseFloat(r.ABAST)||0; });
  if(chMensal) chMensal.destroy();
  chMensal = new Chart(document.getElementById('cMensal'), {
    type:'bar',
    data:{ labels:labels, datasets:[
      { label:'Manutencoes',   data:manut, backgroundColor:'#1D9E75' },
      { label:'Multas',        data:multa, backgroundColor:'#A32D2D' },
      { label:'Abastecimento', data:abast, backgroundColor:'#BA7517' }
    ]},
    options:{ responsive:true, maintainAspectRatio:false,
      plugins:{ legend:{ labels:{ font:{size:11}, boxWidth:12 } },
        tooltip:{ callbacks:{ label:function(c){ return c.dataset.label+': '+brl(c.raw); } } } },
      scales:{ y:{ beginAtZero:true, ticks:{ callback:function(v){ return 'R$ '+v.toLocaleString('pt-BR'); }, font:{size:10} } },
               x:{ ticks:{ font:{size:10} } } } }
  });
}

/* ALERTAS: compara a km prevista de cada manutencao com a maior km ja
   registrada para aquele veiculo. Se a km prevista - km atual <= AVISO, alerta. */
function carregarAlertas(){
  var box = document.getElementById('alertBox');
  box.innerHTML = '<div class="loading">Carregando alertas...</div>';

  var pendentes = 2, todos = [], erro = null;

  function concluir(){
    if(--pendentes > 0) return;
    if(erro){
      box.innerHTML='<div class="alert-row"><div class="alert-ic crit">&#x26A0;&#xFE0F;</div>'+
        '<div class="alert-tx"><div class="at-main">Erro ao carregar alertas</div>'+
        '<div class="at-sub">'+esc(erro)+'</div></div></div>';
      return;
    }
    // ordena por nivel (0=vencido ... 3=aviso) e, dentro do nivel, pelo mais proximo
    todos.sort(function(a,b){
      if(a.nivel !== b.nivel) return a.nivel - b.nivel;
      return a.restante - b.restante;
    });
    document.getElementById('alertCount').textContent = todos.length ? (todos.length+' alerta(s)') : '';
    if(!todos.length){
      box.innerHTML='<div class="alert-row"><div class="alert-ic ok">&#x2705;</div>'+
        '<div class="alert-tx"><div class="at-main">Nenhum alerta no momento</div>'+
        '<div class="at-sub">Nenhuma manutencao ou tacografo proximo do vencimento.</div></div></div>';
      return;
    }
    box.innerHTML = todos.map(function(a){
      return '<div class="alert-row">'+
        '<div class="alert-ic '+a.cls+'">'+a.ic+'</div>'+
        '<div class="alert-tx">'+
          '<div class="at-main">'+
            '<span class="at-tag '+a.cls+'">'+a.tag+'</span> '+
            esc(a.veic)+' &middot; '+esc(a.tipo)+
          '</div>'+
          '<div class="at-sub">'+a.sub+'</div>'+
        '</div>'+
        '<div class="alert-km '+a.cls+'">'+a.msg+'</div>'+
      '</div>';
    }).join('');
  }

  /* ---- classificacao comum as duas origens ---- */
  function faixa(restante, f1, f2, f3){
    if(restante < 0)   return { nivel:0, cls:'crit', ic:'&#x1F534;', tag:'VENCIDO' };
    if(restante <= f3) return { nivel:1, cls:'att',  ic:'&#x1F7E0;', tag:'ATENCAO' };
    if(restante <= f2) return { nivel:2, cls:'warn', ic:'&#x1F7E1;', tag:'AVISO'   };
    return               { nivel:3, cls:'info', ic:'&#x1F535;', tag:'AVISO'   };
  }

  /* ================= 1) MANUTENCAO POR QUILOMETRAGEM ================= */
  // Km atual do veiculo = maior KMFIN informado pelos motoristas no checklist
  // (AD_CHECKLIST.CODVEIC = AD_MANUTVEIC.TGFVEIC). Para cada veiculo + tipo de
  // servico consideramos apenas a manutencao mais recente, que e a que define
  // a proxima quilometragem prevista (QUILOPREV).
  var qKm =
    "SELECT M.NUMANU, M.TGFVEIC, V.PLACA, V.MARCAMODELO, M.TIPSERV, M.QUILOPREV, " +
    "  M.DTPROXMANU, M.QUILOM, " +
    "  (SELECT MAX(C.KMFIN) FROM AD_CHECKLIST C " +
    "    WHERE C.CODVEIC = M.TGFVEIC AND C.KMFIN IS NOT NULL) AS KMCHECK " +
    "FROM AD_MANUTVEIC M " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = M.TGFVEIC " +
    "WHERE M.QUILOPREV IS NOT NULL AND M.QUILOPREV > 0 " +
    "  AND M.NUMANU = (SELECT MAX(M3.NUMANU) FROM AD_MANUTVEIC M3 " +
    "                  WHERE M3.TGFVEIC = M.TGFVEIC AND M3.TIPSERV = M.TIPSERV) " +
    "ORDER BY M.TGFVEIC, M.TIPSERV";

  executeQuery(qKm, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    dados.forEach(function(r){
      var kmCheck = parseFloat(r.KMCHECK);
      if(isNaN(kmCheck) || kmCheck <= 0) return;      // sem checklist nao da para comparar
      var kmPrev = parseFloat(r.QUILOPREV)||0;
      var faltam = kmPrev - kmCheck;
      if(faltam > ALERTA_KM_1) return;                 // ainda longe
      var f = faixa(faltam, ALERTA_KM_1, ALERTA_KM_2, ALERTA_KM_3);
      todos.push({
        nivel:f.nivel, cls:f.cls, ic:f.ic, tag:f.tag, restante:faltam,
        veic: (r.PLACA||('#'+r.TGFVEIC))+(r.MARCAMODELO?' ('+r.MARCAMODELO+')':''),
        tipo: TIPOS_MANUT[parseInt(r.TIPSERV)]?TIPOS_MANUT[parseInt(r.TIPSERV)].nome:'-',
        sub: 'Km do checklist: '+num(kmCheck)+' / prevista: '+num(kmPrev)+
             (r.DTPROXMANU?' &middot; data prevista: '+fmtDate(r.DTPROXMANU):''),
        msg: (faltam < 0) ? ('Venceu ha '+num(Math.abs(faltam))+' km')
                          : ('Faltam '+num(faltam)+' km')
      });
    });
    concluir();
  }, function(err){ erro = err; concluir(); });

  /* ================= 2) TACOGRAFO POR DATA ========================== */
  // Considera o registro mais recente de cada veiculo e compara a data de
  // vencimento (DTVENC) com a data de hoje.
  var qTaco =
    "SELECT T.NROREGISTRO, T.CODVEIC, V.PLACA, V.MARCAMODELO, T.DTVENC " +
    "FROM AD_TACOGRAFO T " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = T.CODVEIC " +
    "WHERE T.DTVENC IS NOT NULL " +
    "  AND T.NROREGISTRO = (SELECT MAX(T2.NROREGISTRO) FROM AD_TACOGRAFO T2 " +
    "                       WHERE T2.CODVEIC = T.CODVEIC) " +
    "ORDER BY T.DTVENC";

  executeQuery(qTaco, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    dados.forEach(function(r){
      var dias = diasAte(r.DTVENC);
      if(dias === null || dias > ALERTA_TACO_1) return;   // ainda longe
      var f = faixa(dias, ALERTA_TACO_1, ALERTA_TACO_2, ALERTA_TACO_3);
      todos.push({
        nivel:f.nivel, cls:f.cls, ic:f.ic, tag:f.tag, restante:dias,
        veic: (r.PLACA||('#'+r.CODVEIC))+(r.MARCAMODELO?' ('+r.MARCAMODELO+')':''),
        tipo: 'Tacografo',
        sub: 'Vencimento da afericao: '+fmtDate(r.DTVENC),
        msg: (dias < 0) ? ('Venceu ha '+num(Math.abs(dias))+' dias')
                        : (dias === 0 ? 'Vence hoje' : ('Faltam '+num(dias)+' dias'))
      });
    });
    concluir();
  }, function(err){ erro = err; concluir(); });
}

/* ==================================================================== */
/* RESUMO DE CHECKLIST - itens marcados como RUIM (valor 2)             */
/* ==================================================================== */
var ITENS_CHECKLIST = {
  "DOCVEIC"     : "Documento do Veiculo",
  "EPC"         : "EPC's",
  "EPI"         : "EPI's",
  "BATERIA"     : "Bateria",
  "CAIXAMAR"    : "Caixa de marchas",
  "CAMBIO"      : "Cambio",
  "CANODESC"    : "Cano de descarga",
  "EMBREAGEM"   : "Embreagem",
  "NIVAGUA"     : "Nivel Agua",
  "NIVOLEO"     : "Nivel Oleo",
  "LIMPARBAR"   : "Limpador para-barro",
  "LIMPARBRISA" : "Limpador para-brisa",
  "VIDRORETRO"  : "Vidro Retrovisor",
  "VIDRODAPORT" : "Vidros das portas",
  "ALINHADIRE"  : "Alinhamento direcao",
  "BALANCEA"    : "Balanceamento",
  "ESTEPE"      : "Estepe",
  "FREIOS"      : "Freios",
  "PNEUS"       : "Pneus",
  "RODAS"       : "Rodas",
  "FAROIS"      : "Farois",
  "FAROLETE"    : "Farolete",
  "LANTRASE"    : "Lanterna Traseira",
  "LUZRE"       : "Luz de Re",
  "LUZBAU"      : "Luzes de Bau",
  "SETADIAN"    : "Seta Dianteira",
  "SETATRAS"    : "Seta Traseira",
  "LATARIA"     : "Lataria",
  "LIMPEZA"     : "Limpeza",
  "PAINDEINSTR" : "Painel de Instrumentos",
  "ARCONDI"     : "Ar condicionado",
  "SISTEMAGUA"  : "Sistema a agua",
  "SISTEMAR"    : "Sistema a ar",
  "BUZINA"      : "Buzina",
  "CHAVRODA"     : "Chave de Roda",
  "CINTSEGU"    : "Cintos de Seguranca",
  "EXTINCED"    : "Extintores de Incendio",
  "FAIXAREFLET" : "Faixa Refletiva",
  "MACACO"      : "Macaco",
  "TRIANGULO"   : "Triangulo"
};

function carregarChecklistRuim(){
  var box = document.getElementById('checkBox');
  box.innerHTML = '<div class="loading">Carregando checklists...</div>';

  var campos = Object.keys(ITENS_CHECKLIST);
  var listaSel = campos.map(function(c){ return "C." + c; }).join(", ");
  // "2 IN (campo1, campo2, ...)" traz so os checklists com algum item Ruim
  var q =
    "SELECT * FROM ( " +
    "  SELECT C.NUCHECK, C.CODVEIC, V.PLACA, V.MARCAMODELO, C.DATA, " +
    "         P.NOMEPARC AS NOMEMOTORISTA, " +
    "         " + TXT("C.OBSGERAL") + " AS OBS, " + listaSel + " " +
    "  FROM AD_CHECKLIST C " +
    "  LEFT JOIN TGFVEI V ON V.CODVEICULO = C.CODVEIC " +
    "  LEFT JOIN TGFPAR P ON P.CODPARC = C.MOTORISTA " +
    "  WHERE 2 IN (" + listaSel + ") " +
    (TRATADO_ATIVO ? ("  AND NVL(C." + CAMPO_CHECK_TRATADO + ",0) <> 1 ") : "") +
    "  ORDER BY C.DATA DESC " +
    ") WHERE ROWNUM <= 50";

  executeQuery(q, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }

    document.getElementById('checkCount').textContent =
      dados.length ? (dados.length + ' checklist(s)') : '';

    if(!dados.length){
      box.innerHTML = '<div class="alert-row"><div class="alert-ic ok">&#x2705;</div>'+
        '<div class="alert-tx"><div class="at-main">Nenhum item ruim nos checklists</div>'+
        '<div class="at-sub">Nenhum motorista apontou problema nos veiculos.</div></div></div>';
      return;
    }

    box.innerHTML = dados.map(function(r){
      // junta os itens que vieram marcados como Ruim (valor 2)
      var ruins = [];
      campos.forEach(function(c){
        if(String(r[c]) === '2') ruins.push(ITENS_CHECKLIST[c]);
      });
      var veic = (r.PLACA||('#'+r.CODVEIC)) + (r.MARCAMODELO?' ('+r.MARCAMODELO+')':'');
      var placa = String(r.PLACA||'').replace(/'/g,"");
      var modelo = String(r.MARCAMODELO||'').replace(/'/g,"");

      var tags = ruins.map(function(n){
        return '<span class="badge b-corr" style="margin:2px 3px 2px 0;">'+esc(n)+'</span>';
      }).join('');

      return '<div class="alert-row" style="align-items:flex-start;">'+
        '<div class="alert-ic crit">&#x1F527;</div>'+
        '<div class="alert-tx">'+
          '<div class="at-main">'+esc(veic)+
            ' <span style="font-weight:400;color:var(--text3);font-size:11px;">&middot; '+
            fmtDate(r.DATA)+(r.NOMEMOTORISTA?' &middot; '+esc(r.NOMEMOTORISTA):'')+
            ' &middot; check '+esc(r.NUCHECK)+'</span></div>'+
          '<div style="margin:5px 0 3px;">'+tags+'</div>'+
          (r.OBS ? '<div class="at-sub" style="font-style:italic;">&#x1F4AC; '+esc(r.OBS)+'</div>' : '')+
        '</div>'+
        '<div style="flex-shrink:0;display:flex;gap:6px;align-items:center;">'+
          '<button class="btn-mini" onclick="novaManutDoChecklist('+r.CODVEIC+',\''+esc(placa)+'\',\''+esc(modelo)+'\')" '+
            'title="Abrir nova manutencao com este veiculo">&#x1F527; Abrir manutencao</button>'+
          '<button class="btn-ok" onclick="marcarChecklistRealizado(\''+esc(String(r.NUCHECK))+'\')" '+
            'title="Marcar como realizado (some deste painel)">&#x2714; Realizado</button>'+
        '</div>'+
      '</div>';
    }).join('');

  }, function(err){
    box.innerHTML = '<div class="alert-row"><div class="alert-ic crit">&#x26A0;&#xFE0F;</div>'+
      '<div class="alert-tx"><div class="at-main">Erro ao carregar checklists</div>'+
      '<div class="at-sub">'+esc(err)+'</div></div></div>';
  });
}

/* Abre a aba Manutencoes em "Nova Manutencao" com o veiculo ja preenchido. */
function novaManutDoChecklist(codVeic, placa, modelo){
  var nav = document.querySelector('.mainnav .navitem[data-page="manut"]');
  if(nav) irPara('manut', nav);
  novoManut();
  if(codVeic) selVeiculo('m', codVeic, placa || ('#'+codVeic), modelo || '');
  toast("Veiculo carregado. Complete os dados da manutencao.", "ok");
  window.scrollTo({top:0, behavior:'smooth'});
}

/* ==================================================================== */
/* BAIXA RAPIDA DO "PENDENTE" (botao de check nas grids)                 */
/* Limpa o campo PENDENTE do registro (UPDATE com a PK no bloco pk).      */
/* ==================================================================== */
function marcarManutOK(numanu){
  var r = MANUT_ALL.filter(function(x){ return String(x.NUMANU)===String(numanu); })[0];
  if(!r) return;
  if(!r.PENDENTE){ toast("Manutencao #"+numanu+" ja esta OK.", ""); return; }
  salvarRegistro(ENT_MANUT, "NUMANU", { NUMANU: r.NUMANU },
    { PENDENTE: '', USUALTER: CODUSU_LOGADO }, function(){
      toast("Manutencao #"+numanu+" marcada como concluida!", "ok");
      carregarManutencoes();
      carregarPendencias();
    }, function(err){ toast("Erro: "+err, "err"); });
}

function marcarMultaOK(numulta){
  var r = MULTA_ALL.filter(function(x){ return String(x.NUMULTA)===String(numulta); })[0];
  if(!r) return;
  if(!r.PENDENTE){ toast("Multa #"+numulta+" ja esta OK.", ""); return; }
  salvarRegistro(ENT_MULTA, "NUMULTA", { NUMULTA: r.NUMULTA },
    { PENDENTE: '', USUALTER: CODUSU_LOGADO }, function(){
      toast("Multa #"+numulta+" marcada como tratada!", "ok");
      carregarMultas();
      carregarPendencias();
    }, function(err){ toast("Erro: "+err, "err"); });
}

/* ==================================================================== */
/* EXCLUIR REGISTRO (DatasetSP.removeRecord) com confirmacao em popup    */
/* ==================================================================== */
var DEL_CFG = {
  manut: { ent:ENT_MANUT, pk:'NUMANU',      nome:'a manutencao', lista:function(){ return MANUT_ALL; },
           recarrega:function(){ carregarManutencoes(); carregarPendencias(); },
           det:function(r){ return '#'+r.NUMANU+' - '+r.VEICULO+' - '+fmtDate(r.DTMAN)+' - '+brl(r.VLRGASTO); } },
  multa: { ent:ENT_MULTA, pk:'NUMULTA',     nome:'a multa',      lista:function(){ return MULTA_ALL; },
           recarrega:function(){ carregarMultas(); carregarPendencias(); },
           det:function(r){ return '#'+r.NUMULTA+' - '+r.VEICULO+' - '+fmtDate(r.DTMULTA)+' - '+brl(r.VALOR); } },
  taco:  { ent:ENT_TACO,  pk:'NROREGISTRO', nome:'o registro de tacografo', lista:function(){ return TACO_ALL; },
           recarrega:function(){ carregarTacografos(); carregarAlertas(); },
           det:function(r){ return '#'+r.NROREGISTRO+' - '+r.VEICULO+' - venc. '+fmtDate(r.DTVENC); } },
  abast: { ent:ENT_ABAST, pk:'NROREG',      nome:'o abastecimento', lista:function(){ return ABAST_ALL; },
           recarrega:function(){ carregarAbastecimentos(); },
           det:function(r){ return '#'+r.NROREG+' - '+r.VEICULO+' - '+fmtDate(r.DTABAST)+' - '+brl(r.VLRABAST); } }
};
var delCtx = null;

function pedirExclusao(tipo, id){
  var cfg = DEL_CFG[tipo]; if(!cfg) return;
  var r = cfg.lista().filter(function(x){ return String(x[cfg.pk])===String(id); })[0];
  if(!r){ toast("Registro nao encontrado na lista. Atualize e tente novamente.", "err"); return; }
  delCtx = { tipo:tipo, id:id };
  document.getElementById('delTxt').innerHTML = 'Deseja realmente excluir <b>' + cfg.nome + ' #' + esc(id) + '</b>?';
  document.getElementById('delDet').textContent = cfg.det(r);
  var b = document.getElementById('btnConfirmaDel'); b.disabled = false; b.textContent = 'Sim, excluir';
  document.getElementById('delOverlay').style.display = 'flex';
}

function fecharExclusao(){
  document.getElementById('delOverlay').style.display = 'none';
  delCtx = null;
}

function confirmarExclusao(){
  if(!delCtx) return;
  var cfg = DEL_CFG[delCtx.tipo], id = delCtx.id;
  var b = document.getElementById('btnConfirmaDel'); b.disabled = true; b.textContent = 'Excluindo...';

  var pkS = {}; pkS[cfg.pk] = String(id);
  var pkN = {}; pkN[cfg.pk] = Number(id);

  /* O formato do removeRecord varia entre versoes do Sankhya; tenta em sequencia
     ate um funcionar. Cada tentativa e registrada no console (F12) com [EXCLUIR]. */
  var tentativas = [
    { svc:"DatasetSP.removeRecord", body:{ entityName:cfg.ent, standAlone:false, pk:pkS } },
    { svc:"DatasetSP.removeRecord", body:{ entityName:cfg.ent, standAlone:false, pk:pkN } },
    { svc:"DatasetSP.removeRecord", body:{ entityName:cfg.ent, standAlone:false, pks:[pkS] } },
    { svc:"DatasetSP.removeRecord", body:{ entityName:cfg.ent, standAlone:false, records:[{ pk:pkS }] } },
    { svc:"CRUDServiceProvider.removeRecord", body:{ entityName:cfg.ent, pk:pkS } },
    { svc:"CRUDServiceProvider.removeRecord", body:{ entity:{ entityName:cfg.ent, pk:pkS } } }
  ];
  var ultimoErro = '';

  function falhou(){
    b.disabled = false; b.textContent = 'Sim, excluir';
    toast("Erro ao excluir: " + (ultimoErro || "sem retorno do servidor") + " (detalhes no console F12)", "err");
  }

  function tentar(i){
    if(i >= tentativas.length){ falhou(); return; }
    var t = tentativas[i];
    var payload = { serviceName:t.svc, requestBody:t.body };
    fetch("service.sbr?serviceName="+t.svc+"&outputType=json", {
      method:"POST", credentials:"same-origin",
      headers:{ "Content-Type":"application/json" },
      body: JSON.stringify(payload)
    })
    .then(function(r){ return r.text(); })
    .then(function(txt){
      var res = null; try{ res = JSON.parse(txt); }catch(e){}
      try{ console.log("[EXCLUIR] tentativa "+(i+1)+" ->", JSON.stringify(payload), "=>", txt); }catch(e){}
      if(res && String(res.status) === "1"){
        fecharExclusao();
        toast("Registro #"+id+" excluido!", "ok");
        cfg.recarrega();
      } else {
        var msg = (res && res.statusMessage) ? res.statusMessage : txt;
        // mensagem de negocio real (trigger/permissao/vinculo) => para aqui, nao adianta tentar outro formato
        if(msg && !/sem mensagem de erro/i.test(msg) && !/servico|service|parametro|requestBody|nullpointer|invalid|inval/i.test(msg)){
          ultimoErro = msg; falhou(); return;
        }
        ultimoErro = msg;
        tentar(i+1);
      }
    })
    .catch(function(e){
      try{ console.log("[EXCLUIR] tentativa "+(i+1)+" falhou:", e); }catch(er){}
      ultimoErro = e.message || String(e);
      tentar(i+1);
    });
  }
  tentar(0);
}

document.addEventListener('keydown', function(ev){
  if(ev.key === 'Escape' && document.getElementById('delOverlay').style.display !== 'none') fecharExclusao();
});

/* Marca o checklist como resolvido -> some do Resumo de Checklist. */
function marcarChecklistRealizado(nucheck){
  if(!TRATADO_ATIVO){
    toast("Crie o campo " + CAMPO_CHECK_TRATADO + " na AD_CHECKLIST para usar esta acao.", "err");
    return;
  }
  var dados = {};
  dados[CAMPO_CHECK_TRATADO] = 1;
  salvarRegistro(ENT_CHECK, "NUCHECK", { NUCHECK: String(nucheck) }, dados, function(){
    toast("Checklist " + nucheck + " marcado como realizado!", "ok");
    carregarChecklistRuim();
  }, function(err){ toast("Erro ao marcar: " + err, "err"); });
}

/* ==================================================================== */
/* PENDENCIAS (Manutencoes e Multas com PENDENTE = 1)                    */
/* ==================================================================== */
function carregarPendencias(){
  // ---- manutencoes pendentes ----
  var qM =
    "SELECT M.NUMANU, M.TGFVEIC, V.PLACA, V.MARCAMODELO, M.TIPSERV, M.DTMAN, " +
    "  " + TXT("M.DESCSERV",120) + " AS DESCSERV, M.VLRGASTO " +
    "FROM AD_MANUTVEIC M " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = M.TGFVEIC " +
    "WHERE M.PENDENTE = 1 " +
    "ORDER BY M.DTMAN DESC, M.NUMANU DESC";
  executeQuery(qM, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    var box = document.getElementById('pendManutBox');
    document.getElementById('pendManutCount').textContent =
      dados.length ? (dados.length + ' pendente(s)') : '';
    if(!dados.length){
      box.innerHTML = '<div class="alert-row"><div class="alert-ic ok">&#x2705;</div>'+
        '<div class="alert-tx"><div class="at-main">Nenhuma manutencao pendente</div>'+
        '<div class="at-sub">Todos os servicos lancados estao concluidos.</div></div></div>';
      return;
    }
    box.innerHTML = dados.map(function(r){
      var tipo = TIPOS_MANUT[parseInt(r.TIPSERV)] ? TIPOS_MANUT[parseInt(r.TIPSERV)].nome : '-';
      var veic = (r.PLACA||('#'+r.TGFVEIC)) + (r.MARCAMODELO?' ('+r.MARCAMODELO+')':'');
      return '<div class="alert-row">'+
        '<div class="alert-ic warn">&#x23F3;</div>'+
        '<div class="alert-tx">'+
          '<div class="at-main">'+esc(veic)+' &middot; '+esc(tipo)+'</div>'+
          '<div class="at-sub">#'+esc(r.NUMANU)+' &middot; '+fmtDate(r.DTMAN)+
            (r.DESCSERV? ' &middot; '+esc(String(r.DESCSERV).substring(0,40)) : '')+'</div>'+
        '</div>'+
        '<div class="alert-km warn">'+brl(r.VLRGASTO)+'</div>'+
      '</div>';
    }).join('');
  }, function(err){
    document.getElementById('pendManutBox').innerHTML =
      '<div class="alert-row"><div class="alert-ic crit">&#x26A0;&#xFE0F;</div>'+
      '<div class="alert-tx"><div class="at-main">Erro</div><div class="at-sub">'+esc(err)+'</div></div></div>';
  });

  // ---- multas pendentes ----
  var qU =
    "SELECT M.NUMULTA, M.CODVEIC, V.PLACA, V.MARCAMODELO, M.DTMULTA, " +
    "  M.TIPOINFRA, M.VALOR " +
    "FROM AD_MULTASVEIC M " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = M.CODVEIC " +
    "WHERE M.PENDENTE = 1 " +
    "ORDER BY M.DTMULTA DESC, M.NUMULTA DESC";
  executeQuery(qU, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    var box = document.getElementById('pendMultaBox');
    document.getElementById('pendMultaCount').textContent =
      dados.length ? (dados.length + ' pendente(s)') : '';
    if(!dados.length){
      box.innerHTML = '<div class="alert-row"><div class="alert-ic ok">&#x2705;</div>'+
        '<div class="alert-tx"><div class="at-main">Nenhuma multa pendente</div>'+
        '<div class="at-sub">Todas as multas lancadas estao tratadas.</div></div></div>';
      return;
    }
    box.innerHTML = dados.map(function(r){
      var veic = (r.PLACA||('#'+r.CODVEIC)) + (r.MARCAMODELO?' ('+r.MARCAMODELO+')':'');
      return '<div class="alert-row">'+
        '<div class="alert-ic warn">&#x23F3;</div>'+
        '<div class="alert-tx">'+
          '<div class="at-main">'+esc(veic)+'</div>'+
          '<div class="at-sub">#'+esc(r.NUMULTA)+' &middot; '+fmtDate(r.DTMULTA)+
            (r.TIPOINFRA? ' &middot; '+esc(TIPOS_INFRACAO[parseInt(r.TIPOINFRA)]||r.TIPOINFRA) : '')+'</div>'+
        '</div>'+
        '<div class="alert-km warn">'+brl(r.VALOR)+'</div>'+
      '</div>';
    }).join('');
  }, function(err){
    document.getElementById('pendMultaBox').innerHTML =
      '<div class="alert-row"><div class="alert-ic crit">&#x26A0;&#xFE0F;</div>'+
      '<div class="alert-tx"><div class="at-main">Erro</div><div class="at-sub">'+esc(err)+'</div></div></div>';
  });
}

/* ==================================================================== */
/* TACOGRAFO                                                             */
/* ==================================================================== */
var TACO_ALL = [], TACO_FIL = [], tacoSortC = 'DIAS', tacoSortD = 1;
var tacoEditId = null;

function novoTaco(){ limparFormTaco(); subModo('taco','cadastrar'); }

function limparFormTaco(){
  tacoEditId = null;
  document.getElementById('tcVenc').value = '';
  limpaSelVeic('tc');
  document.querySelector('#taco-cadastrar .form-head h3').textContent = 'Novo Registro de Tacografo';
  document.getElementById('taco-btn-cadastrar').innerHTML = '&#x2795; Novo Registro';
}

/* Dias entre hoje e a data de vencimento (negativo = vencido). */
function diasAte(dataVenc){
  var iso = paraInputDate(dataVenc);
  if(!iso) return null;
  var p = iso.split('-');
  var venc = new Date(parseInt(p[0]), parseInt(p[1])-1, parseInt(p[2]));
  var hoje = new Date(); hoje.setHours(0,0,0,0);
  return Math.round((venc - hoje) / 86400000);
}

function salvarTacografo(){
  var codVeic = document.getElementById('tcVeic').value;
  var venc    = document.getElementById('tcVenc').value;
  if(!codVeic){ toast("Selecione o veiculo.", "err"); return; }
  if(!venc){    toast("Informe a data de vencimento.", "err"); return; }

  var btn = document.getElementById('btnSalvarTaco');
  btn.disabled = true; btn.innerHTML = 'Salvando...';

  var editando = (tacoEditId != null);
  var reg = { CODVEIC: codVeic, DTVENC: dataBR(venc) };
  if(!editando) reg.DTREGISTRO = dataBR(new Date().toISOString().split('T')[0]);
  var pkObj = editando ? { NROREGISTRO: tacoEditId } : null;

  salvarRegistro(ENT_TACO, "NROREGISTRO", pkObj, reg, function(){
    btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Tacografo';
    toast("Tacografo " + (editando?("#"+tacoEditId+" atualizado"):"salvo") + " com sucesso!", "ok");
    limparFormTaco();
    subModo('taco','consultar');
    carregarTacografos();
    carregarAlertas();          // reflete no painel na hora
  }, function(err){
    btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Tacografo';
    toast("Erro ao salvar: " + err, "err");
  });
}

function editarTaco(nro){
  var r = TACO_ALL.filter(function(x){ return String(x.NROREGISTRO)===String(nro); })[0];
  if(!r) return;
  tacoEditId = r.NROREGISTRO;
  document.getElementById('tcVenc').value = paraInputDate(r.DTVENC);
  if(r.CODVEIC) selVeiculo('tc', r.CODVEIC, r.PLACA||('#'+r.CODVEIC), r.MARCAMODELO||'');
  else limpaSelVeic('tc');
  document.querySelector('#taco-cadastrar .form-head h3').textContent = 'Editar Tacografo #' + r.NROREGISTRO;
  document.getElementById('taco-btn-cadastrar').innerHTML = '&#x270F;&#xFE0F; Editando #' + r.NROREGISTRO;
  subModo('taco','cadastrar');
  window.scrollTo({top:0, behavior:'smooth'});
}

/* Traz o registro mais recente de cada veiculo (maior NROREGISTRO). */
function carregarTacografos(){
  var body = document.getElementById('tacoBody');
  body.innerHTML = '<tr><td colspan="7" class="loading">Carregando...</td></tr>';
  var q =
    "SELECT T.NROREGISTRO, T.CODVEIC, V.PLACA, V.MARCAMODELO, T.DTVENC, T.DTREGISTRO " +
    "FROM AD_TACOGRAFO T " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = T.CODVEIC " +
    "WHERE T.NROREGISTRO = (SELECT MAX(T2.NROREGISTRO) FROM AD_TACOGRAFO T2 " +
    "                       WHERE T2.CODVEIC = T.CODVEIC) " +
    "ORDER BY T.DTVENC";
  executeQuery(q, [], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    TACO_ALL = dados.map(function(r){
      var dias = diasAte(r.DTVENC);
      var sit;
      if(dias === null)                 sit = '-';
      else if(dias < 0)                 sit = 'Vencido';
      else if(dias <= ALERTA_TACO_3)    sit = 'Atencao';
      else if(dias <= ALERTA_TACO_1)    sit = 'Vence em breve';
      else                              sit = 'Em dia';
      return {
        NROREGISTRO: r.NROREGISTRO,
        CODVEIC: r.CODVEIC, PLACA: r.PLACA||'', MARCAMODELO: r.MARCAMODELO||'',
        VEICULO: (r.PLACA||('#'+r.CODVEIC)) + (r.MARCAMODELO?' ('+r.MARCAMODELO+')':''),
        DTVENC: r.DTVENC, DTREGISTRO: r.DTREGISTRO,
        DIAS: (dias===null?9999:dias), SITUACAO: sit
      };
    });
    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
    renderTacos();
  }, function(err){
    body.innerHTML = '<tr><td colspan="7" class="loading">Erro: '+esc(err)+'</td></tr>';
  });
}

function renderTacos(){
  var termo = (document.getElementById('tacoSrch').value||'').toLowerCase();
  var sit   = document.getElementById('tacoSit').value;
  TACO_FIL = TACO_ALL.filter(function(r){
    if(sit==='venc' && r.DIAS >= 0) return false;
    if(sit==='prox' && !(r.DIAS >= 0 && r.DIAS <= ALERTA_TACO_1)) return false;
    if(sit==='ok'   && !(r.DIAS > ALERTA_TACO_1)) return false;
    if(!termo) return true;
    return (r.VEICULO+' '+r.SITUACAO).toLowerCase().indexOf(termo) >= 0;
  });
  TACO_FIL.sort(function(a,b){
    var x=a[tacoSortC], y=b[tacoSortC];
    if(tacoSortC==='DTVENC'||tacoSortC==='DTREGISTRO'){ x=new Date(x)||0; y=new Date(y)||0; }
    if(typeof x==='string'){ x=x.toLowerCase(); y=(y||'').toLowerCase(); }
    return (x>y?1:x<y?-1:0)*tacoSortD;
  });

  var body = document.getElementById('tacoBody');
  document.getElementById('tacoCount').textContent = TACO_FIL.length + ' veiculo(s)';
  if(!TACO_FIL.length){
    body.innerHTML = '<tr><td colspan="7" class="no-data">Nenhum tacografo cadastrado.</td></tr>';
    return;
  }
  body.innerHTML = TACO_FIL.map(function(r){
    var cls, txt;
    if(r.DIAS === 9999)              { cls='b-out';  txt='-'; }
    else if(r.DIAS < 0)              { cls='b-corr'; txt='Vencido'; }
    else if(r.DIAS <= ALERTA_TACO_3) { cls='b-oleo'; txt='Atencao'; }
    else if(r.DIAS <= ALERTA_TACO_2) { cls='b-oleo'; txt='Vence em breve'; }
    else if(r.DIAS <= ALERTA_TACO_1) { cls='b-rev';  txt='Vence em breve'; }
    else                             { cls='b-sim';  txt='Em dia'; }
    var diasTxt = (r.DIAS===9999) ? '-' :
                  (r.DIAS < 0 ? ('vencido ha '+num(Math.abs(r.DIAS))+'d') : (num(r.DIAS)+' dias'));
    return '<tr class="row-click" ondblclick="editarTaco('+r.NROREGISTRO+')">'+
      '<td>'+esc(r.NROREGISTRO)+'</td>'+
      '<td>'+esc(r.VEICULO)+'</td>'+
      '<td>'+fmtDate(r.DTVENC)+'</td>'+
      '<td style="text-align:right">'+diasTxt+'</td>'+
      '<td><span class="badge '+cls+'">'+txt+'</span></td>'+
      '<td>'+fmtDate(r.DTREGISTRO)+'</td>'+
      '<td style="text-align:center;white-space:nowrap"><button class="btn-edit" onclick="editarTaco('+r.NROREGISTRO+')" title="Editar">&#x270F;&#xFE0F;</button> '+
        '<button class="btn-anexo" onclick="abrirAnexos(ENT_TACO,'+r.NROREGISTRO+',\''+esc(r.PLACA||('#'+r.CODVEIC))+'\')" title="Anexos / comprovantes">&#x1F4CE;</button> '+
        '<button class="btn-del" onclick="pedirExclusao(\'taco\','+r.NROREGISTRO+')" title="Excluir">&#x1F5D1;&#xFE0F;</button></td>'+
    '</tr>';
  }).join('');
}

function srtTaco(c){ if(tacoSortC===c) tacoSortD*=-1; else { tacoSortC=c; tacoSortD=1; } renderTacos(); }

function exportarTacosCSV(){
  if(!TACO_FIL.length){ toast("Nada para exportar.", "err"); return; }
  var SEP=';';
  var head=['N Registro','Veiculo','Vencimento','Dias restantes','Situacao','Dt Registro'];
  var linhas = TACO_FIL.map(function(r){
    return [r.NROREGISTRO, r.VEICULO, fmtDate(r.DTVENC), (r.DIAS===9999?'':r.DIAS), r.SITUACAO, fmtDate(r.DTREGISTRO)]
           .map(function(c){ return '"'+String(c==null?'':c).replace(/"/g,'""')+'"'; }).join(SEP);
  });
  baixarCSV("sep=;\r\n"+head.join(SEP)+"\r\n"+linhas.join("\r\n"), "tacografos.csv");
}

/* ==================================================================== */
/* ABASTECIMENTO                                                         */
/* ==================================================================== */
var ABAST_ALL = [], ABAST_FIL = [], abastSortC = 'DTABAST', abastSortD = -1;
var abastEditId = null;

function novoAbast(){ limparFormAbast(); subModo('abast','cadastrar'); }

function limparFormAbast(){
  abastEditId = null;
  ['abData','abTipo','abVlr','abVlrDesc'].forEach(function(id){ document.getElementById(id).value=''; });
  limpaSelVeic('ab'); limpaSelParc('abMot');
  document.querySelector('#abast-cadastrar .form-head h3').textContent = 'Novo Abastecimento';
  document.getElementById('abast-btn-cadastrar').innerHTML = '&#x2795; Novo Abastecimento';
}

function salvarAbastecimento(){
  var codVeic = document.getElementById('abVeic').value;
  var data    = document.getElementById('abData').value;
  var tipo    = document.getElementById('abTipo').value;
  var vlr     = document.getElementById('abVlr').value;

  if(!codVeic){ toast("Selecione o veiculo.", "err"); return; }
  if(!data){    toast("Informe a data do abastecimento.", "err"); return; }
  if(!tipo){    toast("Selecione o tipo.", "err"); return; }
  if(!vlr){     toast("Informe o valor.", "err"); return; }

  var btn = document.getElementById('btnSalvarAbast');
  btn.disabled = true; btn.innerHTML = 'Salvando...';

  var editando = (abastEditId != null);
  var reg = {
    CODVEIC:  codVeic,
    DTABAST:  dataBR(data),
    TIPO:     tipo,          // lista de opcoes: 1=Agua, 2=Arla, 3=Gasolina, 4=Diesel
    VLRABAST: vlr
  };
  var vlrDesc = document.getElementById('abVlrDesc').value;
  if(vlrDesc) reg.VLRDESCON = vlrDesc;
  var mot = document.getElementById('abMot').value;
  if(mot) reg.MOTORISTA = mot;   // CODPARC do motorista (TGFPAR.MOTORISTA='S')

  var pkObj = editando ? { NROREG: abastEditId } : null;

  salvarRegistro(ENT_ABAST, "NROREG", pkObj, reg, function(){
    btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Abastecimento';
    toast("Abastecimento " + (editando?("#"+abastEditId+" atualizado"):"salvo") + " com sucesso!", "ok");
    limparFormAbast();
    subModo('abast','consultar');
    carregarAbastecimentos();
  }, function(err){
    btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar Abastecimento';
    toast("Erro ao salvar: " + err, "err");
  });
}

function editarAbast(nro){
  var r = ABAST_ALL.filter(function(x){ return String(x.NROREG)===String(nro); })[0];
  if(!r) return;
  abastEditId = r.NROREG;
  document.getElementById('abData').value    = paraInputDate(r.DTABAST);
  document.getElementById('abTipo').value    = String(r.TIPO||'');
  document.getElementById('abVlr').value     = r.VLRABAST || '';
  document.getElementById('abVlrDesc').value = r.VLRDESCON || '';
  if(r.CODVEIC) selVeiculo('ab', r.CODVEIC, r.PLACA||('#'+r.CODVEIC), r.MARCAMODELO||'');
  else limpaSelVeic('ab');
  if(r.MOTORISTA) selParceiro('abMot', r.MOTORISTA, r.NOMEMOTORISTA||('#'+r.MOTORISTA));
  else limpaSelParc('abMot');
  document.querySelector('#abast-cadastrar .form-head h3').textContent = 'Editar Abastecimento #' + r.NROREG;
  document.getElementById('abast-btn-cadastrar').innerHTML = '&#x270F;&#xFE0F; Editando #' + r.NROREG;
  subModo('abast','cadastrar');
  window.scrollTo({top:0, behavior:'smooth'});
}

function carregarAbastecimentos(){
  var ini = document.getElementById('abastFiltIni').value;
  var fin = document.getElementById('abastFiltFin').value;
  if(!ini || !fin){ toast("Informe o periodo (data inicial e final).", "err"); return; }

  document.getElementById('abastBody').innerHTML = '<tr><td colspan="8" class="loading">Buscando...</td></tr>';

  var q =
    "SELECT A.NROREG, A.CODVEIC, V.PLACA, V.MARCAMODELO, A.DTABAST, A.TIPO, " +
    "  A.VLRABAST, A.VLRDESCON, A.MOTORISTA, " +
    "  " + TXT("P.NOMEPARC",120) + " AS NOMEMOTORISTA " +
    "FROM AD_ABASTECIMENTO A " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = A.CODVEIC " +
    "LEFT JOIN TGFPAR P ON P.CODPARC = A.MOTORISTA " +
    "WHERE A.DTABAST BETWEEN ? AND ? " +
    "ORDER BY A.DTABAST DESC, A.NROREG DESC";
  var params = [{value: ini + " 00:00:00", type:"D"}, {value: fin + " 23:59:59", type:"D"}];

  executeQuery(q, params, function(res){
    var dados;
    try { dados = JSON.parse(res) || []; }
    catch(e){
      try{ console.log("[GRID ABAST] retorno que nao pode ser lido:", res); }catch(er){}
      document.getElementById('abastBody').innerHTML =
        '<tr><td colspan="8" class="loading">Erro ao ler dados. Veja o console (F12) para o retorno completo.</td></tr>';
      return;
    }
    ABAST_ALL = dados.map(function(r){
      return {
        NROREG: r.NROREG,
        CODVEIC: r.CODVEIC, PLACA: r.PLACA||'', MARCAMODELO: r.MARCAMODELO||'',
        VEICULO: (r.PLACA || ('#'+r.CODVEIC)) + (r.MARCAMODELO ? ' ('+r.MARCAMODELO+')' : ''),
        DTABAST: r.DTABAST, TIPO: parseInt(r.TIPO)||0,
        VLRABAST: parseFloat(r.VLRABAST)||0,
        VLRDESCON: parseFloat(r.VLRDESCON)||0,
        MOTORISTA: r.MOTORISTA||'',
        NOMEMOTORISTA: r.NOMEMOTORISTA || (r.MOTORISTA ? ('#'+r.MOTORISTA) : '-')
      };
    });
    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
    preencherFiltroVeicAbast();
    renderAbast();
  }, function(err){
    document.getElementById('abastBody').innerHTML='<tr><td colspan="8" class="loading">Erro: '+esc(err)+'</td></tr>';
  });
}

/* Preenche o select de veiculos com os que aparecem no periodo carregado. */
function preencherFiltroVeicAbast(){
  var sel = document.getElementById('abastFiltVeic');
  var atual = sel.value;
  var vistos = {}, lista = [];
  ABAST_ALL.forEach(function(r){
    if(r.CODVEIC == null || vistos[r.CODVEIC]) return;
    vistos[r.CODVEIC] = 1;
    lista.push({ cod:r.CODVEIC, nome:r.VEICULO });
  });
  lista.sort(function(a,b){ return a.nome.localeCompare(b.nome); });
  sel.innerHTML = '<option value="">Todos os veiculos</option>' +
    lista.map(function(v){ return '<option value="'+esc(v.cod)+'">'+esc(v.nome)+'</option>'; }).join('');
  if(atual && vistos[atual]) sel.value = atual;
}

function renderAbast(){
  var termo  = (document.getElementById('abastSrch').value||'').toLowerCase();
  var fVeic  = document.getElementById('abastFiltVeic').value;
  var fTipo  = document.getElementById('abastFiltTipo').value;
  ABAST_FIL = ABAST_ALL.filter(function(r){
    if(fVeic && String(r.CODVEIC) !== String(fVeic)) return false;
    if(fTipo && String(r.TIPO) !== String(fTipo)) return false;
    if(!termo) return true;
    var t = TIPOS_ABAST[r.TIPO] ? TIPOS_ABAST[r.TIPO].nome : '';
    return (r.VEICULO+' '+t+' '+r.NOMEMOTORISTA).toLowerCase().indexOf(termo) >= 0;
  });
  ABAST_FIL.sort(function(a,b){
    var x=a[abastSortC], y=b[abastSortC];
    if(abastSortC==='DTABAST'){ x=new Date(x)||0; y=new Date(y)||0; }
    if(typeof x==='string'){ x=x.toLowerCase(); y=(y||'').toLowerCase(); }
    return (x>y?1:x<y?-1:0)*abastSortD;
  });

  var body = document.getElementById('abastBody');
  document.getElementById('abastCount').textContent = ABAST_FIL.length + ' registro(s)';

  if(!ABAST_FIL.length){
    body.innerHTML='<tr><td colspan="8" class="no-data">Nenhum abastecimento no periodo.</td></tr>';
    document.getElementById('abastTotRow').style.display = 'none';
    return;
  }

  // total do que esta sendo exibido (respeita os filtros)
  var totVlr = 0, totDesc = 0;
  ABAST_FIL.forEach(function(r){ totVlr += r.VLRABAST; totDesc += (r.VLRDESCON || r.VLRABAST); });
  document.getElementById('abastTotVlr').textContent  = brl(totVlr);
  document.getElementById('abastTotDesc').textContent = brl(totDesc);
  document.getElementById('abastTotRow').style.display = '';

  body.innerHTML = ABAST_FIL.map(function(r){
    var t = TIPOS_ABAST[r.TIPO] || {nome:'-',cls:'b-out'};
    return '<tr class="row-click" ondblclick="editarAbast('+r.NROREG+')">'+
      '<td>'+esc(r.NROREG)+'</td>'+
      '<td>'+esc(r.VEICULO)+'</td>'+
      '<td>'+esc(r.NOMEMOTORISTA)+'</td>'+
      '<td>'+fmtDate(r.DTABAST)+'</td>'+
      '<td><span class="badge '+t.cls+'">'+esc(t.nome)+'</span></td>'+
      '<td style="text-align:right" class="val">'+brl(r.VLRABAST)+'</td>'+
      '<td style="text-align:right">'+(r.VLRDESCON?brl(r.VLRDESCON):'-')+'</td>'+
      '<td style="text-align:center;white-space:nowrap">'+
        '<button class="btn-edit" onclick="editarAbast('+r.NROREG+')" title="Editar">&#x270F;&#xFE0F;</button> '+
        '<button class="btn-anexo" onclick="abrirAnexos(ENT_ABAST,'+r.NROREG+',\''+esc(r.PLACA||('#'+r.CODVEIC))+'\')" title="Anexos / notas">&#x1F4CE;</button> '+
        '<button class="btn-del" onclick="pedirExclusao(\'abast\','+r.NROREG+')" title="Excluir">&#x1F5D1;&#xFE0F;</button>'+
      '</td>'+
    '</tr>';
  }).join('');
}

function srtAbast(c){ if(abastSortC===c) abastSortD*=-1; else { abastSortC=c; abastSortD=1; } renderAbast(); }

function exportarAbastCSV(){
  if(!ABAST_FIL.length){ toast("Nada para exportar.", "err"); return; }
  var SEP=';';
  var head=['N Registro','Veiculo','Motorista','Data','Tipo','Valor','Vlr c/ Desconto'];
  var linhas = ABAST_FIL.map(function(r){
    var t = TIPOS_ABAST[r.TIPO]?TIPOS_ABAST[r.TIPO].nome:'-';
    return [r.NROREG, r.VEICULO, r.NOMEMOTORISTA, fmtDate(r.DTABAST), t,
            String(r.VLRABAST).replace('.',','), String(r.VLRDESCON||'').replace('.',',')]
           .map(function(c){ return '"'+String(c==null?'':c).replace(/"/g,'""')+'"'; }).join(SEP);
  });
  baixarCSV("sep=;\r\n"+head.join(SEP)+"\r\n"+linhas.join("\r\n"), "abastecimentos.csv");
}

/* ==================================================================== */
/* COMPROVANTES - todos os anexos das duas tabelas (TSIANX)             */
/* ==================================================================== */
var COMP_ALL = [], COMP_FIL = [], compSortC = 'NUATTACH', compSortD = -1;

function carregarComprovantes(){
  var body = document.getElementById('compBody');
  body.innerHTML = '<tr><td colspan="8" class="loading">Carregando...</td></tr>';
  var q = "SELECT A.NUATTACH, A.NOMEINSTANCIA, A.PKREGISTRO, A.CHAVEARQUIVO, " +
          "  " + TXT("A.NOMEARQUIVO",200) + " AS NOMEARQUIVO, " +
          "  " + TXT("A.DESCRICAO",200) + " AS DESCRICAO, A.DHCAD, U.NOMEUSU " +
          "FROM TSIANX A LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU " +
          "WHERE A.NOMEINSTANCIA IN (?, ?, ?, ?) ORDER BY A.NUATTACH DESC";
  executeQuery(q, [{value:ENT_MANUT,type:"S"},{value:ENT_MULTA,type:"S"},
                   {value:ENT_TACO,type:"S"},{value:ENT_ABAST,type:"S"}], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }
    COMP_ALL = dados.map(function(a){
      var inst = a.NOMEINSTANCIA||'';
      // PKREGISTRO vem como "<numero>_<instancia>" -> pega o numero
      var numero = String(a.PKREGISTRO||'').split('_')[0];
      return {
        NUATTACH: a.NUATTACH,
        INSTANCIA: inst,
        ORIGEM: (inst===ENT_MANUT ? 'Manutencao' : (inst===ENT_MULTA ? 'Multa' :
                (inst===ENT_TACO ? 'Tacografo' : (inst===ENT_ABAST ? 'Abastecimento' : inst)))),
        REGISTRO: numero,
        NOMEARQUIVO: a.NOMEARQUIVO||'',
        DESCRICAO: a.DESCRICAO||'',
        NOMEUSU: a.NOMEUSU||'',
        DHCAD: a.DHCAD,
        CHAVEARQUIVO: a.CHAVEARQUIVO||''
      };
    });
    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
    renderComprovantes();
  }, function(err){
    body.innerHTML = '<tr><td colspan="8" class="loading">Erro: '+esc(err)+'</td></tr>';
  });
}

function renderComprovantes(){
  var termo = (document.getElementById('compSrch').value||'').toLowerCase();
  var origem = document.getElementById('compOrigem').value;
  COMP_FIL = COMP_ALL.filter(function(r){
    if(origem && r.INSTANCIA !== origem) return false;
    if(!termo) return true;
    return (r.NOMEARQUIVO+' '+r.DESCRICAO+' '+r.ORIGEM+' '+r.REGISTRO+' '+r.NOMEUSU)
           .toLowerCase().indexOf(termo) >= 0;
  });
  COMP_FIL.sort(function(a,b){
    var x=a[compSortC], y=b[compSortC];
    if(compSortC==='DHCAD'){ x=new Date(x)||0; y=new Date(y)||0; }
    if(compSortC==='NUATTACH'||compSortC==='REGISTRO'){ x=parseInt(x)||0; y=parseInt(y)||0; }
    if(typeof x==='string'){ x=x.toLowerCase(); y=(y||'').toLowerCase(); }
    return (x>y?1:x<y?-1:0)*compSortD;
  });

  var body = document.getElementById('compBody');
  document.getElementById('compCount').textContent = COMP_FIL.length + ' arquivo(s)';
  if(!COMP_FIL.length){
    body.innerHTML = '<tr><td colspan="8" class="no-data">Nenhum comprovante anexado ainda.</td></tr>';
    return;
  }
  body.innerHTML = COMP_FIL.map(function(r){
    var cls = (r.INSTANCIA===ENT_MANUT) ? 'b-prev' :
              (r.INSTANCIA===ENT_TACO ? 'b-rev' :
              (r.INSTANCIA===ENT_ABAST ? 'b-oleo' : 'b-corr'));
    var ch = String(r.CHAVEARQUIVO).replace(/'/g,"");
    var nm = String(r.NOMEARQUIVO).replace(/'/g,"");
    return '<tr>'+
      '<td>'+esc(r.NUATTACH)+'</td>'+
      '<td><span class="badge '+cls+'">'+esc(r.ORIGEM)+'</span></td>'+
      '<td><strong>#'+esc(r.REGISTRO)+'</strong></td>'+
      '<td>'+esc(r.NOMEARQUIVO)+'</td>'+
      '<td>'+esc(r.DESCRICAO)+'</td>'+
      '<td>'+esc(r.NOMEUSU)+'</td>'+
      '<td>'+fmtDate(r.DHCAD)+'</td>'+
      '<td style="text-align:center">'+
        '<button class="btn-mini" onclick="baixarAnexo(\''+esc(r.NUATTACH||'')+'\',\''+ch+'\',\''+nm+'\',\''+r.INSTANCIA+'\',\''+esc(r.REGISTRO)+'\')" title="Baixar">&#x2B07; Baixar</button>'+
      '</td>'+
    '</tr>';
  }).join('');
}

function srtComp(c){ if(compSortC===c) compSortD*=-1; else { compSortC=c; compSortD=1; } renderComprovantes(); }

/* ==================================================================== */
/* INICIALIZACAO                                                        */
/* Painel: inicio do ano ate hoje. Consultas de Manut/Multas: inicio do ano */
/* ate hoje (assim os registros ja lancados aparecem sem precisar ajustar data). */
/* ==================================================================== */
(function(){
  var hoje = new Date();
  var primAno = new Date(hoje.getFullYear(), 0, 1);
  function fmt(d){ return d.toISOString().split('T')[0]; }
  var pFin = fmt(hoje);
  // Painel usa inicio do ano para exibir periodo padrao do dashboard
  document.getElementById('dashIni').value = fmt(primAno);
  document.getElementById('dashFin').value = pFin;
  // Consultas usam janela ampla (inicio do ano) para nao "esconder" lancamentos
  ['manutFiltIni','multaFiltIni','abastFiltIni'].forEach(function(id){ document.getElementById(id).value=fmt(primAno); });
  ['manutFiltFin','multaFiltFin','abastFiltFin'].forEach(function(id){ document.getElementById(id).value=pFin; });
  document.getElementById('mData').value = pFin;
  document.getElementById('muData').value = pFin;
  document.getElementById('abData').value = pFin;
  preencherFiltroVeicDash();   // popula o select de veiculo do painel
  carregarDashboard();
})();

</script>
</body>
</html>
