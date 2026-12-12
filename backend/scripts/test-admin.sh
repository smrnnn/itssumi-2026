#!/usr/bin/env bash

set -euo pipefail

db="itssumi_test_$(python3 -c 'import secrets; print(secrets.token_hex(6))')"
password="$(python3 -c 'import secrets; print(secrets.token_hex(24))')"

mysql_root() {
  docker exec -i itssumi_db sh -c '
    export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"
    exec mariadb -u root "$@"
  ' sh "$@"
}

cleanup() {
  mysql_root <<SQL
DROP DATABASE IF EXISTS \`$db\`;
DROP USER IF EXISTS '$db'@'%';
SQL

  echo "Database pengujian dibersihkan."
}

trap cleanup EXIT

mysql_root <<SQL
CREATE DATABASE \`$db\`
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

CREATE USER '$db'@'%'
IDENTIFIED BY '$password';

GRANT ALL PRIVILEGES ON \`$db\`.*
TO '$db'@'%';
SQL

# Salin struktur tabel tanpa data.
docker exec itssumi_db sh -c '
  export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"
  exec mariadb-dump -u root \
    --no-data --skip-triggers itssumi
' | mysql_root "$db"

# Salin konfigurasi role dan permission saja.
docker exec itssumi_db sh -c '
  export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"
  exec mariadb-dump -u root \
    --no-create-info \
    --skip-triggers \
    --skip-add-locks \
    --skip-disable-keys \
    itssumi roles permissions role_has_permissions
' | mysql_root "$db"

echo "Database pengujian siap."
echo "Konfigurasi role dan permission tersedia."

docker exec \
  -w /var/www/html \
  -e APP_ENV=testing \
  -e APP_CONFIG_CACHE="/tmp/$db-config.php" \
  -e ITSSUMI_TEST_DB="$db" \
  -e DB_CONNECTION=mysql \
  -e DB_HOST=itssumi_db \
  -e DB_PORT=3306 \
  -e DB_DATABASE="$db" \
  -e DB_USERNAME="$db" \
  -e DB_PASSWORD="$password" \
  -e DB_URL= \
  -e DB_SOCKET= \
  -e CACHE_STORE=array \
  -e SESSION_DRIVER=array \
  -e QUEUE_CONNECTION=sync \
  -e MAIL_MAILER=array \
  itssumi_php php artisan test "$@"
