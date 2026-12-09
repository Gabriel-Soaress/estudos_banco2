# 🤖 DIRETRIZES OBRIGATÓRIAS DO AGENTE (BANCO DE DADOS II — ORACLE SQL & PL/SQL)

Este documento define as regras estritas, as restrições da disciplina, o estilo pedagógico e o mapa completo de arquivos deste repositório para que qualquer agente (em qualquer computador) continue o trabalho exatamente com o mesmo padrão.

---

## 1. 🎯 Estilo Didático e Linguagem (REGRA DE OURO)
* **Zero Jargão Sem Tradução:** Nunca use termos técnicos vazios ou acadêmicos (ex: "subquery escalar", "fan-out", "predicado determinístico") sem antes explicar em português claro o que aquilo realmente significa na prática.
* **Sempre Usar Analogias Práticas:** Toda explicação conceitual deve ser acompanhada de uma analogia do cotidiano (ex: células do Excel, caixas de papelão lacradas, post-its, cadeira de 1 lugar, envelopes dos Correios).
* **Foco no "Porquê" e não na "Fórmula":** Explique o que o banco de dados está "pensando" ou tentando fazer por baixo dos panos.
* **Preferência do Aluno na P2 — Didático, porém DIRETO AO PONTO + Muita Prática:** A prova P2 é praticamente toda prática. Mantenha a explicação clara e com analogias, mas **sem enrolação** — vá direto ao mecanismo essencial e parta logo para questões práticas estilo prova real.
* **Documentar nos Arquivos `.md`:** Todo o conteúdo explicativo, analogias, teorias e correções comentadas devem ser salvos diretamente nos arquivos `.md` para consulta offline/online.
* **Enunciados de Exercícios e Simulados (Estilo Prova Real):**
  * **Com Contexto Direto de Negócio:** Exemplo: *"Descobriu-se necessária a criação de uma Procedure capaz de..."*, *"Identificou-se a necessidade de..."*, *"Constatou-se que..."*.
  * **ZERO Código/Spoilers no Enunciado:** Não dê pedaços de código SQL nem entregue o caminho mastigado das tabelas na pergunta.
  * **Ignorar geração automática de `COD_` (`SUBSTR`/`LPAD`):** Nos exercícios novos de `INSERT`, passe o código textual (`P_COD_...`) diretamente como parâmetro de entrada, sem exigir malabarismos de `SUBSTR`/`LPAD`.

---

## 2. 🚫 O que é PROIBIDO vs ✅ O que Agora é LIBERADO e COBRADO na P2
### ❌ Continuam PROIBIDOS (NÃO foram vistos em aula):
* ❌ **NÃO USAR `WITH` (CTEs):** Quando precisar agrupar ou pré-processar antes de um join, use **subqueries aninhadas no `FROM`** (tabelas derivadas: `SELECT ... FROM (SELECT ... FROM ...) t1`) ou **subqueries no `SELECT`**.
* ❌ **NÃO USAR `UNION` ou `UNION ALL`:** Não foi visto em aula. Consultas unificadas em linha única devem ser resolvidas com subqueries no `SELECT` via `FROM DUAL` ou joins apropriados.

### ✅ LIBERADOS E COBRADOS NA P2 (Novo Conteúdo Pós-P1):
* ✅ **`TRIGGER`s (`BEFORE`, `AFTER`, `INSTEAD OF` em View espelho):** Assunto principal da P2, com atenção especial ao erro de **Mutating Table (`ORA-04091`)**.
* ✅ **`SEQUENCE`:** Criação e uso de `SQ_....NEXTVAL` (ex: tabelas de log e auditoria disparadas por triggers).
* ✅ **Blocos `EXCEPTION` e `RAISE` / `RAISE_APPLICATION_ERROR`:** Na P1 eram proibidos, mas **na P2 foram ensinados e são cobrados** (`EXCEPTION WHEN ... THEN`, `RAISE`, e principalmente `RAISE_APPLICATION_ERROR(-20001..-20999, 'mensagem')`).
* ✅ **Cursores Explícitos e Loops (`WHILE`, `LOOP/EXIT`, `FOR`):** Na P1 evitávamos em favor de DML em conjunto, mas **na P2 os 4 formatos de cursor explícito são conteúdo oficial da prova** (incluindo `TYPE ... IS RECORD`, `%ROWTYPE`, cursores com parâmetro e procedures com cursores encadeados).

