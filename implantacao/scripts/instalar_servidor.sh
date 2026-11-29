#!/bin/bash
# =====================================================================
# Instala o servidor de aplicações: Java, MySQL (opcional), Maven, Git e Tomcat 10
# (usa os pacotes do Ubuntu; pode ser executado mais de uma vez sem problema)
#
# Uso (no Ubuntu Server):   sudo bash instalar_servidor.sh
# Na AWS com banco no RDS:  sudo INSTALAR_MYSQL=nao bash instalar_servidor.sh
# =====================================================================
set -e

INSTALAR_MYSQL="${INSTALAR_MYSQL:-sim}"
SENHA_BANCO="${SENHA_BANCO:-saas123}"      # senha do usuário 'saas' do MySQL (TROQUE na nuvem!)

if [ "$(id -u)" -ne 0 ]; then
  echo "Execute com sudo:  sudo bash $0"; exit 1
fi

echo ">>> 1/4 Instalando Java, Maven, Git e Tomcat 10..."
apt-get update
apt-get install -y openjdk-17-jdk-headless maven git curl unzip nano tomcat10

if [ "$INSTALAR_MYSQL" = "sim" ]; then
  echo ">>> 2/4 Instalando MySQL e preparando o usuário 'saas'..."
  apt-get install -y mysql-server
  systemctl enable --now mysql
  # cria o usuário (ou acerta a senha se ele já existir). O banco caixa_erp vem do 01_schema.sql
  mysql -e "CREATE USER IF NOT EXISTS 'saas'@'localhost' IDENTIFIED BY '${SENHA_BANCO}';"
  mysql -e "ALTER USER 'saas'@'localhost' IDENTIFIED BY '${SENHA_BANCO}';"
  mysql -e "GRANT ALL PRIVILEGES ON caixa_erp.* TO 'saas'@'localhost'; FLUSH PRIVILEGES;"
else
  echo ">>> 2/4 MySQL local ignorado (vai usar banco na nuvem / RDS)."
fi

echo ">>> 3/4 Configurando a conexão do sistema com o banco..."
# Arquivo com os dados do banco; o Tomcat lê estas variáveis ao iniciar.
# (se o arquivo já existir, ele é mantido)
if [ ! -f /etc/default/tomcat10-saas ]; then
  cat > /etc/default/tomcat10-saas <<ENV
DB_URL=jdbc:mysql://localhost:3306/caixa_erp?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Sao_Paulo
DB_USER=saas
DB_PASS=${SENHA_BANCO}
ENV
  chmod 640 /etc/default/tomcat10-saas
fi
# "Drop-in": acrescenta o arquivo acima ao serviço do Tomcat sem alterar o serviço original
mkdir -p /etc/systemd/system/tomcat10.service.d
printf '[Service]\nEnvironmentFile=-/etc/default/tomcat10-saas\n' > /etc/systemd/system/tomcat10.service.d/saas.conf

echo ">>> 4/4 Iniciando o Tomcat..."
systemctl daemon-reload
systemctl enable tomcat10
systemctl restart tomcat10

echo
echo "PRONTO! Abra no navegador:  http://IP-DO-SERVIDOR:8080"
echo "Para descobrir o IP:  hostname -I"
echo "Os aplicativos ficam em:  /var/lib/tomcat10/webapps"
