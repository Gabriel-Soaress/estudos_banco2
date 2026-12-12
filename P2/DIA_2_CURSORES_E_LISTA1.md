# 📋 DIA 2 — TODOS OS TIPOS DE CURSOR + GUIA DA LISTA 1

> 🎯 **Objetivo de Hoje:** Dominar os **4 formatos de Cursor** que o professor ensinou em aula (manual, com parâmetro, automatizado e encadeado) e detonar a **`lista cursor1.txt`** no seu Oracle local!

---

## 🧠 1. O que é um Cursor? (Analogia em 10 Segundos)

Quando você dá um `SELECT * INTO v_nome FROM EMPREGADOS`, o Oracle exige que venha **1 única linha** (se vierem 5 linhas, dá erro!).
O **Cursor** é um **marcador (um dedo apontando linha por linha)** para quando o `SELECT` devolve **várias linhas** e você quer percorrer uma por uma dentro do PL/SQL.

**Os 3 Atributos Mágicos de qualquer Cursor:**
* `NOME_CURSOR%FOUND` $\rightarrow$ Verdadeiro enquanto o último `FETCH` conseguiu pegar uma linha.
* `NOME_CURSOR%NOTFOUND` $\rightarrow$ Verdadeiro quando acabaram as linhas.
* `NOME_CURSOR%ROWCOUNT` $\rightarrow$ Conta quantas linhas já foram lidas até agora (`1, 2, 3...`).

---

## 🔄 2. Os 4 Modelos Exatos do Professor (Comparação Direta)

### Modelo 1 — Cursor Manual (`OPEN` / `FETCH` / `CLOSE`)
*(Baseado em `procedure com cursor 1.sql`)*

Você controla tudo na mão: **abre** o cursor (`OPEN`), **puxa** cada linha (`FETCH ... INTO`), checa se achou (`%FOUND`) e **fecha** (`CLOSE`).
* **3 jeitos de fazer o loop manual:**
  1. **`WHILE (cs%FOUND) LOOP`:** Precisa dar **um `FETCH` antes** do `WHILE` (para testar a 1ª linha) e **outro `FETCH` no final** de dentro do loop (para puxar a próxima).
  2. **`LOOP ... EXIT`:** Faz o `FETCH` logo na 1ª linha dentro do `LOOP`; se `cs%FOUND` imprime, `ELSE EXIT;` (mais limpo que o `WHILE`!).
  3. **`FOR i IN 1..10 LOOP`:** Igual ao `LOOP`, mas limita a no máximo `10` voltas (se acabar antes, dá `EXIT`).
* **Como guardar as colunas no `FETCH`?**
  * **Variáveis soltas:** `FETCH cs INTO v_nome, v_sal;`
  * **`TYPE ... IS RECORD` (Struct):** Quando tem muitas colunas escolhidas de tabelas diferentes:
    ```sql
    TYPE r_emp IS RECORD (nome EMPREGADOS.NOME%TYPE, depto DEPARTAMENTOS.DESCRICAO%TYPE);
    r r_emp;
    -- ...
    FETCH cs INTO r;
    -- acessa com r.nome e r.depto
    ```

---

### Modelo 2 — Cursor com Parâmetro + `%ROWTYPE`
*(Baseado em `procedure com cursor 2 COM PARAMETRO.sql`)*

Igual ao Modelo 1, mas o cursor recebe um filtro na hora de abrir:
```sql
CURSOR cs_emp(p_id NUMBER) IS
    SELECT * FROM EMPREGADOS WHERE DEPTO = p_id;

r_emp EMPREGADOS%ROWTYPE; -- %ROWTYPE só funciona quando o SELECT traz TODAS as colunas (*) daquela tabela!
BEGIN
    OPEN cs_emp(P_DEPTO);
    LOOP
        FETCH cs_emp INTO r_emp;
        EXIT WHEN cs_emp%NOTFOUND; -- ou IF cs_emp%FOUND THEN ... ELSE EXIT; END IF;
        -- usa r_emp.NOME, r_emp.SALARIO...
    END LOOP;
    CLOSE cs_emp;
```

