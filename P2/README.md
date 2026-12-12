# 🚀 P2 — Banco de Dados II (Oracle SQL & PL/SQL)

Pasta com o plano de estudos, guias práticos, listas e materiais de aula para a **P2** (Prova na **Segunda, 14/12**).

---

## 📚 Roteiro de Estudos da P2

* **[`CRONOGRAMA_ESTUDOS_P2.md`](./CRONOGRAMA_ESTUDOS_P2.md):** Cronograma completo de Quarta (09/12) a Segunda (14/12), conciliando o concurso na Quinta e Sexta e deixando Sábado e Domingo exclusivos para Banco.
* **[`DIA_1_TRIGGERS_E_MUTATING.md`](./DIA_1_TRIGGERS_E_MUTATING.md):** Guia direto ao ponto de **Triggers + Mutating Table (`ORA-04091`) resolvido com View Espelho (`INSTEAD OF`)** + **3 Casos Reais no `TRE_`**.
* **[`DIA_2_CURSORES_E_LISTA1.md`](./DIA_2_CURSORES_E_LISTA1.md):** 👉 **Dia 2 (Cursores + Lista 1)!** Os 4 modelos do professor (`WHILE`, `LOOP/EXIT`, `FOR`, com parâmetro/`%ROWTYPE`, automatizado e encadeado) + mapa de dicas dos 14 exercícios da Lista 1.
* **[`LISTA1_DDL_DML.sql`](./LISTA1_DDL_DML.sql):** Script pronto (`CREATE TABLE` + `INSERT`s) de `DEPARTAMENTOS` e `EMPREGADOS` para testar a Lista 1 no SQL Developer.

---

## 📂 Materiais de Aula do Professor (Salvos em `P2/`)

### 🔥 Triggers, `INSTEAD OF` (Mutating Table) & `SEQUENCE`
* [`Triggers - Oracle_INSTEAD OF.pdf`](./Triggers%20-%20Oracle_INSTEAD%20OF.pdf) — Apostila teórica de Triggers (`BEFORE`, `AFTER`, `INSTEAD OF`).
* [`trigger com sequ.txt`](./trigger%20com%20sequ.txt) — Exemplos de `BEFORE`, `AFTER`, `SEQUENCE`, log e predicados condicionais (`INSERTING`/`UPDATING`/`DELETING`).
* [`trg_del_upd_lista_presente arquivo essencial de aula1.sql`](./trg_del_upd_lista_presente%20arquivo%20essencial%20de%20aula1.sql) — Exemplo essencial de `INSTEAD OF UPDATE OR DELETE` em View espelho.
* [`trg_insert_lista_presente arquivo essencial 2.sql`](./trg_insert_lista_presente%20arquivo%20essencial%202.sql) — Exemplo essencial de criação da View espelho + `BEFORE INSERT`.
* [`lista trigger sor.txt`](./lista%20trigger%20sor.txt) — Resoluções comentadas de Triggers, `INSTEAD OF` e Trigger em cascata.
* [`TRIGGER-GRUPO.sql`](./TRIGGER-GRUPO.sql) — Trigger feita em grupo no banco `TRE_` (geração automática de recordes a partir de `TRE_SERIE`).

### 📋 Cursores & Lista 1
* [`lista cursor1.txt`](./lista%20cursor1.txt) — **Lista 1** oficial (14 exercícios com `Empregados` e `Departamentos`) — *faremos Quinta (Ex 1–6) e Sexta (Ex 7–14)*.
* [`procedure com cursor 1.sql`](./procedure%20com%20cursor%201.sql) — `WHILE`, `LOOP/EXIT`, `FOR` numérico + `TYPE ... IS RECORD`.
* [`procedure com cursor 2 COM PARAMETRO.sql`](./procedure%20com%20cursor%202%20COM%20PARAMETRO.sql) — Cursor com parâmetro + `%ROWTYPE`.
* [`procedure com cursor 3 AUTOMATIZADO.sql`](./procedure%20com%20cursor%203%20AUTOMATIZADO.sql) — `FOR REG IN CURSOR` automatizado com parâmetro.
* [`CURSOR GRUPO2.sql`](./CURSOR%20GRUPO2.sql) — Cursor no banco `TRE_` (`TRE_EXERCICIO`).
* [`ex 07 12 2026.sql`](./ex%2007%2012%202026.sql) — 3 Procedures encadeadas com Cursores no banco `TRE_` (`Treino -> Item -> Série`).

### 🗄️ Banco Oficial (`TRE_`)
* [`TRE_SCRIPT_DDL.sql`](./TRE_SCRIPT_DDL.sql) | [`TRE_SCRIPT_DML_CORRETO.sql`](./TRE_SCRIPT_DML_CORRETO.sql) | [`ATV_GRUPO.sql`](./ATV_GRUPO.sql) | [`descricao_projeto_treino.pdf`](./descricao_projeto_treino.pdf) | [`mapeamento_modelo_relacional_treinoC.pdf`](./mapeamento_modelo_relacional_treinoC.pdf) | [`logico_novo.png`](./logico_novo.png)

> 📌 Todo o material da **P1** foi arquivado em [`../P1/`](../P1/).
