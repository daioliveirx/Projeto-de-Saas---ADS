# 3. Criar o banco e publicar o sistema

## 3.1 Criar o banco (pasta `banco/`)
Os scripts estao na pasta `banco/` deste repositorio. Entre nela (`cd banco`) e rode **em ordem**:
```bash
sudo mysql < 01_schema.sql
sudo mysql caixa_erp < 02_trigger_procedure.sql
sudo mysql caixa_erp < 03_dados_exemplo.sql
sudo mysql caixa_erp < 04_dw_views.sql
```
Conferir:
```bash
sudo mysql caixa_erp -e "SELECT * FROM CaixaAtual;"
```
> Cuidado: o `01_schema.sql` **apaga e recria** o banco `caixa_erp`. Nao rode de novo depois de ter dados reais.

## 3.2 Publicar o codigo
```bash
sudo bash implantacao/scripts/implantar.sh
```
Ele clona o repositorio do projeto, gera `mini.war` e `caixa-api.war` com o Maven e copia para `/var/lib/tomcat10/webapps`.

## 3.3 Testar
| O que | Endereco |
|---|---|
| Sistema web (MVC) | `http://IP-DA-VM:8080/mini` |
| API - lojas | `http://IP-DA-VM:8080/caixa-api/api/lojas` |
| API - dados do BI | `http://IP-DA-VM:8080/caixa-api/api/dw/fato-loja` |

## 3.4 Trocar senha / endereco do banco
Edite `/etc/default/tomcat10-saas` e reinicie:
```bash
sudo nano /etc/default/tomcat10-saas
sudo systemctl restart tomcat10
```
