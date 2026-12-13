#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

db="itssumi_test_$(python3 -c 'import secrets; print(secrets.token_hex(6))')"

password="$(python3 -c 'import secrets; print(secrets.token_hex(24))')"

jwt_secret="$(python3 -c 'import secrets; print(secrets.token_hex(32))')"

[[ "$db" =~ ^itssumi_test_[a-f0-9]{12}$ ]]

root_db() {
    docker exec -i itssumi_db sh -ec '
        export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"
        test -n "$MYSQL_PWD"
        exec mariadb -u root "$@"
    ' sh "$@"
}

dump_db() {
    docker exec -i itssumi_db sh -ec '
        export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"
        test -n "$MYSQL_PWD"
        exec mariadb-dump -u root "$@"
    ' sh "$@"
}

created_db=0
created_user=0

cleanup() {
    if [[ "$created_user" == 1 ]]; then
        root_db -e "DROP USER '$db'@'%';" || return 1
    fi

    if [[ "$created_db" == 1 ]]; then
        root_db -e "DROP DATABASE \`$db\`;" || return 1
    fi

    echo "Database pengujian dibersihkan."
}

trap cleanup EXIT

root_db -e "
    CREATE DATABASE \`$db\`
    CHARACTER SET utf8mb4;
"

created_db=1

root_db -e "
    CREATE USER '$db'@'%'
    IDENTIFIED BY '$password';
"

created_user=1

root_db -e "
    GRANT ALL PRIVILEGES ON \`$db\`.*
    TO '$db'@'%';
"

# Salin struktur tabel saja.
dump_db --no-data --skip-triggers --ignore-table=itssumi.mobile_auth_sessions itssumi \
    | root_db "$db"

# Salin referensi role, tanpa data pribadi pengguna.
dump_db \
    --no-create-info \
    --skip-triggers \
    --skip-add-locks \
    --skip-disable-keys \
    itssumi roles permissions role_has_permissions alergen kategori_usia standar_antropometri \
    | root_db "$db"

echo "PASS: Database pengujian siap."

php_test=(
    docker exec
    -e APP_ENV=testing
    -e "APP_CONFIG_CACHE=/tmp/$db-config.php"
    -e "ITSSUMI_TEST_DB=$db"
    -e DB_CONNECTION=mysql
    -e DB_HOST=itssumi_db
    -e DB_PORT=3306
    -e "DB_DATABASE=$db"
    -e "DB_USERNAME=$db"
    -e "DB_PASSWORD=$password"
    -e DB_URL=
    -e DB_SOCKET=
    -e CACHE_STORE=array
    -e SESSION_DRIVER=array
    -e QUEUE_CONNECTION=sync
    itssumi_php
)

# Pastikan Laravel tidak memakai database utama.
"${php_test[@]}" php -r '
    require "vendor/autoload.php";
    $app = require "bootstrap/app.php";

    $app->make(
        Illuminate\Contracts\Console\Kernel::class
    )->bootstrap();

    $db = Illuminate\Support\Facades\DB::selectOne(
        "SELECT DATABASE() AS db"
    )->db;

    if (
        !preg_match("/^itssumi_test_[a-f0-9]{12}$/", $db)
        || $db !== getenv("ITSSUMI_TEST_DB")
    ) {
        exit(1);
    }

    echo "PASS: Database migration terisolasi.\n";
'

# Migration hanya pada database sementara.
"${php_test[@]}" php artisan migrate \
    --path=database/migrations/2026_12_12_000004_create_mobile_auth_sessions_table.php \
    --force


# Migration batas satu profil anak per akun.
index_count=$(root_db --batch --skip-column-names "$db" -e "
    SELECT COUNT(*)
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'children'
      AND INDEX_NAME = 'children_user_id_unique'
      AND NON_UNIQUE = 0;
")

if [[ "$index_count" == 0 ]]; then
    "${php_test[@]}" php artisan migrate         --path=database/migrations/2026_12_13_000005_add_unique_user_id_to_children_table.php         --force
fi

# Jalankan pengujian FastAPI.
docker exec -i \
    -e "ITSSUMI_TEST_DB=$db" \
    -e "DB_DATABASE=$db" \
    -e "DB_USERNAME=$db" \
    -e "DB_PASSWORD=$password" \
    -e "JWT_SECRET_KEY=$jwt_secret" \
    itssumi_fastapi \
    python - < fastapi/tests/test_auth.py
