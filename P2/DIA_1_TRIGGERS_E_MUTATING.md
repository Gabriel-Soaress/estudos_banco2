# 🔥 DIA 1 (QUARTA) — TRIGGERS + MUTATING TABLE COM VIEW (`INSTEAD OF`)

> 🎯 **Objetivo de Hoje:** Entender o essencial de Triggers sem enrolação, matar de vez o medo do erro **Mutating Table (`ORA-04091`)** usando os **2 Moldes da View Espelho (`INSTEAD OF`)** do professor e resolver **4 exercícios práticos no `TRE_`** no estilo exato da prova.

---

## ⚡ PARTE 1: Raio-X Rápido de Triggers (Direto ao Ponto)

Uma **Trigger (Gatilho)** é um código PL/SQL que o banco dispara **sozinho** quando alguém tenta fazer `INSERT`, `UPDATE` ou `DELETE` em uma tabela (ou View).

### 1.1 As 4 Partes de Qualquer Trigger
```sql
CREATE OR REPLACE TRIGGER TRG_NOME_DA_TRIGGER
    BEFORE | AFTER | INSTEAD OF          -- 1. MOMENTO (Quando dispara?)
    INSERT | UPDATE [OF coluna] | DELETE -- 2. EVENTO  (Qual comando dispara?)
    ON NOME_TABELA_OU_VIEW
    [FOR EACH ROW]                       -- 3. TIPO    (1x por linha ou 1x por comando?)
    [WHEN (condicao_sem_dois_pontos)]    --    Filtro opcional (só em FOR EACH ROW)
DECLARE
    -- variáveis locais
BEGIN
    -- 4. CORPO (O que faz?)
END;
/
```

| Escolha | Quando usar na prática? |
| :--- | :--- |
| **`BEFORE`** | Para **barrar** algo errado antes de gravar (`RAISE_APPLICATION_ERROR`) ou **preencher/alterar** um campo que está entrando (`:NEW.COLUNA := ...`). |
| **`AFTER`** | Quando o dado já foi salvo e você quer **gravar um Log** ou **atualizar outra tabela** (ex: deu baixa no estoque, inseriu um recorde). |
| **`INSTEAD OF`** | **Só existe para `VIEW`!** Usado para matar o erro de *Mutating Table* (`ORA-04091`). |
| **`FOR EACH ROW`** | Quando você precisa ler **`:NEW`** ou **`:OLD`** (linha por linha). |
| **Sem `FOR EACH ROW`** *(Statement)* | Dispara **1 vez só** pelo comando inteiro, mesmo sem saber qual linha mudou (ex: *"proibir alterações fora do horário comercial"*). |

---

### 1.2 O Segredo de `:OLD` e `:NEW` (Analogia da Foto Antes e Depois)
Quando você usa `FOR EACH ROW`, o Oracle tira duas fotos da linha que está sendo mexida:
* **`:OLD.coluna`** = como o dado estava **ANTES** do comando (foto velha).
* **`:NEW.coluna`** = como o dado vai ficar **DEPOIS** do comando (foto nova).

| Comando | `:OLD` (Antes) | `:NEW` (Depois) | Resumo para não errar nunca |
| :--- | :---: | :---: | :--- |
| **`INSERT`** | `NULL` (não existia!) | ✅ Preenchido | No `INSERT`, só existe **`:NEW`**! |
| **`UPDATE`** | ✅ Preenchido | ✅ Preenchido | No `UPDATE`, existem **`:OLD`** e **`:NEW`**! |
| **`DELETE`** | ✅ Preenchido | `NULL` (vai sumir!) | No `DELETE`, só existe **`:OLD`**! |

---

### 1.3 As 4 Regras de Ouro que Evitam Erro na Prova

1. **🚫 NUNCA coloque dois-pontos (`:`) dentro do `WHEN (...)`!**
   * No cabeçalho da trigger, é `WHEN (NEW.CARGA < OLD.CARGA)` — **SEM `:`**!
   * Já dentro do `BEGIN ... END;`, é obrigatório usar `:` (`IF :NEW.CARGA < :OLD.CARGA THEN`).
2. **✏️ Só dá para mudar `:NEW.COLUNA := ...` em trigger `BEFORE`!**
   * Em `AFTER`, a linha já foi gravada no disco — tentar mudar `:NEW` dá erro de compilação.
