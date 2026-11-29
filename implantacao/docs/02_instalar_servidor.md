# 2. Instalar o servidor de aplicacoes (Java + MySQL + Tomcat 10)

Na VM (por SSH), baixe este repositorio e rode o script:

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/daioliveirx/Projeto-de-Saas---ADS.git
cd Projeto-de-Saas---ADS
sudo bash implantacao/scripts/instalar_servidor.sh
```

O script faz, em ordem:
1. instala Java 17, Maven, Git;
2. instala o MySQL e cria o usuario `saas` (senha padrao `saas123`);
3. baixa o Tomcat 10 para `/opt/tomcat10`;
4. cria o servico `tomcat10` (inicia junto com a VM);
5. inicia o Tomcat.

## Conferir
```bash
systemctl status tomcat10      # deve aparecer "active (running)"
hostname -I                    # seu IP
```
No navegador do Windows: `http://IP-DA-VM:8080` -> aparece a pagina do Tomcat.

## Instalacao manual (se quiser entender cada parte)
```bash
sudo apt-get install -y openjdk-17-jdk-headless maven git mysql-server
java -version
# Tomcat
cd /tmp
curl -LO https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.34/bin/apache-tomcat-10.1.34.tar.gz
sudo mkdir -p /opt/tomcat10
sudo tar -xzf apache-tomcat-10.1.34.tar.gz -C /opt/tomcat10 --strip-components=1
sudo /opt/tomcat10/bin/startup.sh
```

## Problemas comuns
| Sintoma | O que fazer |
|---|---|
| Pagina 8080 nao abre | `sudo ufw status` (se ativo: `sudo ufw allow 8080/tcp`); confira o IP |
| Tomcat nao inicia | `journalctl -u tomcat10 -n 50` |
| Download do Tomcat falhou | a versao pode ter mudado; rode com `TOMCAT_VERSAO=10.1.xx` |
