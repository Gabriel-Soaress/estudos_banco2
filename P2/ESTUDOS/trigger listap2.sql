/*Crie um TRIGGER que impeça a exclusão de uma série quando ela for a última série vinculada a
determinado item de treino. Também deverá impedir que uma atualização do ID_ITEM_TREINO de
uma série deixe o item de origem sem nenhuma série. A inserção de um item de treino sem séries
deverá ser permitida, pois as séries são cadastradas posteriormente. Implemente a solução
utilizando uma VIEW espelho e um trigger INSTEAD OF.*/

CREATE OR REPLACE VIEW VW_TRE_SERIE AS
SELECT * FROM TRE_SERIE;

CREATE OR REPLACE TRIGGER TRG_VERIF_MIN_SERIE_MAX_REP 
INSTEAD OF UPDATE OR DELETE ON VW_TRE_SERIE
FOR EACH ROW
DECLARE
    V_QTD_SERIE_IT NUMBER;
    
BEGIN
    SELECT 
            COUNT(ID_SERIE)
        INTO V_QTD_SERIE_IT
        FROM TRE_SERIE
        WHERE ID_ITEM_TREINO = :OLD.ID_ITEM_TREINO;

    IF DELETING THEN
        IF V_QTD_SERIE_IT < 2 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Operaçao cancelada, não é possivel deixar o item sem series');
        ELSE
            DELETE FROM TRE_SERIE WHERE ID_SERIE = :OLD.ID_SERIE;
        END IF;
    END IF;
        
    IF UPDATING THEN
        IF :NEW.ID_ITEM_TREINO != :OLD.ID_ITEM_TREINO THEN -- SÓ DISPARA SE ALTERARAM O ID
            IF V_QTD_SERIE_IT < 2 THEN
                RAISE_APPLICATION_ERROR(-20001, 'Operaçao cancelada, não é possivel deixar o item sem series');
            END IF;
        END IF;
        
        UPDATE TRE_SERIE
        SET
            ID_ITEM_TREINO = :NEW.ID_ITEM_TREINO,
            COD_SERIE      = :NEW.COD_SERIE,
            NUMERO_SERIE   = :NEW.NUMERO_SERIE,
            REPETICOES     = :NEW.REPETICOES,
            CARGA          = :NEW.CARGA
        WHERE ID_SERIE = :OLD.ID_SERIE;
        
    END IF;
END;

/*Crie um trigger que impeça que um treino possua mais de 8 exercícios cadastrados. 
Sempre que um novo item for inserido na tabela TRE_ITEM_TREINO, deverá ser verificada a 
quantidade de itens associados ao mesmo ID_TREINO. Caso a inserção ultrapasse o limite permitido, 
a operação deverá ser cancelada e uma mensagem de erro deverá ser apresentada. 
Implemente o controle por meio de uma VIEW espelho e um trigger INSTEAD OF.*/

CREATE VIEW VW_ITEM_TREINO AS SELECT * FROM TRE_ITEM_TREINO;

CREATE OR REPLACE TRIGGER TRG_VERF_MAX_EX_TREINO
INSTEAD OF INSERT ON VW_ITEM_TREINO
FOR EACH ROW
DECLARE
    V_QTD_ITEM NUMBER;
BEGIN
    SELECT COUNT(ID_ITEM_TREINO)
    INTO V_QTD_ITEM
    FROM TRE_ITEM_TREINO
    WHERE ID_TREINO = :NEW.ID_TREINO;

    IF V_QTD_ITEM >= 8 THEN
        RAISE_APPLICATION_ERROR(-20002, 'MAXIMO DE EXERCICIOS ATINGIDO!');
    ELSE
        INSERT INTO TRE_ITEM_TREINO
        (ID_TREINO, ID_EXERCICIO, ORDEM)
        VALUES (:NEW.ID_TREINO, :NEW.ID_EXERCICIO, :NEW.ORDEM);
    END IF;
END;

/*Crie um mecanismo que impeça que o mesmo exercício seja adicionado mais de uma vez ao mesmo treino. 
Ao inserir ou atualizar um registro de TRE_ITEM_TREINO, verifique se já existe outro registro com a mesma 
combinação de ID_TREINO e ID_EXERCICIO. A validação deverá considerar o registro que está sendo alterado, 
sem comparar a linha consigo mesma. 
Implemente a solução utilizando uma VIEW espelho e um trigger INSTEAD OF.*/


CREATE OR REPLACE TRIGGER TRG_VERIF_EX_DUPLICADO
INSTEAD OF INSERT OR UPDATE ON VW_ITEM_TREINO
FOR EACH ROW
DECLARE
    V_EXIST NUMBER;
BEGIN 
    SELECT 
        COUNT(ID_ITEM_TREINO)
    INTO V_EXIST
    FROM TRE_ITEM_TREINO
    WHERE ID_EXERCICIO = :NEW.ID_EXERCICIO AND ID_TREINO = :NEW.ID_TREINO;
    
    IF INSERTING THEN
        IF V_EXIST > 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'ESSE EXERCICIO JÁ FAZ PARTE DO TREINO!!');
        ELSE
            INSERT INTO TRE_ITEM_TREINO
            (ID_TREINO, ID_EXERCICIO, ORDEM)
            VALUES (:NEW.ID_TREINO, :NEW.ID_EXERCICIO, :NEW.ORDEM);
        END IF;
    END IF;
    
    IF UPDATING THEN
        SELECT 
        COUNT(ID_ITEM_TREINO)
        INTO V_EXIST
        FROM TRE_ITEM_TREINO
        WHERE 
            ID_EXERCICIO = :NEW.ID_EXERCICIO AND 
            ID_TREINO = :NEW.ID_TREINO AND
            ID_ITEM_TREINO != :OLD.ID_ITEM_TREINO;
            
        IF V_EXIST > 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'ESSE EXERCICIO JÁ FAZ PARTE DO TREINO!!');
        ELSE
            UPDATE TRE_ITEM_TREINO
            SET
                ID_TREINO = :NEW.ID_TREINO,
                ID_EXERCICIO      = :NEW.ID_EXERCICIO,
                ORDEM   = :NEW.ORDEM
            WHERE ID_ITEM_TREINO = :OLD.ID_ITEM_TREINO;
        END IF; 
    END IF;
        
