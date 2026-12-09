CREATE OR REPLACE PROCEDURE PRC_LISTAR_SERIES (
    p_id_itemTreino tre_item_treino.id_item_treino%type
) IS
    CURSOR CS_LISTA_SERIE(p_id number) IS
        SELECT cod_serie, repeticoes, carga
        FROM TRE_SERIE
        WHERE id_item_treino = p_id
        ORDER BY cod_serie;
BEGIN
    FOR r_serie IN CS_LISTA_SERIE(p_id_itemTreino) LOOP
        DBMS_OUTPUT.PUT_LINE(
            '     - Série ' || r_serie.cod_serie || 
            ': ' || r_serie.repeticoes || ' reps | Carga: ' || r_serie.carga || ' kg'
        );
    END LOOP;
END;


CREATE OR REPLACE PROCEDURE PRC_LISTAR_EXERCICIOS (
    p_id_treino tre_treino.id_treino%type
) AS
    CURSOR CS_LISTA_EXERCICIO IS
        SELECT  
            IT.ID_ITEM_TREINO,
            E.NOME
        FROM TRE_ITEM_TREINO IT
        JOIN TRE_exercicio E ON IT.id_exercicio = E.id_exercicio
        WHERE IT.id_treino = p_id_treino
        ORDER BY IT.ordem;
BEGIN
    FOR r_ex IN CS_LISTA_EXERCICIO LOOP
        DBMS_OUTPUT.PUT_LINE('   * Exercício: ' || r_ex.NOME);
        
        -- Chama a procedure de séries passando o ID atual do loop
        PRC_LISTAR_SERIES(r_ex.ID_ITEM_TREINO);
    END LOOP;
END;


CREATE OR REPLACE PROCEDURE PRC_LISTAR_TREINOS (
    p_data_treino TRE_TREINO.DATA_TREINO%TYPE
) AS
    CURSOR CS_LISTA_TREINO(p_data DATE) IS
        SELECT 
            id_treino,
            cod_treino,
            OBSERVACOES
        FROM tre_treino
        -- TRUNC garante que a comparação ignore horas/minutos
        WHERE TRUNC(data_treino) = TRUNC(p_data)
        ORDER BY id_treino;
        
    v_encontrou BOOLEAN := FALSE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== RELATÓRIO DE TREINOS DO DIA: ' || TO_CHAR(p_data_treino, 'DD/MM/YYYY') || ' ===');

    FOR r_treino IN CS_LISTA_TREINO(p_data_treino) LOOP
        v_encontrou := TRUE;
        DBMS_OUTPUT.PUT_LINE(CHR(10) || 'TREINO: ' || r_treino.OBSERVACOES || ' (cod: ' || r_treino.cod_treino || ')');
        
        -- Chama a procedure de exercícios passando o ID do treino
        PRC_LISTAR_EXERCICIOS(r_treino.id_treino);
    END LOOP;

    IF NOT v_encontrou THEN
        DBMS_OUTPUT.PUT_LINE('Nenhum treino encontrado para esta data.');
    END IF;
END;

exec PRC_LISTAR_TREINOS('15/05/26');
