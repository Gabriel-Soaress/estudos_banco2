-- ============================================================================
-- SCRIPT BASE PARA A LISTA 1 DE CURSORES (DEPARTAMENTOS E EMPREGADOS)
-- Rode no SQL Developer (F5) para criar e popular as tabelas da Lista 1!
-- ============================================================================

CREATE TABLE TB_CSDEPARTAMENTOS (
    CODIGO    NUMBER(3) PRIMARY KEY,
    DESCRICAO VARCHAR2(30) NOT NULL
);

CREATE TABLE TB_CSEMPREGADOS (
    CODIGO          NUMBER(5) PRIMARY KEY,
    NOME            VARCHAR2(50) NOT NULL,
    SOBRENOME       VARCHAR2(50) NOT NULL,
    DATA_NASCIMENTO DATE NOT NULL,
    DATA_ADMISSAO   DATE NOT NULL,
    DATA_RESCISAO   DATE,
    SALARIO         NUMBER(9,2) NOT NULL,
    PROFISSAO       VARCHAR2(40) NOT NULL,
    DEPTO           NUMBER(3) NOT NULL,
    CONSTRAINT FK_EMP_DEPTO FOREIGN KEY (DEPTO) REFERENCES TB_CSDEPARTAMENTOS(CODIGO)
);


COMMIT;
-- Departamentos
INSERT INTO TB_CSDEPARTAMENTOS VALUES (10, 'Tecnologia da Informacao');
INSERT INTO TB_CSDEPARTAMENTOS VALUES (20, 'Recursos Humanos');
INSERT INTO TB_CSDEPARTAMENTOS VALUES (30, 'Financeiro');
INSERT INTO TB_CSDEPARTAMENTOS VALUES (40, 'Comercial');

-- Empregados (com variedade de salarios para IR, datas de admissao/rescisao e aniversarios)
INSERT INTO TB_CSEMPREGADOS VALUES (1, 'Ana', 'Silva', DATE '1995-12-10', DATE '2021-03-15', NULL, 1100.00, 'Assistente de RH', 20);
INSERT INTO TB_CSEMPREGADOS VALUES (2, 'Bruno', 'Costa', DATE '1990-05-22', DATE '2020-01-10', NULL, 2100.00, 'Analista Financeiro', 30);
INSERT INTO TB_CSEMPREGADOS VALUES (3, 'Carla', 'Mendes', DATE '1988-12-25', DATE '2019-11-05', NULL, 4500.00, 'Desenvolvedora Senior', 10);
INSERT INTO TB_CSEMPREGADOS VALUES (4, 'Diego', 'Almeida', DATE '1992-07-08', DATE '2022-06-01', DATE '2024-11-20', 1850.00, 'Vendedor', 40);
INSERT INTO TB_CSEMPREGADOS VALUES (5, 'Eduarda', 'Rocha', DATE '1998-03-14', DATE '2023-02-01', NULL, 3200.00, 'Analista de Sistemas', 10);
INSERT INTO TB_CSEMPREGADOS VALUES (6, 'Felipe', 'Nunes', DATE '1985-11-30', DATE '2018-08-12', DATE '2023-08-30', 2400.00, 'Contador', 30);
INSERT INTO TB_CSEMPREGADOS VALUES (7, 'Gabriela', 'Lima', DATE '1997-01-19', DATE '2024-04-10', NULL, 1164.00, 'Auxiliar Comercial', 40);
INSERT INTO TB_CSEMPREGADOS VALUES (8, 'Henrique', 'Souza', DATE '1993-09-03', DATE '2021-11-18', NULL, 5800.00, 'Arquiteto de Dados', 10);

--1-) Mostrar todos os nomes de funcionários em letras maiúsculas, sobrenome em minúsculas.

CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_NOME_UP_LOW IS
    CURSOR CS_LS1_BUSCA_NOME IS
        SELECT
            NOME,
            SOBRENOME
        FROM TB_CSEMPREGADOS;
        
    V_NOME TB_CSEMPREGADOS.NOME%TYPE;
    V_SOBRENOME TB_CSEMPREGADOS.SOBRENOME%TYPE;
BEGIN
    OPEN CS_LS1_BUSCA_NOME;
    LOOP
        FETCH CS_LS1_BUSCA_NOME INTO V_NOME,V_SOBRENOME;
        IF (CS_LS1_BUSCA_NOME%FOUND) THEN
            DBMS_OUTPUT.PUT_LINE(CS_LS1_BUSCA_NOME%ROWCOUNT || '--' || UPPER(V_NOME) || '--' || LOWER(V_SOBRENOME));
        ELSE
            DBMS_OUTPUT.PUT_LINE( 'NADA ENCONTRADO' );
            EXIT;
        END IF;
    
    END LOOP;
            
    CLOSE CS_LS1_BUSCA_NOME;
