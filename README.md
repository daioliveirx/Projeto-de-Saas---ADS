# Projeto de SaaS - Caixa da Loja (ADS)

Modulo de **Caixa de Loja** de um ERP: cadastro de lojas, registro de Receitas e Despesas com atualizacao
automatica do saldo, API REST + JSON, painel novo (padrao *Strangler Fig*), data mart para Business Intelligence
e implantacao em VM Ubuntu e na AWS.

## Estrutura do repositorio
| Pasta | Conteudo |
|---|---|
| `banco/` | scripts SQL (tabelas, triggers, procedure, dados, views do BI) e DER |
| `mini/` | sistema web **MVC** (Java, Servlets, JSP) - `/mini` |
| `caixa-api/` | servico **REST + JSON** (inclui endpoints para o BI) - `/caixa-api/api/...` |
| `painel/` | painel de receita novo (HTML + JavaScript, so le a API) - `/painel` |
| `bi/` | modelo estrela do data mart (imagem e explicacao) |
| `implantacao/` | passo a passo da VM, scripts de instalacao e deploy, migracao para AWS |

## Como rodar (resumo)
1. Criar a VM e instalar o servidor: `implantacao/docs/01_criar_a_vm.md` e `02_instalar_servidor.md`.
2. Criar o banco: `banco/README.md`.
3. Publicar o sistema: `implantacao/docs/03_banco_e_deploy.md`.
4. Testar: `http://IP:8080/mini`, `http://IP:8080/caixa-api/api/lojas`, `http://IP:8080/painel`.
5. Migrar para a AWS: `implantacao/docs/04_migracao_aws.md`.
6. Padrao Strangler Fig: `implantacao/docs/05_strangler_fig.md`. BI: `bi/README.md`.

## Arquitetura
```
Navegador -> mini (Servlet -> DAO) ----------------> MySQL
Navegador -> painel -> caixa-api (REST+JSON) -----> MySQL / views do data mart
BI / outros sistemas -> caixa-api (REST+JSON)
```
Fluxo MVC do `mini`: navegador -> **Servlet** (controller) -> **DAO** (SQL) -> banco -> **JSP** (tela).
O saldo do caixa e atualizado por uma **trigger** do banco a cada movimento.

## Gerar os .war manualmente
```bash
cd mini && mvn clean package           # gera target/mini.war
cd ../caixa-api && mvn clean package   # gera target/caixa-api.war
```
Configuracao do banco por variaveis de ambiente: `DB_URL`, `DB_USER`, `DB_PASS`.

## API REST
| Metodo | Endereco | Funcao |
|---|---|---|
| GET | `/api/lojas`, `/api/lojas/1` | lojas com saldo |
| GET | `/api/movimentos` | ultimos 50 movimentos |
| POST | `/api/movimentos` | registra movimento (JSON) |
| GET | `/api/dw/fato-loja` (e `dim-estado`, `dim-cidade`, `dim-loja`, `dim-departamento`, `dim-historia`) | dados do BI |

## Equipe

| Nome | RA |
|---|---|
| Daiana Fernanda Oliveira da Conceição | 2404196 |
| Gustavo Silva Ferreira | 2403815 |
| Maria Eduarda Rodrigues Ruiz | 2500104 |
| Mariana Alves Mendes | 2403346 |
| Mellyssa Deborah Souza de Jesus | 2403866 |
