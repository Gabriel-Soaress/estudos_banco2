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