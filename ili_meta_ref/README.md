# ili2db metadata prototype

This prototype imports `SO_AFU_Bodeneinheiten_20251210` into a local PostGIS database for investigating how ili2pg maps data tables and columns to INTERLIS classes and attributes.

## Start and import

```sh
docker compose up -d
./import-schema.sh bodeneinheiten_default
./import-schema.sh bodeneinheiten_smart2 smart2
```

The database is reachable at `postgresql://ili_meta_ref:ili_meta_ref@127.0.0.1:55432/ili_meta_ref`; imported objects are in the `bodeneinheiten_default` (no explicit inheritance option) and `bodeneinheiten_smart2` (`--smart2Inheritance`) schemas. Stop it with `docker compose down`. Add `-v` only when discarding the generated database is intended.

The database bootstrap enables `uuid-ossp`, required by ili2pg's UUID default values. Because PostgreSQL initialization scripts run only for a new data volume, run `docker compose down -v` before starting again if the bootstrap files change.

## INTERLIS metadata queries

The queries in `queries/` operate on exactly one ili2pg schema selected by the caller's `search_path`. They use the ili2pg metadata tables to identify INTERLIS `CLASS` tables and mappings, and PostgreSQL's catalog to return only physical tables and columns.

```sh
{
  printf 'BEGIN; SET LOCAL search_path TO bodeneinheiten_default, pg_catalog;\n'
  cat queries/interlis_tables.sql
  printf 'COMMIT;\n'
} | docker compose exec --no-TTY postgis psql \
  --username ili_meta_ref --dbname ili_meta_ref --set ON_ERROR_STOP=1
```

Replace `interlis_tables.sql` with `interlis_columns.sql` for the column result, or replace `bodeneinheiten_default` with `bodeneinheiten_smart2` to inspect the Smart2 schema. The column query excludes association attributes and retains technical ili2pg columns with a null `column_interlis_attribute`.
