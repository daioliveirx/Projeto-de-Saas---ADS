# 4. Migracao para a nuvem (AWS): SaaS

**Objetivo:** o sistema deixa de ser "uma VM so" e vira SaaS:
- **EC2** (servidor Ubuntu) roda o Tomcat com `mini.war` e `caixa-api.war`;
- **RDS MySQL** guarda o banco (a base sai da VM e vai para a nuvem);
- o BI consome os dados pela API (`/api/dw/...`).

```
 Usuario/BI --HTTP--> EC2 (Tomcat: mini + caixa-api) --3306--> RDS MySQL
```

> Os nomes de botoes do console AWS mudam de vez em quando. Siga a ideia dos passos.
> **Atencao a custos:** ao terminar os testes, apague a EC2 e o RDS.

## Passo 1 - Criar o banco no RDS
1. Console AWS > **RDS > Create database**.
2. *Standard create* > **MySQL 8** > template **Free tier** (ou Dev/Test).
3. Identificador: `caixa-erp`; usuario master: `admin`; defina uma senha forte (anote).
4. Classe: `db.t3.micro` (ou a menor disponivel). Armazenamento: 20 GB.
5. Conectividade: **Public access = No**. Crie um Security Group novo `sg-rds`.
6. Crie. Quando ficar *Available*, copie o **Endpoint** (ex.: `caixa-erp.xxxx.us-east-1.rds.amazonaws.com`).

## Passo 2 - Criar a EC2
1. **EC2 > Launch instance**: nome `saas-web`; imagem **Ubuntu Server LTS**; tipo `t3.micro` (ou `t2.micro`).
2. Crie um **key pair** (`.pem`) e guarde o arquivo.
3. Security group `sg-web` com regras de entrada:
   - SSH (22) - Origem: *My IP*
   - TCP 8080 - Origem: *My IP* (ou `0.0.0.0/0` so para demonstracao)
4. Volte ao `sg-rds` e adicione regra de entrada: **MySQL/Aurora (3306)** com origem = `sg-web`.
   (Assim so a EC2 fala com o banco.)

## Passo 3 - Instalar o servidor na EC2
```bash
ssh -i minha-chave.pem ubuntu@IP-PUBLICO-DA-EC2
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/daioliveirx/Projeto-de-Saas---ADS.git
cd Projeto-de-Saas---ADS
sudo INSTALAR_MYSQL=nao bash implantacao/scripts/instalar_servidor.sh
```
(`INSTALAR_MYSQL=nao` porque o banco agora esta no RDS.)

## Passo 4 - Levar o banco da VM para o RDS
Na **VM local** (onde o banco ja existe), gere o backup. O `sed` remove o `DEFINER`, que o RDS nao aceita:
```bash
sudo mysqldump --databases caixa_erp --routines --triggers --single-transaction \
  | sed -E 's/DEFINER=`[^`]+`@`[^`]+`//g' > caixa_erp_backup.sql
```
Leve o arquivo para a EC2 (no seu Windows, na pasta do arquivo):
```bash
scp -i minha-chave.pem caixa_erp_backup.sql ubuntu@IP-PUBLICO-DA-EC2:~
```
Na **EC2**, importe no RDS:
```bash
sudo apt-get install -y mysql-client
mysql -h ENDPOINT-DO-RDS -u admin -p < caixa_erp_backup.sql
```
Crie o usuario da aplicacao no RDS:
```bash
mysql -h ENDPOINT-DO-RDS -u admin -p -e "CREATE USER 'saas'@'%' IDENTIFIED BY 'UMA-SENHA-FORTE'; GRANT ALL PRIVILEGES ON caixa_erp.* TO 'saas'@'%'; FLUSH PRIVILEGES;"
```

## Passo 5 - Apontar o sistema para o RDS (so troca configuracao, nao codigo)
```bash
sudo nano /etc/default/tomcat10-saas
```
```
DB_URL=jdbc:mysql://ENDPOINT-DO-RDS:3306/caixa_erp?serverTimezone=America/Sao_Paulo
DB_USER=saas
DB_PASS=UMA-SENHA-FORTE
```
```bash
sudo bash implantacao/scripts/implantar.sh
```

## Passo 6 - Testar
- `http://IP-PUBLICO-DA-EC2:8080/mini`
- `http://IP-PUBLICO-DA-EC2:8080/caixa-api/api/lojas`
- `http://IP-PUBLICO-DA-EC2:8080/caixa-api/api/dw/fato-loja`

Registre um movimento pelo sistema e confira que o saldo mudou: isso comprova que a trigger funciona no RDS.

## Passo 7 - Encerrar (evita cobranca)
Apague a instancia EC2 (*Terminate*) e o banco RDS (*Delete*, sem snapshot final se nao precisar).

## Por que isso e "SaaS" e nao mais um monolito?
- O **banco** esta separado, em servico gerenciado (RDS).
- A **API REST + JSON** (`caixa-api`) e um servico independente: qualquer sistema (BI, app, outra loja) consome sem usar as telas.
- O **front web** (`mini`) e outra aplicacao, publicada separadamente.
