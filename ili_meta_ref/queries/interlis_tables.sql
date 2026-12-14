-- Run after selecting exactly one ili2pg-generated schema, for example:
-- SET LOCAL search_path TO bodeneinheiten_default, pg_catalog;
--
-- Returns only physical ili2pg CLASS tables. ENUM, ASSOCIATION, STRUCTURE,
-- and t_ili2db_* metadata tables are excluded by the tableKind filter.
WITH target_schema AS (
  SELECT current_schema() AS schema_name
),
data_tables AS (
  SELECT
    target_schema.schema_name AS table_schema_name,
    relation.relname AS table_name,
    class_name.iliname AS table_interlis_class
  FROM target_schema
  JOIN pg_catalog.pg_namespace AS namespace
    ON namespace.nspname = target_schema.schema_name
  JOIN pg_catalog.pg_class AS relation
    ON relation.relnamespace = namespace.oid
   AND relation.relkind IN ('r', 'p')
  JOIN t_ili2db_table_prop AS table_prop
    ON table_prop.tablename = relation.relname
   AND table_prop.tag = 'ch.ehi.ili2db.tableKind'
   AND table_prop.setting = 'CLASS'
  JOIN t_ili2db_classname AS class_name
    ON class_name.sqlname = relation.relname
)
SELECT
  table_schema_name,
  table_name,
  table_interlis_class
FROM data_tables
ORDER BY table_name;
