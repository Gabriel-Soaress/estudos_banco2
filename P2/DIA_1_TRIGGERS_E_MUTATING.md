# 🔥 DIA 1 — DECIFRANDO MUTATING TABLE COM VIEW (`INSTEAD OF`)

> 🎯 **Foco Total:** Sem enrolação. Vamos dominar o **Mutating Table (`ORA-04091`)** usando **View Espelho (`INSTEAD OF`)** em **3 situações reais diferentes** do banco `TRE_` (incluindo `SEQUENCE` ligada ao `ID` e Trigger em cascata).

---

## 🧠 1. O Mecanismo em 1 Minuto (Sem Jargão)

### Por que dá `ORA-04091` (Mutating Table)?
Quando você cria uma trigger **`BEFORE` ou `AFTER` com `FOR EACH ROW`** na **Tabela X**, e lá dentro tenta dar `SELECT` na **mesma Tabela X**, o Oracle trava porque a tabela está no meio de uma mudança.

### Como a View (`INSTEAD OF`) resolve?
1. Você cria uma **View Espelho** da tabela: `CREATE OR REPLACE VIEW VW_TABELA AS SELECT * FROM TABELA;`
2. Você coloca a trigger na View: `CREATE OR REPLACE TRIGGER ... INSTEAD OF INSERT OR UPDATE OR DELETE ON VW_TABELA FOR EACH ROW`
3. O usuário faz `INSERT` / `UPDATE` / `DELETE` na **View (`VW_TABELA`)**.
4. A **Tabela Real fica 100% livre** para você fazer qualquer `SELECT` dentro da trigger sem dar `ORA-04091`!
5. **⚠️ Regra de Ouro do `INSTEAD OF`:** Como `INSTEAD OF` significa **"EM VEZ DE"**, o Oracle **não** grava nada sozinho — **você** precisa escrever o `INSERT`, `UPDATE` ou `DELETE` na **Tabela Real** dentro da trigger!

### Sobre `SEQUENCE` no `ID` (Padrão do `TRIGGER-GRUPO.sql`):
Quando uma trigger precisa gerar um registro novo com `ID` automático + código (`COD_...`):
```sql
CREATE SEQUENCE SQ_TRE_RECORD START WITH 100 INCREMENT BY 1;

-- Dentro de uma trigger BEFORE INSERT ON TRE_RECORD FOR EACH ROW:
:NEW.ID_RECORD  := SQ_TRE_RECORD.NEXTVAL;
:NEW.COD_RECORD := 'REC-' || LPAD(:NEW.ID_RECORD, 3, '0');
```

---

## 🧪 CASO 1 (LABORATÓRIO GUIADO PASSO A PASSO) — `TRE_SERIE`

Crie uma View espelho para a tabela `TRE_SERIE` e uma trigger `INSTEAD OF` (cobrindo `INSERT`, `UPDATE` e `DELETE`) que impeça que um item de treino (`ID_ITEM_TREINO`) fique sem nenhuma série cadastrada (bloqueando a exclusão caso só reste 1 série) e que também impeça que a soma total de repetições (`REPETICOES`) das séries de um mesmo item de treino ultrapasse `60`, tanto ao inserir uma nova série quanto ao alterar uma série já existente, efetivando na tabela `TRE_SERIE` todas as operações válidas.

---

### Passo 1 — Criar a View Espelho
Crie uma View simples espelhando todas as colunas da tabela `TRE_SERIE` (ex: `VW_TRE_SERIE`). É em cima dela que você vai disparar os comandos para que a tabela real fique livre para consultas dentro da trigger.

---

### Passo 2 — Cabeçalho da Trigger e Variáveis
Crie uma trigger `INSTEAD OF` apontando para a View que você criou, respondendo aos três eventos (`INSERT`, `UPDATE` e `DELETE`) para cada linha (`FOR EACH ROW`). No `DECLARE`, prepare 3 variáveis:
1. Uma para guardar o `ID_ITEM_TREINO` da linha que está sendo mexida;
2. Uma para guardar a **quantidade atual de séries** daquele item;
3. Uma para guardar a **soma atual de repetições** daquele item.

---