3. **🛑 `RAISE_APPLICATION_ERROR` e Predicados (`INSERTING`, `UPDATING`, `DELETING`):**
   * Quando uma trigger serve para **impedir** uma operação inválida, use `RAISE_APPLICATION_ERROR(-20001, 'Sua mensagem');` (o número precisa estar entre **`-20000` e `-20999`**).
   * Quando a mesma trigger responde a mais de um evento (`BEFORE INSERT OR UPDATE OR DELETE`), descubra o que o usuário fez usando `IF INSERTING THEN ... ELSIF UPDATING THEN ... ELSIF DELETING THEN ...`. (E se quiser saber se mexeu numa coluna específica: `UPDATING('NOME_COLUNA')`).
4. **🔢 `SEQUENCE` para Tabelas de Log/Auditoria:**
   ```sql
   CREATE SEQUENCE SQ_LOG START WITH 1 INCREMENT BY 1;
   -- Dentro da trigger AFTER DELETE / UPDATE:
   INSERT INTO TB_LOG (ID_LOG, USUARIO, DATA_LOG, ACAO)
   VALUES (SQ_LOG.NEXTVAL, USER, SYSDATE, 'EXCLUSAO: ' || :OLD.COD_RECORD);
   ```

---

## 🔥 PARTE 2: O Coração da Prova — Mutating Table (`ORA-04091`) & View Espelho (`INSTEAD OF`)

### 2.1 Por que o erro `ORA-04091` (Mutating Table) acontece?
Imagina que você está **arrumando uma estante de livros** (alterando linhas da tabela `TRE_SERIE` dentro de uma trigger `FOR EACH ROW`).
No meio da arrumação, com os livros na mão, você pede para alguém **contar quantos livros tem na mesma estante** (`SELECT COUNT(*) FROM TRE_SERIE` dentro da trigger).

O Oracle trava e grita:
> **`ORA-04091: table TRE_SERIE is mutating, trigger/function may not see it`**
> *(Tradução: "Essa tabela está sendo modificada agora mesmo! Você não pode dar `SELECT`, `UPDATE` ou `DELETE` nela mesma enquanto a linha está no meio da mudança!")*

**Quando dá Mutating Table na prática?**
Sempre que você cria uma trigger **`BEFORE` ou `AFTER` com `FOR EACH ROW`** na **Tabela X** e, lá dentro do `BEGIN ... END`, faz um **`SELECT` (ou `INSERT`/`UPDATE`/`DELETE`) na própria Tabela X**!

---

### 2.2 Por que a View (`INSTEAD OF`) resolve? (Analogia do "Balcão Espelho")
Muita gente chama a View de "tabela temporária", mas ela **NÃO** cria uma cópia física pesada dos dados. Pense nela como um **Balcão de Recepção (Espelho)** colocado na frente da Tabela Real:

```
   [Usuário roda INSERT / UPDATE / DELETE]
                      │
                      ▼
       📦 VIEW ESPELHO (VW_SERIE)     ◄── Recepcionista na porta!
                      │
                      ▼  (Dispara Trigger INSTEAD OF na View)
      ⚙️ CORPO DA TRIGGER INSTEAD OF
        1. Tabela REAL (TRE_SERIE) está PARADA e LIVRE! (Zero ORA-04091!)
        2. Trigger faz SELECT COUNT/SUM/AVG direto na Tabela REAL à vontade!
        3. Trigger decide se bloqueia (RAISE_APPLICATION_ERROR)
           ou se efetiva o INSERT / UPDATE / DELETE na Tabela REAL!
```

Como o comando foi enviado para a **View**, quem está "em mutação" é a View — a **Tabela Real** não está travada! Por isso você pode dar `SELECT` nela quantas vezes quiser sem nunca dar erro `ORA-04091`!

> ⚠️ **A REGRA MAIS IMPORTANTE DO `INSTEAD OF` (Nunca esqueça!):**
> `INSTEAD OF` significa **"EM VEZ DE"**.
> O Oracle literalmente **joga fora** o comando que você mandou na View e roda **apenas** o código da sua trigger.
> **Consequência:** Se você não escrever `INSERT INTO TABELA_REAL ...`, `UPDATE TABELA_REAL ...` ou `DELETE FROM TABELA_REAL ...` lá dentro da trigger, **NADA será salvo ou alterado no banco!**

---

### 2.3 Os 2 Moldes Exatos do Professor (Decore Esses 2 Esqueletos!)