END;

/*Crie um mecanismo que impeça que um usuário possua mais de 5 metas com STATUS igual a
'ATIVA'. A validação deverá ocorrer tanto na inserção de uma nova meta quanto na atualização do
STATUS de uma meta existente para 'ATIVA'. Considere o ID_USUARIO da operação e impeça a
alteração quando ela ultrapassar o limite. Implemente a solução utilizando uma VIEW espelho e um
trigger INSTEAD OF.*/

CREATE VIEW VW_TRE_META AS SELECT * FROM TRE_META;

CREATE OR REPLACE TRIGGER TRG_VERIF_META_MAX_ATIVA
INSTEAD OF INSERT OR UPDATE ON VW_TRE_META
FOR EACH ROW
DECLARE
    V_QTD_META_ATIV NUMBER;
BEGIN
     SELECT
            COUNT(ID_META)
    INTO V_QTD_META_ATIV
    FROM TRE_META
    WHERE ID_USUARIO = :NEW.ID_USUARIO AND
    STATUS = 'ATIVA';
    
    IF INSERTING THEN
        IF V_QTD_META_ATIV >= 5 AND :NEW.STATUS = 'ATIVA' THEN
           RAISE_APPLICATION_ERROR(-20003, 'MAXIMO DE METAS ATIVAS ALCANÇADA!!');  
        ELSE
            INSERT INTO TRE_META
            (ID_USUARIO, ID_EXERCICIO, COD_META,CARGA_ALVO,DATA_CRIACAO,DATA_ALVO,DATA_CONCLUSAO,STATUS)
            VALUES(:NEW.ID_USUARIO, :NEW.ID_EXERCICIO, :NEW.COD_META,:NEW.CARGA_ALVO,:NEW.DATA_CRIACAO,:NEW.DATA_ALVO,:NEW.DATA_CONCLUSAO,:NEW.STATUS);
        END IF;
    END IF;
    
    IF UPDATING THEN
        IF :NEW.STATUS = 'ATIVA' AND :OLD.STATUS != 'ATIVA' THEN
            IF V_QTD_META_ATIV >= 5 THEN
               RAISE_APPLICATION_ERROR(-20003, 'MAXIMO DE METAS ATIVAS ALCANÇADA!!'); 
            END IF;
        END IF;    
    
    
        UPDATE TRE_META
            SET ID_USUARIO     = :NEW.ID_USUARIO,
                ID_EXERCICIO   = :NEW.ID_EXERCICIO,
                COD_META       = :NEW.COD_META,
                CARGA_ALVO     = :NEW.CARGA_ALVO,
                DATA_CRIACAO   = :NEW.DATA_CRIACAO,
                DATA_ALVO      = :NEW.DATA_ALVO,
                DATA_CONCLUSAO = :NEW.DATA_CONCLUSAO,
                STATUS         = :NEW.STATUS
            WHERE ID_META = :OLD.ID_META;
    END IF; 
END;

/*Crie um trigger que impeça o cadastro ou a alteração de uma série cuja coluna REPETICOES seja
menor que 1 ou maior que 60. A regra deverá ser aplicada nas operações de INSERT e UPDATE
realizadas em TRE_SERIE. Quando a regra for violada, cancele a operação e apresente uma
mensagem de erro personalizada.*/

CREATE OR REPLACE TRIGGER TRG_VERIF_REP_MAX_MIN
BEFORE INSERT OR UPDATE ON TRE_SERIE
FOR EACH ROW
DECLARE
    
BEGIN
    IF :NEW.REPETICOES < 1 THEN 
         RAISE_APPLICATION_ERROR(-20004, 'Não alcnçou o minimo exigido (1)');
    ELSIF :NEW.REPETICOES > 60 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Essa quantidade é maior que o maximo (60)');
    END IF;
END;

/*Crie um mecanismo que impeça a exclusão de um registro de TRE_EXERCICIO quando ele estiver
sendo utilizado em algum item de treino na tabela TRE_ITEM_TREINO. Antes de permitir a exclusão,
verifique se existe algum item associado ao ID_EXERCICIO. Caso exista, a operação deverá ser
cancelada. Utilize uma VIEW espelho e um trigger INSTEAD OF.*/

CREATE OR REPLACE TRIGGER TRG_DEL_EX_VERIF_IT
BEFORE DELETE ON TRE_EXERCICIO
FOR EACH ROW
DECLARE
    V_USADO NUMBER;
BEGIN
    SELECT
        COUNT(ID_EXERCICIO)
    INTO V_USADO
    FROM TRE_ITEM_TREINO
    WHERE ID_EXERcICIO =  :OLD.ID_EXERCICIO;
    
    IF V_USADO > 0 THEN 
        RAISE_APPLICATION_ERROR(-20006, 'Esse exercicio está em uso!!');
    end if;
END;








