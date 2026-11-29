-- =====================================================================
-- Projeto: Caixa da Loja (modulo de um ERP)  |  Banco: MySQL 8
-- Arquivo 1: cria o banco e as tabelas
-- Como executar:  mysql -u root -p < 01_schema.sql
-- =====================================================================

DROP DATABASE IF EXISTS caixa_erp;
CREATE DATABASE caixa_erp CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE caixa_erp;

-- Pais: sigla de 3 letras (BRA)
CREATE TABLE Pais (
    siglaPK  VARCHAR(3)  NOT NULL,
    nome     VARCHAR(50) NOT NULL,
    PRIMARY KEY (siglaPK)
) ENGINE=InnoDB;

-- Estado: sigla de 2 letras (SP). Cada estado pertence a um pais.
CREATE TABLE Estado (
    siglaPK      VARCHAR(2)  NOT NULL,
    nome         VARCHAR(50) NOT NULL,
    paisSiglaFK  VARCHAR(3)  NOT NULL,
    PRIMARY KEY (siglaPK),
    FOREIGN KEY (paisSiglaFK) REFERENCES Pais (siglaPK)
) ENGINE=InnoDB;

-- Cidade: cada cidade pertence a um estado.
CREATE TABLE Cidade (
    idPK           INT         NOT NULL AUTO_INCREMENT,
    nome           VARCHAR(50) NOT NULL,
    estadoSiglaFK  VARCHAR(2)  NOT NULL,
    PRIMARY KEY (idPK),
    FOREIGN KEY (estadoSiglaFK) REFERENCES Estado (siglaPK)
) ENGINE=InnoDB;

-- Loja: cada loja fica em uma cidade.
CREATE TABLE Loja (
    idPK          INT         NOT NULL AUTO_INCREMENT,
    nomeFantasia  VARCHAR(50) NOT NULL,
    cidadeIdFK    INT         NOT NULL,
    PRIMARY KEY (idPK),
    FOREIGN KEY (cidadeIdFK) REFERENCES Cidade (idPK)
) ENGINE=InnoDB;

-- Departamento: um departamento pode existir em varias lojas.
CREATE TABLE Departamento (
    idPK      INT         NOT NULL AUTO_INCREMENT,
    nome      VARCHAR(50) NOT NULL,
    telefone  VARCHAR(20),
    ramal     VARCHAR(10),
    PRIMARY KEY (idPK)
) ENGINE=InnoDB;

-- LojaDepartamento: liga Loja e Departamento (relacao N para N).
-- A chave primaria e COMPOSTA: o mesmo departamento nao repete na mesma loja.
CREATE TABLE LojaDepartamento (
    idLojaFK  INT NOT NULL,
    idDptoFK  INT NOT NULL,
    PRIMARY KEY (idLojaFK, idDptoFK),
    FOREIGN KEY (idLojaFK) REFERENCES Loja (idPK),
    FOREIGN KEY (idDptoFK) REFERENCES Departamento (idPK)
) ENGINE=InnoDB;

-- CaixaAtual: o saldo atual de cada loja (uma linha por loja).
-- Quem atualiza esta tabela e a TRIGGER (arquivo 02). O programa so le.
CREATE TABLE CaixaAtual (
    idLojaPK       INT           NOT NULL,
    valor          DECIMAL(12,2) NOT NULL DEFAULT 0,
    atualizadoEm   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (idLojaPK),
    FOREIGN KEY (idLojaPK) REFERENCES Loja (idPK)
) ENGINE=InnoDB;

-- HistoriaMovimento: todo movimento do caixa: R = Receita, D = Despesa.
-- Nunca se apaga nem se altera: so se insere (e um historico).
CREATE TABLE HistoriaMovimento (
    idPK        INT           NOT NULL AUTO_INCREMENT,
    idLojaFK    INT           NOT NULL,
    idDptoFK    INT           NOT NULL,
    notaFiscal  VARCHAR(20),
    op          CHAR(1)       NOT NULL,
    descricao   VARCHAR(100),
    valor       DECIMAL(12,2) NOT NULL,
    dataHora    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (idPK),
    -- o departamento precisa existir naquela loja:
    FOREIGN KEY (idLojaFK, idDptoFK) REFERENCES LojaDepartamento (idLojaFK, idDptoFK),
    CHECK (op IN ('R', 'D')),
    CHECK (valor > 0)
) ENGINE=InnoDB;