END;

SET SERVEROUTPUT ON;
EXEC PR_CS_LISTA1_NOME_UP_LOW;
COMMIT;

--2-) Verificar se existem aniversariantes no mês, se sim mostrar 
--a quantidade e os nomes e sobrenomes dos aniversariantes; se não, mostrar “nenhum aniversariante neste mês”.
CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_QTD_NIVER_NOME IS
    CURSOR CS_BUSCA_NOME_NIVER IS
        SELECT 
            NOME,
            SOBRENOME,
            DATA_NASCIMENTO
        FROM TB_CSEMPREGADOS
        WHERE TO_CHAR(DATA_NASCIMENTO, 'MM') = TO_CHAR(SYSDATE, 'MM');
        
    V_QTD NUMBER:=0;
BEGIN
    FOR REG IN CS_BUSCA_NOME_NIVER LOOP
        V_QTD:= V_QTD +1;
        DBMS_OUTPUT.PUT_LINE('-- ' || 
        REG.NOME || '--' ||
        REG.SOBRENOME);
    END LOOP;

    IF V_QTD = 0 THEN
        DBMS_OUTPUT.PUT_LINE( 'NENHUM ENCONTRADO');
    ELSE
        DBMS_OUTPUT.PUT_LINE( 'QUANTIDADE DE ANIVERSARIANTES:  ' ||V_QTD);
    END IF;
END;

EXEC PR_CS_LISTA1_QTD_NIVER_NOME;

--3-) Receber um valor e trazer nome,data_admissao,salario de todos os empregados que ganhem acima deste valor.
--4-) Idem a anterior, mas trazer também a descrição do departamento em que trabalha.

CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_BUSCA_SALARIO_MAIOR_3(
    P_VALOR TB_CSEMPREGADOS.SALARIO%TYPE
) IS
    CURSOR CS_FUNCIONARIO(P_VALOR NUMBER) IS
        SELECT 
            E.NOME, 
            E.DATA_ADMISSAO, 
            E.SALARIO,
            D.DESCRICAO
        FROM TB_CSEMPREGADOS E
        INNER JOIN TB_CSDEPARTAMENTOS D ON E.DEPTO = D.CODIGO
        WHERE SALARIO > P_VALOR;
        
        V_EXISTE BOOLEAN:= FALSE;
BEGIN
    FOR REG IN CS_FUNCIONARIO(P_VALOR) LOOP
         V_EXISTE:=TRUE;
        DBMS_OUTPUT.PUT_LINE('-- ' || 
        REG.NOME || '--' ||
        REG.DATA_ADMISSAO|| '--' ||
        REG.SALARIO|| '--' ||
        REG.DESCRICAO);
    END LOOP;
    IF V_EXISTE = FALSE THEN
        DBMS_OUTPUT.PUT_LINE('NENHUM ENCONTRADO');  
    END IF;
END;
SET SERVEROUTPUT ON;
EXEC PR_CS_LISTA1_BUSCA_SALARIO_MAIOR_3(1500);

--5-) Receber o código do departamento e traga a média de salário de cada departamento.
CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_MEDIA_SAL_DPT_MAIOR_5(
    P_COD TB_CSDEPARTAMENTOS.CODIGO%TYPE
) IS
    CURSOR CS_MEDIA_DEPTO IS
        SELECT
            D.DESCRICAO,
            AVG(E.SALARIO) AS MEDIA_SALARIAL
        FROM TB_CSEMPREGADOS E
        INNER JOIN TB_CSDEPARTAMENTOS D ON E.DEPTO = D.CODIGO
        WHERE D.CODIGO = P_COD
        GROUP BY D.DESCRICAO;

BEGIN
    FOR REG IN CS_MEDIA_DEPTO LOOP
        DBMS_OUTPUT.PUT_LINE(
            REG.DESCRICAO || ' - ' || REG.MEDIA_SALARIAL
        );
    END LOOP;
END;

EXEC PR_CS_LISTA1_MEDIA_SAL_DPT_MAIOR_5(10);

