# 📅 CRONOGRAMA DE ESTUDOS P2 — BANCO DE DADOS II (09/12 a 14/12)

> **Foco da Prova (Praticamente 100% Prática):**
> 1. 🔥 **Triggers + Mutating Table (`ORA-04091`) resolvido com View Espelho (`INSTEAD OF`)** *(Peso Máximo)*
> 2. ⚡ **Exceptions (`EXCEPTION WHEN ... THEN`, `RAISE`, `RAISE_APPLICATION_ERROR`)**
> 3. 📋 **Todos os Tipos de Cursor + Lista 1 + Cursores Encadeados**

---

## 🗓️ Roteiro Dia a Dia (Conciliado com o Concurso)

### ✅ DIA 1 — Quarta (09/12) | 🟢 100% Banco de Dados
**Missão de Hoje:** Destravar **Triggers + Mutating Table (`INSTEAD OF` View)** antes da rotina de concurso de quinta/sexta.
* [ ] Ler o guia direto ao ponto **[`DIA_1_TRIGGERS_E_MUTATING.md`](./DIA_1_TRIGGERS_E_MUTATING.md)**:
  * As 4 partes da Trigger, `:NEW` vs `:OLD`, `WHEN` (sem `:`), predicados (`INSERTING`, `UPDATING`, `DELETING`), `RAISE_APPLICATION_ERROR` e `SEQUENCE`.
  * O porquê do erro *Mutating Table* (`ORA-04091`) e os **2 Moldes da View Espelho (`INSTEAD OF`)** do professor (Molde A: *Valida Antes $\rightarrow$ Grava na Real*; Molde B: *Grava na Real $\rightarrow$ Recalcula e Atualiza outra Tabela*).
* [ ] Resolver na prática os **4 Exercícios no `TRE_`** do Dia 1 no SQL Developer (do `BEFORE` simples até o `INSTEAD OF` + cascata) e validar comigo.

---

### 🟡 DIA 2 — Quinta (10/12) | Concurso + Bloco Curto de Banco (~1h–1h30)
**Missão:** Manter o cérebro leve para o concurso, revisar **Exceptions + Tipos de Cursor** e **começar a Lista 1**.
* [ ] Leitura rápida (15 min) do guia do Dia 2:
  * **`EXCEPTION WHEN ... THEN`** (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `ZERO_DIVIDE`, `OTHERS`, `RAISE` e `RAISE_APPLICATION_ERROR`).
  * **Os 4 estilos de Cursor** vistos em aula (`WHILE`, `LOOP/EXIT`, `FOR` numérico + `RECORD`, `%ROWTYPE` com parâmetro e `FOR reg IN cursor` automatizado).
* [ ] Criar as tabelas `Empregados` e `Departamentos` da [`lista cursor1.txt`](./lista%20cursor1.txt) e resolver os **Exercícios 1 a 6** (começando a lista hoje para não acumular na sexta!).

---

### 🟡 DIA 3 — Sexta (11/12) | Concurso + Bloco Curto de Banco (~1h–1h30)
**Missão:** **Finalizar a Lista 1 de Cursores** e dominar Cursores Encadeados.
* [ ] Resolver os **Exercícios 7 a 14** da [`lista cursor1.txt`](./lista%20cursor1.txt) (faixas de IR reutilizando função, relatório mensal de admissões/demissões, função de mês por extenso).
* [ ] Revisar + fazer 1 exercício prático no `TRE_` no molde das **3 Procedures Encadeadas com Cursor** ([`ex 07 12 2026.sql`](./ex%2007%2012%202026.sql)).

---

### 🟢 DIA 4 — Sábado (12/12) | 100% Exclusivo Banco de Dados
**Missão:** Maratona prática pesada nos cenários exatos que o professor cobra em prova.
* [ ] **Manhã — Maratona de Triggers no `TRE_` (Espelhando [`lista trigger sor.txt`](./lista%20trigger%20sor.txt) e [`TRIGGER-GRUPO.sql`](./TRIGGER-GRUPO.sql)):**
  * Validações `BEFORE` cruzando tabelas mães;
  * Bloqueio de horário/operação com predicados condicionais;
  * Auditoria com `SEQUENCE` e tabela de Log;
  * **3 exercícios seguidos de `INSTEAD OF` (View Espelho)** cobrindo Molde A, Molde B e **Triggers em Cascata** (`TRE_SERIE` $\rightarrow$ `TRE_RECORD` $\rightarrow$ `TRE_META`).
* [ ] **Tarde — Bateria Mista de Cursores + Exceptions no `TRE_`:**
  * Juntar Procedure + Cursor + `EXCEPTION WHEN NO_DATA_FOUND / TOO_MANY_ROWS` + `RAISE_APPLICATION_ERROR`.
  * Revisar o **Guia de Pegadinhas da P2** (o que dá erro de compilação vs erro em execução).

---

### 🟢 DIA 5 — Domingo (13/12) | 100% Exclusivo Banco de Dados
**Missão:** Simulado em condições reais de prova e revisão leve no final do dia.
* [ ] **Manhã — Simulado Prático Real da P2 (Cronometrado no `TRE_`):**
  * Questões no nível real da prova (Triggers `INSTEAD OF`, cascata, Exceptions e Cursor) sem spoilers, com correção linha a linha.
* [ ] **Tarde — Caça aos Bugs P2 (HTML Interativo ou Bateria Rápida):**
  * Treinar o olho para detectar na hora: onde falta `INSTEAD OF`, onde falta DML na tabela real, onde `WHEN` tem `:` errado, onde cursor esqueceu `FETCH`/`CLOSE` ou onde `EXCEPTION` engoliu erro.
* [ ] **Noite — Revisão Leve + Descanso:**
  * Só reler os **Moldes de Bolso** (Cola Rápida da P2) e dormir cedo!

---

### 🏆 SEGUNDA (14/12) — DIA DA PROVA!
* [ ] Revisão express de 15 min nos 2 Moldes da View `INSTEAD OF` e na estrutura de Cursor/Exception.
* [ ] Chegar tranquilo e arrebentar na P2! 🚀
