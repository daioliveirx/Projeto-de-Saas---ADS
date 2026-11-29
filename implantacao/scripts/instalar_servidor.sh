#!/bin/bash
# =====================================================================
# Instala o servidor de aplicacoes: Java, MySQL (opcional), Maven, Git e Tomcat 10
# Uso (no Ubuntu Server):   sudo bash instalar_servidor.sh
# Na AWS com banco no RDS:  sudo INSTALAR_MYSQL=nao bash instalar_servidor.sh
# =====================================================================
set -e

TOMCAT_VERSAO="${TOMCAT_VERSAO:-10.1.34}"      # versao do Tomcat 10 (pode trocar)
INSTALAR_MYSQL="${INSTALAR_MYSQL:-sim}"
SENHA_BANCO="${SENHA_BANCO:-saas123}"          # senha do usuario 'saas' do MySQL (TROQUE na nuvem!)

if [ "$(id -u)" -ne 0 ]; then
  echo "Execute com sudo:  sudo bash $0"; exit 1
fi

echo ">>> 1/5 Atualizando pacotes e instalando Java, Maven, Git..."
apt-get update
apt-get install -y openjdk-17-jdk-headless maven git curl unzip nano

if [ "$INSTALAR_MYSQL" = "sim" ]; then
  echo ">>> 2/5 Instalando MySQL..."
  apt-get install -y mysql-server
  systemctl enable --now mysql
  # cria o usuario da aplicacao (o banco caixa_erp e criado depois pelo 01_schema.sql)
  mysql -e "CREATE USER IF NOT EXISTS 'saas'@'localhost' IDENTIFIED BY '${SENHA_BANCO}';"
  mysql -e "GRANT ALL PRIVILEGES ON caixa_erp.* TO 'saas'@'localhost'; FLUSH PRIVILEGES;"
else
  echo ">>> 2/5 MySQL local ignorado (vai usar banco na nuvem / RDS)."
fi

echo ">>> 3/5 Baixando Tomcat ${TOMCAT_VERSAO} para /opt/tomcat10 ..."
if [ ! -d /opt/tomcat10 ]; then
  cd /tmp
  curl -fSL -o tomcat.tar.gz \
    "https://archive.apache.org/dist/tomcat/tomcat-10/v${TOMCAT_VERSAO}/bin/apache-tomcat-${TOMCAT_VERSAO}.tar.gz"
  mkdir -p /opt/tomcat10
  tar -xzf tomcat.tar.gz -C /opt/tomcat10 --strip-components=1
fi

echo ">>> 4/5 Criando usuario 'tomcat' e servico do sistema..."
id tomcat >/dev/null 2>&1 || useradd -r -m -d /opt/tomcat10 -s /usr/sbin/nologin tomcat
chown -R tomcat:tomcat /opt/tomcat10
JAVA_HOME_DETECTADO=$(readlink -f "$(which java)" | sed 's:/bin/java::')

# Arquivo de configuracao do banco (o Tomcat le estas variaveis ao iniciar)
if [ ! -f /etc/default/tomcat10-saas ]; then
  cat > /etc/default/tomcat10-saas <<ENV
DB_URL=jdbc:mysql://localhost:3306/caixa_erp?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Sao_Paulo
DB_USER=saas
DB_PASS=${SENHA_BANCO}
ENV
  chmod 640 /etc/default/tomcat10-saas
fi

cat > /etc/systemd/system/tomcat10.service <<UNIT
[Unit]
Description=Apache Tomcat 10
After=network.target

[Service]
Type=forking
User=tomcat
Group=tomcat
Environment=JAVA_HOME=${JAVA_HOME_DETECTADO}
Environment=CATALINA_HOME=/opt/tomcat10
Environment=CATALINA_BASE=/opt/tomcat10
EnvironmentFile=-/etc/default/tomcat10-saas
ExecStart=/opt/tomcat10/bin/startup.sh
ExecStop=/opt/tomcat10/bin/shutdown.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT

echo ">>> 5/5 Iniciando o Tomcat..."
systemctl daemon-reload
systemctl enable --now tomcat10

echo
echo "PRONTO! Abra no navegador:  http://IP-DO-SERVIDOR:8080"
echo "Para descobrir o IP:  hostname -I"
