# 5. Padrao Strangler Fig (figueira estranguladora)

## Ideia
Em vez de **reescrever** um sistema antigo de uma vez (arriscado), voce cria o sistema novo **ao lado** dele
e vai transferindo funcoes aos poucos. Como a figueira que cresce em volta da arvore, o novo vai
"tomando o lugar" do antigo ate o antigo poder ser desligado.

## Como isso aparece no nosso projeto
| Etapa | Situacao | No projeto |
|---|---|---|
| 1. Sistema antigo funcionando | Monolito: telas e banco juntos | `mini` (JSP + DAO direto no banco) |
| 2. Criar a "fachada" | Servico com contrato claro, em JSON | `caixa-api` (`/api/lojas`, `/api/movimentos`, `/api/dw/...`) |
| 3. Funcoes **novas** nascem no lado novo | Nao mexem no sistema antigo | `painel` (Painel de Receita) le **somente** a API |
| 4. Migrar funcoes antigas, uma por vez | Cada tela antiga passa a chamar a API | proximo passo: trocar o DAO do `mini` por chamadas a `caixa-api` |
| 5. Desligar o antigo | Quando nada mais depende dele | remover `mini` |

Enquanto isso, **os dois convivem** no mesmo Tomcat e no mesmo banco, e o usuario pode usar um ou outro:

```
 /mini     (antigo)  ---> banco
 /painel   (novo)    ---> /caixa-api ---> banco / data mart
```

## O painel novo
- Endereco: `http://IP-DO-SERVIDOR:8080/painel`
- Mostra o **saldo por loja** (grafico de barras) e a tabela receita / despesa / saldo, com total, por ano.
- Os dados vem de `GET /caixa-api/api/dw/fato-loja` e `dim-loja` (o data mart "Fato Loja").
- Nao ha acesso ao banco no painel: so HTTP + JSON. Por isso ele pode rodar em outro servidor sem mudar nada.

## Vantagens e cuidados (para o relatorio)
- Vantagem: risco baixo; o sistema antigo continua funcionando durante toda a migracao.
- Vantagem: cada pedaco novo pode ser testado e publicado sozinho.
- Cuidado: por um tempo existem **duas** versoes para manter.
- Cuidado: a API precisa ser mantida estavel, pois outros sistemas (BI) passam a depender dela.
