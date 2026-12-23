#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y apache2 git curl unzip python3-minimal mysql-client-core-8.0 \
  php libapache2-mod-php php-mysql php-mbstring php-xml php-curl

if [ ! -d /var/www/classic-php-store/.git ]; then
  git clone https://github.com/RohitCloudOpsX/classic-php-store.git \
    /var/www/classic-php-store
fi

curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install
rm -rf /tmp/aws /tmp/awscliv2.zip

SECRET_JSON="$(aws secretsmanager get-secret-value \
  --secret-id '${db_secret_arn}' \
  --query SecretString \
  --output text \
  --region '${aws_region}')"
DB_PASS="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["password"])' <<< "$SECRET_JSON")"

# JSON quoting safely encloses generated passwords containing dotenv metacharacters.
DB_PASS_DOTENV="$(DB_PASS="$DB_PASS" python3 -c 'import json,os; print(json.dumps(os.environ["DB_PASS"]))')"

cat > /var/www/classic-php-store/.env <<EOT
DB_HOST=${db_host}
DB_USER=${db_user}
DB_PASS=$DB_PASS_DOTENV
DB_NAME=${db_name}
EOT
chmod 640 /var/www/classic-php-store/.env
chown www-data:www-data /var/www/classic-php-store/.env

MYSQL_PWD="$DB_PASS" mysql \
  --host='${db_host}' \
  --port=3306 \
  --user='${db_user}' \
  '${db_name}' \
  < /var/www/classic-php-store/db_name.sql

sudo tee /etc/apache2/sites-available/classic-php-store.conf > /dev/null <<'APACHE'
<VirtualHost *:80>
    ServerName localhost
    ServerAdmin webmaster@localhost

    DocumentRoot /var/www
    RedirectMatch ^/$ /classic-php-store/

    <Directory /var/www/classic-php-store>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog $${APACHE_LOG_DIR}/classic-php-store-error.log
    CustomLog $${APACHE_LOG_DIR}/classic-php-store-access.log combined
</VirtualHost>
APACHE

a2enmod rewrite
a2dissite 000-default.conf
a2ensite classic-php-store.conf
apache2ctl configtest
systemctl enable --now apache2
systemctl reload apache2
chown -R www-data:www-data /var/www/classic-php-store
find /var/www/classic-php-store -type d -exec chmod 755 {} +
find /var/www/classic-php-store -type f -exec chmod 644 {} +
chmod 640 /var/www/classic-php-store/.env
chmod 775 /var/www/classic-php-store/assets/images/products