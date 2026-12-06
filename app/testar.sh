#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
php_cmd=(php)
if ! php -r 'exit(extension_loaded("pdo_pgsql") ? 0 : 1);' 2>/dev/null; then
    php_cmd+=(-d extension=pdo_pgsql)
    if ! "${php_cmd[@]}" -r 'exit(extension_loaded("pdo_pgsql") ? 0 : 1);' 2>/dev/null; then
        echo 'Instale o driver com sudo pacman -S --needed php-pgsql e execute este script novamente.' >&2
        exit 1
    fi
fi

# Banco local exclusivo da demonstração, persistente entre execuções.
dados="${XDG_DATA_HOME:-$HOME/.local/share}/farmacia-demo"
mkdir -p -m 700 "$dados"
export PGHOST="$dados" PGPORT=55432 PGDATABASE=postgres PGUSER="$(id -un)"
if [[ ! -f "$dados/banco/PG_VERSION" ]]; then
    initdb -D "$dados/banco" -A trust -U "$PGUSER" >/dev/null
fi
if ! pg_ctl -D "$dados/banco" status >/dev/null; then
    pg_ctl -D "$dados/banco" -l "$dados/postgres.log" -o "-k '$dados' -p $PGPORT -c listen_addresses=''" -w start
    trap 'pg_ctl -D "$dados/banco" -m fast -w stop >/dev/null' EXIT
fi
if [[ $(psql -XAt -v ON_ERROR_STOP=1 -c "SELECT count(*) FROM pg_database WHERE datname = 'farmacia_e6'") == 0 ]]; then
    createdb farmacia_e6
fi
export PGDATABASE=farmacia_e6
echo 'Preparando o banco do grupo. A primeira carga inclui 200 mil vendas e pode levar alguns minutos.'
psql -X -v ON_ERROR_STOP=1 -f sql/instalar.sql >/dev/null
echo 'Abra http://127.0.0.1:8000/crudUsuarios no navegador. Use Ctrl+C para encerrar.'
"${php_cmd[@]}" -S 127.0.0.1:8000 -t public