---

### Modelo 3 — Cursor Automatizado (`FOR reg IN cursor LOOP`) ⭐ *O Mais Rápido na Prova!*
*(Baseado em `procedure com cursor 3 AUTOMATIZADO.sql` e `CURSOR GRUPO2.sql`)*

Você **NÃO** declara variável `reg`, **NÃO** dá `OPEN`, **NÃO** dá `FETCH` e **NÃO** dá `CLOSE`! O próprio `FOR` faz tudo sozinho:
```sql
CREATE OR REPLACE PROCEDURE PRC_EXEMPLO(P_DEPTO IN NUMBER) IS
    CURSOR cs_emp(p_id NUMBER) IS
        SELECT E.NOME, D.DESCRICAO
        FROM EMPREGADOS E
        INNER JOIN DEPARTAMENTOS D ON D.CODIGO = E.DEPTO
        WHERE E.DEPTO = p_id;
BEGIN
    FOR reg IN cs_emp(P_DEPTO) LOOP
        DBMS_OUTPUT.PUT_LINE(cs_emp%ROWCOUNT || ' - ' || reg.NOME || ' (' || reg.DESCRICAO || ')');
    END LOOP;
END;
```
> ⚠️ **Atenção:** Se o exercício da prova **não exigir** explicitamente `WHILE` ou `LOOP/EXIT`, use o **`FOR reg IN cursor LOOP`** — é 3x menor e impossível de esquecer o `CLOSE` ou entrar em loop infinito!

---

### Modelo 4 — Cursores Encadeados (Procedure Chamando Procedure)
*(Baseado em `ex 07 12 2026.sql`)*

Quando você tem uma relação **Pai $\rightarrow$ Filho** (ex: Departamento $\rightarrow$ Empregados, ou Treino $\rightarrow$ Exercícios $\rightarrow$ Séries):
1. Crie a **Procedure Filha** primeiro (recebe `p_id_pai`, abre um cursor filtrando por `p_id_pai` e imprime os filhos).
2. Crie a **Procedure Pai** depois: ela abre o cursor dos pais e, **dentro do `FOR r_pai IN cs_pai LOOP`**, imprime o pai e chama `PRC_FILHA(r_pai.CODIGO);`!
3. **Dica bônus do `ex 07 12 2026.sql`:** Use uma variável `v_encontrou BOOLEAN := FALSE;` antes do `FOR`, marque `TRUE` dentro do `FOR`, e depois do `END LOOP` faça `IF NOT v_encontrou THEN DBMS_OUTPUT.PUT_LINE('Nenhum registro...'); END IF;`!

---

## 📝 3. Preparando e Fazendo a Lista 1 (`lista cursor1.txt`)

1. **Crie as tabelas agora em 5 segundos:** Abra o arquivo **[`LISTA1_DDL_DML.sql`](./LISTA1_DDL_DML.sql)** no SQL Developer e aperte **`F5`**. Ele cria `DEPARTAMENTOS` e `EMPREGADOS` já com dados de teste!
2. **Lembre-se:** Antes de testar qualquer procedure, rode `SET SERVEROUTPUT ON;`.

### 🗺️ Mapa Rápido dos 14 Exercícios (Dicas Sem Spoiler!)