### Passo 3 — Descobrir o Item Afetado e Consultar a Tabela Real
Logo após o `BEGIN`, você precisa saber qual `ID_ITEM_TREINO` está entrando ou mudando, lembrando que no `INSERT` só existe `:NEW` e no `DELETE` só existe `:OLD` (no `UPDATE` você pode pegar `:OLD`).
Com esse ID guardado na variável, faça um único `SELECT` direto na **tabela real `TRE_SERIE`** contando quantas séries existem e somando as repetições daquele item (não esqueça do `NVL(..., 0)` na soma!).

---

### Passo 4 — Validar Cada Evento e Efetivar na Tabela Real
Agora trate os três cenários separadamente usando `IF INSERTING`, `ELSIF UPDATING` e `ELSIF DELETING`:
1. **Na inclusão (`INSERTING`):** Some o total atual com as repetições novas (`:NEW.REPETICOES`). Se passar de `60`, dispare `RAISE_APPLICATION_ERROR`. Se não passar, **insira** o novo registro na tabela real `TRE_SERIE` usando os valores `:NEW`.
2. **Na alteração (`UPDATING`):** Lembre que o total atual já contém o valor antigo da linha que está sendo alterada! Portanto, calcule `soma atual + valor novo - valor antigo`. Se passar de `60`, dispare `RAISE_APPLICATION_ERROR`. Se não passar, **atualize** a tabela real `TRE_SERIE` usando os valores `:NEW` e filtrando pela chave primária (`WHERE ID_SERIE = :OLD.ID_SERIE`).
3. **Na exclusão (`DELETING`):** Se a quantidade atual de séries daquele item for `<= 1`, dispare `RAISE_APPLICATION_ERROR` impedindo que o item fique vazio. Caso contrário, **delete** a linha da tabela real `TRE_SERIE` filtrando pela chave primária (`WHERE ID_SERIE = :OLD.ID_SERIE`).

---

### Passo 5 — Testar Sempre Pela View!
Depois de compilar, teste um `INSERT` que estoure `60` repetições, um `INSERT` válido, um `UPDATE` que estoure `60` e um `DELETE` em um item que só tenha `1` série — **sempre rodando os comandos em cima da `VW_TRE_SERIE`**, nunca direto na `TRE_SERIE`. Ao terminar, rode `ROLLBACK;` se quiser limpar os testes.

---

## 📝 CASO 2 (PARA VOCÊ FAZER) — `TRE_META`

Crie uma View espelho para a tabela `TRE_META` e uma trigger `INSTEAD OF` (cobrindo `INSERT`, `UPDATE` e `DELETE`) que impeça que um usuário possua mais de uma meta com status `'ATIVA'` para o mesmo exercício ao mesmo tempo — tanto ao inserir uma nova meta `'ATIVA'` quanto ao alterar o status de uma meta existente para `'ATIVA'` — e que também impeça a exclusão da última meta restante de um usuário (caso ele só tenha 1 meta cadastrada, bloqueie com `RAISE_APPLICATION_ERROR`). Quando a operação for válida, a trigger deve efetivar o `INSERT`, `UPDATE` ou `DELETE` normalmente na tabela `TRE_META`.

---

## 🚀 CASO 3 (PARA VOCÊ FAZER) — `TRE_SERIE` $\rightarrow$ `TRE_RECORD` $\rightarrow$ `TRE_META`

Crie uma `SEQUENCE` (iniciando após os IDs atuais) e uma trigger `BEFORE INSERT` na tabela `TRE_RECORD` que preencha automaticamente o `ID_RECORD` usando essa sequence e gere o `COD_RECORD` no formato `'REC-XXX'` (com zeros à esquerda). Em seguida, crie uma View espelho para a tabela `TRE_SERIE` e uma trigger `INSTEAD OF` (cobrindo `INSERT`, `UPDATE` e `DELETE`) que efetive a operação na tabela `TRE_SERIE`, descubra qual é a maior carga levantada por aquele usuário naquele exercício consultando a própria `TRE_SERIE` já atualizada e, caso essa maior carga supere o maior recorde atual dele em `TRE_RECORD`, insira automaticamente o novo recorde na `TRE_RECORD`. Por fim, crie uma segunda trigger em cascata na `TRE_RECORD` que, ao inserir ou atualizar um recorde, conclua automaticamente (`STATUS = 'CONCLUIDA'` e `DATA_CONCLUSAO = SYSDATE`) qualquer meta `'ATIVA'` daquele usuário e exercício cuja `CARGA_ALVO` tenha sido atingida ou superada.
