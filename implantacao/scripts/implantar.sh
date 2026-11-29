#!/bin/bash
# =====================================================================
# Baixa o codigo do GitHub, gera os .war com Maven e publica no Tomcat.
# Uso:  sudo bash implantar.sh   (usa o repositorio do projeto; ou passe outra URL)
# =====================================================================
set -e
REPO="${1:-https://github.com/daioliveirx/Projeto-de-Saas---ADS.git}"

cd /tmp
rm -rf projeto_build
git clone "$REPO" projeto_build
cd projeto_build

echo ">>> Gerando mini.war ..."
(cd mini && mvn -q clean package)
echo ">>> Gerando caixa-api.war ..."
(cd caixa-api && mvn -q clean package)

echo ">>> Publicando no Tomcat..."
systemctl stop tomcat10
rm -rf /opt/tomcat10/webapps/mini /opt/tomcat10/webapps/caixa-api /opt/tomcat10/webapps/painel
cp mini/target/mini.war /opt/tomcat10/webapps/
cp caixa-api/target/caixa-api.war /opt/tomcat10/webapps/
cp -r painel /opt/tomcat10/webapps/painel      # painel novo (paginas simples, sem .war)
chown -R tomcat:tomcat /opt/tomcat10/webapps
systemctl start tomcat10

echo "PRONTO!"
echo "  Sistema web:  http://IP-DO-SERVIDOR:8080/mini"
echo "  Painel novo:  http://IP-DO-SERVIDOR:8080/painel"
echo "  API:          http://IP-DO-SERVIDOR:8080/caixa-api/api/lojas"
