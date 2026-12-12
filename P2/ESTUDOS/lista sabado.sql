/*Crie um trigger para a tabela TRE_META que, em operações de 
inserção ou atualização, impeça a gravação com mensagem de erro 
personalizada caso a DATA_ALVO informada seja anterior à DATA_CRIACAO, 
caso STATUS seja 'CONCLUIDA' com DATA_CONCLUSAO nula ou anterior à DATA_CRIACAO,
ou caso STATUS seja 'ATIVA' ou 'CANCELADA' com DATA_CONCLUSAO preenchida.*/

/*
    -data_alvo tem q ser posterior que data_criacao
    -em status conluido, data conclusão não pode ser nula
    -em status ativo/cancelado não pode ter data conclusão preenchida

*/

CREATE OR REPLACE TRIGGER TRG_LISTAP2_VERIF_DATAS_01
BEFORE INSERT OR UPDATE ON TRE_META
FOR EACH ROW
DECLARE
   
BEGIN
        IF :NEW.DATA_ALVO < :NEW.DATA_CRIACAO THEN
            RAISE_APPLICATION_ERROR(-20001, 'DATA ALVO TEM QUE SER POSTERIOR A DATA CRIAÇÃO!!');
        END IF;
        
        IF :NEW.STATUS = 'CONCLUIDA' AND (:NEW.DATA_CONCLUSAO IS NULL OR 
        :NEW.DATA_CONCLUSAO < :NEW.DATA_CRIACAO) THEN
        
            RAISE_APPLICATION_ERROR(-20002, 'OBRIGATORIO INFORMAR A DATA DE CONCLUSÃO!');
            
        ELSIF (:NEW.STATUS = 'ATIVA' OR :NEW.STATUS = 'CANCELADA') AND :NEW.DATA_CONCLUSAO IS NOT NULL THEN
             RAISE_APPLICATION_ERROR(-20003, 'O STATUS CANCELADO/ATIVO, NÃO PODEM SER CADASTRADOS COM DATA CONCLUSÃO');
        END IF;   

END;

/*Crie um trigger para a tabela TRE_TREINO que impeça a inserção ou atualização de um treino 
cuja DATA_TREINO seja posterior à data atual do sistema, desconsiderando o horário. 
Além disso, quando DURACAO_MINUTO estiver preenchida, seu valor deverá estar entre 
10 e 300 minutos, inclusive. Caso a duração seja nula, a operação deverá ser permitida, 
desde que as demais condições sejam atendidas.*/


CREATE OR REPLACE TRIGGER TRG_LISTAP2_VERIF_DURACAO_TREINO_02 
BEFORE INSERT OR UPDATE ON TRE_TREINO
FOR EACH ROW
DECLARE
BEGIN
    IF TRUNC(:NEW.DATA_TREINO) > TRUNC(SYSDATE)THEN
        RAISE_APPLICATION_ERROR(-20001,'NÃO É POSSIVEL REGISTRAR TREINOS FUTUROS!');
    ELSIF :NEW.DURACAO_MINUTO IS NOT NULL AND (:NEW.DURACAO_MINUTO < 1 OR :NEW.DURACAO_MINUTO > 300) THEN
        RAISE_APPLICATION_ERROR(-20002,'A DURAÇÃO EXTRAPOLA OS LIMITES DE TEMPO!');
    END IF;
END;



