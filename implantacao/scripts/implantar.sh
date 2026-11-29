#!/bin/bash
# =====================================================================
# Baixa o código do GitHub, gera os .war com Maven e publica no Tomcat.
# Uso:  sudo bash implantar.sh   (usa o repositório do projeto; ou passe outra URL)
# =====================================================================
set -e
REPO="${1:-https://github.com/daioliveirx/Projeto-de-Saas---ADS.git}"
WEBAPPS=/var/lib/tomcat10/webapps      # pasta de aplicativos do Tomcat 10 (pacote do Ubuntu)

if [ ! -d "$WEBAPPS" ]; then
  echo "Não encontrei $WEBAPPS. Rode antes: sudo bash implantacao/scripts/instalar_servidor.sh"; exit 1
fi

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
rm -rf "$WEBAPPS/mini" "$WEBAPPS/caixa-api" "$WEBAPPS/painel"
cp mini/target/mini.war "$WEBAPPS/"
cp caixa-api/target/caixa-api.war "$WEBAPPS/"
cp -r painel "$WEBAPPS/painel"           # painel novo (páginas simples, sem .war)
chown -R tomcat:tomcat "$WEBAPPS"
systemctl start tomcat10

echo "PRONTO! (aguarde uns 20 segundos para o Tomcat abrir os aplicativos)"
echo "  Sistema web:  http://IP-DO-SERVIDOR:8080/mini"
echo "  Painel novo:  http://IP-DO-SERVIDOR:8080/painel"
echo "  API:          http://IP-DO-SERVIDOR:8080/caixa-api/api/lojas"
