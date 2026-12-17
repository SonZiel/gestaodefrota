# 🚚 Gestão de Frota — Sankhya ERP

Sistema de **controle de frota** construído como telas HTML5/JSP dentro do **Sankhya ERP**. Ele substitui as planilhas e os formulários de papel da Logística por um fluxo único e integrado ao cadastro de veículos, parceiros e anexos do próprio ERP.

Diferente dos relatórios JSP tradicionais, que só **leem** dados, estas telas **gravam, editam e excluem** registros em tabelas customizadas (`AD_*`) e ainda disparam **alertas automáticos por e-mail**.

> **Resumo em uma frase:** o motorista preenche o checklist, a quilometragem entra no sistema, o sistema compara essa km com a próxima manutenção prevista e avisa a Logística antes de o veículo passar do ponto.

---

## 📑 Sumário

1. [Visão geral](#-visão-geral)
2. [O problema que resolve](#-o-problema-que-resolve)
3. [Componentes do projeto](#-componentes-do-projeto)
4. [Como o fluxo funciona (de ponta a ponta)](#-como-o-fluxo-funciona-de-ponta-a-ponta)
5. [Módulo 1 — Gestão de Frota](#-módulo-1--gestão-de-frota-gestaofrotajsp)
   - [Painel](#painel)
   - [Manutenções](#manutenções)
   - [Multas](#multas)
   - [Tacógrafo](#tacógrafo)
   - [Abastecimento](#abastecimento)
   - [Comprovantes](#comprovantes)
6. [Módulo 2 — Checklist de Veículos](#-módulo-2--checklist-de-veículos-checklistveiculosjsp)
7. [Sistema de alertas](#-sistema-de-alertas)
8. [Alertas por e-mail (procedure Oracle)](#-alertas-por-e-mail-procedure-oracle)
9. [Card de alertas para a tela inicial](#-card-de-alertas-para-a-tela-inicial)
10. [Modelo de dados](#-modelo-de-dados)
11. [Instalação](#-instalação)
12. [Arquitetura técnica](#-arquitetura-técnica)
13. [Lições aprendidas](#-lições-aprendidas)
14. [Estrutura do repositório](#-estrutura-do-repositório)
15. [Possíveis evoluções](#-possíveis-evoluções)

---

## 🎯 Visão geral

O projeto é composto por três entregas que conversam entre si através do banco de dados do Sankhya:

| Entrega | Para que serve | Quem usa |
|---|---|---|
| **Gestão de Frota** (`gestaofrota.jsp`) | Cadastro e consulta de manutenções, multas, tacógrafo e abastecimento, com painel gerencial | Logística / gestores |
| **Checklist de Veículos** (`checklistveiculos.jsp`) | Inspeção digital do veículo antes da saída e na chegada, com fotos e assinatura | Motoristas (tablet/celular) e supervisores |
| **Alertas automáticos** (`AD_ALERTA_MANUT_EMAIL.sql` + `cardalertasfrota.jsp`) | Avisar quando uma manutenção está próxima ou vencida | Logística, Estoque, TI |

O elo entre eles é a **quilometragem**: o motorista informa a km no checklist, e o sistema a compara com a km prevista da próxima manutenção.

Imagens:
<img width="1819" height="679" alt="Captura de tela 2026-12-17 084347" src="https://github.com/user-attachments/assets/be0ea556-fb83-421e-8868-0774d1252f5d" />
<img width="1897" height="898" alt="Captura de tela 2026-12-17 084511" src="https://github.com/user-attachments/assets/33033ae2-91b5-4f79-827e-ff01ebe9deff" />
<img width="1897" height="901" alt="Captura de tela 2026-12-17 084644" src="https://github.com/user-attachments/assets/7a615617-0112-479f-b7b8-847dcc316902" />
<img width="1867" height="858" alt="Captura de tela 2026-12-17 084933" src="https://github.com/user-attachments/assets/96604f4d-16ab-4d00-834b-21aa910ff1f7" />
<img width="1852" height="860" alt="Captura de tela 2026-12-17 085045" src="https://github.com/user-attachments/assets/7eba9d52-afb5-40b0-a28f-c95eea7860a3" />
<img width="1889" height="895" alt="Captura de tela 2026-12-17 085221" src="https://github.com/user-attachments/assets/a076cc5b-32c0-4fa6-8adb-ce368d626685" />

---

## 🧩 O problema que resolve

Antes, o controle era feito assim:

- **Planilhas manuais** de manutenção, multas e abastecimento, cada uma de um jeito, sem ligação com o cadastro de veículos do ERP.
- **Checklist em papel**, preenchido à caneta toda vez que o veículo saía e voltava. Difícil de consultar, fácil de perder, sem histórico pesquisável.
- **Nenhum aviso proativo**: a troca de óleo ou a revisão só era lembrada quando alguém percebia — ou quando o veículo já estava com a manutenção vencida.
- **Multas e anexos espalhados**: comprovantes em pastas, e-mails e papéis, sem vínculo com o veículo ou com o motorista.
- **Sem visão consolidada**: quanto a frota gasta por mês? Quanto vai para manutenção, multas e combustível? Qual veículo custa mais?

Com este sistema:

- ✅ Tudo fica **vinculado ao veículo** (`TGFVEI`) e ao **motorista** (`TGFPAR`) do cadastro oficial.
- ✅ O histórico é **pesquisável, filtrável e exportável** (CSV).
- ✅ As manutenções são **avisadas antes** de vencerem, por tela e por e-mail.
- ✅ Itens ruins do checklist viram **pendências visíveis** no painel, com botão para já abrir a manutenção.
- ✅ Comprovantes (notas, boletos, fotos, assinaturas) ficam **anexados ao registro** e consolidados em uma aba única.
- ✅ O gestor enxerga **custos por tipo, por mês e por veículo** em gráficos.

---

## 🧱 Componentes do projeto

```
┌───────────────────────────┐        ┌───────────────────────────┐
│  checklistveiculos.jsp    │        │      gestaofrota.jsp      │
│  (motorista preenche)     │        │  (Logística gerencia)     │
└─────────────┬─────────────┘        └─────────────┬─────────────┘
              │ grava                              │ grava / lê
              ▼                                    ▼
        ┌─────────────┐   ┌──────────────┐  ┌──────────────┐  ┌─────────────────┐
        │ AD_CHECKLIST│   │ AD_MANUTVEIC │  │ AD_MULTASVEIC│  │ AD_TACOGRAFO     │
        │  (km, itens)│   │ (manutenção) │  │   (multas)   │  │ AD_ABASTECIMENTO │
        └──────┬──────┘   └──────┬───────┘  └──────────────┘  └─────────────────┘
               │                 │
               └───────┬─────────┘
                       ▼
        ┌────────────────────────────────────┐
        │  Regra de alerta: km atual (checklist)│
        │  x km prevista (manutenção)          │
        └───────┬──────────────────┬───────────┘
                ▼                  ▼
   ┌──────────────────────┐  ┌──────────────────────────┐
   │ Painel e card na tela │  │ Procedure AD_ALERTA_MANUT │
   │ inicial do Sankhya    │  │ _EMAIL (Ação Agendada)    │
   └──────────────────────┘  └──────────────────────────┘
```

---

## 🔄 Como o fluxo funciona (de ponta a ponta)

### 1. Registrar a manutenção e prever a próxima

Quando a Logística lança uma manutenção (por exemplo, uma troca de óleo), ela informa, além do valor e do fornecedor, a **km em que o serviço foi feito** e a **km prevista para o próximo serviço** (`QUILOPREV`). Exemplo: troca feita aos 190.474 km, próxima prevista aos 195.474 km.

### 2. O motorista registra a km no checklist

Toda vez que o veículo sai ou chega, o motorista abre o checklist no tablet, informa o veículo, a rota e a **quilometragem** (`KMINI`/`KMFIN`), marca cada item como Bom, Ruim ou N/A, tira fotos e assina.

### 3. O sistema compara as duas informações

A **km atual** do veículo é a maior `KMFIN` registrada em `AD_CHECKLIST` para aquele veículo. Para cada veículo e tipo de serviço, o sistema pega a **última manutenção** e calcula:

```
faltam = QUILOPREV (última manutenção) − KMFIN (maior km do checklist)
```

### 4. O alerta é classificado por faixa

| Faltam | Situação | Cor |
|---|---|---|
| ≤ 500 km | **AVISO** | 🔵 Azul |
| ≤ 250 km | **AVISO** (mais próximo) | 🟡 Âmbar |
| ≤ 50 km | **ATENÇÃO** | 🟠 Laranja |
| < 0 km | **VENCIDO** | 🔴 Vermelho |

*(As faixas são constantes configuráveis no topo do script.)*

### 5. O aviso chega a quem precisa

- Na **tela**: bloco de alertas no Painel e card na tela inicial do Sankhya.
- Por **e-mail**: uma procedure agendada envia a lista de alertas para os destinatários configurados, com as cores e valores iguais aos da tela.

### 6. O ciclo se fecha

Um item marcado como **Ruim** no checklist aparece no "Resumo de Checklist" do Painel. Dali, o gestor clica em **Abrir manutenção** (que já abre o formulário com o veículo preenchido) ou em **Realizado** quando o problema foi resolvido. Ao registrar a manutenção, o ciclo recomeça no passo 1.

---

## 📊 Módulo 1 — Gestão de Frota (`gestaofrota.jsp`)

Tela única com abas: **Painel · Manutenções · Multas · Tacógrafo · Abastecimento · Comprovantes**. Dentro de Manutenções, Multas, Tacógrafo e Abastecimento há dois modos: **Consultar** e **Novo / Editar**.

### Painel

Visão gerencial com período de análise e filtro por veículo.

**Cards de indicadores**
- Gasto em manutenções (e média por manutenção)
- Manutenções registradas no período
- Total em multas
- Multas registradas (e quantas estão em aberto)
- Gasto em abastecimento (valor efetivamente pago, considerando desconto)
- Veículos com movimento (manutenção + multa + abastecimento)

**Gráficos**
- **Gastos por tipo** (rosca): trocas de óleo, pneus, preventivas, corretivas, freios, outros serviços **e abastecimento**.
- **Custo mensal** (barras): manutenções × multas × abastecimento, mês a mês.

**Alertas**
- Bloco "Alertas de Manutenção e Tacógrafo", ordenado do mais urgente para o menos urgente.

**Pendências**
- **Manutenções pendentes** e **Multas pendentes**, lado a lado, com baixa rápida.

**Resumo de Checklist**
- Lista os checklists com **algum item marcado como Ruim**, mostrando veículo, data, motorista, itens ruins (em badges vermelhos) e a observação geral.
- Botão **Abrir manutenção**: leva para a aba Manutenções, no modo Nova, com o veículo já preenchido.
- Botão **Realizado**: marca o checklist como tratado e o remove do painel.

### Manutenções

Registra cada serviço feito na frota.

| Campo | Descrição |
|---|---|
| Veículo | Autocomplete por placa/código (cadastro `TGFVEI`) |
| Data | Data da manutenção |
| Tipo de serviço | Troca de óleo · Pneus · Manutenções preventivas · Manutenções corretivas · Freios · Outros serviços |
| Km atual / Km anterior | Quilometragem do serviço e do serviço anterior |
| Descrição | O que foi feito |
| Valor gasto | Custo total; com opção de **parcelas** (1 a 12) e valor da parcela |
| Fornecedor | Autocomplete de parceiros (`TGFPAR`) |
| Próxima manutenção | Data prevista e **km prevista** (base dos alertas) |
| Pendente | Caixa de marcar para serviços ainda não resolvidos |
| Observação | Texto livre |

**Na consulta:** filtro por período, **por veículo e por tipo de serviço**, busca livre, ordenação por coluna, exportação CSV, edição, exclusão, anexo (clipe) e baixa rápida de pendência (✔).

### Multas

Controle de infrações de trânsito por veículo e motorista.

| Campo | Descrição |
|---|---|
| Veículo / Motorista | Veículo da frota e motorista responsável (autocomplete só com parceiros marcados como motorista) |
| Data e valor | Data da infração e valor |
| Tipo de infração | Lista com 13 opções (uso de celular, velocidade, estacionamento proibido, CNH vencida, avanço de sinal, etc.) |
| Gravidade | Leve · Média · Grave · Gravíssima |
| Local | Onde ocorreu |
| RENAINF · AIT · Órgão autuador | Dados do auto de infração |
| Condutor identificado? | Sim / Não |
| Multa paga? | Sim / Não, com atalho **"marcar paga"** na grid |
| Pendente | Caixa de marcar |
| Observação | Texto livre |

**Na consulta:** filtro por período e **por tipo de infração**, busca livre, CSV, edição, exclusão, anexo (para guardar o auto e o comprovante de pagamento), baixa rápida de pendência e atalho de pagamento.

### Tacógrafo

Controle do vencimento da **aferição do tacógrafo** de cada veículo.

- Cadastro com veículo, data de vencimento e data do registro.
- A consulta mostra **sempre o registro mais recente de cada veículo**, com os **dias restantes** e a situação.
- Alertas por **data**: 30, 15 e 5 dias antes; depois, vencido.
- Filtro por situação, busca, CSV e anexo do certificado.

### Abastecimento

Substitui a planilha de acompanhamento de abastecimento.

| Campo | Descrição |
|---|---|
| Veículo | Autocomplete da frota |
| **Motorista** | Autocomplete listando **somente parceiros ativos marcados como motorista** (`TGFPAR.MOTORISTA = 'S'`) |
| Data | Data do abastecimento |
| Tipo | Água desmineralizada · Arla · Gasolina · Diesel |
| Valor | Valor do abastecimento |
| Valor com desconto | Valor efetivamente pago, quando há desconto |

**Na consulta:** filtro por período, veículo e tipo; busca livre (inclui motorista); CSV; anexo da nota; **linha de TOTAL** no rodapé respeitando todos os filtros. O total de abastecimento também alimenta os cards e os gráficos do Painel.

### Comprovantes

Aba que **consolida todos os anexos** das quatro origens (Manutenção, Multa, Tacógrafo e Abastecimento) em uma única lista:

- origem, número do registro, nome do arquivo, descrição, quem anexou e quando;
- filtro por origem e busca;
- botão para **baixar** o arquivo.

---

## ✅ Módulo 2 — Checklist de Veículos (`checklistveiculos.jsp`)

Versão digital do formulário em papel que o motorista preenchia a caneta a cada saída e chegada. Foi desenhada para ser **intuitiva e usável em tablet ou celular**.

### Cabeçalho do checklist

Veículo, motorista, data, rota, tipo de movimento (**Saída** ou **Entrada**), hora de saída, hora de retorno, **KM inicial** e **KM final**.

**Regras do movimento**
- Marcar **Saída** ou **Entrada** é obrigatório, e os dois são mutuamente exclusivos.
- **Saída:** KM inicial obrigatório; KM final fica bloqueado.
- **Entrada:** KM inicial e KM final obrigatórios, e o KM final não pode ser menor que o inicial — o sistema precisa calcular os **km rodados**.

### 40 itens em 8 grupos

Cada item é marcado como **Bom**, **Ruim** ou **N/A**, com botão **"Tudo Bom"** por grupo para agilizar.

| # | Grupo | Itens |
|---|---|---|
| 1 | Principais | Documento do veículo, EPC's, EPI's |
| 2 | Motor / Transmissão / Direção | Bateria, caixa de marchas, câmbio, cano de descarga, embreagem, nível de água, nível de óleo |
| 3 | Vidros | Limpador de para-barro, limpador de para-brisa, vidro retrovisor, vidros das portas |
| 4 | Rodas | Alinhamento da direção, balanceamento, estepe, freios, pneus, rodas |
| 5 | Iluminação | Faróis, farolete, lanterna traseira, luz de ré, luzes de baú, seta dianteira, seta traseira |
| 6 | Lataria | Lataria, limpeza, painel de instrumentos |
| 7 | Arrefecimento | Ar condicionado, sistema a água, sistema a ar |
| 8 | Acessórios | Buzina, chave de roda, cintos de segurança, extintores de incêndio, faixa refletiva, macaco, triângulo |

Uma barra de progresso acompanha o preenchimento, e há um campo de **observação geral**.

### Fotos e assinatura

Depois de salvar, abre uma janela para:

- **anexar fotos** do veículo (registro fotográfico);
- **assinar com o dedo** em uma caixa de assinatura (canvas), que vira imagem e é anexada ao registro;
- **a conclusão é bloqueada enquanto não houver assinatura do motorista**.

### Listagem para o gestor

- Filtro por período e busca por placa, motorista ou rota.
- Colunas: número, data, movimento, veículo, motorista, rota, km inicial/final, **km rodados**, **situação** (OK ou "N ruim(ns)") e **registros** (quantidade de fotos e se está **Assinado**).
- Ações: editar, anexos, **✔ marcar como tratado** (toggle) e excluir (com confirmação).

### Integração com a Gestão de Frota

- A **maior `KMFIN`** do checklist é a **km atual** usada nos alertas de manutenção.
- Checklists com itens **Ruins** e ainda não tratados aparecem no **Resumo de Checklist** do Painel.

---

## 🔔 Sistema de alertas

Há **duas fontes** de alerta, combinadas numa lista única e ordenada por urgência:

### Alertas por quilometragem (manutenção)

- **Km atual:** maior `KMFIN` do veículo em `AD_CHECKLIST`.
- **Km prevista:** `QUILOPREV` da **última** manutenção de cada combinação veículo + tipo de serviço.
- Faixas: **500 km**, **250 km**, **50 km** e **vencido**.
- Veículo **sem checklist** não gera alerta (não há km para comparar).

### Alertas por data (tacógrafo)

- Faixas: **30**, **15** e **5 dias** antes do vencimento, e **vencido**.

Cada linha traz uma etiqueta (**AVISO / ATENÇÃO / VENCIDO**) e a lista é ordenada do mais urgente para o menos urgente.

---

## 📧 Alertas por e-mail (procedure Oracle)

A procedure **`AD_ALERTA_MANUT_EMAIL`** aplica a mesma regra de quilometragem da tela e envia um e-mail HTML com a lista de alertas.

- **Sem parâmetros**: pode ser apontada direto numa **Ação Agendada** do Sankhya (tipo "Procedure de banco de dados").
- **Somente lê** `AD_MANUTVEIC`, `AD_CHECKLIST` e `TGFVEI`; **só grava** na fila de e-mails do Sankhya (`TMDFMG`) — um registro por destinatário.
- Os destinatários ficam **fixos dentro da procedure** (edite a lista para o seu ambiente).
- Se um veículo continua em alerta, ele é reenviado a cada execução — de propósito, para que a Logística não esqueça.
- O resultado da execução sai por `DBMS_OUTPUT.PUT_LINE` (sem alerta, sucesso ou erro), e a exceção é capturada para **não derrubar a rotina agendada**.

**Teste manual** (SQL Developer, com `DBMS_OUTPUT` ligado):

```sql
BEGIN
  AD_ALERTA_MANUT_EMAIL;
END;
/
```

> ⚠️ Se executar o script no SQL Developer como *Worksheet*, mantenha o `SET DEFINE OFF;` no topo (o `&nbsp;` do HTML dispara um prompt de variável de substituição). Para compilar no *editor de objeto*, use a versão **sem** essa linha.

---

## 🖥️ Card de alertas para a tela inicial

`cardalertasfrota.jsp` é um card independente (**590 × 448 px**, Cartão Inteligente) que mostra só os alertas de manutenção por km:

- resumo por faixa no topo (Vencidas · Atenção · 250 km · 500 km);
- lista rolável com os veículos;
- rodapé com a hora da última atualização;
- clique na linha abre a tela de Manutenções no registro correspondente.

O Sankhya recarrega o card sozinho pelo campo **"Tempo p/ atualização"** do componente.

---

## 🗄️ Modelo de dados

Todas as tabelas são criadas pelo **Dicionário de Dados** do Sankhya (instância com o mesmo nome da tabela). Campos "Lista de Opções" guardam o código numérico, e a tela traduz para o texto.

### `AD_MANUTVEIC` — Manutenções

| Campo | Descrição |
|---|---|
| `NUMANU` (PK) | Número da manutenção |
| `TGFVEIC` | Veículo (→ `TGFVEI.CODVEICULO`) |
| `DTMAN` | Data da manutenção |
| `TIPSERV` | 1=Troca de óleo · 2=Pneus · 3=Preventivas · 4=Corretivas · 5=Freios · 6=Outros |
| `QUILOM` / `QUILOMANT` | Km atual / km anterior |
| `DESCSERV` | Descrição do serviço |
| `VLRGASTO` | Valor gasto |
| `DTPROXMANU` / `QUILOPREV` | Data e **km** previstas para a próxima manutenção |
| `CODPARC` | Fornecedor (→ `TGFPAR`) |
| `PARCELA` / `VLRPARC` | Nº de parcelas (1–12) e valor da parcela |
| `PENDENTE` | 1 = pendente |
| `OBSERV` · `DTREGIS` · `USUALTER` | Observação, data do registro, último usuário que alterou |

### `AD_MULTASVEIC` — Multas

| Campo | Descrição |
|---|---|
| `NUMULTA` (PK) | Número da multa |
| `CODVEIC` · `CODMOT` | Veículo e motorista (→ `TGFPAR`) |
| `DTMULTA` · `VALOR` · `LOCAL` | Data, valor e local |
| `TIPOINFRA` | Tipo da infração (lista de 13 opções) |
| `GRAVIDADE` | 1=Leve · 2=Média · 3=Grave · 4=Gravíssima |
| `RENAINF` · `AIT` · `ORGAUT` | Dados do auto de infração |
| `CONDUIND` · `MULTPAG` | Condutor identificado? / multa paga? (S/N) |
| `PENDENTE` | 1 = pendente |
| `OBSERV` · `DTREGIS` · `USUALTER` | Observação, data do registro, último usuário que alterou |

### `AD_TACOGRAFO` — Tacógrafo

| Campo | Descrição |
|---|---|
| `NROREGISTRO` (PK) | Número do registro |
| `CODVEIC` | Veículo |
| `DTVENC` | Data de vencimento |
| `DTREGISTRO` | Data do registro |

### `AD_ABASTECIMENTO` — Abastecimento

| Campo | Descrição |
|---|---|
| `NROREG` (PK) | Número do registro |
| `CODVEIC` | Veículo |
| `MOTORISTA` | Motorista (`CODPARC` de quem tem `TGFPAR.MOTORISTA = 'S'`) |
| `DTABAST` | Data |
| `TIPO` | 1=Água desmineralizada · 2=Arla · 3=Gasolina · 4=Diesel |
| `VLRABAST` / `VLRDESCON` | Valor e valor com desconto |

### `AD_CHECKLIST` — Checklist

- **Cabeçalho:** `NUCHECK` (PK, texto — a tela calcula MAX+1), `CODVEIC`, `MOTORISTA`, `DATA`, `ROTA`, `HRSAIDA`, `HRRETORNO`, `KMINI`, `KMFIN`, `OBSGERAL`.
- **Movimento:** `SAIDA` e `ENTRADA` (caixas de marcar, valor 1).
- **Tratativa:** `TRATADO` (1 = checklist conferido/resolvido).
- **40 itens**, todos com 1=Bom · 2=Ruim · 3=N/A: `DOCVEIC`, `EPC`, `EPI`, `BATERIA`, `CAIXAMAR`, `CAMBIO`, `CANODESC`, `EMBREAGEM`, `NIVAGUA`, `NIVOLEO`, `LIMPARBAR`, `LIMPARBRISA`, `VIDRORETRO`, `VIDRODAPORT`, `ALINHADIRE`, `BALANCEA`, `ESTEPE`, `FREIOS`, `PNEUS`, `RODAS`, `FAROIS`, `FAROLETE`, `LANTRASE`, `LUZRE`, `LUZBAU`, `SETADIAN`, `SETATRAS`, `LATARIA`, `LIMPEZA`, `PAINDEINSTR`, `ARCONDI`, `SISTEMAGUA`, `SISTEMAR`, `BUZINA`, `CHAVRODA`, `CINTSEGU`, `EXTINCED`, `FAIXAREFLET`, `MACACO`, `TRIANGULO`.

### Tabelas nativas do Sankhya utilizadas

| Tabela | Uso |
|---|---|
| `TGFVEI` | Cadastro de veículos (placa, marca/modelo) |
| `TGFPAR` | Parceiros: fornecedores e motoristas (`MOTORISTA = 'S'`) |
| `TSIREG` | Rotas / regiões |
| `TSIANX` | Anexos (`NOMEINSTANCIA` + `PKREGISTRO = '<pk>_<ENTIDADE>'`) |
| `TSIUSU` | Usuários (quem anexou) |
| `TMDFMG` | Fila de e-mails |

---

## ⚙️ Instalação

### Pré-requisitos

- Sankhya ERP com acesso ao **Dicionário de Dados** e ao **Construtor de Componentes**.
- Permissão para criar tabelas `AD_*` e cadastrar componentes HTML5.
- Para o e-mail: configuração de SMTP no Sankhya e permissão para criar **Ações Agendadas**.

### Passo a passo

1. **Criar as tabelas** no Dicionário de Dados, conforme o [modelo de dados](#-modelo-de-dados): `AD_MANUTVEIC`, `AD_MULTASVEIC`, `AD_TACOGRAFO`, `AD_ABASTECIMENTO` e `AD_CHECKLIST`. Os campos de lista de opções precisam ter exatamente os códigos descritos acima.
2. **Cadastrar as telas** em *Construtor de Componentes* → componente **HTML5**, subindo o arquivo `.jsp` pelo botão de importar e informando o arquivo como **ponto de entrada**:
   - `gestaofrota.jsp`
   - `checklistveiculos.jsp`
3. **Cadastrar o card** `cardalertasfrota.jsp` como componente HTML5 com **Cartão Inteligente** ligado, resolução **590 × 448** e "Tempo p/ atualização" em minutos.
4. **Criar a procedure** `AD_ALERTA_MANUT_EMAIL` no Oracle, ajustando os destinatários e o código SMTP (`CODSMTP`) do seu ambiente.
5. **Testar manualmente** a procedure e, se o e-mail chegar certo, criar a **Ação Agendada** apontando para ela.
6. **Ajustar as constantes** de configuração no topo do script, se necessário:

```javascript
var ENT_MANUT = "AD_MANUTVEIC";
var ENT_MULTA = "AD_MULTASVEIC";
var ENT_TACO  = "AD_TACOGRAFO";
var ENT_CHECK = "AD_CHECKLIST";
var ENT_ABAST = "AD_ABASTECIMENTO";

var ALERTA_KM_1 = 500, ALERTA_KM_2 = 250, ALERTA_KM_3 = 50;   // faixas por km
var ALERTA_TACO_1 = 30, ALERTA_TACO_2 = 15, ALERTA_TACO_3 = 5; // faixas por dias

var TRATADO_ATIVO = true;  // false se o campo TRATADO ainda não existir
```

> **Importante:** não é possível publicar JSPs auxiliares no servidor do Sankhya. Por isso **cada tela é um arquivo único e autossuficiente** (HTML, CSS e JavaScript juntos).

---

## 🛠️ Arquitetura técnica

| Camada | Tecnologia |
|---|---|
| Interface | HTML5 + CSS + JavaScript puro, dentro de JSP |
| Gráficos | Chart.js 4.4 (rosca e barras) |
| Leitura de dados | `executeQuery(sql, params, onOk, onErr)`, helper injetado pela tag `<snk:load/>` |
| Gravação | `DatasetSP.save` (insert/update) via `service.sbr` |
| Exclusão | `DatasetSP.removeRecord` |
| Anexos | `sessionUpload.mge` + `AnexoSistemaSP.salvar` / `AnexoSistemaSP.baixar` (tabela `TSIANX`) |
| Alertas por e-mail | Oracle PL/SQL + fila `TMDFMG` + Ação Agendada |
| Usuário logado | Capturado no JSP e gravado em `USUALTER` |

**Como a gravação funciona (`DatasetSP.save`)**

- `fields` começa pelo campo da PK (posição 0, sem valor); `values` é indexado a partir de 1.
- **Update:** o registro leva um bloco `pk: { NOME_PK: valor }`.
- **Insert:** sem o bloco `pk` — a chave é gerada pelo servidor e volta em `responseBody.result[0][0]`.

**Como o anexo funciona (3 etapas)**

1. `GET sessionUpload.mge?sessionkey=ANEXO_SISTEMA_<entidade>_<pk>&fitem=S&salvar=S&useCache=N` registra a chave na sessão.
2. `POST` multipart (campo `arquivo`) para `sessionUpload.mge?salvar=S`.
3. `POST service.sbr?serviceName=AnexoSistemaSP.salvar` vincula o arquivo ao registro.

**Como o download funciona (2 etapas)**

1. `AnexoSistemaSP.baixar` devolve uma **chave de sessão** (`ARQUIVOANEXO<hash>`).
2. A tela navega para `visualizadorArquivos.mge?chaveArquivo=<chave>&forcarDownload=S`. A nova aba é aberta **antes** do `fetch`, para o navegador não bloquear como pop-up.

---

## 📚 Lições aprendidas

Problemas reais encontrados durante o desenvolvimento e como foram resolvidos — úteis para quem for fazer algo parecido no Sankhya.

| Problema | Causa | Solução |
|---|---|---|
| `ORA-00001` ao editar | A PK estava dentro de `values` | PK no bloco `pk: {}` do record; sem `pk` = insert |
| Anexo gravava vazio | Campo binário `IMG` e a macro `$file.session.key{}` não são interpretados pelo `DatasetSP.save` | Abandonar o campo binário e usar o fluxo nativo da `TSIANX` via `AnexoSistemaSP` |
| Upload não funcionava | `sessionUpload.mge` só aceita o arquivo em **duas chamadas** | Primeiro `GET` para registrar a chave, depois `POST` multipart |
| Download não abria | A `CHAVEARQUIVO` do banco não é a chave de sessão esperada | Obter a chave com `AnexoSistemaSP.baixar` antes do visualizador |
| "Erro ao ler dados" na grid | **Quebra de linha** em campo de texto livre invalida o JSON | Limpar no SELECT com `REPLACE(... CHR(13), CHR(10), CHR(9) ...)` |
| Campo de hora dava erro de conversão | Tipo "Hora" do Sankhya não aceita texto `"13:03"` | Gravar como número `HHMM` (1303) e converter na leitura |
| Lista do autocomplete cortada | `overflow: hidden` no card | Usar `overflow: visible` |
| Prompt de variável no SQL Developer | O `&nbsp;` do HTML na procedure | `SET DEFINE OFF;` no topo do script |
| `ORA-00922` ao compilar | `SET DEFINE OFF` não é PL/SQL válido no editor de objeto | Manter duas versões do script |
| Ação Agendada não aceitava a procedure | Procedure com parâmetros | Reescrever **sem parâmetros**, com saída por `DBMS_OUTPUT` |

**Regra de ouro para qualquer tela que leia texto livre via `executeQuery`:**

```sql
REPLACE(REPLACE(REPLACE(TO_CHAR(SUBSTR(campo,1,500)),CHR(13),' '),CHR(10),' '),CHR(9),' ')
```

---

## 📁 Estrutura do repositório

```
.
├── README.md
├── gestaofrota.jsp                 # Painel, manutenções, multas, tacógrafo, abastecimento, comprovantes
├── checklistveiculos.jsp           # Checklist digital com fotos e assinatura
├── cardalertasfrota.jsp            # Card 590x448 de alertas para a tela inicial
├── sql/
│   ├── AD_ALERTA_MANUT_EMAIL.sql               # Versão para Worksheet (com SET DEFINE OFF)
│   └── AD_ALERTA_MANUT_EMAIL_editor_objeto.sql # Versão para o editor de objeto
└── docs/
    └── img/                        # Capturas de tela (veja a observação abaixo)
```

> 🔒 **Antes de publicar:** capturas de tela podem expor placas, nomes de motoristas e valores reais. Desfoque esses dados (ou use dados fictícios) antes de subir as imagens. O mesmo vale para os **e-mails dos destinatários** e o `CODSMTP` dentro da procedure — troque por valores de exemplo no repositório público.

---

## 🚀 Possíveis evoluções

- Incluir os alertas de **tacógrafo** no card da tela inicial (hoje ele mostra só os de km) e no e-mail.
- Filtro rápido **"só pendentes / só não tratados"** na listagem do checklist.
- **Observação por item** no checklist, com uma tabela filha (`AD_CHECKLISTOBS`) em vez de dezenas de colunas novas.
- Bloquear os campos de **hora de saída/retorno** conforme o tipo de movimento, como já é feito com a km.
- Destinatários do e-mail em uma **tabela de configuração**, em vez de fixos na procedure.
- Indicador de **custo por km rodado** por veículo, cruzando abastecimento, manutenção e os km do checklist.

---

## 👤 Autoria

Desenvolvido por **Jesiel** — Desenvolvedor na **Tradipar**, para uso da Logística, sobre o Sankhya ERP.