Analisando todos os arquivos do professor, **toda questão de Mutating + `INSTEAD OF` cai em um destes 2 moldes**:

---

#### 🅰️ MOLDE A: "Valida ANTES na Real $\rightarrow$ Se passar, Grava na Real"
*(Baseado no `trg_del_upd_lista_presente arquivo essencial de aula1.sql` e Atividades 2 e 3 da `lista trigger sor.txt`)*

**Quando usar:** Quando a regra proíbe ultrapassar um limite (máximo de itens, teto de soma) ou proíbe deixar um grupo vazio ao deletar/atualizar.

**🔑 A Fórmula Mágica do `UPDATE` no Molde A:**
Quando o usuário troca um valor antigo (`:OLD`) por um valor novo (`:NEW`) em uma linha existente, o novo total daquele grupo é:
> **`V_NOVO_TOTAL := V_TOTAL_ATUAL + V_VALOR_NOVO - V_VALOR_VELHO;`**
*(Soma o novo valor que vai entrar e subtrai o valor antigo que estava naquela linha!)*

**Esqueleto Pronto (Molde A):**
```sql
-- PASSO 1: Criar a View Espelho da tabela problemática
CREATE OR REPLACE VIEW VW_TABELA AS
SELECT * FROM TABELA_REAL;
/

-- PASSO 2: Trigger INSTEAD OF na View
CREATE OR REPLACE TRIGGER TRG_VW_TABELA_VALIDA
INSTEAD OF INSERT OR UPDATE OR DELETE ON VW_TABELA
FOR EACH ROW
DECLARE
    V_QTD         NUMBER;
    V_SOMA_ATUAL  NUMBER;
BEGIN
    -- 1. Lê o estado atual direto na TABELA REAL!
    -- ⚠️ Cuidado: no INSERT não existe :OLD; no DELETE não existe :NEW!
    IF INSERTING THEN
        SELECT COUNT(*), NVL(SUM(VALOR), 0)
        INTO V_QTD, V_SOMA_ATUAL
        FROM TABELA_REAL
        WHERE ID_PAI = :NEW.ID_PAI;

        IF (V_SOMA_ATUAL + :NEW.VALOR) > 500 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Limite de 500 excedido!');
        ELSE
            -- ✅ OBRIGATÓRIO gravar na tabela real!
            INSERT INTO TABELA_REAL (COL1, COL2, VALOR)
            VALUES (:NEW.COL1, :NEW.COL2, :NEW.VALOR);
        END IF;

    ELSIF UPDATING THEN
        SELECT COUNT(*), NVL(SUM(VALOR), 0)
        INTO V_QTD, V_SOMA_ATUAL
        FROM TABELA_REAL
        WHERE ID_PAI = :OLD.ID_PAI;

        -- Fórmula mágica do UPDATE: soma atual + novo - velho
        IF (V_SOMA_ATUAL + :NEW.VALOR - :OLD.VALOR) > 500 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Limite de 500 excedido na alteração!');
        ELSE
            -- ✅ OBRIGATÓRIO atualizar a tabela real usando a PK no WHERE!
            UPDATE TABELA_REAL
            SET VALOR = :NEW.VALOR
            WHERE ID_PK = :OLD.ID_PK;
        END IF;

    ELSIF DELETING THEN
        SELECT COUNT(*)
        INTO V_QTD
        FROM TABELA_REAL
        WHERE ID_PAI = :OLD.ID_PAI;

        IF V_QTD <= 1 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Não pode apagar o último item!');
        ELSE
            -- ✅ OBRIGATÓRIO deletar na tabela real usando a PK no WHERE!
            DELETE FROM TABELA_REAL
            WHERE ID_PK = :OLD.ID_PK;
        END IF;
    END IF;
END;
/
```

---

#### 🅱️ MOLDE B: "Grava na Real PRIMEIRO $\rightarrow$ Recalcula na Real $\rightarrow$ Atualiza Outra Tabela (+ Cascata)"
*(Baseado nas Atividades 5 e 6 da `lista trigger sor.txt` — `TGR_CALC_MEDIA_FOR_MATRI`)*

**Quando usar:** Quando você precisa que toda vez que inserirem, alterarem ou apagarem uma linha na tabela filha (`ALUNO_AVALIACAO`, `TRE_SERIE`), uma tabela resumo (`MATRICULA`, `TRE_TREINO`) recalcule a média/soma automaticamente (e opcionalmente dispare uma 2ª trigger em cascata nessa tabela resumo!).

