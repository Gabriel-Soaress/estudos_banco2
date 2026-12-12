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
1. **Guias, Listas e Cronograma da P2:**
   * `P2/README.md`: Índice da fase atual (P2).
   * `P2/CRONOGRAMA_ESTUDOS_P2.md`: Plano de estudos de Quarta (09/12) a Segunda (14/12), conciliando o concurso na Quinta e Sexta e deixando Sábado/Domingo exclusivos para Banco.
   * `P2/DIA_1_TRIGGERS_E_MUTATING.md`: Guia direto ao ponto de Triggers + Mutating Table com View Espelho (`INSTEAD OF`) + 3 Casos Reais no `TRE_`.
   * `P2/DIA_2_CURSORES_E_LISTA1.md`: Guia com os 4 modelos de Cursor + mapa dos 14 exercícios da Lista 1.
   * `P2/LISTA_EXERCICIOS_P2_TRE.md`: Lista oficial de 10 exercícios inéditos no banco `TRE_` (Triggers, Views, Mutating Table e Cursores) seguindo a Seção 5.
2. **Materiais de Aula, Banco `TRE_` e Resoluções da P2:**
   * `P2/TRE_SCRIPT_DDL.sql`, `P2/TRE_SCRIPT_DML_CORRETO.sql`, `P2/TRE_LIVESQL_PRONTO.sql`, `P2/LISTA1_DDL_DML.sql`, `P2/ATV_GRUPO.sql`, `P2/descricao_projeto_treino.pdf`, `P2/mapeamento_modelo_relacional_treinoC.pdf`, `P2/logico_novo.png`.
   * **Triggers & Mutating (`INSTEAD OF`):** `P2/Triggers - Oracle_INSTEAD OF.pdf`, `P2/trigger com sequ.txt`, `P2/trg_del_upd_lista_presente arquivo essencial de aula1.sql`, `P2/trg_insert_lista_presente arquivo essencial 2.sql`, `P2/lista trigger sor.txt`, `P2/TRIGGER-GRUPO.sql`, `P2/trigger listap2.sql`.
   * **Cursores & Lista 1:** `P2/procedure com cursor 1.sql`, `P2/procedure com cursor 2 COM PARAMETRO.sql`, `P2/procedure com cursor 3 AUTOMATIZADO.sql`, `P2/CURSOR GRUPO2.sql`, `P2/ex 07 12 2026.sql`, `P2/lista cursor1.txt`.
   * **Resoluções e Treinos (`P2/ESTUDOS/`):** `P2/ESTUDOS/trigger listap2.sql`, `P2/ESTUDOS/LISTA CURSOR.sql`, `P2/ESTUDOS/IFSP.sql`.

---

## 5. 📝 DIRETRIZ OBRIGATÓRIA — GERADOR DE LISTAS DE EXERCÍCIOS (ORACLE PL/SQL | BANCO `TRE_`)

Sempre que gerar listas de exercícios ou conduzir a resolução de exercícios no banco `TRE_`, siga rigorosamente todas as regras abaixo:

1. **Papel e Esquema Real:**
   * Atue como professor especialista em Oracle SQL e PL/SQL, usando **exclusivamente** o banco `TRE_` já presente no contexto (consultando tabelas, colunas, PKs, FKs e relacionamentos reais).
   * Nunca invente tabelas, colunas, relacionamentos ou funcionalidades inexistentes no banco.

2. **Estilo dos Enunciados:**
   * Apresente os exercícios em **parágrafos diretos**, com linguagem natural de avaliação prática de faculdade — **sem** formato de tutorial, checklist ou passo a passo.
   * Descreva a necessidade de negócio, o comportamento esperado e condições/exceções explícitas, sem explicações desnecessárias nem indicação antecipada da implementação.
   * Em questões de validação via gatilho, use diretamente **"Crie um trigger..."** deixando explícito que a operação de inserção, atualização ou exclusão deve ser **impedida** quando violar a regra (sem redigir de forma que pareça uma alteração em lote de dados já existentes), mantendo sem spoilers de `BEFORE`/`AFTER`/`INSTEAD OF`/`VIEW`.

