# 2. Instalar o servidor de aplicacoes (Java + MySQL + Tomcat 10)

Na VM (por SSH), baixe este repositorio e rode o script:

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/daioliveirx/Projeto-de-Saas---ADS.git
cd Projeto-de-Saas---ADS
sudo bash implantacao/scripts/instalar_servidor.sh
```

O script faz, em ordem:
1. instala Java 17, Maven, Git e o Tomcat 10;
2. instala o MySQL e cria o usuario `saas` (senha padrao `saas123`; se o usuario ja existir, a senha e acertada);
3. instala o Tomcat 10 (pacote do Ubuntu; os aplicativos ficam em `/var/lib/tomcat10/webapps`);
4. liga o Tomcat ao banco e inicia o servico `tomcat10` (inicia junto com a VM).

## Conferir
```bash
systemctl status tomcat10      # deve aparecer "active (running)"
hostname -I                    # seu IP
```
No navegador do Windows: `http://IP-DA-VM:8080` -> aparece a pagina do Tomcat.

## Instalacao manual (se quiser entender cada parte)
```bash
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk-headless maven git mysql-server tomcat10
java -version
systemctl status tomcat10
```
O script `instalar_servidor.sh` pode ser executado mais de uma vez sem problema.

## Problemas comuns
| Sintoma | O que fazer |
|---|---|
| Pagina 8080 nao abre | `sudo ufw status` (se ativo: `sudo ufw allow 8080/tcp`); confira o IP |
| Tomcat nao inicia | `journalctl -u tomcat10 -n 50` |
| `Access denied for user 'saas'` na API | rode o script de novo (ele acerta a senha) ou veja `/etc/default/tomcat10-saas` |
| Teclado da VM com simbolos trocados (`;` no lugar de `/`) | acesse por SSH pelo Windows: `ssh usuario@IP-DA-VM` |