---

## 3. ✅ O que DEVE ser priorizado e cobrado na prova
* **Subqueries aninhadas em todos os lugares:**
  * Subquery no `SELECT` (célula única; excelente para `COUNT` sem risco de produto cartesiano).
  * Subquery no `FROM` (post-it / tabela derivada entre parênteses, exigindo crachá `ID_` no `SELECT` e no `GROUP BY`).
  * Subquery no `WHERE` (filtro de elite para achar dono do maior/menor valor) e no `HAVING` (ex: `HAVING AVG(...) = (SELECT MAX(AVG(...)) ... GROUP BY ...)`).
  * Subqueries aninhadas dentro de comandos DML (`INSERT INTO ... SELECT`, `UPDATE ... SET = CASE WHEN (SELECT ...)`, `DELETE ... WHERE ID NOT IN (SELECT ID ... WHERE ID IS NOT NULL)`).
* **Prevenção do Produto Cartesiano:** Nunca cruzar duas tabelas filhas `1:N` (ex: `TRE_META`, `TRE_RECORD`, `TRE_SERIE`) soltas no mesmo nível e nunca separar tabelas/subqueries por vírgula no `FROM`.
* **Relacionamentos Indiretos / Temporais do Banco `TRE_`:**
  * `TRE_META` $\leftrightarrow$ `TRE_RECORD`: Mesmo `ID_USUARIO`, mesmo `ID_EXERCICIO` e `r.DATA_RECORD BETWEEN m.DATA_CRIACAO AND NVL(m.DATA_CONCLUSAO, SYSDATE)`.
  * `TRE_RECORD` $\leftrightarrow$ `TRE_SERIE`: Mesmo `ID_USUARIO`, `TRUNC(t.DATA_TREINO) = TRUNC(r.DATA_RECORD)`, mesmo `ID_EXERCICIO` em `TRE_ITEM_TREINO` e `s.CARGA = r.CARGA_RECORD`.
* **Funções Auxiliares:** `NVL` (obrigatório em `MAX`, `MIN`, `SUM`, `AVG` quando pode não haver linhas), `COALESCE`, `NULLIF` (proteção contra divisão por zero), `ROUND`, `TRUNC`, `CASE WHEN ... END` (no SQL) vs `CASE ... ELSE ... END CASE;` (no PL/SQL).
* **Views Analíticas (`CREATE OR REPLACE VIEW`).**
* **PL/SQL Base (herdado da P1):**
  * `PROCEDURE` e `FUNCTION` com parâmetros `IN`, `OUT` e `IN OUT` (variáveis obrigatórias na chamada de `OUT`/`IN OUT`).
  * Uso de `%TYPE` e `%ROWTYPE` (sempre com `SELECT * INTO v_rowtype`).
  * `SQL%ROWCOUNT` após comandos DML.
  * Padrão do `ATV_GRUPO.sql`: Procedure V1 (com subquery no `FROM` + `GROUP BY` + desempate `MIN(ID)`) $\rightarrow$ Function de contagem/cálculo por `COD_` $\rightarrow$ Procedure V2 consumindo a Function dentro da subquery do `FROM`.