--6-) Receber o código do departamento e mostre a descrição do depto. 
--o nome do empregado e a quantos meses o empregado trabalha na empresa.
CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_DPT_FUNCION_TIME_6(
    P_COD TB_CSDEPARTAMENTOS.CODIGO%TYPE
) IS
    CURSOR CS_DPT_FUNCIO_TIME IS
        SELECT
            D.DESCRICAO,
            E.NOME,
            (SYSDATE - E.DATA_ADMISSAO)/30 AS QTD_TEMPO
        FROM TB_CSEMPREGADOS E
        INNER JOIN TB_CSDEPARTAMENTOS D ON E.DEPTO = D.CODIGO
        WHERE D.CODIGO = P_COD AND E.DATA_RESCISAO IS NULL;
        
    V_DPT_EXIBIDO BOOLEAN := FALSE;
BEGIN
    FOR REG IN CS_DPT_FUNCIO_TIME LOOP

    IF NOT V_DPT_EXIBIDO THEN
        DBMS_OUTPUT.PUT_LINE('--------- DEPARTAMENTO: ' || REG.DESCRICAO || ' ---------');
        V_DPT_EXIBIDO := TRUE;
    END IF;

    DBMS_OUTPUT.PUT_LINE(REG.NOME || ' - ' || TRUNC(REG.QTD_TEMPO) || ' meses');

END LOOP;
END;

EXEC PR_CS_LISTA1_DPT_FUNCION_TIME_6(10);

--7-) Mostrar todos os empregados demitidos, e quantos meses estes trabalharam na empresa
CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_DEMISSAO_7 IS
    CURSOR CS_DPT_DEMISSAO IS
        SELECT
            E.NOME,
            (e.data_rescisao - E.DATA_ADMISSAO)/30 AS QTD_TEMPO,
            D.DESCRICAO
        FROM TB_CSEMPREGADOS E
        INNER JOIN TB_CSDEPARTAMENTOS D ON E.DEPTO = D.CODIGO
        WHERE E.DATA_RESCISAO IS NOT NULL;
        
BEGIN
    FOR REG IN CS_DPT_DEMISSAO LOOP
        DBMS_OUTPUT.PUT_LINE(REG.NOME || ' MESES TRABALHADOS:  ' || TRUNC(REG.QTD_TEMPO) || '-' || REG.DESCRICAO);
    END LOOP;
END;
SET SERVEROUTPUT ON;
EXEC PR_CS_LISTA1_DEMISSAO_7;

--8-) Receber uma porcentagem e recalcule o salário de todos os funcionários que estão empregados, 
--mostrando na tela o seu nome, salário atual e salário projetado.

CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_CALC_SALARIO_MAIOR_8(
    P_PORCENTO NUMBER
) IS
    CURSOR CS_FUNCIONARIO(P_VALOR NUMBER) IS
        SELECT 
            E.NOME, 
            E.SALARIO,
            (E.SALARIO * (P_VALOR/100 + 1)) AS NEW_SALARIO
        FROM TB_CSEMPREGADOS E
        WHERE E.DATA_RESCISAO IS NULL;--NÃO FORAM DEMITIDOS
        
        V_EXISTE BOOLEAN:= FALSE;
BEGIN
    FOR REG IN CS_FUNCIONARIO(P_PORCENTO) LOOP
         V_EXISTE:=TRUE;
        DBMS_OUTPUT.PUT_LINE('-- ' || 
        REG.NOME || '--' ||
        REG.SALARIO|| '--' ||
        REG.NEW_SALARIO);
    END LOOP;
    IF V_EXISTE = FALSE THEN
        DBMS_OUTPUT.PUT_LINE('NENHUM ENCONTRADO');  
    END IF;
END;
EXEC PR_CS_LISTA1_CALC_SALARIO_MAIOR_8(20);
/*9-) De acordo com a nova tabela do IR:

Estão isentos os rendimentos líquidos mensais de até R$ 1.164,00;
De R$ 1.164,01 a R$ 2.326,00, a alíquota será de 15%;
Acima de R$ 2.326,00 incidirá a alíquota de 27,5%.
Mostrar na tela o nome do funcionário, seu salário e sua contribuição ao imposto de renda. 
IMPORTANTE: Você deverá utilizar a função criada no exercício 1.*/

CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_CALC_IMPOSTO_9 IS
    CURSOR CS_FUNCIONARIO IS
        SELECT
            E.NOME,
            E.SALARIO
        FROM TB_CSEMPREGADOS E
        WHERE E.DATA_RESCISAO IS NULL;--NÃO FORAM DEMITIDOS
        
        V_EXISTE BOOLEAN:= FALSE;
