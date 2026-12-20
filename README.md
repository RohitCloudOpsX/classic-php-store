# Classic PHP Store

Classic PHP Store is a simple educational e-commerce application built with procedural PHP and MySQL/MariaDB. It includes customer accounts, products, categories, a shopping cart, checkout, order management, and an admin panel.

## Requirements

- Ubuntu Server 22.04 or later
- Apache 2
- PHP 7.4 or later
- MySQL or MariaDB
- Git
- PHP MySQL support

The steps below assume Apache is installed and the project will be available at:

```text
http://SERVER_IP/classic-php-store/
```

## 1. Install the required packages

Update Ubuntu and install Apache, PHP, MySQL, and the required PHP extensions:

```bash
sudo apt update
sudo apt upgrade -y

sudo apt install -y apache2 mysql-server git \
  libapache2-mod-php php php-mysql php-mbstring php-xml php-curl
```

Start and enable Apache and MySQL:

```bash
sudo systemctl enable --now apache2
sudo systemctl enable --now mysql

sudo systemctl status apache2 --no-pager
sudo systemctl status mysql --no-pager
```

## 2. Clone the project

The project name and folder name must match `classic-php-store` because the application is configured with `/classic-php-store/` as its base URL.

```bash
cd /var/www/html
sudo git clone https://github.com/RohitCloudOpsX/classic-php-store.git
cd classic-php-store
```

## 3. Create the database

Open the MySQL administration shell:

```bash
sudo mysql
```

Run the following SQL. Replace `CHANGE_THIS_PASSWORD` with a strong password:

```sql
CREATE DATABASE classic_php_store
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

CREATE USER 'storeuser'@'localhost'
  IDENTIFIED BY 'CHANGE_THIS_PASSWORD';

GRANT ALL PRIVILEGES ON classic_php_store.*
  TO 'storeuser'@'localhost';

FLUSH PRIVILEGES;
EXIT;

mysql -u root -p classic_php_store  < db_name.sql

```

Import the database schema:

```bash
cd /var/www/html/classic-php-store
mysql -u storeuser -p classic_php_store < config/schema.sql
```

Enter the database password when prompted.

## 4. Configure the database connection

Create the local environment file from the provided example:

```bash
cd /var/www/html/classic-php-store
cp .env.example .env
nano .env
```

Set the values to match the database created in the previous step:

```dotenv
DB_HOST=127.0.0.1
DB_USER=storeuser
DB_PASS=CHANGE_THIS_PASSWORD
DB_NAME=classic_php_store
MYSQL_ROOT_PASSWORD=CHANGE_THIS_PASSWORD
SESSION_SECURE=0

```

Save and close the file in `nano` with `Ctrl+O`, `Enter`, and `Ctrl+X`.

`127.0.0.1` is correct when the application and MySQL are installed on the same server.

## 5. Configure Apache and permissions

Ubuntu's default Apache virtual host already serves files from `/var/www/html`. Enable Apache modules and restart it:

```bash
sudo tee /etc/apache2/sites-available/classic-php-store.conf > /dev/null <<'EOF'
<VirtualHost *:80>
    ServerName localhost
    ServerAdmin webmaster@localhost
    DocumentRoot /var/www/html

    # Redirect root requests (http://<server-ip>/) directly to the store
    RedirectMatch ^/$ /classic-php-store/

    <Directory /var/www/html/classic-php-store>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/classic-php-store-error.log
    CustomLog ${APACHE_LOG_DIR}/classic-php-store-access.log combined
</VirtualHost>
EOF

sudo a2enmod rewrite
sudo a2dissite 000-default.conf
sudo a2ensite classic-php-store.conf
sudo apache2ctl configtest
sudo systemctl reload apache2

```

Give Apache ownership of the project files and make the upload directory writable:

```bash
sudo chown -R www-data:www-data /var/www/html/classic-php-store
sudo find /var/www/html/classic-php-store -type d -exec chmod 755 {} +
sudo find /var/www/html/classic-php-store -type f -exec chmod 644 {} +
sudo chmod 640 /var/www/html/classic-php-store/.env
sudo chmod 775 /var/www/html/classic-php-store/assets/images/products
```