**Esqueleto Pronto (Molde B):**
```sql
-- PASSO 1: View Espelho
CREATE OR REPLACE VIEW VW_FILHA AS
SELECT * FROM TABELA_FILHA;
/

-- PASSO 2: Trigger INSTEAD OF na View
CREATE OR REPLACE TRIGGER TRG_VW_FILHA_RECALCULA
INSTEAD OF INSERT OR UPDATE OR DELETE ON VW_FILHA
FOR EACH ROW
DECLARE
    V_ID_PAI     NUMBER;
    V_NOVO_TOTAL NUMBER;
BEGIN
    -- 1. Descobre quem é o dono afetado (:NEW no INSERT/UPDATE, :OLD no DELETE)
    IF INSERTING OR UPDATING THEN
        V_ID_PAI := :NEW.ID_PAI;
    ELSE
        V_ID_PAI := :OLD.ID_PAI;
    END IF;

    -- 2. EFETIVA O COMANDO NA TABELA REAL PRIMEIRO!
    IF INSERTING THEN
        INSERT INTO TABELA_FILHA (ID_PAI, VALOR)
        VALUES (:NEW.ID_PAI, :NEW.VALOR);
    ELSIF UPDATING THEN
        UPDATE TABELA_FILHA
        SET VALOR = :NEW.VALOR
        WHERE ID_PK = :OLD.ID_PK;
    ELSIF DELETING THEN
        DELETE FROM TABELA_FILHA
        WHERE ID_PK = :OLD.ID_PK;
    END IF;

    -- 3. AGORA recalcula direto na TABELA REAL (ela já está atualizada e livre!)
    SELECT NVL(SUM(VALOR), 0)
    INTO V_NOVO_TOTAL
    FROM TABELA_FILHA
    WHERE ID_PAI = V_ID_PAI;

    -- 4. Atualiza a tabela resumo (se ela tiver trigger BEFORE UPDATE OF TOTAL, dispara em cascata!)
    UPDATE TABELA_RESUMO
    SET TOTAL = V_NOVO_TOTAL
    WHERE ID_PAI = V_ID_PAI;
END;
/
```

---

### 2.4 Os 5 Erros Fatais que Quebram uma `INSTEAD OF` na Prova
1. **Esquecer de dar `INSERT`/`UPDATE`/`DELETE` na tabela real:** A View só intercepta; sem o comando lá dentro, o dado nunca entra ou nunca sai.
2. **Usar `:NEW` dentro do `IF DELETING`:** No `DELETE`, `:NEW` é sempre `NULL`! Tem que usar `:OLD`.
3. **Esquecer `WHERE PK = :OLD.PK` no `UPDATE`/`DELETE` interno:** Sem esse `WHERE`, você apaga ou altera a tabela real inteira!
4. **Testar na tabela real em vez de testar na View:** Se você rodar `DELETE FROM TABELA_REAL`, a trigger `INSTEAD OF` da `VW_TABELA` **nem dispara**! Sempre teste fazendo `INSERT/UPDATE/DELETE` na **`VW_...`**.
5. **Esquecer `NVL(..., 0)` no `SUM`/`AVG`:** Se apagarem todos os itens, `SUM` ou `AVG` vira `NULL` (e `NULL + 10` vira `NULL`!).

---

## 🏋️ PARTE 3: Bateria Prática de Hoje (4 Questões no `TRE_`)

> 💡 **Dicas rápidas para testar no SQL Developer sem estragar seu banco:**
> * Rode `SET SERVEROUTPUT ON;` no começo do script.
> * Se uma trigger der erro de compilação, rode **`SHOW ERRORS TRIGGER NOME_DA_TRIGGER;`** para o Oracle mostrar a linha exata.
> * Nos **Exercícios 3 e 4**, lembre-se de testar os comandos `INSERT`, `UPDATE` e `DELETE` **em cima da View** que você criou!
> * Ao terminar de testar um exercício, você pode dar `ROLLBACK;` para desfazer os testes e manter os dados do `TRE_` limpinhos.

---

