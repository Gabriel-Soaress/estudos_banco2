-- ============================================================================
-- SCRIPT BASE PARA A LISTA 1 DE CURSORES (DEPARTAMENTOS E EMPREGADOS)
-- Rode no SQL Developer (F5) para criar e popular as tabelas da Lista 1!
-- ============================================================================

CREATE TABLE DEPARTAMENTOS (
    CODIGO    NUMBER(3) PRIMARY KEY,
    DESCRICAO VARCHAR2(30) NOT NULL
);

CREATE TABLE EMPREGADOS (
    CODIGO          NUMBER(5) PRIMARY KEY,
    NOME            VARCHAR2(50) NOT NULL,
    SOBRENOME       VARCHAR2(50) NOT NULL,
    DATA_NASCIMENTO DATE NOT NULL,
    DATA_ADMISSAO   DATE NOT NULL,
    DATA_RESCISAO   DATE,
    SALARIO         NUMBER(9,2) NOT NULL,
    PROFISSAO       VARCHAR2(40) NOT NULL,
    DEPTO           NUMBER(3) NOT NULL,
    CONSTRAINT FK_EMP_DEPTO FOREIGN KEY (DEPTO) REFERENCES DEPARTAMENTOS(CODIGO)
);

-- Departamentos
INSERT INTO DEPARTAMENTOS VALUES (10, 'Tecnologia da Informacao');
INSERT INTO DEPARTAMENTOS VALUES (20, 'Recursos Humanos');
INSERT INTO DEPARTAMENTOS VALUES (30, 'Financeiro');
INSERT INTO DEPARTAMENTOS VALUES (40, 'Comercial');

-- Empregados (com variedade de salarios para IR, datas de admissao/rescisao e aniversarios)
INSERT INTO EMPREGADOS VALUES (1, 'Ana', 'Silva', DATE '1995-12-10', DATE '2021-03-15', NULL, 1100.00, 'Assistente de RH', 20);
INSERT INTO EMPREGADOS VALUES (2, 'Bruno', 'Costa', DATE '1990-05-22', DATE '2020-01-10', NULL, 2100.00, 'Analista Financeiro', 30);
INSERT INTO EMPREGADOS VALUES (3, 'Carla', 'Mendes', DATE '1988-12-25', DATE '2019-11-05', NULL, 4500.00, 'Desenvolvedora Senior', 10);
INSERT INTO EMPREGADOS VALUES (4, 'Diego', 'Almeida', DATE '1992-07-08', DATE '2022-06-01', DATE '2024-11-20', 1850.00, 'Vendedor', 40);
INSERT INTO EMPREGADOS VALUES (5, 'Eduarda', 'Rocha', DATE '1998-03-14', DATE '2023-02-01', NULL, 3200.00, 'Analista de Sistemas', 10);
INSERT INTO EMPREGADOS VALUES (6, 'Felipe', 'Nunes', DATE '1985-11-30', DATE '2018-08-12', DATE '2023-08-30', 2400.00, 'Contador', 30);
INSERT INTO EMPREGADOS VALUES (7, 'Gabriela', 'Lima', DATE '1997-01-19', DATE '2024-04-10', NULL, 1164.00, 'Auxiliar Comercial', 40);
INSERT INTO EMPREGADOS VALUES (8, 'Henrique', 'Souza', DATE '1993-09-03', DATE '2021-11-18', NULL, 5800.00, 'Arquiteto de Dados', 10);

COMMIT;
