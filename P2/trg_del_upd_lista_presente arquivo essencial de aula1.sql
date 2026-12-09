CREATE OR REPLACE TRIGGER TRG_VERIF_LISTA_V_LPRES
INSTEAD OF UPDATE OR DELETE ON V_LISTAPRES
FOR EACH ROW
DECLARE
    V_TOT_PRES INTEGER;
    V_VLR_PRES NUMBER;
    V_VLR_NOVO NUMBER;
    V_VLR_VELHO NUMBER;
    V_NOME AMIGO.ANOME%TYPE;
    V_NOME_PRES PRESENTE.PDESCRICAO%TYPE;
    V_PID INTEGER;
BEGIN
    SELECT SUM(P.PVALOR), COUNT(LP.PID)
        INTO V_VLR_PRES, V_TOT_PRES
        FROM LISTAPRESENTE LP, PRESENTE P
        WHERE LP.AID = :OLD.AID AND
              LP.PID = P.PID;
              
    IF DELETING THEN
        V_PID := :OLD.PID;
    ELSE
        V_PID := :NEW.PID;
    END IF;

    SELECT PVALOR, PDESCRICAO 
        INTO V_VLR_NOVO, V_NOME_PRES
        FROM PRESENTE 
        WHERE PID = V_PID;

    IF DELETING THEN
        DBMS_OUTPUT.PUT_LINE('TOT: ' ||V_TOT_PRES);
        IF V_TOT_PRES = 1 THEN
            RAISE_APPLICATION_ERROR(-20001,'LISTA DE PRESENTES DE '||V_NOME|| 
                                    ' SÓ TEM O ITEM ' || V_NOME_PRES || ' E NÃO PODE FICAR VAZIA!!');
        --ELSE
            --DELETE FROM LISTAPRESENTE 
                --WHERE AID = :OLD.AID AND PID = :OLD.PID;
        END IF;
    ELSE
        SELECT PVALOR 
            INTO V_VLR_VELHO
            FROM PRESENTE 
            WHERE PID = :OLD.PID;
  
        V_VLR_PRES := V_VLR_PRES + V_VLR_NOVO - V_VLR_VELHO;
        SELECT ANOME
            INTO V_NOME
            FROM AMIGO
            WHERE AID = :NEW.AID;
        IF V_VLR_PRES > 500 THEN
            RAISE_APPLICATION_ERROR(-20001,'LISTA DE PRESENTES DE '||V_NOME|| 
                                            ' NÃO PODE EXCEDER R$ 500,00. O PRESENTE '||
                                            V_NOME_PRES|| ' TÁ GERANDO UMA LISTA COM VALOR ' || V_VLR_PRES|| '!!');                                         
        ELSE
            UPDATE LISTAPRESENTE
            SET PID = :NEW.PID
            WHERE PID = :OLD.PID;
        END IF;
    END IF;    
END;

SELECT SUM(P.PVALOR), COUNT(LP.PID)
        
        FROM LISTAPRESENTE LP, PRESENTE P
        WHERE LP.AID = 3 AND
              LP.PID = P.PID;