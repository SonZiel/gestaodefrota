<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<!DOCTYPE html>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%
  // ===== Codigo do usuario logado (CODUSU) via reflexao =====
  // Mesmo padrao usado na gestaofrota.jsp (nao depende de referencia estatica de classe).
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
<title>Checklist de Veiculos - Tradipar</title>
<snk:load/>
<style>
  :root {
    --bg: #f4f3f0; --surface: #ffffff; --surface2: #f9f8f5;
    --border: rgba(0,0,0,0.10); --border2: rgba(0,0,0,0.18);
    --text: #1a1a18; --text2: #5f5e5a; --text3: #888780;
    --teal: #1D9E75; --teal-light: #E1F5EE; --teal-dark: #0F6E56;
    --amber: #BA7517; --amber-light: #FAEEDA;
    --red: #A32D2D; --red-light: #FCEBEB;
    --blue: #185FA5; --blue-light: #E6F1FB;
    /* Faixas dos grupos - mesmas cores do formulario impresso */
    --brand: #C2202B; --brand-dark: #3A3A38;
    --radius: 10px; --radius-sm: 6px;
  }
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  body { font-family: 'Segoe UI', system-ui, sans-serif; background: var(--bg); color: var(--text); font-size: 14px; line-height: 1.5; }

  /* ===== HEADER ===== */
  header { background: var(--surface); border-bottom: 1px solid var(--border2); padding: 12px 24px; display: flex; align-items: center; justify-content: space-between; position: sticky; top: 0; z-index: 100; }
  .logo { display: flex; align-items: center; gap: 10px; }
  .logo-box { width: 34px; height: 34px; background: var(--brand); border-radius: var(--radius-sm); display: flex; align-items: center; justify-content: center; font-size: 18px; }
  .logo-text { font-size: 15px; font-weight: 600; letter-spacing: -0.3px; }
  .logo-sub { font-size: 12px; color: var(--text2); }
  .head-status { font-size: 12px; color: var(--text3); }

  /* ===== NAV PRINCIPAL ===== */
  .mainnav { display: flex; gap: 4px; background: var(--surface); padding: 0 24px; border-bottom: 1px solid var(--border); position: sticky; top: 58px; z-index: 90; }
  .mainnav .navitem { padding: 12px 18px; font-size: 13px; font-weight: 500; cursor: pointer; color: var(--text2); border-bottom: 2px solid transparent; margin-bottom: -1px; display: flex; align-items: center; gap: 7px; transition: color .15s; }
  .mainnav .navitem:hover { color: var(--text); }
  .mainnav .navitem.act { color: var(--brand); border-bottom-color: var(--brand); }

  main { padding: 22px 24px 110px; display: flex; flex-direction: column; gap: 20px; max-width: 1500px; margin: 0 auto; width: 100%; }

  .page { display: none; flex-direction: column; gap: 20px; }
  .page.act { display: flex; }

  /* ===== FORMULARIO ===== */
  /* overflow visivel: sem isso o card corta a lista do autocomplete (veiculo/motorista/rota) */
  .form-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow: visible; }
  .form-head { padding: 15px 20px; border-bottom: 1px solid var(--border); display:flex; align-items:center; gap:10px; }
  .form-head .fh-icon { width:32px; height:32px; border-radius:8px; background:var(--red-light); display:flex; align-items:center; justify-content:center; font-size:16px; }
  .form-head h3 { font-size: 15px; font-weight: 600; }
  .form-head p { font-size: 12px; color: var(--text2); }
  .form-body { padding: 20px; }
  .form-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 16px; }
  .field { display: flex; flex-direction: column; gap: 5px; }
  .field.col-2 { grid-column: span 2; }
  .field label { font-size: 12px; color: var(--text2); font-weight: 500; }
  .field label .req { color: var(--brand); margin-left: 2px; }
  input[type=text], input[type=date], input[type=time], input[type=number], select, textarea {
    width: 100%; padding: 9px 11px; border: 1px solid var(--border2);
    border-radius: var(--radius-sm); background: var(--surface2);
    color: var(--text); font-size: 13px; outline: none; font-family: inherit;
  }
  input:focus, select:focus, textarea:focus { border-color: var(--brand); background: #fff; }
  textarea { resize: vertical; min-height: 62px; }
  input:disabled, select:disabled { background: #eceae5; color: var(--text3); cursor: not-allowed; border-style: dashed; }

  /* ===== CAIXAS SAIDA / ENTRADA ===== */
  .mov-box { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
  .mov-opt { display: flex; align-items: center; gap: 10px; padding: 11px 13px; border: 1px solid var(--border2);
             background: var(--surface2); border-radius: var(--radius-sm); font-size: 13px; font-weight: 600;
             color: var(--text3); cursor: pointer; font-family: inherit; text-align: left; transition: all .12s; }
  .mov-opt:hover { border-color: var(--text3); }
  .mov-cx { width: 20px; height: 20px; flex: none; border: 2px solid var(--border2); border-radius: 4px;
            background: #fff; display: flex; align-items: center; justify-content: center; font-size: 13px; color: #fff; }
  .mov-opt.sel { border-color: var(--brand); background: var(--red-light); color: var(--brand); }
  .mov-opt.sel .mov-cx { border-color: var(--brand); background: var(--brand); }
  .mov-opt.sel .mov-cx::after { content: '\2714'; }
  .mov-opt.bloq { opacity: .45; }
  .form-actions { padding: 16px 20px; border-top: 1px solid var(--border); display: flex; justify-content: flex-end; gap: 10px; background: var(--surface2); border-radius: 0 0 var(--radius) var(--radius); }

  .btn { padding: 9px 18px; border-radius: var(--radius-sm); font-size: 13px; font-weight: 500; cursor: pointer; border: none; transition: opacity 0.15s; display:inline-flex; align-items:center; gap:7px; }
  .btn:hover { opacity: .9; }
  .btn-primary { background: var(--brand); color: #fff; }
  .btn-ghost { background: transparent; color: var(--text2); border: 1px solid var(--border2); }
  .btn-ghost:hover { background: var(--surface2); opacity:1; }
  .btn:disabled { opacity: .5; cursor: not-allowed; }

  /* ===== AUTOCOMPLETE ===== */
  .ac-wrap { position: relative; }
  .ac-list { position: absolute; top: 100%; left: 0; right: 0; background: var(--surface); border: 1px solid var(--border2); border-radius: 0 0 var(--radius-sm) var(--radius-sm); max-height: 230px; overflow-y: auto; z-index: 999; box-shadow: 0 4px 12px rgba(0,0,0,0.12); }
  .ac-item { padding: 10px 11px; cursor: pointer; font-size: 12px; border-bottom: 1px solid var(--border); display: flex; gap: 8px; }
  .ac-item:hover { background: var(--red-light); }
  .ac-cod { font-weight: 600; color: var(--brand); min-width: 42px; }
  .ac-nome { color: var(--text2); }
  .ac-selected { background: var(--red-light); border: 1px solid var(--brand); border-radius: var(--radius-sm); padding: 9px 11px; font-size: 12px; color: var(--brand); font-weight: 500; display: flex; align-items: center; justify-content: space-between; }
  .ac-selected button { background: none; border: none; cursor: pointer; color: var(--brand); font-size: 15px; padding: 0; line-height:1; }

  /* ===== BLOCOS DE CHECAGEM (espelham o formulario de papel) ===== */
  .grp { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow: hidden; }
  .grp-head { background: var(--brand-dark); color: #fff; padding: 10px 16px; display: flex; align-items: center; justify-content: space-between; gap: 12px; }
  .grp-head .gh-tit { font-size: 13px; font-weight: 700; letter-spacing: .4px; text-transform: uppercase; }
  .grp-head .gh-cnt { font-size: 11px; color: rgba(255,255,255,.65); font-weight: 400; margin-left: 8px; }
  .btn-todos { background: rgba(255,255,255,.14); border: 1px solid rgba(255,255,255,.3); color: #fff; border-radius: var(--radius-sm); padding: 5px 11px; font-size: 11px; font-weight: 600; cursor: pointer; white-space: nowrap; }
  .btn-todos:hover { background: rgba(255,255,255,.26); }

  .chk-legenda { display: grid; grid-template-columns: 1fr 264px; align-items: center; background: var(--brand); color: #fff; padding: 6px 16px; font-size: 11px; font-weight: 600; letter-spacing: .4px; }
  .chk-legenda .lg-opts { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; text-align: center; }

  .chk-row { display: grid; grid-template-columns: 1fr 264px; align-items: center; gap: 12px; padding: 9px 16px; border-bottom: 1px solid var(--border); border-left: 3px solid transparent; }
  .chk-row:last-child { border-bottom: none; }
  .chk-row.ruim { border-left-color: var(--brand); background: var(--red-light); }
  .chk-row.pend { background: #FFFDF5; }
  .chk-nome { font-size: 13px; font-weight: 500; }
  .chk-opts { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
  .chk-opt {
    padding: 10px 4px; border: 1px solid var(--border2); background: var(--surface2);
    border-radius: var(--radius-sm); font-size: 12px; font-weight: 600; color: var(--text2);
    cursor: pointer; text-align: center; user-select: none; transition: all .12s; font-family: inherit;
  }
  .chk-opt:hover { border-color: var(--text3); }
  .chk-opt.sel.v1 { background: var(--teal); border-color: var(--teal); color: #fff; }
  .chk-opt.sel.v2 { background: var(--brand); border-color: var(--brand); color: #fff; }
  .chk-opt.sel.v3 { background: var(--text3); border-color: var(--text3); color: #fff; }
  .chk-opt:focus-visible { outline: 2px solid var(--blue); outline-offset: 2px; }

  /* ===== BARRA FIXA DE PROGRESSO / SALVAR ===== */
  .bottombar { position: fixed; left: 0; right: 0; bottom: 0; background: var(--surface); border-top: 1px solid var(--border2); padding: 10px 24px; display: none; align-items: center; justify-content: space-between; gap: 14px; z-index: 120; box-shadow: 0 -3px 14px rgba(0,0,0,.07); flex-wrap: wrap; }
  .bottombar.act { display: flex; }
  .bb-info { font-size: 12px; color: var(--text2); display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }
  .bb-num { font-weight: 700; color: var(--text); }
  .bb-bar { width: 190px; height: 6px; background: var(--surface2); border: 1px solid var(--border); border-radius: 20px; overflow: hidden; }
  .bb-bar span { display: block; height: 100%; background: var(--teal); width: 0%; transition: width .2s; }

  /* ===== ASSINATURA ===== */
  .assina-wrap { position: relative; height: 280px; background: #fff; border: 2px dashed var(--border2); border-radius: var(--radius-sm); overflow: hidden; }
  #assinaCanvas { display: block; width: 100%; height: 100%; touch-action: none; cursor: crosshair; }
  .assina-linha { position: absolute; left: 28px; right: 28px; bottom: 52px; border-top: 1px solid #d6d4cf; pointer-events: none; }
  .assina-linha::after { content: 'Assine acima da linha'; position: absolute; left: 0; top: 6px; font-size: 10px; color: var(--text3); letter-spacing: .4px; }
  .assina-hint { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; color: var(--text3); font-size: 14px; pointer-events: none; }
  .btn-assinar { width: 100%; padding: 14px; border-radius: var(--radius-sm); font-size: 14px; font-weight: 700; cursor: pointer; font-family: inherit; display: flex; align-items: center; justify-content: center; gap: 9px; margin-bottom: 14px; border: 1px solid var(--brand); background: var(--red-light); color: var(--brand); }
  .btn-assinar:hover { background: var(--brand); color: #fff; }
  .btn-assinar.ok { border-color: var(--teal); background: var(--teal-light); color: var(--teal-dark); }
  .btn-assinar.ok:hover { background: var(--teal); color: #fff; }
  .btn-assinar.pisca { animation: pisca 0.5s ease 3; }
  @keyframes pisca { 0%,100%{ transform:none; } 50%{ transform: scale(1.03); box-shadow: 0 0 0 4px var(--red-light); } }

  /* ===== TABELA ===== */
  .table-card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow: hidden; }
  .table-header { padding: 14px 18px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; }
  .table-header .th-title { font-size: 13px; font-weight: 600; display:flex; align-items:center; gap:8px; }
  .th-count { font-size: 11px; color: var(--text3); font-weight:400; }
  .search-wrap { position: relative; }
  .search-wrap input { padding: 7px 10px 7px 30px; width: 250px; font-size: 12px; }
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
  .b-ok   { background: var(--teal-light); color: var(--teal-dark); }
  .b-ruim { background: var(--red-light); color: var(--brand); }
  .b-na   { background: var(--surface2); color: var(--text3); border:1px solid var(--border2); }
  .b-inc  { background: var(--amber-light); color: var(--amber); }
  .no-data, .loading { text-align: center; padding: 40px; color: var(--text3); font-style: italic; }
  tbody tr.row-click { cursor: pointer; }
  .btn-edit { background: var(--surface2); border: 1px solid var(--border2); border-radius: var(--radius-sm); padding: 5px 9px; cursor: pointer; font-size: 12px; line-height: 1; }
  .btn-edit:hover { background: var(--red-light); border-color: var(--brand); }
  .btn-mini { background: var(--teal-light); border: 1px solid var(--teal); color: var(--teal-dark); border-radius: var(--radius-sm); padding: 5px 9px; cursor: pointer; font-size: 11px; font-weight: 600; line-height: 1; }
  .btn-mini:hover { background: var(--teal); color: #fff; }
  .btn-anexo { background: var(--blue-light); border: 1px solid var(--blue); color: var(--blue); border-radius: var(--radius-sm); padding: 5px 9px; cursor: pointer; font-size: 12px; line-height: 1; }
  .btn-anexo:hover { background: var(--blue); color: #fff; }
  .btn-tratado { background: var(--surface2); border: 1px solid var(--border2); color: var(--text3); border-radius: var(--radius-sm); padding: 5px 9px; cursor: pointer; font-size: 12px; line-height: 1; font-weight: 600; }
  .btn-tratado:hover { border-color: var(--teal); color: var(--teal-dark); background: var(--teal-light); }
  .btn-tratado.ok { background: var(--teal); border-color: var(--teal); color: #fff; }
  .btn-tratado.ok:hover { background: var(--teal-dark); color: #fff; }
  .btn-del { background: var(--surface2); border: 1px solid var(--border2); color: var(--text3); border-radius: var(--radius-sm); padding: 5px 9px; cursor: pointer; font-size: 12px; line-height: 1; }
  .btn-del:hover { background: var(--red-light); border-color: var(--brand); color: var(--brand); }
  .btn-danger { background: var(--brand); color: #fff; }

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
  .file-btns { display:flex; gap:10px; flex-wrap:wrap; margin-bottom: 10px; }
  .file-btn { background: var(--surface2); border: 1px dashed var(--border2); border-radius: var(--radius-sm); padding: 12px 16px; font-size: 13px; font-weight: 600; color: var(--text2); cursor: pointer; display:flex; align-items:center; gap:8px; flex:1; justify-content:center; font-family: inherit; }
  .file-btn:hover { border-color: var(--brand); color: var(--brand); background: var(--red-light); }
  .file-nomes { font-size: 11px; color: var(--text2); margin-bottom: 12px; min-height: 15px; }

  /* ===== TOAST ===== */
  #toast { position: fixed; bottom: 78px; right: 24px; z-index: 2000; display:flex; flex-direction:column; gap:8px; }
  .toast-item { background: var(--text); color:#fff; padding: 12px 18px; border-radius: 8px; font-size: 13px; box-shadow: 0 6px 18px rgba(0,0,0,0.25); display:flex; align-items:center; gap:10px; animation: slidein .25s ease; max-width: 340px; }
  .toast-item.ok { background: var(--teal-dark); }
  .toast-item.err { background: var(--brand); }
  @keyframes slidein { from { transform: translateX(30px); opacity:0; } to { transform:none; opacity:1; } }

  .filters-inline { display:flex; gap:12px; flex-wrap:wrap; align-items:flex-end; }
  .filters-inline .field { min-width: 150px; }
  .hint { font-size: 11px; color: var(--text3); margin-top: 4px; }

  /* ===== TABLET / CELULAR ===== */
  @media (max-width: 820px){
    header { padding: 10px 14px; }
    .mainnav { padding: 0 10px; }
    .mainnav .navitem { padding: 12px 12px; }
    main { padding: 14px 12px 120px; }
    .field.col-2 { grid-column: span 1; }
    .chk-legenda { display: none; }
    .chk-row { grid-template-columns: 1fr; gap: 8px; padding: 12px 14px; }
    .chk-nome { font-size: 14px; }
    .chk-opt { padding: 13px 4px; font-size: 13px; }
    .search-wrap input { width: 100%; }
  }
  @media (prefers-reduced-motion: reduce){ *{ animation: none !important; transition: none !important; } }
</style>
</head>
<body>

<header>
  <div class="logo">
    <div class="logo-box">&#x1F4CB;</div>
    <div>
      <div class="logo-text">Checklist de Ve&iacute;culos</div>
      <div class="logo-sub">Log&iacute;stica &middot; Tradipar</div>
    </div>
  </div>
  <div class="head-status" id="upd"></div>
</header>

<nav class="mainnav">
  <div class="navitem act" onclick="irPara('lista', this)">&#x1F4C4; Checklists</div>
  <div class="navitem" onclick="novoChecklist(this)">&#x2795; Novo Checklist</div>
</nav>

<main>

  <!-- ================= PAGINA: LISTA ================= -->
  <section id="page-lista" class="page act">
    <div class="form-card">
      <div class="form-body">
        <div class="filters-inline">
          <div class="field">
            <label>Data inicial</label>
            <input type="date" id="filtIni">
          </div>
          <div class="field">
            <label>Data final</label>
            <input type="date" id="filtFin">
          </div>
          <button class="btn btn-primary" onclick="carregarChecklists()">&#x1F50D; Buscar</button>
          <button class="btn btn-ghost" onclick="novoChecklist()">&#x2795; Novo Checklist</button>
        </div>
      </div>
    </div>

    <div class="table-card">
      <div class="table-header">
        <div class="th-title">Checklists realizados <span class="th-count" id="lstCount"></span></div>
        <div class="search-wrap">
          <span class="search-icon">&#x1F50E;</span>
          <input type="text" id="lstSrch" placeholder="Placa, motorista, rota..." oninput="renderLista()">
        </div>
      </div>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th onclick="srt('NUCHECK')">N&ordm;</th>
              <th onclick="srt('DATA')">Data</th>
              <th onclick="srt('MOV')" style="text-align:center">Mov.</th>
              <th onclick="srt('VEICULO')">Ve&iacute;culo</th>
              <th onclick="srt('MOTORISTANOME')">Motorista</th>
              <th onclick="srt('ROTANOME')">Rota</th>
              <th onclick="srt('HRSAIDA')">Sa&iacute;da</th>
              <th onclick="srt('HRRETORNO')">Retorno</th>
              <th onclick="srt('KMINI')" style="text-align:right">KM Inicial</th>
              <th onclick="srt('KMFIN')" style="text-align:right">KM Final</th>
              <th onclick="srt('RODADOS')" style="text-align:right">Rodados</th>
              <th onclick="srt('QTRUIM')" style="text-align:center">Situa&ccedil;&atilde;o</th>
              <th onclick="srt('QTASSINA')" style="text-align:center">Registros</th>
              <th style="text-align:center">A&ccedil;&otilde;es</th>
            </tr>
          </thead>
          <tbody id="lstBody">
            <tr><td colspan="14" class="loading">Informe o per&iacute;odo e clique em Buscar.</td></tr>
          </tbody>
        </table>
      </div>
    </div>
    <div class="hint">Duplo clique na linha abre o checklist para conferir ou corrigir. O cl&iacute;pe abre as fotos e arquivos daquele checklist.</div>
  </section>

  <!-- ================= PAGINA: FORMULARIO ================= -->
  <section id="page-form" class="page">

    <div class="form-card">
      <div class="form-head">
        <div class="fh-icon">&#x1F69B;</div>
        <div>
          <h3 id="formTitulo">Novo Checklist</h3>
          <p id="formSub">Preencha a identifica&ccedil;&atilde;o da viagem e marque cada item.</p>
        </div>
      </div>
      <div class="form-body">
        <div class="form-grid">

          <div class="field col-2">
            <label>Ve&iacute;culo <span class="req">*</span></label>
            <div class="ac-wrap">
              <input type="hidden" id="fVeic">
              <input type="text" id="fVeicBusca" placeholder="Digite a placa ou o c&oacute;digo..." oninput="buscarVeiculo(this.value)" autocomplete="off">
              <div class="ac-list" id="fVeicList" style="display:none;"></div>
            </div>
            <div id="fVeicSel" style="display:none;"></div>
          </div>

          <div class="field col-2">
            <label>Motorista <span class="req">*</span></label>
            <div class="ac-wrap">
              <input type="hidden" id="fMot">
              <input type="text" id="fMotBusca" placeholder="Digite o nome ou o c&oacute;digo..." oninput="buscarMotorista(this.value)" autocomplete="off">
              <div class="ac-list" id="fMotList" style="display:none;"></div>
            </div>
            <div id="fMotSel" style="display:none;"></div>
          </div>

          <div class="field">
            <label>Data <span class="req">*</span></label>
            <input type="date" id="fData">
          </div>

          <div class="field col-2">
            <label>Rota</label>
            <div class="ac-wrap">
              <input type="hidden" id="fRota">
              <input type="text" id="fRotaBusca" placeholder="Digite a rota / regi&atilde;o..." oninput="buscarRota(this.value)" autocomplete="off">
              <div class="ac-list" id="fRotaList" style="display:none;"></div>
            </div>
            <div id="fRotaSel" style="display:none;"></div>
          </div>

          <div class="field col-2">
            <label>Tipo de movimento <span class="req">*</span></label>
            <div class="mov-box">
              <button type="button" class="mov-opt" id="movSaida" onclick="marcarMov('S')"><span class="mov-cx"></span> Sa&iacute;da</button>
              <button type="button" class="mov-opt" id="movEntrada" onclick="marcarMov('E')"><span class="mov-cx"></span> Entrada</button>
            </div>
          </div>

          <div class="field">
            <label>Hora de sa&iacute;da</label>
            <input type="time" id="fHrSaida">
          </div>
          <div class="field">
            <label>Hora de retorno</label>
            <input type="time" id="fHrRetorno">
          </div>
          <div class="field">
            <label>KM inicial <span class="req" id="reqKmIni">*</span></label>
            <input type="number" id="fKmIni" placeholder="0" inputmode="numeric">
          </div>
          <div class="field">
            <label>KM final <span class="req" id="reqKmFin">*</span></label>
            <input type="number" id="fKmFin" placeholder="0" inputmode="numeric">
          </div>

        </div>
      </div>
    </div>

    <!-- Grupos de itens: montados por JS a partir da constante GRUPOS -->
    <div id="gruposBox" style="display:flex;flex-direction:column;gap:16px;"></div>

    <div class="form-card">
      <div class="form-body">
        <div class="field">
          <label>Observa&ccedil;&atilde;o geral</label>
          <textarea id="fObs" placeholder="Alguma observa&ccedil;&atilde;o sobre o ve&iacute;culo ou a viagem..."></textarea>
        </div>
        <div class="hint">Marcou algum item como <strong>Ruim</strong>? Descreva aqui o que foi e anexe a foto pelo bot&atilde;o de fotos.</div>
      </div>
      <div class="form-actions">
        <button class="btn btn-ghost" onclick="cancelarForm()">Cancelar</button>
        <button class="btn btn-ghost" id="btnFotosForm" onclick="abrirAnexosDoForm()" style="display:none;">&#x1F4F7; Fotos e arquivos</button>
        <button class="btn btn-primary" id="btnSalvar" onclick="salvarChecklist()">&#x1F4BE; Salvar checklist</button>
      </div>
    </div>

  </section>

</main>

<!-- ===== BARRA FIXA (apenas progresso - salvar fica no fim do formulario) ===== -->
<div class="bottombar" id="bottombar">
  <div class="bb-info">
    <div class="bb-bar"><span id="bbFill"></span></div>
    <div><span class="bb-num" id="bbMarcados">0</span> de <span id="bbTotal">0</span> itens</div>
    <div id="bbRuins" style="color:var(--brand);font-weight:600;"></div>
  </div>
</div>

<!-- ===== MODAL DA ASSINATURA (canvas -> PNG -> anexo) ===== -->
<div id="assinaOverlay" class="modal-overlay" style="display:none; z-index:1600;">
  <div class="modal-box" style="max-width:740px;">
    <div class="modal-head">
      <div style="display:flex;align-items:center;gap:10px;">
        <div class="fh-icon">&#x270D;&#xFE0F;</div>
        <div>
          <h3>Assinatura do motorista</h3>
          <p id="assinaSub" style="font-size:12px;color:var(--text2);"></p>
        </div>
      </div>
      <button class="modal-x" onclick="fecharAssinatura()">&times;</button>
    </div>
    <div class="modal-body">
      <div class="assina-wrap">
        <canvas id="assinaCanvas"></canvas>
        <div class="assina-linha"></div>
        <div class="assina-hint" id="assinaHint">Assine aqui com o dedo</div>
      </div>
    </div>
    <div class="form-actions" style="justify-content:space-between;">
      <button class="btn btn-ghost" onclick="limparAssinatura()">&#x1F9F9; Apagar</button>
      <div style="display:flex;gap:10px;">
        <button class="btn btn-ghost" onclick="fecharAssinatura()">Cancelar</button>
        <button class="btn btn-primary" id="btnSalvarAssina" onclick="salvarAssinatura()">&#x1F4BE; Salvar assinatura</button>
      </div>
    </div>
  </div>
</div>

<!-- ===== MODAL DE CONFIRMACAO DE EXCLUSAO ===== -->
<div id="delOverlay" class="modal-overlay" style="display:none; z-index:1700;">
  <div class="modal-box" style="max-width:460px;">
    <div class="modal-head">
      <div style="display:flex;align-items:center;gap:10px;">
        <div class="fh-icon" style="background:var(--red-light);">&#x1F5D1;&#xFE0F;</div>
        <h3>Excluir checklist</h3>
      </div>
      <button class="modal-x" onclick="fecharExclusao()">&times;</button>
    </div>
    <div class="modal-body">
      <p style="font-size:13px;margin-bottom:12px;">Deseja realmente excluir este checklist?</p>
      <div id="delResumo" style="background:var(--surface2);border:1px solid var(--border);border-radius:var(--radius-sm);padding:12px;font-size:12px;line-height:1.7;"></div>
      <p style="font-size:12px;color:var(--brand);margin-top:12px;">Esta a&ccedil;&atilde;o n&atilde;o pode ser desfeita.</p>
    </div>
    <div class="form-actions">
      <button class="btn btn-ghost" onclick="fecharExclusao()">Cancelar</button>
      <button class="btn btn-danger" id="btnConfirmDel" onclick="confirmarExclusao()">&#x1F5D1;&#xFE0F; Excluir</button>
    </div>
  </div>
</div>

<div id="toast"></div>

<!-- ===== MODAL DE ANEXOS (TSIANX - mesmo mecanismo do clipe nativo) ===== -->
<div id="anexoOverlay" class="modal-overlay" style="display:none;">
  <div class="modal-box">
    <div class="modal-head">
      <div style="display:flex;align-items:center;gap:10px;">
        <div class="fh-icon">&#x1F4CE;</div>
        <div>
          <h3 id="anexoTitulo">Fotos e arquivos</h3>
          <p id="anexoSub" style="font-size:12px;color:var(--text2);"></p>
        </div>
      </div>
      <button class="modal-x" onclick="fecharAnexos()">&times;</button>
    </div>
    <div class="modal-body">
      <button class="btn-assinar" id="btnAbrirAssina" onclick="abrirAssinatura()">&#x270D;&#xFE0F; <span id="txtAssinar">Assinar checklist</span></button>

      <div id="anexoLista" class="anexo-lista"></div>

      <div class="file-btns">
        <button class="file-btn" onclick="document.getElementById('anexoCamera').click()">&#x1F4F7; Tirar foto</button>
        <button class="file-btn" onclick="document.getElementById('anexoArquivo').click()">&#x1F4C1; Escolher arquivo</button>
      </div>
      <input type="file" id="anexoCamera" accept="image/*" capture="environment" multiple style="display:none;" onchange="mostrarSelecionados()">
      <input type="file" id="anexoArquivo" multiple style="display:none;" onchange="mostrarSelecionados()">
      <div class="file-nomes" id="anexoNomes"></div>

      <div class="field">
        <label>Descri&ccedil;&atilde;o <span style="color:var(--text3);font-weight:400;">(at&eacute; 20 caracteres)</span></label>
        <input type="text" id="anexoDesc" maxlength="20" placeholder="Ex: Pneu dianteiro">
      </div>
    </div>
    <div class="form-actions" style="justify-content:space-between;">
      <button class="btn btn-ghost" onclick="abrirAnexoNativo()" title="Abre a janela de anexos padrao do Sankhya para este registro">&#x1F517; Abrir no Sankhya</button>
      <div style="display:flex;gap:10px;">
        <button class="btn btn-ghost" id="btnEnviarAnexo" onclick="enviarAnexo()">&#x2B06; Enviar</button>
        <button class="btn btn-primary" id="btnConcluir" onclick="fecharAnexos()">&#x2714; Concluir</button>
      </div>
    </div>
  </div>
</div>

<script>
/* ==================================================================== */
/* CONFIGURACAO                                                          */
/* ==================================================================== */
var ENT_CHECK = "AD_CHECKLIST";        // nome da instancia/entidade criada no Construtor de Telas
var CODUSU_LOGADO = "${codUsuLogado}"; // usuario logado (disponivel se voce criar um campo p/ guardar)
var DEBUG_ANEXO = true;

/* O campo NUCHECK foi criado como TEXTO no Construtor de Telas. Campo texto o
   Sankhya NAO numera sozinho, entao a tela calcula o proximo numero (MAX + 1).
   Se voce trocar NUCHECK para "Numero Inteiro" (recomendado - o banco passa a
   gerar a PK e acaba o risco de dois motoristas pegarem o mesmo numero),
   basta mudar esta linha para true. Nada mais muda.                        */
var PK_AUTOINCREMENTO = false;

/* Campos HRSAIDA / HRRETORNO sao do tipo "Hora". No Oracle o Sankhya cria a
   coluna como NUMBER(5) e mostra com a mascara 999:99 - ou seja, o campo NAO
   recebe texto ("13:03" da erro de conversao), e sim um NUMERO onde os dois
   ultimos digitos sao os minutos: 13:03 => 1303.
   Se ao conferir no DBExplorer o valor gravado estiver em minutos (13:03 => 783),
   mude esta linha para true - a leitura e a gravacao se ajustam juntas.        */
var HORA_COMO_MINUTOS = false;

/* Depois de salvar um checklist NOVO a tela abre a janela de fotos quando ha
   item marcado como Ruim. Coloque true se quiser que ela abra sempre, mesmo
   com o veiculo 100% OK (o motorista so clica em Fechar quando nao tiver foto). */
var SEMPRE_PEDIR_FOTO = false;

/* Assinatura: com true, a janela sempre abre depois de salvar um checklist novo
   e o motorista e cobrado a assinar antes de sair. O arquivo vai para os anexos
   como "assinatura.png". Coloque false para deixar a assinatura opcional.      */
var ASSINATURA_OBRIGATORIA = true;

/* Campo da TGFPAR que marca o parceiro como motorista. A busca de motorista
   so traz parceiros com esse campo = 'S'. Se no cadastro de voces a marcacao
   estiver num campo proprio (AD_MOTORISTA, por exemplo), troque so esta linha. */
var CAMPO_MOTORISTA = "MOTORISTA";

/* Lista de opcoes dos campos de item: 1=Bom 2=Ruim 3=N/A */
var OPCOES = [
  { valor: 1, rotulo: "Bom",  cls: "v1" },
  { valor: 2, rotulo: "Ruim", cls: "v2" },
  { valor: 3, rotulo: "N/A",  cls: "v3" }
];

/* ====================================================================
   ITENS DO CHECKLIST - espelha o formulario impresso.
   Para incluir/remover item: mexa SO nesta constante (e crie o campo na
   AD_CHECKLIST com a mesma Lista de Opcoes). A tela se monta sozinha.
   ==================================================================== */
var GRUPOS = [
  { titulo: "1. Principais", itens: [
      { campo:"DOCVEIC",     nome:"Documento do Ve&iacute;culo" },
      { campo:"EPC",         nome:"EPC's" },
      { campo:"EPI",         nome:"EPI's" }
  ]},
  { titulo: "2. Motor / Transmiss&atilde;o / Dire&ccedil;&atilde;o", itens: [
      { campo:"BATERIA",     nome:"Bateria" },
      { campo:"CAIXAMAR",    nome:"Caixa de marchas" },
      { campo:"CAMBIO",      nome:"C&acirc;mbio" },
      { campo:"CANODESC",    nome:"Cano de descarga" },
      { campo:"EMBREAGEM",   nome:"Embreagem" },
      { campo:"NIVAGUA",     nome:"N&iacute;vel &Aacute;gua" },
      { campo:"NIVOLEO",     nome:"N&iacute;vel &Oacute;leo" }
  ]},
  { titulo: "3. Vidros", itens: [
      { campo:"LIMPARBAR",   nome:"Limpador para-barro" },
      { campo:"LIMPARBRISA", nome:"Limpador para-brisa" },
      { campo:"VIDRORETRO",  nome:"Vidro Retrovisor" },
      { campo:"VIDRODAPORT", nome:"Vidros das portas" }
  ]},
  { titulo: "4. Rodas", itens: [
      { campo:"ALINHADIRE",  nome:"Alinhamento dire&ccedil;&atilde;o" },
      { campo:"BALANCEA",    nome:"Balanceamento" },
      { campo:"ESTEPE",      nome:"Estepe" },
      { campo:"FREIOS",      nome:"Freios" },
      { campo:"PNEUS",       nome:"Pneus" },
      { campo:"RODAS",       nome:"Rodas" }
  ]},
  { titulo: "5. Ilumina&ccedil;&atilde;o", itens: [
      { campo:"FAROIS",      nome:"Far&oacute;is" },
      { campo:"FAROLETE",    nome:"Farolete" },
      { campo:"LANTRASE",    nome:"Lanterna Traseira" },
      { campo:"LUZRE",       nome:"Luz de R&eacute;" },
      { campo:"LUZBAU",      nome:"Luzes de Ba&uacute;" },
      { campo:"SETADIAN",    nome:"Seta Dianteira" },
      { campo:"SETATRAS",    nome:"Seta Traseira" }
  ]},
  { titulo: "6. Lataria", itens: [
      { campo:"LATARIA",     nome:"Lataria" },
      { campo:"LIMPEZA",     nome:"Limpeza" },
      { campo:"PAINDEINSTR", nome:"Painel de Instrumentos" }
  ]},
  { titulo: "7. Arrefecimento", itens: [
      { campo:"ARCONDI",     nome:"Ar condicionado" },
      { campo:"SISTEMAGUA",  nome:"Sistema a &aacute;gua" },
      { campo:"SISTEMAR",    nome:"Sistema a ar" }
  ]},
  { titulo: "8. Acess&oacute;rios", itens: [
      { campo:"BUZINA",      nome:"Buzina" },
      { campo:"CHAVRODA",     nome:"Chave de Roda" },
      { campo:"CINTSEGU",    nome:"Cintos de Seguran&ccedil;a" },
      { campo:"EXTINCED",    nome:"Extintores de Inc&ecirc;ndio" },
      { campo:"FAIXAREFLET", nome:"Faixa Refletiva" },
      { campo:"MACACO",      nome:"Macaco" },
      { campo:"TRIANGULO",   nome:"Tri&acirc;ngulo" }
  ]}
];

/* Lista plana de todos os campos de item (usada na query e no salvar) */
var CAMPOS_ITENS = [];
GRUPOS.forEach(function(g){ g.itens.forEach(function(i){ CAMPOS_ITENS.push(i.campo); }); });

/* Estado */
var RESP = {};        // { CAMPO: 1|2|3 } - respostas marcadas na tela
var RESP_ORIG = {};   // como veio do banco (para saber o que precisa ser limpo no update)
var checkEditId = null;
var LST_ALL = [], LST_FIL = [], srtC = 'DATA', srtD = -1;
var acTimer = null;

/* ==================================================================== */
/* HELPERS                                                               */
/* ==================================================================== */
function esc(s){ return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function num(v){ return (parseFloat(v)||0).toLocaleString('pt-BR'); }
function fmtDate(d){ if(!d) return ''; var dt=(d instanceof Date)?d:new Date(d); if(isNaN(dt)) return esc(d); return dt.toLocaleDateString('pt-BR'); }
function dataBR(iso){ if(!iso) return ''; var p=iso.split('-'); return p.length===3 ? (p[2]+'/'+p[1]+'/'+p[0]) : iso; }

function paraInputDate(d){
  if(!d) return '';
  var s = String(d);
  var iso = s.match(/^(\d{4})-(\d{2})-(\d{2})/); if(iso) return iso[1]+'-'+iso[2]+'-'+iso[3];
  var br  = s.match(/^(\d{2})\/(\d{2})\/(\d{4})/); if(br) return br[3]+'-'+br[2]+'-'+br[1];
  var dt = new Date(s);
  if(!isNaN(dt)) return dt.getFullYear()+'-'+String(dt.getMonth()+1).padStart(2,'0')+'-'+String(dt.getDate()).padStart(2,'0');
  return '';
}
/* ---- Campos do tipo Hora (NUMBER(5) com mascara 999:99) ----
   Gravacao: "13:03" -> 1303 (ou 783 se o padrao do ambiente for minutos).
   Leitura:  1303 -> "13:03". Aceita tambem valor ja formatado, por seguranca. */
function horaParaNumero(txt){
  if(!txt) return null;
  var m = String(txt).match(/^(\d{1,2}):(\d{2})/);
  if(!m) return null;
  var h = parseInt(m[1], 10) || 0, mi = parseInt(m[2], 10) || 0;
  return HORA_COMO_MINUTOS ? (h*60 + mi) : (h*100 + mi);
}
function numeroParaHora(v){
  if(v === null || v === undefined || v === '') return '';
  var s = String(v).trim();
  var jaForm = s.match(/^(\d{1,2}):(\d{2})/);   // ja veio "13:03"
  if(jaForm) return String(jaForm[1]).padStart(2,'0') + ':' + jaForm[2];
  var n = parseInt(s, 10);
  if(isNaN(n)) return '';
  var h, mi;
  if(HORA_COMO_MINUTOS){ h = Math.floor(n/60); mi = n % 60; }
  else { h = Math.floor(n/100); mi = n % 100; }
  return String(h).padStart(2,'0') + ':' + String(mi).padStart(2,'0');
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
/* SALVAR (DatasetSP.save) - mesma convencao da documentacao oficial     */
/*  - "fields" comeca pelo campo da PK; "values" indexa a partir de 1.   */
/*  - PK com valor no indice "0" => insere com numero informado.         */
/*  - "pk": {NOME_PK: valor} => UPDATE. Sem pk => INSERT.                */
/* ==================================================================== */
function salvarRegistro(entityName, pkNome, pkObj, dados, onOk, onErr, pkValorInsert){
  var fields = [pkNome];          // indice 0 = PK
  var values = {};
  if(pkValorInsert != null && pkValorInsert !== '') values["0"] = String(pkValorInsert);
  Object.keys(dados).forEach(function(campo, i){
    fields.push(campo);
    values[String(i+1)] = dados[campo];
  });

  var record = { values: values };
  if(pkObj && Object.keys(pkObj).length){ record.pk = pkObj; }

  var payload = {
    serviceName: "DatasetSP.save",
    requestBody: { entityName: entityName, standAlone: false, fields: fields, records: [ record ] }
  };

  fetch("service.sbr?serviceName=DatasetSP.save&outputType=json", {
    method: "POST", credentials: "same-origin",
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

/* Le a PK gerada no retorno do insert (result[0][0]) */
function pkDoRetorno(res){
  try { return res.responseBody.result[0][0]; } catch(e){ return null; }
}

/* ==================================================================== */
/* ANEXOS via TSIANX (identico ao da Gestao de Frota)                    */
/*  1) GET  sessionUpload.mge?sessionkey=ANEXO_SISTEMA_<ent>_<pk>...     */
/*  2) POST sessionUpload.mge?salvar=S (multipart, campo "arquivo")      */
/*  3) POST service.sbr?serviceName=AnexoSistemaSP.salvar                */
/* ==================================================================== */
var anexoCtx = { entidade:null, pk:null };
/* Quando a janela de fotos e aberta logo apos salvar, o "Fechar" devolve o
   motorista para a lista de checklists em vez de deixa-lo no formulario. */
var voltarAoFechar = false;

/* Download do anexo - mesmo caminho que a janela de Anexos nativa usa.
   Sao DUAS etapas: o chaveArquivo do visualizadorArquivos.mge e uma chave de
   SESSAO gerada na hora (ARQUIVOANEXO<hash>), e NAO a CHAVEARQUIVO da TSIANX
   (para o mesmo arquivo os dois hashes sao diferentes - por isso montar a URL
   direto do banco nunca funciona).
     1) service.sbr?serviceName=AnexoSistemaSP.baixar  -> devolve a chave
     2) visualizadorArquivos.mge?chaveArquivo=<chave>&forcarDownload=S
   A aba e aberta ANTES do fetch: depois da resposta assincrona o navegador
   trataria window.open como pop-up e bloquearia. Iframe tambem nao serve -
   a tela roda dentro do iframe do gadget e downloads de iframe aninhado sao
   descartados sem erro.                                                      */
function baixarAnexo(nuAttach, chave, nomeArq){
  if(!nuAttach && !chave){ toast("Anexo sem identificacao.", "err"); return; }

  var win = window.open('', '_blank');   // abre agora, ainda no clique do usuario
  if(!win){ toast("Permita pop-ups neste endereco para baixar o arquivo.", "err"); return; }
  try { win.document.write('Preparando o download...'); } catch(e){}

  var payload = {
    serviceName: "AnexoSistemaSP.baixar",
    requestBody: { paramsDown: {
      keyAttach:  String(chave || ''),
      nameAttach: String(nomeArq || ''),
      nameEntity: anexoCtx.entidade,
      nuAttach:   String(nuAttach || ''),
      pkEntity:   String(anexoCtx.pk)
    }}
  };

  fetch("service.sbr?serviceName=AnexoSistemaSP.baixar&outputType=json", {
    method: "POST", credentials: "same-origin",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  })
  .then(function(r){ return r.json(); })
  .then(function(res){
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
  temAssinatura = false;
  atualizarStatusAssinatura();
  document.getElementById('anexoTitulo').textContent = 'Fotos e assinatura - ' + titulo;
  document.getElementById('anexoSub').textContent = 'Checklist #' + pk;
  document.getElementById('anexoDesc').value = '';
  document.getElementById('anexoArquivo').value = '';
  document.getElementById('anexoCamera').value = '';
  document.getElementById('anexoNomes').textContent = '';
  document.getElementById('anexoOverlay').style.display = 'flex';
  carregarListaAnexos();
}
function abrirAnexosDoForm(){
  if(!checkEditId){ toast("Salve o checklist antes de anexar as fotos.", "err"); return; }
  abrirAnexos(ENT_CHECK, checkEditId, 'Checklist #' + checkEditId);
}
function fecharAnexos(){
  // Depois de salvar um checklist novo, so conclui com a assinatura do motorista.
  if(ASSINATURA_OBRIGATORIA && voltarAoFechar && !temAssinatura){
    var bt = document.getElementById('btnAbrirAssina');
    if(bt){ bt.classList.remove('pisca'); void bt.offsetWidth; bt.classList.add('pisca'); }
    toast("Falta a assinatura do motorista para concluir o checklist.", "err");
    return;
  }
  document.getElementById('anexoOverlay').style.display = 'none';
  if(voltarAoFechar){
    voltarAoFechar = false;
    cancelarForm();
    carregarChecklists();
  }
}

/* ==================================================================== */
/* ASSINATURA - canvas desenhado com o dedo, salvo como PNG nos anexos  */
/* ==================================================================== */
var assinaCtx = null, assinando = false, assinaVazia = true;
var temAssinatura = false;
var NOME_ASSINATURA = "assinatura.png";

function abrirAssinatura(){
  if(!anexoCtx.pk){ toast("Salve o checklist antes de assinar.", "err"); return; }
  document.getElementById('assinaSub').textContent = 'Checklist #' + anexoCtx.pk;
  document.getElementById('assinaOverlay').style.display = 'flex';
  var btn = document.getElementById('btnSalvarAssina');
  btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar assinatura';
  setTimeout(prepararCanvas, 40);   // espera o modal ter tamanho real
}
function fecharAssinatura(){ document.getElementById('assinaOverlay').style.display = 'none'; }

function prepararCanvas(){
  var c = document.getElementById('assinaCanvas');
  var r = c.parentNode.getBoundingClientRect();
  var dpr = window.devicePixelRatio || 1;
  // resolucao real x tamanho em tela: sem isso o traco sai serrilhado no tablet
  c.width  = Math.round(r.width  * dpr);
  c.height = Math.round(r.height * dpr);
  c.style.width  = r.width  + 'px';
  c.style.height = r.height + 'px';
  assinaCtx = c.getContext('2d');
  assinaCtx.setTransform(dpr, 0, 0, dpr, 0, 0);
  assinaCtx.lineWidth = 2.4;
  assinaCtx.lineCap = 'round';
  assinaCtx.lineJoin = 'round';
  assinaCtx.strokeStyle = '#12233a';
  assinaVazia = true;
  document.getElementById('assinaHint').style.display = 'flex';
}

function limparAssinatura(){
  var c = document.getElementById('assinaCanvas');
  if(assinaCtx){ assinaCtx.clearRect(0, 0, c.width, c.height); }
  assinaVazia = true;
  document.getElementById('assinaHint').style.display = 'flex';
}

function ligarEventosAssinatura(){
  var c = document.getElementById('assinaCanvas');
  function ponto(e){
    var r = c.getBoundingClientRect();
    return { x: e.clientX - r.left, y: e.clientY - r.top };
  }
  c.addEventListener('pointerdown', function(e){
    if(!assinaCtx) return;
    assinando = true;
    try { c.setPointerCapture(e.pointerId); } catch(err){}
    var p = ponto(e);
    assinaCtx.beginPath();
    assinaCtx.moveTo(p.x, p.y);
    assinaCtx.lineTo(p.x + 0.1, p.y);   // ponto isolado tambem marca
    assinaCtx.stroke();
    assinaVazia = false;
    document.getElementById('assinaHint').style.display = 'none';
    e.preventDefault();
  });
  c.addEventListener('pointermove', function(e){
    if(!assinando || !assinaCtx) return;
    var p = ponto(e);
    assinaCtx.lineTo(p.x, p.y);
    assinaCtx.stroke();
    e.preventDefault();
  });
  ['pointerup','pointercancel','pointerleave'].forEach(function(ev){
    c.addEventListener(ev, function(){ assinando = false; });
  });
}

function salvarAssinatura(){
  if(assinaVazia){ toast("Assine dentro da caixa antes de salvar.", "err"); return; }
  var btn = document.getElementById('btnSalvarAssina');
  btn.disabled = true; btn.innerHTML = 'Salvando...';
  function liberar(){ btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar assinatura'; }

  var c = document.getElementById('assinaCanvas');
  // Fundo branco: PNG transparente aparece preto em varios visualizadores
  var out = document.createElement('canvas');
  out.width = c.width; out.height = c.height;
  var octx = out.getContext('2d');
  octx.fillStyle = '#ffffff';
  octx.fillRect(0, 0, out.width, out.height);
  octx.drawImage(c, 0, 0);

  out.toBlob(function(blob){
    if(!blob){ liberar(); toast("Nao foi possivel gerar a imagem da assinatura.", "err"); return; }
    enviarUmAnexo(anexoCtx.entidade, anexoCtx.pk, blob, "Assinatura", NOME_ASSINATURA)
      .then(function(){
        liberar();
        temAssinatura = true;
        atualizarStatusAssinatura();
        fecharAssinatura();
        toast("Assinatura salva nos anexos do checklist.", "ok");
        carregarListaAnexos();
      })
      .catch(function(e){
        liberar();
        toast("Erro ao salvar a assinatura: " + (e.message || e), "err");
      });
  }, 'image/png');
}

function atualizarStatusAssinatura(){
  var bt = document.getElementById('btnAbrirAssina');
  var tx = document.getElementById('txtAssinar');
  if(bt && tx){
    bt.classList.toggle('ok', temAssinatura);
    tx.textContent = temAssinatura ? 'Checklist assinado - assinar novamente' : 'Assinar checklist';
  }
  // Concluir fica apagado enquanto a assinatura for exigida e nao existir.
  var bc = document.getElementById('btnConcluir');
  if(bc){
    var pendente = (ASSINATURA_OBRIGATORIA && voltarAoFechar && !temAssinatura);
    bc.classList.toggle('btn-primary', !pendente);
    bc.classList.toggle('btn-ghost', pendente);
    bc.title = pendente ? 'Assine o checklist para concluir' : 'Concluir e voltar para a lista';
  }
}

/* Abre a janela de anexos NATIVA do Sankhya para este registro.
   Serve como alternativa quando o link direto do repositorio nao resolve. */
function abrirAnexoNativo(){
  if(!anexoCtx.pk){ return; }
  var sessionkey = "ANEXO_SISTEMA_" + anexoCtx.entidade + "_" + anexoCtx.pk;
  var url = "sessionUpload.mge?sessionkey=" + encodeURIComponent(sessionkey) + "&fitem=S&salvar=S&useCache=N";
  var win = window.open(url, "_blank", "width=760,height=520");
  if(!win){ toast("Permita pop-ups para abrir os anexos do Sankhya.", "err"); }
}

function mostrarSelecionados(){
  var arqs = arquivosSelecionados();
  document.getElementById('anexoNomes').textContent =
    arqs.length ? arqs.length + ' arquivo(s): ' + arqs.map(function(a){ return a.name; }).join(', ') : '';
}
function arquivosSelecionados(){
  var a = Array.prototype.slice.call(document.getElementById('anexoCamera').files || []);
  var b = Array.prototype.slice.call(document.getElementById('anexoArquivo').files || []);
  return a.concat(b);
}

function carregarListaAnexos(){
  var box = document.getElementById('anexoLista');
  box.innerHTML = '<div class="anexo-vazio">Carregando...</div>';
  var pkReg = anexoCtx.pk + "_" + anexoCtx.entidade;
  var q = "SELECT A.NUATTACH, A.NOMEARQUIVO, A.DESCRICAO, A.DHCAD, A.CHAVEARQUIVO, U.NOMEUSU " +
          "FROM TSIANX A LEFT JOIN TSIUSU U ON U.CODUSU = A.CODUSU " +
          "WHERE A.NOMEINSTANCIA = ? AND A.PKREGISTRO = ? ORDER BY A.NUATTACH DESC";
  executeQuery(q, [{value:anexoCtx.entidade,type:"S"},{value:pkReg,type:"S"}], function(res){
    var dados; try{ dados = JSON.parse(res)||[]; }catch(e){ dados = []; }

    // ja existe assinatura neste checklist?
    temAssinatura = false;
    for(var i=0;i<dados.length;i++){
      if(/assinatura/i.test(String(dados[i].NOMEARQUIVO||''))){ temAssinatura = true; break; }
    }
    atualizarStatusAssinatura();

    if(!dados.length){
      box.innerHTML = '<div class="anexo-vazio">Nenhuma foto ou arquivo neste checklist ainda.</div>';
      return;
    }
    box.innerHTML = dados.map(function(a){
      var ch = String(a.CHAVEARQUIVO||'').replace(/'/g,"");
      var nm = String(a.NOMEARQUIVO||'').replace(/'/g,"");
      var ehAssina = /assinatura/i.test(nm);
      return '<div class="anexo-row">'+
        '<span class="ax-ic">'+(ehAssina ? '&#x270D;&#xFE0F;' : '&#x1F5BC;')+'</span>'+
        '<div style="flex:1;min-width:0;">'+
          '<div class="ax-nome">'+esc(a.NOMEARQUIVO||'arquivo')+'</div>'+
          '<div class="ax-meta">'+esc(a.DESCRICAO||'')+
             (a.NOMEUSU? ' &middot; '+esc(a.NOMEUSU):'')+
             (a.DHCAD? ' &middot; '+fmtDate(a.DHCAD):'')+'</div>'+
        '</div>'+
        '<button class="btn-mini" onclick="baixarAnexo(\''+(a.NUATTACH||'')+'\',\''+ch+'\',\''+nm+'\')">&#x2B07; Baixar</button>'+
      '</div>';
    }).join('');
  }, function(err){
    box.innerHTML = '<div class="anexo-vazio">Erro ao listar: '+esc(err)+'</div>';
  });
}

function enviarAnexo(){
  var arquivos = arquivosSelecionados();
  if(!arquivos.length){ toast("Escolha uma foto ou arquivo.", "err"); return; }

  var btn = document.getElementById('btnEnviarAnexo');
  btn.disabled = true; btn.innerHTML = 'Enviando...';

  var descBase = document.getElementById('anexoDesc').value || '';
  var entidade = anexoCtx.entidade, pk = anexoCtx.pk;
  var enviados = 0;

  var chain = Promise.resolve();
  arquivos.forEach(function(arq){
    chain = chain.then(function(){
      return enviarUmAnexo(entidade, pk, arq, descBase || arq.name).then(function(){ enviados++; });
    });
  });

  chain.then(function(){
    btn.disabled = false; btn.innerHTML = '&#x2B06; Enviar';
    toast(enviados + " arquivo(s) anexado(s) ao checklist #" + pk + "!", "ok");
    document.getElementById('anexoDesc').value = '';
    document.getElementById('anexoArquivo').value = '';
    document.getElementById('anexoCamera').value = '';
    document.getElementById('anexoNomes').textContent = '';
    carregarListaAnexos();
  }).catch(function(e){
    btn.disabled = false; btn.innerHTML = '&#x2B06; Enviar';
    toast("Erro ao anexar: " + (e.message||e), "err");
  });
}

/* nomeForcado: usado pela assinatura, que envia um Blob gerado do canvas
   (Blob nao tem .name como um arquivo escolhido pelo usuario). */
function enviarUmAnexo(entidade, pk, arquivo, descricao, nomeForcado){
  var nomeArq = nomeForcado || arquivo.name;
  var sessionkey = "ANEXO_SISTEMA_" + entidade + "_" + pk;
  var urlInit = "sessionUpload.mge?sessionkey=" + encodeURIComponent(sessionkey) + "&fitem=S&salvar=S&useCache=N";
  var urlSave = "sessionUpload.mge?salvar=S";

  if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 1) registrando sessionkey:", sessionkey); }catch(e){} }

  return fetch(urlInit, { method:"GET", credentials:"same-origin" })
    .then(function(r){ if(!r.ok){ throw new Error("registro da chave HTTP " + r.status); } return r.text(); })
    .then(function(){
      var fd = new FormData();
      fd.append("arquivo", arquivo, nomeArq);
      if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 2) enviando arquivo:", nomeArq, arquivo.size+" bytes"); }catch(e){} }
      return fetch(urlSave, { method:"POST", credentials:"same-origin", body: fd });
    })
    .then(function(r){ if(!r.ok){ throw new Error("upload HTTP " + r.status); } return r.text(); })
    .then(function(){
      var payload = {
        serviceName: "AnexoSistemaSP.salvar",
        requestBody: { params: {
            pkEntity:   String(pk),
            keySession: sessionkey,
            nameEntity: entidade,
            description: String(descricao).substring(0,20),   // limite de 20 chars
            keyAttach:  "", typeAcess: "ALL", typeApres: "GLO",
            nuAttach:   "", nameAttach: nomeArq,
            fileSelect: 1, oldFile: ""
        }}
      };
      if(DEBUG_ANEXO){ try{ console.log("[ANEXO] 3) AnexoSistemaSP.salvar:", JSON.stringify(payload)); }catch(e){} }
      return fetch("service.sbr?serviceName=AnexoSistemaSP.salvar&outputType=json", {
        method:"POST", credentials:"same-origin",
        headers:{ "Content-Type":"application/json" },
        body: JSON.stringify(payload)
      }).then(function(r){ return r.json(); });
    })
    .then(function(res){
      if(res && res.status === "1"){ return res; }
      throw new Error((res && res.statusMessage) ? res.statusMessage : JSON.stringify(res));
    });
}

/* ==================================================================== */
/* NAVEGACAO                                                             */
/* ==================================================================== */
function irPara(page, el){
  document.querySelectorAll('.mainnav .navitem').forEach(function(n){ n.classList.remove('act'); });
  if(el) el.classList.add('act');
  document.querySelectorAll('.page').forEach(function(p){ p.classList.remove('act'); });
  document.getElementById('page-'+page).classList.add('act');
  document.getElementById('bottombar').classList.toggle('act', page==='form');
  window.scrollTo(0,0);
}

function novoChecklist(el){
  limparForm();
  document.getElementById('formTitulo').textContent = 'Novo Checklist';
  document.getElementById('formSub').textContent = 'Preencha a identificacao da viagem e marque cada item.';
  document.getElementById('btnFotosForm').style.display = 'none';
  var nav = document.querySelectorAll('.mainnav .navitem')[1];
  irPara('form', el || nav);
}
function cancelarForm(){
  limparForm();
  irPara('lista', document.querySelectorAll('.mainnav .navitem')[0]);
}

/* ==================================================================== */
/* AUTOCOMPLETE - VEICULO (TGFVEI), MOTORISTA (TGFPAR), ROTA (TSIREG)    */
/* ==================================================================== */
function buscarVeiculo(termo){
  clearTimeout(acTimer);
  var list = document.getElementById('fVeicList');
  if(!termo || termo.length < 2){ list.style.display='none'; list.innerHTML=''; return; }
  acTimer = setTimeout(function(){
    var like = '%' + termo.toUpperCase() + '%';
    var q = "SELECT CODVEICULO, PLACA, MARCAMODELO FROM TGFVEI " +
            "WHERE (UPPER(PLACA) LIKE ? OR TO_CHAR(CODVEICULO) LIKE ?) AND ROWNUM <= 15 ORDER BY PLACA";
    executeQuery(q, [{value:like,type:"S"},{value:like,type:"S"}], function(res){
      var dados = JSON.parse(res);
      if(!dados || !dados.length){
        list.innerHTML='<div class="ac-item"><span class="ac-nome">Nenhum veiculo encontrado</span></div>';
        list.style.display='block'; return;
      }
      list.innerHTML = dados.map(function(v){
        var placa = (v.PLACA||'').replace(/'/g,"\\'");
        var mm = (v.MARCAMODELO||'').replace(/'/g,"\\'").replace(/"/g,'&quot;');
        return '<div class="ac-item" onclick="selVeiculo('+v.CODVEICULO+',\''+placa+'\',\''+mm+'\')">'+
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
function selVeiculo(cod, placa, mm){
  document.getElementById('fVeic').value = cod;
  document.getElementById('fVeicBusca').value = '';
  document.getElementById('fVeicList').style.display='none';
  var sel = document.getElementById('fVeicSel');
  sel.style.display='block';
  sel.innerHTML = '<div class="ac-selected"><span>'+cod+' - '+esc(placa)+(mm?' ('+esc(mm)+')':'')+'</span>'+
                  '<button onclick="limpaVeic()">&times;</button></div>';
}
function limpaVeic(){
  document.getElementById('fVeic').value='';
  document.getElementById('fVeicSel').style.display='none';
  document.getElementById('fVeicSel').innerHTML='';
}

function buscarMotorista(termo){
  clearTimeout(acTimer);
  var list = document.getElementById('fMotList');
  if(!termo || termo.length < 2){ list.style.display='none'; list.innerHTML=''; return; }
  acTimer = setTimeout(function(){
    var like = '%' + termo.toUpperCase() + '%';
    var q = "SELECT CODPARC, NOMEPARC FROM TGFPAR " +
            "WHERE (UPPER(NOMEPARC) LIKE ? OR TO_CHAR(CODPARC) LIKE ?) " +
            "  AND ATIVO='S' AND " + CAMPO_MOTORISTA + " = 'S' " +
            "  AND ROWNUM <= 15 ORDER BY NOMEPARC";
    executeQuery(q, [{value:like,type:"S"},{value:like,type:"S"}], function(res){
      var dados = JSON.parse(res);
      if(!dados || !dados.length){
        list.innerHTML='<div class="ac-item"><span class="ac-nome">Nenhum parceiro ativo marcado como motorista com esse nome/codigo</span></div>';
        list.style.display='block'; return;
      }
      list.innerHTML = dados.map(function(p){
        var nome = (p.NOMEPARC||'').replace(/'/g,"\\'").replace(/"/g,'&quot;');
        return '<div class="ac-item" onclick="selMotorista('+p.CODPARC+',\''+nome+'\')">'+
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
function selMotorista(cod, nome){
  document.getElementById('fMot').value = cod;
  document.getElementById('fMotBusca').value = '';
  document.getElementById('fMotList').style.display='none';
  var sel = document.getElementById('fMotSel');
  sel.style.display='block';
  sel.innerHTML = '<div class="ac-selected"><span>'+cod+' - '+esc(nome)+'</span>'+
                  '<button onclick="limpaMot()">&times;</button></div>';
}
function limpaMot(){
  document.getElementById('fMot').value='';
  document.getElementById('fMotSel').style.display='none';
  document.getElementById('fMotSel').innerHTML='';
}

function buscarRota(termo){
  clearTimeout(acTimer);
  var list = document.getElementById('fRotaList');
  if(!termo || termo.length < 2){ list.style.display='none'; list.innerHTML=''; return; }
  acTimer = setTimeout(function(){
    var like = '%' + termo.toUpperCase() + '%';
    var q = "SELECT CODREG, NOMEREG FROM TSIREG " +
            "WHERE (UPPER(NOMEREG) LIKE ? OR TO_CHAR(CODREG) LIKE ?) AND ROWNUM <= 15 ORDER BY NOMEREG";
    executeQuery(q, [{value:like,type:"S"},{value:like,type:"S"}], function(res){
      var dados = JSON.parse(res);
      if(!dados || !dados.length){
        list.innerHTML='<div class="ac-item"><span class="ac-nome">Nenhuma rota encontrada</span></div>';
        list.style.display='block'; return;
      }
      list.innerHTML = dados.map(function(r){
        var nome = (r.NOMEREG||'').replace(/'/g,"\\'").replace(/"/g,'&quot;');
        return '<div class="ac-item" onclick="selRota('+r.CODREG+',\''+nome+'\')">'+
               '<span class="ac-cod">'+r.CODREG+'</span>'+
               '<span class="ac-nome">'+esc(r.NOMEREG)+'</span></div>';
      }).join('');
      list.style.display='block';
    }, function(err){
      list.innerHTML='<div class="ac-item"><span class="ac-nome">Erro: '+esc(err)+'</span></div>';
      list.style.display='block';
    });
  }, 300);
}
function selRota(cod, nome){
  document.getElementById('fRota').value = cod;
  document.getElementById('fRotaBusca').value = '';
  document.getElementById('fRotaList').style.display='none';
  var sel = document.getElementById('fRotaSel');
  sel.style.display='block';
  sel.innerHTML = '<div class="ac-selected"><span>'+cod+' - '+esc(nome)+'</span>'+
                  '<button onclick="limpaRota()">&times;</button></div>';
}
function limpaRota(){
  document.getElementById('fRota').value='';
  document.getElementById('fRotaSel').style.display='none';
  document.getElementById('fRotaSel').innerHTML='';
}

document.addEventListener('click', function(e){
  if(!e.target.closest('.ac-wrap')){
    document.querySelectorAll('.ac-list').forEach(function(l){ l.style.display='none'; });
  }
});

/* ==================================================================== */
/* MONTAGEM DOS GRUPOS DE ITENS                                          */
/* Cada item tem 3 caixas (Bom / Ruim / N/A) e so aceita uma marcada.    */
/* ==================================================================== */
function montarGrupos(){
  var html = GRUPOS.map(function(g, gi){
    var linhas = g.itens.map(function(it){
      var opts = OPCOES.map(function(o){
        return '<button type="button" class="chk-opt '+o.cls+'" id="op_'+it.campo+'_'+o.valor+'" '+
               'onclick="marcar(\''+it.campo+'\','+o.valor+')" '+
               'aria-label="'+o.rotulo+'">'+o.rotulo+'</button>';
      }).join('');
      return '<div class="chk-row" id="row_'+it.campo+'">'+
               '<div class="chk-nome">'+it.nome+'</div>'+
               '<div class="chk-opts">'+opts+'</div>'+
             '</div>';
    }).join('');

    return '<div class="grp">'+
      '<div class="grp-head">'+
        '<div><span class="gh-tit">'+g.titulo+'</span><span class="gh-cnt" id="gcnt_'+gi+'"></span></div>'+
        '<button type="button" class="btn-todos" onclick="marcarGrupo('+gi+',1)">&#x2714; Tudo Bom</button>'+
      '</div>'+
      '<div class="chk-legenda"><span>Itens</span><span class="lg-opts"><span>Bom</span><span>Ruim</span><span>N/A</span></span></div>'+
      linhas +
    '</div>';
  }).join('');
  document.getElementById('gruposBox').innerHTML = html;
  document.getElementById('bbTotal').textContent = CAMPOS_ITENS.length;
}

/* Marca uma opcao. Clicar de novo na mesma opcao desmarca o item. */
function marcar(campo, valor){
  if(RESP[campo] === valor) delete RESP[campo];
  else RESP[campo] = valor;
  pintarItem(campo);
  atualizarProgresso();
}

function pintarItem(campo){
  var atual = RESP[campo];
  OPCOES.forEach(function(o){
    var b = document.getElementById('op_'+campo+'_'+o.valor);
    if(b) b.classList.toggle('sel', atual === o.valor);
  });
  var row = document.getElementById('row_'+campo);
  if(row){
    row.classList.toggle('ruim', atual === 2);
    row.classList.remove('pend');
  }
}

function marcarGrupo(gi, valor){
  GRUPOS[gi].itens.forEach(function(it){ RESP[it.campo] = valor; pintarItem(it.campo); });
  atualizarProgresso();
}

function atualizarProgresso(){
  var marcados = 0, ruins = 0;
  CAMPOS_ITENS.forEach(function(c){
    if(RESP[c]){ marcados++; if(RESP[c]===2) ruins++; }
  });
  document.getElementById('bbMarcados').textContent = marcados;
  document.getElementById('bbFill').style.width = Math.round(marcados/CAMPOS_ITENS.length*100) + '%';
  document.getElementById('bbRuins').textContent = ruins ? (ruins + ' item(ns) ruim(ns)') : '';

  GRUPOS.forEach(function(g, gi){
    var m = g.itens.filter(function(it){ return RESP[it.campo]; }).length;
    var el = document.getElementById('gcnt_'+gi);
    if(el) el.textContent = m + '/' + g.itens.length;
  });
}

/* Marca em amarelo os itens que ficaram sem resposta */
function destacarPendentes(){
  var primeiro = null;
  CAMPOS_ITENS.forEach(function(c){
    var row = document.getElementById('row_'+c);
    if(!row) return;
    var pend = !RESP[c];
    row.classList.toggle('pend', pend);
    if(pend && !primeiro) primeiro = row;
  });
  if(primeiro) primeiro.scrollIntoView({block:'center', behavior:'smooth'});
}

/* ==================================================================== */
/* TIPO DE MOVIMENTO - campos ENTRADA e SAIDA (lista de opcoes, 1=Sim)   */
/* Saida  -> so o KM inicial (o KM final ainda nao existe)               */
/* Entrada-> KM inicial E KM final, para calcular o km percorrido        */
/* ==================================================================== */
var tipoMov = null;   // 'S' = saida, 'E' = entrada, null = nao marcado

function marcarMov(t){
  tipoMov = (tipoMov === t) ? null : t;   // clicar de novo desmarca
  aplicarMov();
}

function aplicarMov(){
  var bS = document.getElementById('movSaida');
  var bE = document.getElementById('movEntrada');
  bS.classList.toggle('sel',  tipoMov === 'S');
  bE.classList.toggle('sel',  tipoMov === 'E');
  bS.classList.toggle('bloq', tipoMov === 'E');   // marcou entrada -> saida apagada
  bE.classList.toggle('bloq', tipoMov === 'S');

  var kmf = document.getElementById('fKmFin');
  var bloqFin = (tipoMov === 'S');   // unico bloqueio: KM final na saida
  kmf.disabled = bloqFin;
  if(bloqFin) kmf.value = '';

  // asterisco de obrigatorio some do campo bloqueado
  var rF = document.getElementById('reqKmFin');
  if(rF) rF.style.visibility = bloqFin ? 'hidden' : 'visible';
}

/* ==================================================================== */
/* SALVAR CHECKLIST                                                      */
/* ==================================================================== */
function salvarChecklist(){
  var codVeic = document.getElementById('fVeic').value;
  var codMot  = document.getElementById('fMot').value;
  var data    = document.getElementById('fData').value;

  if(!codVeic){ toast("Selecione o veiculo.", "err"); return; }
  if(!codMot){  toast("Selecione o motorista.", "err"); return; }
  if(!data){    toast("Informe a data.", "err"); return; }
  if(!tipoMov){ toast("Marque se e Saida ou Entrada do veiculo.", "err"); return; }

  var vKmIni = document.getElementById('fKmIni').value;
  var vKmFin = document.getElementById('fKmFin').value;
  if(!vKmIni){ toast("Informe o KM inicial.", "err"); document.getElementById('fKmIni').focus(); return; }
  if(tipoMov === 'E'){
    if(!vKmFin){ toast("Informe o KM final.", "err"); document.getElementById('fKmFin').focus(); return; }
    if(parseFloat(vKmFin) < parseFloat(vKmIni)){
      toast("O KM final nao pode ser menor que o KM inicial.", "err");
      document.getElementById('fKmFin').focus(); return;
    }
  }

  var faltando = CAMPOS_ITENS.filter(function(c){ return !RESP[c]; });
  if(faltando.length){
    destacarPendentes();
    toast(faltando.length + " item(ns) ainda sem resposta - os pendentes estao destacados.", "err");
    return;
  }

  var btn = document.getElementById('btnSalvar');
  btn.disabled = true; btn.innerHTML = 'Salvando...';
  function liberar(){ btn.disabled = false; btn.innerHTML = '&#x1F4BE; Salvar checklist'; }

  var editando = (checkEditId != null);

  // Cabecalho. Data em dd/mm/yyyy; campos Hora em HH:MM.
  var reg = {
    CODVEIC:   codVeic,
    MOTORISTA: codMot,
    DATA:      dataBR(data),
    OBSGERAL:  document.getElementById('fObs').value || ''
  };
  var rota = document.getElementById('fRota').value;
  var hs   = document.getElementById('fHrSaida').value;
  var hr   = document.getElementById('fHrRetorno').value;
  var kmi  = vKmIni;
  var kmf  = vKmFin;
  if(rota) reg.ROTA = rota;
  if(hs)   reg.HRSAIDA   = horaParaNumero(hs);     // "13:03" -> 1303
  if(hr)   reg.HRRETORNO = horaParaNumero(hr);

  // ENTRADA / SAIDA: lista de opcoes com um unico valor (1 = Sim).
  // Na edicao, o que nao esta marcado precisa ir vazio para limpar a coluna.
  if(tipoMov === 'E') reg.ENTRADA = 1; else if(editando) reg.ENTRADA = "";
  if(tipoMov === 'S') reg.SAIDA   = 1; else if(editando) reg.SAIDA   = "";

  if(kmi) reg.KMINI = kmi; else if(editando) reg.KMINI = "";
  if(kmf) reg.KMFIN = kmf; else if(editando) reg.KMFIN = "";

  // Itens: manda o valor marcado. Se estava marcado no banco e foi desmarcado, limpa.
  CAMPOS_ITENS.forEach(function(c){
    if(RESP[c]) reg[c] = RESP[c];
    else if(editando && RESP_ORIG[c]) reg[c] = "";
  });

  function gravar(proximoNum){
    var pkObj = editando ? { NUCHECK: checkEditId } : null;
    salvarRegistro(ENT_CHECK, "NUCHECK", pkObj, reg, function(res){
      liberar();
      var novoId = editando ? checkEditId : (proximoNum != null ? proximoNum : pkDoRetorno(res));
      checkEditId = novoId;
      RESP_ORIG = JSON.parse(JSON.stringify(RESP));

      var ruins = CAMPOS_ITENS.filter(function(c){ return RESP[c]===2; }).length;
      toast("Checklist #" + novoId + (editando ? " atualizado!" : " salvo!"), "ok");

      document.getElementById('formTitulo').textContent = 'Checklist #' + novoId;
      document.getElementById('btnFotosForm').style.display = 'inline-flex';

      if(editando){ return; }   // editando: continua no formulario

      // Novo checklist: abre a janela para foto/assinatura. Com assinatura
      // obrigatoria ela abre sempre; senao, so quando ha item ruim.
      // Ao fechar, volta para a lista de checklists.
      if(ruins > 0 || SEMPRE_PEDIR_FOTO || ASSINATURA_OBRIGATORIA){
        if(ruins > 0) toast(ruins + " item(ns) marcado(s) como Ruim. Anexe a foto.", "err");
        voltarAoFechar = true;
        abrirAnexos(ENT_CHECK, novoId, 'Checklist #' + novoId);
      } else {
        cancelarForm();
        carregarChecklists();
      }
    }, function(err){
      liberar();
      toast("Erro ao salvar: " + err, "err");
    }, (!editando && proximoNum != null) ? proximoNum : null);
  }

  if(editando || PK_AUTOINCREMENTO){ gravar(null); return; }

  // NUCHECK e campo texto: calcula o proximo numero antes de inserir
  proximoNucheck(function(prox){ gravar(prox); }, function(err){
    liberar(); toast("Erro ao gerar o numero do checklist: " + err, "err");
  });
}

/* Proximo numero para o NUCHECK (campo texto) */
function proximoNucheck(onOk, onErr){
  var q = "SELECT NVL(MAX(TO_NUMBER(NUCHECK)),0) + 1 AS PROX FROM AD_CHECKLIST " +
          "WHERE REGEXP_LIKE(NUCHECK, '^[0-9]+$')";
  executeQuery(q, [], function(res){
    var d; try{ d = JSON.parse(res)||[]; }catch(e){ d = []; }
    var prox = (d[0] && d[0].PROX) ? parseInt(d[0].PROX) : 1;
    onOk(prox);
  }, onErr);
}

function limparForm(){
  checkEditId = null;
  RESP = {}; RESP_ORIG = {};
  limpaVeic(); limpaMot(); limpaRota();
  document.getElementById('fVeicBusca').value = '';
  document.getElementById('fMotBusca').value = '';
  document.getElementById('fRotaBusca').value = '';
  document.getElementById('fData').value = new Date().toISOString().split('T')[0];
  document.getElementById('fHrSaida').value = '';
  document.getElementById('fHrRetorno').value = '';
  document.getElementById('fKmIni').value = '';
  document.getElementById('fKmFin').value = '';
  tipoMov = null; aplicarMov();
  document.getElementById('fObs').value = '';
  CAMPOS_ITENS.forEach(pintarItem);
  atualizarProgresso();
  document.getElementById('btnFotosForm').style.display = 'none';
}

/* ==================================================================== */
/* CONSULTA                                                              */
/* ==================================================================== */
/* Mostra na tabela o que o servidor devolveu quando nao da para ler como JSON
   (normalmente a mensagem de erro do banco), em vez de um "Erro" sem causa. */
function falhaConsulta(res){
  var bruto = String(res == null ? '' : res).replace(/<[^>]*>/g,' ').replace(/\s+/g,' ').trim();
  try { console.error("[CHECKLIST] resposta nao-JSON da consulta:", res); } catch(ex){}
  document.getElementById('lstBody').innerHTML =
    '<tr><td colspan="14" class="loading" style="text-align:left;white-space:normal;line-height:1.6;">' +
      '<strong>Erro ao ler dados.</strong><br>' +
      esc(bruto.substring(0,600) || '(o servidor nao devolveu mensagem)') +
    '</td></tr>';
}

function carregarChecklists(){
  var ini = document.getElementById('filtIni').value;
  var fin = document.getElementById('filtFin').value;
  if(!ini || !fin){ toast("Informe o periodo (data inicial e final).", "err"); return; }

  document.getElementById('lstBody').innerHTML = '<tr><td colspan="14" class="loading">Buscando...</td></tr>';

  var q =
    "SELECT C.NUCHECK, C.CODVEIC, V.PLACA, V.MARCAMODELO, C.MOTORISTA, P.NOMEPARC, " +
    "  C.DATA, C.ROTA, R.NOMEREG, C.HRSAIDA, C.HRRETORNO, C.KMINI, C.KMFIN, " +
    // OBSGERAL e um texto livre (CLOB): se o motorista digitar em varias linhas,
    // a quebra de linha vai crua para dentro da string JSON e quebra o parse.
    // Troca CR/LF por espaco e aspas duplas por simples ja no banco.
    "  REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR(C.OBSGERAL,1,1000)), CHR(13), ' '), CHR(10), ' '), '\"', '''') AS OBSGERAL, " +
    "  C.ENTRADA, C.SAIDA, C.TRATADO, " +
    "  NVL(AX.QTANEXO,0) AS QTANEXO, NVL(AX.QTASSINA,0) AS QTASSINA, " +
    CAMPOS_ITENS.map(function(c){ return "C."+c; }).join(", ") + " " +
    "FROM AD_CHECKLIST C " +
    "LEFT JOIN TGFVEI V ON V.CODVEICULO = C.CODVEIC " +
    "LEFT JOIN TGFPAR P ON P.CODPARC = C.MOTORISTA " +
    "LEFT JOIN TSIREG R ON R.CODREG = C.ROTA " +
    // Anexos agregados de uma vez so. Antes eram DUAS subconsultas correlacionadas
    // por linha (2 x N varreduras na TSIANX) - funcionava com poucos registros e
    // ficava pesado conforme o periodo cresce.
    "LEFT JOIN ( SELECT X.PKREGISTRO AS PKREG, COUNT(*) AS QTANEXO, " +
    "                   SUM(CASE WHEN UPPER(X.NOMEARQUIVO) LIKE 'ASSINATURA%' THEN 1 ELSE 0 END) AS QTASSINA " +
    "            FROM TSIANX X WHERE X.NOMEINSTANCIA = 'AD_CHECKLIST' " +
    "            GROUP BY X.PKREGISTRO ) AX " +
    "       ON AX.PKREG = C.NUCHECK || '_AD_CHECKLIST' " +
    "WHERE C.DATA BETWEEN ? AND ? " +
    "ORDER BY C.DATA DESC, C.NUCHECK DESC";
  var params = [{value: ini + " 00:00:00", type:"D"}, {value: fin + " 23:59:59", type:"D"}];

  executeQuery(q, params, function(res){
    var dados;
    try { dados = JSON.parse(res) || []; }
    catch(ePrim){
      // 2a tentativa: tira caracteres de controle (quebra de linha, tab) que o
      // usuario digitou num campo de texto e que deixam o JSON invalido.
      try { dados = JSON.parse(String(res).replace(/[\u0000-\u001F]/g, ' ')) || []; }
      catch(e){ return falhaConsulta(res); }
    }
    LST_ALL = dados.map(function(r){
      var ruins = 0, marcados = 0, listaRuins = [];
      GRUPOS.forEach(function(g){
        g.itens.forEach(function(it){
          var v = parseInt(r[it.campo]);
          if(v){ marcados++; if(v===2){ ruins++; listaRuins.push(it.nome.replace(/&[a-z]+;/g,'')); } }
        });
      });
      var kmi = parseFloat(r.KMINI)||0, kmf = parseFloat(r.KMFIN)||0;
      var obj = {
        NUCHECK: r.NUCHECK,
        CODVEIC: r.CODVEIC, PLACA: r.PLACA||'',
        VEICULO: (r.PLACA || ('#'+r.CODVEIC)) + (r.MARCAMODELO ? ' ('+r.MARCAMODELO+')' : ''),
        MOTORISTA: r.MOTORISTA, MOTORISTANOME: r.NOMEPARC || (r.MOTORISTA?('#'+r.MOTORISTA):'-'),
        DATA: r.DATA, ROTA: r.ROTA, ROTANOME: r.NOMEREG || (r.ROTA?('#'+r.ROTA):'-'),
        HRSAIDA: numeroParaHora(r.HRSAIDA), HRRETORNO: numeroParaHora(r.HRRETORNO),
        KMINI: kmi, KMFIN: kmf, RODADOS: (kmf>kmi ? kmf-kmi : 0),
        OBSGERAL: r.OBSGERAL||'',
        ENTRADA: r.ENTRADA, SAIDA: r.SAIDA, TRATADO: (parseInt(r.TRATADO)===1 ? 1 : 0),
        MOV: (parseInt(r.ENTRADA)===1 ? 'Entrada' : (parseInt(r.SAIDA)===1 ? 'Saida' : '-')),
        QTANEXO: parseInt(r.QTANEXO)||0, QTASSINA: parseInt(r.QTASSINA)||0,
        QTRUIM: ruins, QTMARC: marcados, LISTARUINS: listaRuins.join(', ')
      };
      CAMPOS_ITENS.forEach(function(c){ obj[c] = r[c]; });
      return obj;
    });

    document.getElementById('upd').textContent = "Atualizado: " + new Date().toLocaleTimeString('pt-BR');
    renderLista();
  }, function(err){
    document.getElementById('lstBody').innerHTML='<tr><td colspan="14" class="loading">Erro: '+esc(err)+'</td></tr>';
  });
}

function renderLista(){
  var termo = (document.getElementById('lstSrch').value||'').toLowerCase();
  LST_FIL = LST_ALL.filter(function(r){
    if(!termo) return true;
    return (r.VEICULO+' '+r.MOTORISTANOME+' '+r.ROTANOME+' '+r.OBSGERAL).toLowerCase().indexOf(termo) >= 0;
  });
  LST_FIL.sort(function(a,b){
    var x=a[srtC], y=b[srtC];
    if(srtC==='DATA'){ x=new Date(x)||0; y=new Date(y)||0; }
    if(srtC==='NUCHECK'){ x=parseInt(x)||0; y=parseInt(y)||0; }
    if(typeof x==='string'){ x=x.toLowerCase(); y=(y||'').toLowerCase(); }
    return (x>y?1:x<y?-1:0)*srtD;
  });

  var body = document.getElementById('lstBody');
  document.getElementById('lstCount').textContent = LST_FIL.length + ' checklist(s)';
  if(!LST_FIL.length){ body.innerHTML='<tr><td colspan="14" class="no-data">Nenhum checklist no periodo.</td></tr>'; return; }

  body.innerHTML = LST_FIL.map(function(r){
    var sit;
    if(r.QTMARC < CAMPOS_ITENS.length) sit = '<span class="badge b-inc" title="'+(CAMPOS_ITENS.length-r.QTMARC)+' item(ns) sem resposta">Incompleto</span>';
    else if(r.QTRUIM > 0) sit = '<span class="badge b-ruim" title="'+esc(r.LISTARUINS)+'">'+r.QTRUIM+' ruim(ns)</span>';
    else sit = '<span class="badge b-ok">OK</span>';

    var pl = String(r.PLACA||('#'+r.CODVEIC)).replace(/'/g,"");
    var mov = (r.MOV === 'Sa\u00edda' || r.MOV === 'Saida')
                ? '<span class="badge b-na">&#x2197; Sa&iacute;da</span>'
                : (r.MOV === 'Entrada' ? '<span class="badge b-na">&#x2199; Entrada</span>' : '-');
    var fotos = r.QTANEXO - r.QTASSINA;
    var reg = (fotos > 0 ? '<span class="badge b-na" title="'+fotos+' foto(s)/arquivo(s)">&#x1F4CE; '+fotos+'</span> ' : '') +
              (r.QTASSINA > 0
                 ? '<span class="badge b-ok" title="Checklist assinado">&#x270D;&#xFE0F; Assinado</span>'
                 : '<span class="badge b-inc" title="Sem assinatura do motorista">Sem assinatura</span>') +
              (r.TRATADO ? ' <span class="badge b-ok" title="Conferido pela gestao">&#x2714; Tratado</span>' : '');
    return '<tr class="row-click" ondblclick="editarCheck(\''+r.NUCHECK+'\')">'+
      '<td>'+esc(r.NUCHECK)+'</td>'+
      '<td>'+fmtDate(r.DATA)+'</td>'+
      '<td style="text-align:center">'+mov+'</td>'+
      '<td>'+esc(r.VEICULO)+'</td>'+
      '<td>'+esc(r.MOTORISTANOME)+'</td>'+
      '<td>'+esc(r.ROTANOME)+'</td>'+
      '<td>'+esc(r.HRSAIDA||'-')+'</td>'+
      '<td>'+esc(r.HRRETORNO||'-')+'</td>'+
      '<td style="text-align:right">'+(r.KMINI?num(r.KMINI):'-')+'</td>'+
      '<td style="text-align:right">'+(r.KMFIN?num(r.KMFIN):'-')+'</td>'+
      '<td style="text-align:right">'+(r.RODADOS?num(r.RODADOS):'-')+'</td>'+
      '<td style="text-align:center">'+sit+'</td>'+
      '<td style="text-align:center;white-space:nowrap">'+reg+'</td>'+
      '<td style="text-align:center;white-space:nowrap">'+
        '<button class="btn-edit" onclick="editarCheck(\''+r.NUCHECK+'\')" title="Abrir">&#x270F;&#xFE0F;</button> '+
        '<button class="btn-anexo" onclick="abrirAnexos(ENT_CHECK,\''+r.NUCHECK+'\',\''+pl+'\')" title="Fotos e arquivos">&#x1F4CE;</button> '+
        '<button class="btn-tratado'+(r.TRATADO?' ok':'')+'" onclick="alternarTratado(\''+r.NUCHECK+'\','+r.TRATADO+')" title="'+(r.TRATADO?'Conferido - clique para desmarcar':'Marcar como tratado/conferido')+'">&#x2714;</button> '+
        '<button class="btn-del" onclick="pedirExclusao(\''+r.NUCHECK+'\')" title="Excluir checklist">&#x1F5D1;&#xFE0F;</button>'+
      '</td>'+
    '</tr>';
  }).join('');
}
function srt(c){ if(srtC===c) srtD*=-1; else { srtC=c; srtD=1; } renderLista(); }

/* ==================================================================== */
/* EXCLUSAO DE CHECKLIST (DatasetSP.removeRecord)                        */
/* ==================================================================== */
var delAlvo = null;

function pedirExclusao(nucheck){
  var r = LST_ALL.filter(function(x){ return String(x.NUCHECK) === String(nucheck); })[0];
  if(!r){ toast("Registro nao encontrado na lista carregada.", "err"); return; }
  delAlvo = r.NUCHECK;
  document.getElementById('delResumo').innerHTML =
    '<strong>Checklist n&ordm; ' + esc(r.NUCHECK) + '</strong><br>' +
    esc(r.VEICULO) + '<br>' +
    esc(r.MOTORISTANOME) + '<br>' +
    fmtDate(r.DATA) + (r.MOV && r.MOV !== '-' ? ' &middot; ' + esc(r.MOV) : '') +
    (r.QTANEXO ? '<br>' + r.QTANEXO + ' anexo(s) vinculado(s)' : '');
  var b = document.getElementById('btnConfirmDel');
  b.disabled = false; b.innerHTML = '&#x1F5D1;&#xFE0F; Excluir';
  document.getElementById('delOverlay').style.display = 'flex';
}

function fecharExclusao(){
  document.getElementById('delOverlay').style.display = 'none';
  delAlvo = null;
}

function confirmarExclusao(){
  if(delAlvo == null) return;
  var nucheck = delAlvo;
  var b = document.getElementById('btnConfirmDel');
  b.disabled = true; b.innerHTML = 'Excluindo...';

  var payload = {
    serviceName: "DatasetSP.removeRecord",
    requestBody: {
      entityName: ENT_CHECK,
      standAlone: false,
      pks: [ { NUCHECK: String(nucheck) } ]
    }
  };

  fetch("service.sbr?serviceName=DatasetSP.removeRecord&outputType=json", {
    method: "POST", credentials: "same-origin",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  })
  .then(function(r){ return r.json(); })
  .then(function(res){
    if(res && res.status === "1"){
      LST_ALL = LST_ALL.filter(function(x){ return String(x.NUCHECK) !== String(nucheck); });
      fecharExclusao();
      renderLista();
      toast("Checklist #" + nucheck + " excluido.", "ok");
    } else {
      throw new Error((res && res.statusMessage) ? res.statusMessage : JSON.stringify(res));
    }
  })
  .catch(function(e){
    b.disabled = false; b.innerHTML = '&#x1F5D1;&#xFE0F; Excluir';
    toast("Erro ao excluir: " + (e.message || e), "err");
  });
}

/* ==================================================================== */
/* TRATADO - o gestor marca o checklist como conferido.                  */
/* Campo TRATADO (lista de opcoes, 1 = Sim). Vazio limpa a marcacao.     */
/* Alimenta tambem o painel "Resumo de Checklist" da tela de frota.      */
/* ==================================================================== */
function alternarTratado(nucheck, atual){
  var marcar = (parseInt(atual) !== 1);
  salvarRegistro(ENT_CHECK, "NUCHECK", { NUCHECK: nucheck }, { TRATADO: marcar ? 1 : "" },
    function(){
      for(var i=0;i<LST_ALL.length;i++){
        if(String(LST_ALL[i].NUCHECK) === String(nucheck)){ LST_ALL[i].TRATADO = marcar ? 1 : 0; break; }
      }
      renderLista();
      toast(marcar ? ("Checklist #" + nucheck + " marcado como tratado.")
                   : ("Checklist #" + nucheck + " voltou para pendente."), "ok");
    },
    function(err){ toast("Erro ao marcar como tratado: " + err, "err"); }
  );
}

/* Abre um checklist existente no formulario */
function editarCheck(nucheck){
  var r = LST_ALL.filter(function(x){ return String(x.NUCHECK)===String(nucheck); })[0];
  if(!r){ toast("Registro nao encontrado na lista carregada.", "err"); return; }

  limparForm();
  checkEditId = r.NUCHECK;

  if(r.CODVEIC) selVeiculo(r.CODVEIC, r.PLACA || ('#'+r.CODVEIC), '');
  if(r.MOTORISTA) selMotorista(r.MOTORISTA, r.MOTORISTANOME);
  if(r.ROTA) selRota(r.ROTA, r.ROTANOME);

  document.getElementById('fData').value = paraInputDate(r.DATA);
  document.getElementById('fHrSaida').value = r.HRSAIDA || '';       // ja vem "13:03"
  document.getElementById('fHrRetorno').value = r.HRRETORNO || '';
  document.getElementById('fKmIni').value = r.KMINI || '';
  document.getElementById('fKmFin').value = r.KMFIN || '';
  // aplicarMov depois dos valores: ele limpa o KM que ficar bloqueado
  tipoMov = (parseInt(r.ENTRADA) === 1) ? 'E' : ((parseInt(r.SAIDA) === 1) ? 'S' : null);
  aplicarMov();
  document.getElementById('fObs').value = r.OBSGERAL || '';

  RESP = {};
  CAMPOS_ITENS.forEach(function(c){
    var v = parseInt(r[c]);
    if(v) RESP[c] = v;
    pintarItem(c);
  });
  RESP_ORIG = JSON.parse(JSON.stringify(RESP));
  atualizarProgresso();

  document.getElementById('formTitulo').textContent = 'Checklist #' + r.NUCHECK;
  document.getElementById('formSub').textContent = r.VEICULO + '  |  ' + r.MOTORISTANOME;
  document.getElementById('btnFotosForm').style.display = 'inline-flex';
  irPara('form', document.querySelectorAll('.mainnav .navitem')[1]);
}

/* ==================================================================== */
/* INICIALIZACAO                                                         */
/* ==================================================================== */
(function init(){
  montarGrupos();
  ligarEventosAssinatura();

  var hoje = new Date();
  var ini = new Date(); ini.setDate(hoje.getDate() - 30);
  function fmt(d){ return d.toISOString().split('T')[0]; }
  document.getElementById('filtIni').value = fmt(ini);
  document.getElementById('filtFin').value = fmt(hoje);
  document.getElementById('fData').value = fmt(hoje);

  atualizarProgresso();
  carregarChecklists();
})();
</script>

</body>
</html>
