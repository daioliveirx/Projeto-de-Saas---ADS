-- =====================================================================
-- Arquivo 3: dados de exemplo (para testar o sistema e o BI)
-- Como executar:  mysql -u root -p caixa_erp < 03_dados_exemplo.sql
-- =====================================================================
USE caixa_erp;

INSERT INTO Pais (siglaPK, nome) VALUES ('BRA', 'Brasil');

INSERT INTO Estado (siglaPK, nome, paisSiglaFK) VALUES
 ('SP', 'Sao Paulo',      'BRA'),
 ('RJ', 'Rio de Janeiro', 'BRA'),
 ('MG', 'Minas Gerais',   'BRA');

INSERT INTO Cidade (nome, estadoSiglaFK) VALUES
 ('Sao Paulo',       'SP'),   -- id 1
 ('Campinas',        'SP'),   -- id 2
 ('Rio de Janeiro',  'RJ'),   -- id 3
 ('Belo Horizonte',  'MG');   -- id 4

-- A trigger cria o CaixaAtual (saldo 0) de cada loja automaticamente.
INSERT INTO Loja (nomeFantasia, cidadeIdFK) VALUES
 ('Loja Paulista',   1),   -- id 1
 ('Loja Campinas',   2),   -- id 2
 ('Loja Carioca',    3),   -- id 3
 ('Loja Mineira',    4);   -- id 4

INSERT INTO Departamento (nome, telefone, ramal) VALUES
 ('Vendas',     '1130000001', '101'),   -- id 1
 ('Financeiro', '1130000002', '102'),   -- id 2
 ('Estoque',    '1130000003', '103');   -- id 3

INSERT INTO LojaDepartamento (idLojaFK, idDptoFK) VALUES
 (1,1),(1,2),(1,3),
 (2,1),(2,3),
 (3,1),(3,2),
 (4,1);

-- Movimentos com datas diferentes (para o BI ter o que analisar).
-- Usamos a procedure; a data vira "agora", entao depois ajustamos algumas.
CALL registrar_movimento(1, 1, 'NF001', 'R', 'Venda de produtos',      1500.00);
CALL registrar_movimento(1, 1, 'NF002', 'R', 'Venda de produtos',       800.50);
CALL registrar_movimento(1, 2, 'NF003', 'D', 'Pagamento de fornecedor', 600.00);
CALL registrar_movimento(1, 3, 'NF004', 'D', 'Compra de embalagens',    120.00);
CALL registrar_movimento(2, 1, 'NF005', 'R', 'Venda de produtos',      2200.00);
CALL registrar_movimento(2, 3, 'NF006', 'D', 'Reposicao de estoque',    900.00);
CALL registrar_movimento(3, 1, 'NF007', 'R', 'Venda de produtos',      3100.00);
CALL registrar_movimento(3, 2, 'NF008', 'D', 'Aluguel',               1800.00);
CALL registrar_movimento(4, 1, 'NF009', 'R', 'Venda de produtos',       950.00);
CALL registrar_movimento(4, 1, 'NF010', 'D', 'Conta de luz',            300.00);

-- Espalha os movimentos em dias diferentes, do mais antigo para o mais novo (so para o exemplo).
UPDATE HistoriaMovimento SET dataHora = DATE_SUB(NOW(), INTERVAL (10 - idPK) DAY);