* **Conteúdo Principal da P2 (Foco Máximo):**
  * **Triggers (`BEFORE` / `AFTER` / `INSTEAD OF`):** As 4 partes (Momento, Evento, Tipo `STATEMENT` vs `FOR EACH ROW`, Corpo), `:NEW` vs `:OLD`, cláusula `WHEN (NEW.col ...)` **sem dois-pontos**, predicados (`INSERTING`, `UPDATING`, `UPDATING('COL')`, `DELETING`), `SEQUENCE` (`NEXTVAL`) em auditoria/log e triggers em cascata (`AFTER`/`BEFORE UPDATE OF coluna`).
  * **Mutating Table (`ORA-04091`) resolvido exclusivamente com View Espelho (`INSTEAD OF`):** O professor exige resolver mutating criando uma View espelho (`CREATE OR REPLACE VIEW VW_... AS SELECT * FROM TABELA;`) e uma trigger `INSTEAD OF ... ON VW_... FOR EACH ROW`, seguindo os **2 Moldes do Professor**:
    * **Molde A (Valida Antes $\rightarrow$ Grava na Real):** Valida limites/regras na tabela real antes de efetivar o DML na tabela real (no `UPDATE`, usa `V_TOTAL + V_NOVO - V_VELHO`).
    * **Molde B (Grava na Real Primeiro $\rightarrow$ Recalcula e Atualiza outra Tabela):** Efetiva `INSERT`/`UPDATE`/`DELETE` na tabela real, depois calcula `AVG`/`SUM`/`COUNT` na tabela real já atualizada e dá `UPDATE` na tabela resumo (podendo disparar uma 2ª trigger em cascata).
  * **Exceptions e `RAISE_APPLICATION_ERROR`:** Tratamento com `EXCEPTION WHEN ... THEN`, `RAISE` e validações com `RAISE_APPLICATION_ERROR(-20001..-20999, 'mensagem')`.
  * **Cursores Explícitos (4 formatos vistos em aula + Lista 1):** `OPEN / FETCH / CLOSE` com `WHILE (%FOUND)`, `LOOP / EXIT`, `FOR` numérico + `TYPE ... IS RECORD`, `%ROWTYPE`, `FOR reg IN cursor` automatizado (com e sem parâmetro) e procedures encadeadas chamando outras procedures com cursor (`ex 07 12 2026.sql`).

---

## 4. 📂 Mapa Completo dos Arquivos no Repositório

Os arquivos agora estão separados por avaliação:

### 📁 `P1/` (Primeira Prova — Concluída)
1. **Scripts SQL Base, de Aula, Arsenal e Respostas da P1:**
   * `P1/TRE_SCRIPT_DDL.sql`: Estrutura completa das 8 tabelas do sistema de treinos (`TRE_USUARIO`, `TRE_GRUPOMUSCULAR`, `TRE_EXERCICIO`, `TRE_META`, `TRE_RECORD`, `TRE_TREINO`, `TRE_ITEM_TREINO`, `TRE_SERIE`).
   * `P1/TRE_SCRIPT_DML_CORRETO.sql`: Massa de dados oficial populada e validada.
   * `P1/ATV_GRUPO.sql`: Script feito em grupo na aula (CRUDs em Procedures + `TREINO_MAX_SERIE`, `COUNT_SERIES_TREINO` e `TREINO_MAX_SERIE2`).
   * `P1/ARSENAL_PROVA_TRE.sql`: Script completo com 8 Views Salva-Vidas (JOINs completos + SUM, AVG, MAX, MIN, COUNT), 8 Functions diretas no `SELECT`, 4 novos Trios de Procedures V1/V2 e CRUDs das 5 tabelas que faltavam no `ATV_GRUPO.sql`.
   * `P1/RESPOSTAS_PROVA_GABRIEL.pdf` e `P1/RESPOSTAS_PROVA_GABRIEL.sql`: Respostas entregues na P1 (19/10/2026).
