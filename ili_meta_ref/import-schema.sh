#!/usr/bin/env bash
set -euo pipefail

readonly root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly ili2pg_jar="${root_dir}/tools/ili2pg-5.1.0.jar"
readonly model="${root_dir}/models/SO_AFU_Bodeneinheiten_20251210.ili"
readonly db_schema="${1:?Usage: $0 <schema-name> [smart2]}"
readonly inheritance_mode="${2:-default}"

test -f "${ili2pg_jar}"
test -f "${model}"

case "${inheritance_mode}" in
  default) inheritance_option=() ;;
  smart2) inheritance_option=(--smart2Inheritance) ;;
  *)
    echo "Inheritance mode must be 'default' or 'smart2'." >&2
    exit 2
    ;;
esac

java -jar "${ili2pg_jar}" \
  --schemaimport \
  --dbhost 127.0.0.1 \
  --dbport 55432 \
  --dbdatabase ili_meta_ref \
  --dbusr ili_meta_ref \
  --dbpwd ili_meta_ref \
  --dbschema "${db_schema}" \
  --createEnumTabs \
  --defaultSrsAuth EPSG \
  --defaultSrsCode 2056 \
  "${inheritance_option[@]}" \
  --modeldir "${root_dir}/models;https://models.interlis.ch/;https://geo.so.ch/models/" \
  "${model}"
