-- =====================================================================
-- Arquivo 4: DATA MART "Caixa da Loja" (modelo estrela) feito com VIEWS
-- Como executar:  mysql -u root -p caixa_erp < 04_dw_views.sql
--
-- FATO      : FatoLoja            (cada linha = 1 movimento de caixa)
-- DIMENSOES : DimEstado, DimCidade, DimLoja, DimDepartamento, DimHistoriaDoCaixa
-- MEDIDAS   : receita, despesa, valorLiquido (somaveis) e saldoAcumulado (saldo do caixa)
-- =====================================================================
USE caixa_erp;

-- ---------- DIMENSOES ----------
CREATE OR REPLACE VIEW DimEstado AS
SELECT e.siglaPK AS estadoSiglaPK,      -- chave NATURAL (a propria sigla)
       e.nome    AS estado,
       p.nome    AS pais
  FROM Estado e
  JOIN Pais   p ON p.siglaPK = e.paisSiglaFK;

CREATE OR REPLACE VIEW DimCidade AS
SELECT c.idPK AS cidadeIdPK,            -- chave SUBSTITUTIVA
       c.nome AS cidade
  FROM Cidade c;

CREATE OR REPLACE VIEW DimLoja AS
SELECT l.idPK         AS lojaIdPK,      -- chave SUBSTITUTIVA
       l.nomeFantasia AS nomeFantasia
  FROM Loja l;

CREATE OR REPLACE VIEW DimDepartamento AS
SELECT d.idPK AS dptoIdPK,              -- chave SUBSTITUTIVA
       d.nome AS departamento
  FROM Departamento d;

CREATE OR REPLACE VIEW DimHistoriaDoCaixa AS
SELECT h.idPK       AS historiaIdPK,    -- chave SUBSTITUTIVA
       h.notaFiscal AS notaFiscal,
       h.op         AS operacao,        -- R ou D
       h.descricao  AS descricao
  FROM HistoriaMovimento h;

-- ---------- FATO ----------
-- Cada linha da fato liga o movimento as dimensoes (por chaves estrangeiras).
CREATE OR REPLACE VIEW FatoLoja AS
SELECT ROW_NUMBER() OVER (ORDER BY h.dataHora, h.idPK) AS idPK,  -- chave SUBSTITUTIVA da fato
       c.estadoSiglaFK AS estadoSiglaFK,   -- FK natural  -> DimEstado
       c.idPK          AS cidadeIdFK,      -- FK substitutiva -> DimCidade
       h.idLojaFK      AS lojaIdFK,        -- FK substitutiva -> DimLoja
       h.idDptoFK      AS dptoIdFK,        -- FK substitutiva -> DimDepartamento
       h.idPK          AS historiaIdFK,    -- FK substitutiva -> DimHistoriaDoCaixa
       DATE(h.dataHora) AS data,
       CASE WHEN h.op = 'R' THEN h.valor ELSE 0 END AS receita,
       CASE WHEN h.op = 'D' THEN h.valor ELSE 0 END AS despesa,
       CASE WHEN h.op = 'R' THEN h.valor ELSE -h.valor END AS valorLiquido,
       -- saldo do caixa da loja depois deste movimento (soma corrida)
       SUM(CASE WHEN h.op = 'R' THEN h.valor ELSE -h.valor END)
           OVER (PARTITION BY h.idLojaFK ORDER BY h.dataHora, h.idPK) AS saldoAcumulado
  FROM HistoriaMovimento h
  JOIN Loja   l ON l.idPK = h.idLojaFK
  JOIN Cidade c ON c.idPK = l.cidadeIdFK;