### Exercício 1 — Aquecimento (`BEFORE INSERT OR UPDATE` + `RAISE_APPLICATION_ERROR`)
Identificou-se a necessidade de blindar o cadastro e a edição de metas de treino contra valores inconsistentes. Crie uma trigger para a tabela de metas (`TRE_META`) que seja executada antes da gravação de cada linha e impeça qualquer operação com uma mensagem de erro personalizada caso ocorra alguma das situações abaixo:
1. A carga-alvo informada seja menor ou igual a zero;
2. A data-alvo seja anterior à data de criação da meta;
3. Em uma operação de alteração de uma meta já existente, o usuário tente diminuir o valor da carga-alvo em relação ao valor anterior (dica: use diferentes códigos de erro como `-20001`, `-20002`, `-20003` para cada caso).

---

### Exercício 2 — Auditoria com `SEQUENCE`, Predicados e Horário Comercial
Constatou-se que a diretoria precisa auditar alterações e exclusões no histórico de recordes (`TRE_RECORD`), além de impedir exclusões fora do expediente. Para isso:
1. Crie uma tabela `TRE_LOG_RECORD` contendo um ID numérico de log, nome do usuário do banco (`VARCHAR2(50)`), data/hora do evento (`DATE`), tipo de operação (`VARCHAR2(30)`), código do recorde afetado (`VARCHAR2(50)`) e a carga antiga (`NUMBER(6,2)`), além de uma `SEQUENCE` chamada `SQ_LOG_RECORD` iniciando em 1.
2. Crie uma trigger na tabela de recordes que, ao ocorrer **exclusão** fora do horário comercial (finais de semana `'SAB'`/`'DOM'` ou horário fora de `'08:00'` às `'18:00'`), bloqueie a ação imediatamente com `RAISE_APPLICATION_ERROR`.
3. Crie uma trigger na mesma tabela que, após qualquer **atualização ou exclusão** de registro, grave automaticamente na `TRE_LOG_RECORD` quem executou o comando (`USER`), a data atual, a operação realizada (`'ATUALIZACAO'` ou `'EXCLUSAO'`), o código do recorde e o valor da carga anterior ao comando.

---

### Exercício 3 — 🔥 Mutating Table com View Espelho (Molde A na `TRE_SERIE`)
Descobriu-se necessária uma trava de integridade na tabela de séries (`TRE_SERIE`) envolvendo consultas à própria tabela durante inclusões, alterações e exclusões:
* Um exercício dentro de um treino (`ID_ITEM_TREINO`) **nunca pode ficar sem nenhuma série registrada** (ou seja, se só restar 1 série para aquele item, a exclusão deve ser bloqueada);
* A **soma total de repetições** das séries de um mesmo `ID_ITEM_TREINO` **nunca pode ultrapassar 60 repetições**, seja no momento de inserir uma nova série ou de alterar as repetições de uma série já existente.

Implemente a View espelho necessária e a respectiva trigger para resolver o problema sem erro de *Mutating Table*, garantindo que as operações válidas sejam efetivadas normalmente na tabela original.

---

### Exercício 4 — 🔥 Mutating Table com View Espelho + Cascata (Molde B em `TRE_SERIE` $\rightarrow$ `TRE_TREINO`)
Constatou-se que a tabela de treinos (`TRE_TREINO`) precisa manter o volume total levantado sempre sincronizado com suas séries e classificar a intensidade do treino automaticamente:
1. Adicione à tabela `TRE_TREINO` duas novas colunas: `VOLUME_TOTAL NUMBER(10,2)` e `INTENSIDADE VARCHAR2(20)`.
2. Utilizando uma View espelho para a tabela de séries (`TRE_SERIE`) e sua trigger `INSTEAD OF` (cobrindo inclusão, alteração e exclusão), efetive a operação na tabela real de séries, recalcule o novo volume total do treino afetado (soma de `CARGA * REPETICOES` de todas as séries ligadas àquele treino) e atualize a coluna `VOLUME_TOTAL` na tabela `TRE_TREINO`.
3. Crie uma segunda trigger na tabela `TRE_TREINO`, disparada antes da atualização especificamente da coluna `VOLUME_TOTAL`, que preencha automaticamente a coluna `INTENSIDADE` seguindo a regra:
   * Menor que `1000` $\rightarrow$ `'LEVE'`
   * Entre `1000` e `3000` (inclusive) $\rightarrow$ `'MODERADO'`
   * Acima de `3000` $\rightarrow$ `'INTENSO'`

---

✍️ **Resolva esses 4 no seu SQL Developer e cole aqui (mesmo que trave em algum passo) que eu corrijo linha por linha com você!**
