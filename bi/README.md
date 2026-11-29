# Interoperacao com Business Intelligence - Data Mart "Caixa da Loja"

Fluxo (esboco do projeto):

```
Outros sistemas --RESTful+JSON--> Webserver SaaS (caixa-api) --> Banco de dados (MySQL)
                                          |
                                          +--RESTful+JSON--> Data Warehouse --> BI
```

O banco operacional continua igual. O data mart e criado por **views** (arquivo `banco/04_dw_views.sql`),
e o BI le os dados pela API (`GET /api/dw/...`).

![Modelo em estrela](modelo_estrela.png)

## Fato e medidas
**FatoLoja** - cada linha e **1 movimento de caixa** (esse e o "grao" da tabela).

| Coluna | Tipo | Descricao |
|---|---|---|
| idPK | chave substitutiva | numero sequencial da fato |
| estadoSiglaFK | chave **natural** | sigla do estado (SP, RJ...) -> DimEstado |
| cidadeIdFK | substitutiva | -> DimCidade |
| lojaIdFK | substitutiva | -> DimLoja |
| dptoIdFK | substitutiva | -> DimDepartamento |
| historiaIdFK | substitutiva | -> DimHistoriaDoCaixa |
| data | data | dia do movimento |
| **receita** | medida | valor se for Receita, senao 0 |
| **despesa** | medida | valor se for Despesa, senao 0 |
| **valorLiquido** | medida | receita positiva, despesa negativa |
| **saldoAcumulado** | medida | saldo do caixa da loja depois do movimento |

Receita, despesa e valorLiquido podem ser **somadas** em qualquer dimensao. O `saldoAcumulado` **nao** deve ser somado
entre dias/lojas: use o ultimo valor do periodo (ou some `valorLiquido`, que da o saldo do periodo).

## Dimensoes
| Dimensao | Chave | Atributos |
|---|---|---|
| DimEstado | estadoSiglaPK (natural) | estado, pais |
| DimCidade | cidadeIdPK | cidade |
| DimLoja | lojaIdPK | nomeFantasia |
| DimDepartamento | dptoIdPK | departamento |
| DimHistoriaDoCaixa | historiaIdPK | notaFiscal, operacao (R/D), descricao |

## O que foi corrigido em relacao ao modelo "PARA REFAZER"
| Problema do desenho antigo | Como ficou |
|---|---|
| `cidadeDegenerada` e `nomeFantasia` soltos dentro da fato | viraram dimensoes (`DimCidade`, `DimLoja`) ligadas por chave estrangeira |
| `DimLojaDepartamento` misturava loja, departamento e valor | separado: `DimLoja` + `DimDepartamento`; o valor virou **medida** na fato |
| `caixa` (float) na fato | medidas `receita`, `despesa`, `valorLiquido`, `saldoAcumulado` em `DECIMAL(12,2)` (float erra centavos) |
| chave `externoPK` | todas as dimensoes tem chave propria (natural no estado; substitutiva nas demais) |
| sem dimensao para o historico | `DimHistoriaDoCaixa` (nota fiscal, tipo, descricao) |

Observacoes:
- `DimHistoriaDoCaixa` e 1 para 1 com a fato (porque o grao e o movimento). Em BI isso se chama *dimensao degenerada*; foi mantida por pedir o enunciado.
- Melhoria futura: criar uma `DimTempo` (ano, mes, dia da semana). Hoje a fato tem a coluna `data`.

## Consultas de exemplo (testadas)
Saldo por loja:
```sql
SELECT l.nomeFantasia, SUM(f.receita) AS receita, SUM(f.despesa) AS despesa, SUM(f.valorLiquido) AS saldo
FROM FatoLoja f JOIN DimLoja l ON l.lojaIdPK = f.lojaIdFK
GROUP BY l.nomeFantasia ORDER BY saldo DESC;
```
Saldo por estado:
```sql
SELECT e.estado, SUM(f.valorLiquido) AS saldo
FROM FatoLoja f JOIN DimEstado e ON e.estadoSiglaPK = f.estadoSiglaFK
GROUP BY e.estado;
```
Despesa por departamento:
```sql
SELECT d.departamento, SUM(f.despesa) AS despesa
FROM FatoLoja f JOIN DimDepartamento d ON d.dptoIdPK = f.dptoIdFK
GROUP BY d.departamento;
```

## Endpoints para o Data Warehouse
`GET /caixa-api/api/dw/fato-loja`, `dim-estado`, `dim-cidade`, `dim-loja`, `dim-departamento`, `dim-historia`
(resposta em JSON, uma lista de objetos).

## Equipe

| Nome | RA |
|---|---|
| Daiana Fernanda Oliveira da Conceição | 2404196 |
| Gustavo Silva Ferreira | 2403815 |
| Maria Eduarda Rodrigues Ruiz | 2500104 |
| Mariana Alves Mendes | 2403346 |
| Mellyssa Deborah Souza de Jesus | 2403866 |
