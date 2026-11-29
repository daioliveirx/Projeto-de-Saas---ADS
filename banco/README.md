# Banco de dados - Caixa da Loja (MySQL 8)

Rode **em ordem**:
```bash
mysql -u root -p < 01_schema.sql                      # tabelas (apaga e recria o banco caixa_erp)
mysql -u root -p caixa_erp < 02_trigger_procedure.sql # triggers e procedure
mysql -u root -p caixa_erp < 03_dados_exemplo.sql     # dados para teste
mysql -u root -p caixa_erp < 04_dw_views.sql          # views do BI (data mart)
```
Depois crie o usuario do sistema:
```sql
CREATE USER 'saas'@'localhost' IDENTIFIED BY 'saas123';
GRANT ALL PRIVILEGES ON caixa_erp.* TO 'saas'@'localhost';
```

![DER](der.png)

## Como o caixa funciona
- Cada **Loja** tem uma linha em `CaixaAtual` (criada pela trigger `trg_loja_cria_caixa`, saldo 0).
- Todo movimento entra em `HistoriaMovimento` pela procedure `registrar_movimento`.
- A trigger `trg_movimento_atualiza_caixa` soma (Receita `R`) ou subtrai (Despesa `D`) do saldo.
- O banco **recusa** movimento com tipo diferente de R/D, valor <= 0, ou departamento que nao existe na loja.

## Decisoes
- `DECIMAL(12,2)` para dinheiro (nunca `float`).
- `LojaDepartamento` tem chave primaria composta (loja + departamento) e `HistoriaMovimento` aponta para ela.
- Foi criada a tabela `Cidade`, para a loja nao guardar o nome da cidade como texto solto.
- A coluna `ano` do desenho de `CaixaAtual` nao foi usada: o saldo e unico por loja e o historico por data fica em `HistoriaMovimento`.

## Testar na mao
```sql
CALL registrar_movimento(1, 1, 'NF900', 'R', 'Venda teste', 100.00);
SELECT * FROM CaixaAtual WHERE idLojaPK = 1;   -- saldo subiu 100
```

## Equipe

| Nome | RA |
|---|---|
| Daiana Fernanda Oliveira da Conceição | 2404196 |
| Gustavo Silva Ferreira | 2403815 |
| Maria Eduarda Rodrigues Ruiz | 2500104 |
| Mariana Alves Mendes | 2403346 |
| Mellyssa Deborah Souza de Jesus | 2403866 |
