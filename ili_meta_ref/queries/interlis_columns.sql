-- Rationale:
-- ili2pg metadata supplies the INTERLIS meaning; PostgreSQL's catalog supplies
-- the physical columns. t_ili2db_table_prop restricts the result to tables
-- whose tableKind is CLASS, excluding ili2pg metadata, ENUM, STRUCTURE, and
-- ASSOCIATION tables. t_ili2db_classname maps each selected table to its
-- INTERLIS class, while t_ili2db_attrname maps physical columns to INTERLIS
-- attributes. pg_attribute remains the driving source for columns so ili2pg
-- technical columns are retained with a NULL column_interlis_attribute.
-- Attributes defined by an INTERLIS ASSOCIATION are excluded by matching their
-- owning INTERLIS element to an ASSOCIATION entry in t_ili2db_table_prop.
--
-- Run after selecting exactly one ili2pg-generated schema, for example:
-- SET LOCAL search_path TO bodeneinheiten_default, pg_catalog;
--
-- Returns every physical user column of an ili2pg CLASS table, excluding
-- columns sourced from INTERLIS ASSOCIATION attributes. Technical ili2pg
-- columns have a NULL column_interlis_attribute.
WITH target_schema AS (
  SELECT current_schema() AS schema_name
),
data_tables AS (
  SELECT
    target_schema.schema_name AS table_schema_name,
    relation.oid AS relation_oid,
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
),
association_classes AS (
  SELECT class_name.iliname
  FROM t_ili2db_table_prop AS table_prop
  JOIN t_ili2db_classname AS class_name
    ON class_name.sqlname = table_prop.tablename
  WHERE table_prop.tag = 'ch.ehi.ili2db.tableKind'
    AND table_prop.setting = 'ASSOCIATION'
)
SELECT
  data_tables.table_schema_name,
  data_tables.table_name,
  attribute.attname AS column_name,
  data_tables.table_interlis_class,
  attribute_name.iliname AS column_interlis_attribute
FROM data_tables
JOIN pg_catalog.pg_attribute AS attribute
  ON attribute.attrelid = data_tables.relation_oid
 AND attribute.attnum > 0
 AND NOT attribute.attisdropped
LEFT JOIN t_ili2db_attrname AS attribute_name
  ON attribute_name.colowner = data_tables.table_name
 AND attribute_name.sqlname = attribute.attname
LEFT JOIN association_classes
  ON association_classes.iliname = regexp_replace(attribute_name.iliname, '\\.[^.]+$', '')
WHERE association_classes.iliname IS NULL
ORDER BY data_tables.table_name, attribute.attnum;
