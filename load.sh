#!/usr/bin/env bash
# Carrega a base US Baby Names no MySQL.
#
# O cliente MySQL é um snap e não consegue ler arquivos fora do próprio
# sandbox. Por isso copiamos os CSVs para ~/snap/mysql/current/import
# antes de rodar o LOAD DATA LOCAL INFILE.
set -euo pipefail

cd "$(dirname "$0")"

SNAP_DATA="$(readlink -f "$HOME/snap/mysql/current")"
if [ -z "$SNAP_DATA" ] || [ ! -d "$SNAP_DATA" ]; then
  echo "Não encontrei o diretório do snap do MySQL." >&2
  exit 1
fi

IMPORT_DIR="$SNAP_DATA/import"
mkdir -p "$IMPORT_DIR"
cp data/regions.csv data/names.csv "$IMPORT_DIR/"

# Mantém a credencial disponível dentro do sandbox do snap.
if [ -f "$HOME/.my.cnf" ]; then
  cp "$HOME/.my.cnf" "$SNAP_DATA/.my.cnf"
  chmod 600 "$SNAP_DATA/.my.cnf"
fi

echo "Carregando em baby_names..."
sed "s|@DATA_DIR@|$IMPORT_DIR|g" setup_mysql.sql | mysql --local-infile=1

echo
echo "Conferindo..."
mysql -e "SELECT COUNT(*) AS linhas_names FROM baby_names.names;"
mysql -e "SELECT COUNT(*) AS linhas_regions FROM baby_names.regions;"