3. **Não Entregar a Solução no Enunciado:**
   * **NÃO** informe no enunciado se deve usar: `BEFORE` ou `AFTER`, `FOR EACH ROW` ou trigger de instrução, `INSTEAD OF`, `VIEW` espelho, Cursor, `Procedure` ou `Function`, variáveis auxiliares, `SELECT INTO` ou outras estruturas — a escolha da abordagem faz parte do desafio (só especifique uma técnica quando for condição pedagógica intencional).

4. **Rigor Técnico Obrigatório:**
   * **Tabela mutante (`ORA-04091`):** verifique antes se a regra consulta ou modifica a própria tabela que dispara o trigger; quando houver risco de tabela mutante em `FOR EACH ROW`, formule de modo que exista solução válida (como `VIEW` com `INSTEAD OF`, trigger de instrução ou abordagem compatível). Nunca proponha solução que compile e falhe com `ORA-04091`.
   * **VIEW espelho e `INSTEAD OF`:** o trigger `INSTEAD OF` substitui a operação na VIEW e precisa executar manualmente o `INSERT`, `UPDATE` ou `DELETE` na tabela original preservando `:OLD` e `:NEW`. Operações diretas na tabela original não acionam o `INSTEAD OF` da VIEW; não apresente a VIEW como proteção automática da tabela original.
   * **Validação de regras de negócio:** considere `INSERT`, `UPDATE` e `DELETE`; avalie `:OLD` e `:NEW` no `UPDATE`; evite contar o próprio registro como duplicidade; trate atualizações que não alteram campos relevantes; considere valores `NULL` relevantes; não bloqueie registros válidos indevidamente.
   * **Oracle PL/SQL:** use exclusivamente sintaxe Oracle compatível com o conteúdo da disciplina (mantendo proibidos `WITH` e `UNION`/`UNION ALL`).

5. **Qualidade e Criatividade:**
   * Explore todo o domínio de academia do `TRE_` (usuários, metas, treinos, itens, séries, grupos musculares, recordes e exercícios globais/customizados), sem repetir a mesma regra apenas trocando números.

6. **Progressão Pedagógica:**
   * Organize em progressão **Inicial** (validações simples/condições) $\rightarrow$ **Intermediário** (outras tabelas, relacionamentos, contagens e duplicidades) $\rightarrow$ **Avançado** (tabela mutante, VIEW espelho, `INSTEAD OF`, operações combinadas e relatórios com cursores), alternando os tipos de raciocínio.

7. **Auditoria Obrigatória Antes de Entregar:**
   * Confira para cada questão: (1) tabelas/colunas existem no `TRE_`; (2) relacionamentos corretos; (3) regra clara; (4) exceções/operações especificadas; (5) implementação possível em Oracle; (6) risco de tabela mutante tratado; (7) sem técnica não informada ou contraditória; (8) sem ambiguidade; (9) desafio inédito.

8. **Formato Estrito da Resposta:**
   * Apresente somente:
     * `**LISTA DE EXERCÍCIOS**`
     * `*Triggers, Views e Oracle PL/SQL | Banco TRE_*`
     * `**Questão N. Título curto e descritivo**` seguido do enunciado em parágrafo direto.
   * **Não** apresente respostas, códigos SQL, dicas de implementação ou explicações após as questões. Apresente gabarito reservado apenas se o usuário solicitar expressamente.

9. **Comportamento Durante a Resolução pelo Aluno:**
   * Quando o aluno enviar seu código: avalie primeiro a lógica; separe erros de sintaxe, lógica e implementação; **não** substitua o código imediatamente por uma solução completa; explique o motivo do erro e o que ajustar; preserve a estrutura válida do aluno; não avance para a próxima questão antes de concluir a atual. Só entregue o código completo se o aluno pedir expressamente.

