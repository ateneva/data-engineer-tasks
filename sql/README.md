# SQL patterns & antipatterns

## TABLE UPDATES

### `DROP TABLE IF EXISTS` -->  `CREATE TABLE` --> `INSERT INTO`

```sql
DROP TABLE IF EXISTS table_name;
CREATE TABLE table_name(
    column_name1 datatype,
    column_name2 datatype,  
    column_name3 datatype,
    PRIMARY KEY(column_name1)
)

INESERT INTO table_name
VALUES (value1, value2, value3);
```

### `DROP TABLE IF EXISTS` -->  `CREATE TABLE AS SELECT`

```sql
DROP TABLE IF EXISTS table_name;
CREATE TABLE table_name 
AS
    SELECT column_name1, column_name2, column_name3
    FROM another_table
    WHERE condition
;
```

## ANTI-PATTERNS

- updaing multiple rows with a single `UPDATE` statement without a `WHERE` clause

- deleting multiple rows with a single `DELETE` statement without a `WHERE` clause

- updating multiple physical tables in the same sql file

- not using `IF EXISTS` when dropping tables and columns

- not using `IF NOT EXISTS` when creating tables and columns

- not spe§cifying column names in `INSERT INTO` statements

- using `SELECT *` in queries instead of specifying column names

- using sub-quieris instead of CTEs