| Ex | O que pede? | Dica rápida de SQL / PL/SQL |
| :-: | :--- | :--- |
| **1** | Nomes em MAIÚSCULO e sobrenomes em minúsculo | Use `UPPER(NOME)` e `LOWER(SOBRENOME)` dentro do cursor. |
| **2** | Aniversariantes do mês (qtd + nomes, ou aviso se vazio) | Compare `EXTRACT(MONTH FROM DATA_NASCIMENTO) = EXTRACT(MONTH FROM SYSDATE)` (ou receba `P_MES`). Use um contador ou `BOOLEAN` para saber se achou alguém. |
| **3** | Receber valor e mostrar `nome, data_admissao, salario` acima dele | Cursor **com parâmetro** (`P_VALOR`) filtrando `WHERE SALARIO > p_val`. |
| **4** | Idem ao 3, trazendo também descrição do depto | Mesmo do 3, fazendo `INNER JOIN DEPARTAMENTOS` e trazendo `D.DESCRICAO`. |
| **5** | Receber código do depto e trazer média salarial | Pode fazer `SELECT AVG(SALARIO)` direto na tabela (ou percorrer com cursor somando e dividindo pelo `%ROWCOUNT`). |
| **6** | Receber código do depto e mostrar depto, nome e **quantos meses trabalha** | Use `TRUNC(MONTHS_BETWEEN(SYSDATE, DATA_ADMISSAO))` (ou `NVL(DATA_RESCISAO, SYSDATE)`). |
| **7** | Empregados demitidos e quantos meses trabalharam | Filtre `WHERE DATA_RESCISAO IS NOT NULL` e calcule `TRUNC(MONTHS_BETWEEN(DATA_RESCISAO, DATA_ADMISSAO))`. |
| **8** | Receber `%`, recalcular salário dos **empregados ativos** (`nome, atual, projetado`) | *"virando os olhos"* no txt é o número **8**! Filtre `WHERE DATA_RESCISAO IS NULL` e calcule `SALARIO * (1 + P_PERC / 100)`. *(Decida se quer só exibir ou também dar `UPDATE`!).* |
| **9** | Tabela do IR (Isento até 1164; 15% de 1164,01 a 2326; 27,5% acima) | Crie uma `FUNCTION FN_CALC_IR(P_SALARIO NUMBER) RETURN NUMBER` (ou reutilize função auxiliar) e chame dentro do cursor! *(Nota: o enunciado diz "função do ex 1" por erro de digitação da lista, pode criar a função de IR ou aproveitar se tiver feito em função).* |
| **10** | Receber mês e mostrar admitidos e demitidos nesse mês | `WHERE EXTRACT(MONTH FROM DATA_ADMISSAO) = P_MES OR EXTRACT(MONTH FROM DATA_RESCISAO) = P_MES` (pode indicar no `DBMS_OUTPUT` se foi admitido ou demitido no mês). |
| **11** | Todos os meses (1 a 12) com nº de demitidos e contratados | Faça um `FOR v_mes IN 1..12 LOOP` e dentro conte quantos têm `EXTRACT(MONTH FROM DATA_ADMISSAO) = v_mes` e `DATA_RESCISAO` no `v_mes`! |
| **12** | Procedure: total empregados ativos, bruto da folha e total de descontos (IR) | Cursor nos ativos (`DATA_RESCISAO IS NULL`) acumulando `v_bruto := v_bruto + reg.SALARIO;` e `v_desc := v_desc + FN_CALC_IR(reg.SALARIO);` (e `cs%ROWCOUNT` ou contador para o total). |
| **13** | Function que recebe nº do mês e retorna o nome do mês | `CASE P_MES WHEN 1 THEN RETURN 'Janeiro'; ... END CASE;` |
| **14** | Nome, data admissão e demissão no formato `'07 de novembro de 2006'` usando a function do ex 13 | Monte com `TO_CHAR(data, 'DD') || ' de ' || FN_NOME_MES(EXTRACT(MONTH FROM data)) || ' de ' || TO_CHAR(data, 'YYYY')` (tratando `DATA_RESCISAO IS NULL`!). |

---

✍️ **Bora pra prática!** Rode o [`LISTA1_DDL_DML.sql`](./LISTA1_DDL_DML.sql) e vai mandando os exercícios aqui (pode mandar em blocos, ex: 1 ao 5, 6 ao 10, 11 ao 14) que eu corrijo e tiro qualquer dúvida na hora! 🚀