BEGIN
    FOR REG IN CS_FUNCIONARIO LOOP
         V_EXISTE:=TRUE;
        DBMS_OUTPUT.PUT_LINE('NOME:' || REG.NOME || ' SALARIO: '|| REG.SALARIO);
        IF REG.SALARIO <= 1164 THEN
            DBMS_OUTPUT.PUT_LINE('IMPOSTO: ' ||'ISENTO');  
        ELSIF REG.SALARIO > 1164 AND REG.SALARIO <= 2326 THEN
            DBMS_OUTPUT.PUT_LINE('IMPOSTO: ' || REG.SALARIO*0.15); 
        ELSE
            DBMS_OUTPUT.PUT_LINE('IMPOSTO: ' || REG.SALARIO*0.275);
        END IF;
        
    END LOOP;
    
    IF V_EXISTE = FALSE THEN
        DBMS_OUTPUT.PUT_LINE('NENHUM ENCONTRADO');  
    END IF;
END;

EXEC PR_CS_LISTA1_CALC_IMPOSTO_9;

--10-) Receber o mês e mostrar os nomes dos funcionários admitidos e demitidos neste mês.
CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_ADMITIDOS_DEMITIDOS_10(
    P_MES NUMBER
) IS

    CURSOR CS_FUNCIONARIOS IS
        SELECT NOME, DATA_ADMISSAO, DATA_RESCISAO
        FROM TB_CSEMPREGADOS
        WHERE TO_CHAR(DATA_RESCISAO, 'MM') =  TO_CHAR(P_MES, 'FM00')
           OR TO_CHAR(DATA_ADMISSAO, 'MM') =  TO_CHAR(P_MES, 'FM00');

BEGIN
    DBMS_OUTPUT.PUT_LINE('===== ADMITIDOS =====');

    FOR REG IN CS_FUNCIONARIOS LOOP
        IF TO_CHAR(REG.DATA_ADMISSAO, 'MM') = TO_CHAR(P_MES, 'FM00') THEN
            DBMS_OUTPUT.PUT_LINE(REG.NOME);
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('===== DEMITIDOS =====');

    FOR REG IN CS_FUNCIONARIOS LOOP
        IF REG.DATA_RESCISAO IS NOT NULL
           AND TO_CHAR(REG.DATA_RESCISAO, 'MM') = TO_CHAR(P_MES, 'FM00') THEN
            DBMS_OUTPUT.PUT_LINE(REG.NOME);
        END IF;
    END LOOP;

END;

EXEC PR_CS_LISTA1_ADMITIDOS_DEMITIDOS_10(02);

--11-) Mostrar todos os meses, e para cada um deles, o número de demitidos e contratados

CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_MESES_BALANCO_DEMI_11 IS
    CURSOR cs_mov(p_mes NUMBER) IS
        SELECT DATA_ADMISSAO, DATA_RESCISAO
        FROM TB_CSEMPREGADOS
        WHERE TO_NUMBER(TO_CHAR(DATA_ADMISSAO, 'MM')) = p_mes
           OR TO_NUMBER(TO_CHAR(DATA_RESCISAO, 'MM')) = p_mes;

    v_contratados NUMBER;
    v_demitidos   NUMBER;
BEGIN
    FOR v_mes IN 1..12 LOOP
        v_contratados := 0;
        v_demitidos   := 0;

        FOR reg IN cs_mov(v_mes) LOOP
            IF TO_NUMBER(TO_CHAR(reg.DATA_ADMISSAO, 'MM')) = v_mes THEN
                v_contratados := v_contratados + 1;
            END IF;

            IF reg.DATA_RESCISAO IS NOT NULL AND TO_NUMBER(TO_CHAR(reg.DATA_RESCISAO, 'MM')) = v_mes THEN
                v_demitidos := v_demitidos + 1;
            END IF;
        END LOOP;

        DBMS_OUTPUT.PUT_LINE(
            'Mês ' || LPAD(v_mes, 2, '0') ||
            ' | Contratados: ' || v_contratados ||
            ' | Demitidos: '   || v_demitidos
        );
    END LOOP;
END;
SET SERVEROUTPUT ON;
EXEC PR_CS_LISTA1_MESES_BALANCO_DEMI_11;

--12-) Criar um procedure que mostre o total de funcionários empregados, 
--total bruto da folha de pagamento e total de descontos da folha de pagamento (descontos referentes a IR).

CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_BALANCO_GERAL_12 IS
    CURSOR CS_FUNCIONARIO IS
        SELECT
           COUNT( E.CODIGO) AS QTD_FUNCIONARIOS,
           SUM(E.SALARIO)AS TOTAL_BRUTO
        FROM TB_CSEMPREGADOS E
        WHERE E.DATA_RESCISAO IS NULL;--NÃO FORAM DEMITIDOS
        V_DESCONTO NUMBER;

    
    CURSOR CS_SALARIOS IS
        SELECT 
            SALARIO
        FROM TB_CSEMPREGADOS
        WHERE DATA_RESCISAO IS NULL;
        
    V_TOTAL_DESCONTO NUMBER:=0;
            
