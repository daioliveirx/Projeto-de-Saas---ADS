-- =====================================================================
-- Arquivo 2: TRIGGERS e PROCEDURE
-- Como executar:  mysql -u root -p caixa_erp < 02_trigger_procedure.sql
-- =====================================================================
USE caixa_erp;

DELIMITER $$

-- TRIGGER 1: quando uma loja nasce, o caixa dela nasce com saldo zero.
CREATE TRIGGER trg_loja_cria_caixa
AFTER INSERT ON Loja
FOR EACH ROW
BEGIN
    INSERT INTO CaixaAtual (idLojaPK, valor) VALUES (NEW.idPK, 0);
END$$

-- TRIGGER 2: quando entra um movimento, atualiza o saldo da loja.
--   Receita (R) soma, Despesa (D) subtrai.
CREATE TRIGGER trg_movimento_atualiza_caixa
AFTER INSERT ON HistoriaMovimento
FOR EACH ROW
BEGIN
    IF NEW.op = 'R' THEN
        UPDATE CaixaAtual
           SET valor = valor + NEW.valor, atualizadoEm = NOW()
         WHERE idLojaPK = NEW.idLojaFK;
    ELSE
        UPDATE CaixaAtual
           SET valor = valor - NEW.valor, atualizadoEm = NOW()
         WHERE idLojaPK = NEW.idLojaFK;
    END IF;
END$$

-- PROCEDURE: o programa Java chama esta procedure para registrar movimento.
-- Assim a regra fica guardada no banco e todo sistema (web, API) usa igual.
CREATE PROCEDURE registrar_movimento(
    IN p_loja  INT,
    IN p_dpto  INT,
    IN p_nf    VARCHAR(20),
    IN p_op    CHAR(1),
    IN p_desc  VARCHAR(100),
    IN p_valor DECIMAL(12,2)
)
BEGIN
    INSERT INTO HistoriaMovimento (idLojaFK, idDptoFK, notaFiscal, op, descricao, valor)
    VALUES (p_loja, p_dpto, p_nf, p_op, p_desc, p_valor);
END$$

DELIMITER ;