2. **Manuais de Estudo, Arsenal e Revisão Geral:**
   * `P1/ARSENAL_PROVA_COMENTADO.md`: Mapa de bolso em tabela explicando todas as Views, Functions e Procedures do `ARSENAL_PROVA_TRE.sql` e como usá-las na prova.
   * `P1/CONTEUDO_COMPLETO_BANCO2.md`: Enciclopédia unificada (~1.170 linhas) com toda a teoria, **Seção 1.8 (Guia Mestre Comparativo de Subqueries)**, diagramas ASCII, analogias e exemplos comentados dos 4 dias.
   * `P1/GUIA_DE_DUVIDAS_E_PEGADINHAS.md`: Os 15 erros e armadilhas reais enfrentados pelo aluno durante os estudos, explicados com código errado vs código certo.
   * `P1/LISTA_EXERCICIOS_REVISAO_RAPIDA.md`: 11 exercícios diretos por tópico + resoluções enviadas pelo aluno e código do `ATV_GRUPO.sql`.
3. **Simulados Finais da P1:**
   * `P1/SIMULADO_TEORICO.html`: 1º Simulado Teórico & Caça aos Bugs interativo em HTML (gabaritado 10/10 pelo aluno).
   * `P1/SIMULADO_TEORICO_DOMINGO.html`: 2º Simulado Teórico & Caça aos Bugs interativo em HTML (focado nos ajustes finos e nas 4 questões do professor).
   * `P1/SIMULADO_PRATICO_FINAL.md`: 1º Simulado Prático completo + script resolvido pelo aluno (9,1/10) com comentários inline detalhando cada acerto e ajuste fino.
   * `P1/SIMULADO_PRATICO_DOMINGO.md`: 2º Simulado Prático completo + gabarito oficial 100% comentado no final para revisão rápida.
4. **Guias Diários Originais (Dias 1 a 4 + Cronograma):**
   * `P1/CRONOGRAMA_ESTUDOS_5_DIAS.md`
   * `P1/DIA_1_GUIA_E_EXERCICIOS.md`
   * `P1/DIA_2_GUIA_E_EXERCICIOS.md`
   * `P1/DIA_3_GUIA_E_EXERCICIOS.md`
   * `P1/DIA_4_GUIA_E_EXERCICIOS.md`
5. **Prática de Subqueries (19/10/2026):**
   * `P1/PRATICA_SUBQUERIES_19_10.md` e `P1/19 10 2026.sql`.

### 📁 `P2/` (Segunda Prova — Fase Atual)
1. **Guias e Cronograma da P2:**
   * `P2/README.md`: Índice da fase atual (P2).
   * `P2/CRONOGRAMA_ESTUDOS_P2.md`: Plano de estudos de Quarta (09/12) a Segunda (14/12), conciliando o concurso na Quinta e Sexta e deixando Sábado/Domingo exclusivos para Banco.
   * `P2/DIA_1_TRIGGERS_E_MUTATING.md`: Guia direto ao ponto de Triggers + Mutating Table com View Espelho (`INSTEAD OF` Molde A e Molde B) + 4 exercícios práticos no `TRE_`.
2. **Materiais de Aula, Banco `TRE_` e Listas da P2:**
   * `P2/TRE_SCRIPT_DDL.sql`, `P2/TRE_SCRIPT_DML_CORRETO.sql`, `P2/ATV_GRUPO.sql`, `P2/descricao_projeto_treino.pdf`, `P2/mapeamento_modelo_relacional_treinoC.pdf`, `P2/logico_novo.png`.
   * **Triggers & Mutating (`INSTEAD OF`):** `P2/Triggers - Oracle_INSTEAD OF.pdf`, `P2/trigger com sequ.txt`, `P2/trg_del_upd_lista_presente arquivo essencial de aula1.sql`, `P2/trg_insert_lista_presente arquivo essencial 2.sql`, `P2/lista trigger sor.txt`, `P2/TRIGGER-GRUPO.sql`.
   * **Cursores & Lista 1:** `P2/procedure com cursor 1.sql`, `P2/procedure com cursor 2 COM PARAMETRO.sql`, `P2/procedure com cursor 3 AUTOMATIZADO.sql`, `P2/CURSOR GRUPO2.sql`, `P2/ex 07 12 2026.sql`, `P2/lista cursor1.txt`.