BEGIN
    
    FOR REG IN CS_SALARIOS LOOP
        IF REG.SALARIO > 1164 AND REG.SALARIO <= 2326 THEN
            V_TOTAL_DESCONTO:= V_TOTAL_DESCONTO + (REG.SALARIO*0.15); 
        ELSIF REG.SALARIO > 2326 THEN
            V_TOTAL_DESCONTO:= V_TOTAL_DESCONTO + (REG.SALARIO*0.275);
        END IF;
    END LOOP;
        
    FOR REG IN CS_FUNCIONARIO LOOP
        DBMS_OUTPUT.PUT_LINE('===== BALANÇO GERAL =====');
    
        DBMS_OUTPUT.PUT_LINE('TOTAL DE FUNCIONÁRIOS: ' || REG.QTD_FUNCIONARIOS);
        DBMS_OUTPUT.PUT_LINE('TOTAL BRUTO DA FOLHA: R$ ' || REG.TOTAL_BRUTO);
        DBMS_OUTPUT.PUT_LINE('TOTAL DE DESCONTOS (IR): R$ ' || V_TOTAL_DESCONTO);
    END LOOP;

END;

EXEC PR_CS_LISTA1_BALANCO_GERAL_12;


--13-) Criar uma função que receba o número do mês e retorne o nome deste.
CREATE OR REPLACE FUNCTION FN_CS_LISTA1_NOME_MES_13(
    P_MES NUMBER
) RETURN VARCHAR2 IS

    V_NOME_MES VARCHAR2(20);

BEGIN
    CASE P_MES
        WHEN 1 THEN V_NOME_MES := 'JANEIRO';
        WHEN 2 THEN V_NOME_MES := 'FEVEREIRO';
        WHEN 3 THEN V_NOME_MES := 'MARÇO';
        WHEN 4 THEN V_NOME_MES := 'ABRIL';
        WHEN 5 THEN V_NOME_MES := 'MAIO';
        WHEN 6 THEN V_NOME_MES := 'JUNHO';
        WHEN 7 THEN V_NOME_MES := 'JULHO';
        WHEN 8 THEN V_NOME_MES := 'AGOSTO';
        WHEN 9 THEN V_NOME_MES := 'SETEMBRO';
        WHEN 10 THEN V_NOME_MES := 'OUTUBRO';
        WHEN 11 THEN V_NOME_MES := 'NOVEMBRO';
        WHEN 12 THEN V_NOME_MES := 'DEZEMBRO';
        ELSE V_NOME_MES := 'MÊS INVÁLIDO';
    END CASE;

    RETURN V_NOME_MES;

END;

--14-) Mostrar o nome dos funcionários e a data de admissão e demissão no seguinte formato: 
--07 de novembro de 2006. (Utilizar a função criada anteriormente)
CREATE OR REPLACE PROCEDURE PR_CS_LISTA1_DATAS_FUNCIONARIOS_14 IS

    CURSOR CS_FUNCIONARIOS IS
        SELECT
            NOME,
            DATA_ADMISSAO,
            DATA_RESCISAO
        FROM TB_CSEMPREGADOS;

BEGIN
    FOR REG IN CS_FUNCIONARIOS LOOP

        DBMS_OUTPUT.PUT_LINE('FUNCIONÁRIO: ' || REG.NOME);

        DBMS_OUTPUT.PUT_LINE(
            'ADMISSÃO: ' ||
            TO_CHAR(REG.DATA_ADMISSAO, 'DD') || ' de ' ||
            FN_CS_LISTA1_NOME_MES_13(TO_NUMBER(TO_CHAR(REG.DATA_ADMISSAO, 'MM'))) || ' de ' ||
            TO_CHAR(REG.DATA_ADMISSAO, 'YYYY')
        );

        IF REG.DATA_RESCISAO IS NOT NULL THEN
            DBMS_OUTPUT.PUT_LINE(
                'DEMISSÃO: ' ||
                TO_CHAR(REG.DATA_RESCISAO, 'DD') || ' de ' ||
                FN_CS_LISTA1_NOME_MES_13(TO_NUMBER(TO_CHAR(REG.DATA_RESCISAO, 'MM'))) || ' de ' ||
                TO_CHAR(REG.DATA_RESCISAO, 'YYYY')
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE('DEMISSÃO: NÃO DEMITIDO');
        END IF;

        DBMS_OUTPUT.PUT_LINE('----------------------------');

    END LOOP;

END;

EXEC PR_CS_LISTA1_DATAS_FUNCIONARIOS_14;