Do not use `chmod 777` for the project or upload directory.

Allow HTTP traffic through the Ubuntu firewall, if UFW is enabled:

```bash
sudo ufw allow 'Apache Full'
```

Open the application in a browser:

```text
http://SERVER_IP/classic-php-store/
```

If PHP reports a database connection error, verify the values in `/var/www/html/classic-php-store/.env`.

### Hosting under a different folder or domain

The default configuration uses `/classic-php-store/` as `BASE_URL`. If the project is moved to a different folder, update this line in `config/config.php`:

```php
define('BASE_URL', '/your-folder-name/');
```

For a virtual host that serves the project as the website root, use:

```php
define('BASE_URL', '/');
```

## 6. Create an admin account

Run the admin creation script from the project directory:

```bash
cd /var/www/html/classic-php-store
php createsuperuser.php \
  --name "Administrator" \
  --email "admin@example.com" \
  --password "CHANGE_THIS_PASSWORD"
```

Change the example credentials before running this command. The password should be a strong, production-quality password.

Open the admin login page:

```text
http://SERVER_IP/classic-php-store/admin-sign-in.php
```

The script does not add demo products or categories. The database will contain the required tables but no catalog data unless you add it through the admin panel or import your own SQL data.

## 7. Production configuration

Before using this project outside a development or classroom environment:

- Set `DEBUG` to `false` in `config/config.php`.
- Replace the example database and admin passwords.
- Restrict access to the database and `.env` file.
- Use HTTPS and a domain name.
- Create regular MySQL backups.
- Review authentication, validation, and authorization before accepting real customer or payment data.

This project is educational and is not a complete production-ready payment or security implementation.

## Troubleshooting

### Database connection failed

Check that MySQL is running:

```bash
sudo systemctl status mysql --no-pager
```

Confirm the database and user exist:

```bash
sudo mysql -e "SHOW DATABASES; SELECT User, Host FROM mysql.user;"
```

Confirm `.env` contains the same database name, username, and password used by MySQL.

### 403 or 404 error

Confirm Apache can read the project and the folder exists:

```bash
ls -l /var/www/html
ls -l /var/www/html/classic-php-store
```

Then open `http://SERVER_IP/classic-php-store/` using the server's actual IP address or domain name.

### Apache cannot write uploaded product images

Reset ownership and permissions for the upload directory:

```bash
sudo chown -R www-data:www-data \
  /var/www/html/classic-php-store/assets/images/products
sudo chmod 775 /var/www/html/classic-php-store/assets/images/products
```

---

## Screenshots

<table>
  <tr>
    <td><img src="screenshots/home.png" width="300"/></td>
    <td><img src="screenshots/about-us.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/products.png" width="300"/></td>
    <td><img src="screenshots/cart.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/checkout.png" width="300"/></td>
    <td><img src="screenshots/order-confirmation.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/orders.png" width="300"/></td>
    <td><img src="screenshots/order-details.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/sign-in.png" width="300"/></td>
    <td><img src="screenshots/sign-up.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/account.png" width="300"/></td>
    <td><img src="screenshots/faqs.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/how-it-works.png" width="300"/></td>
    <td><img src="screenshots/contact-us.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/support-center.png" width="300"/></td>
    <td><img src="screenshots/store-location.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/privacy-policy.png" width="300"/></td>
    <td><img src="screenshots/terms-of-use.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/admin-sign-in.png" width="300"/></td>
    <td><img src="screenshots/admin-categories.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/admin-sub-categories.png" width="300"/></td>
    <td><img src="screenshots/admin-products.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/admin-customers.png" width="300"/></td>
    <td><img src="screenshots/admin-orders.png" width="300"/></td>
  </tr>
  <tr>
    <td><img src="screenshots/admin-edit-customer.png" width="300"/></td>
    <td><img src="screenshots/admin-edit-order.png" width="300"/></td>
  </tr>
</table>

## License

This project is for educational purposes. Feel free to use and modify the code as needed. See [LICENSE](LICENSE).
