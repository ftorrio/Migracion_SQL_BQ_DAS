# Guía de Conversión SQL Server a BigQuery

## Introducción

Esta guía documenta las diferencias principales entre T-SQL (SQL Server) y BigQuery SQL, y proporciona patrones de conversión para la migración de stored procedures.

## Diferencias Principales

### 1. Sintaxis de Stored Procedures

#### SQL Server (T-SQL)
```sql
CREATE PROCEDURE dbo.MyProcedure
    @param1 INT,
    @param2 VARCHAR(50)
AS
BEGIN
    -- código
END
```

#### BigQuery
```sql
CREATE OR REPLACE PROCEDURE `project.dataset.MyProcedure`(
    param1 INT64,
    param2 STRING
)
BEGIN
    -- código
END;
```

### 2. Tipos de Datos

| SQL Server | BigQuery | Notas |
|------------|----------|-------|
| VARCHAR/NVARCHAR | STRING | Sin límite de tamaño en BQ |
| INT/BIGINT | INT64 | Todo es INT64 en BQ |
| DECIMAL/NUMERIC | NUMERIC | NUMERIC(38,9) en BQ |
| FLOAT/REAL | FLOAT64 | |
| DATETIME/DATETIME2 | TIMESTAMP | |
| DATE | DATE | |
| BIT | BOOL | |
| UNIQUEIDENTIFIER | STRING | Usar GENERATE_UUID() |

### 3. Variables

#### SQL Server
```sql
DECLARE @myVar INT;
SET @myVar = 10;
SELECT @myVar = COUNT(*) FROM Table;
```

#### BigQuery
```sql
DECLARE myVar INT64;
SET myVar = 10;
SET myVar = (SELECT COUNT(*) FROM Table);
```

**Nota:** En BigQuery no se usa `@` para variables.

### 4. Tablas Temporales

#### SQL Server
```sql
-- Variable de tabla
DECLARE @tempTable TABLE (
    id INT,
    name VARCHAR(50)
);

-- Tabla temporal
CREATE TABLE #tempTable (
    id INT,
    name VARCHAR(50)
);
```

#### BigQuery
```sql
-- Solo tablas temporales
CREATE TEMP TABLE tempTable AS
SELECT id, name FROM source_table;

-- O declarar estructura
CREATE TEMP TABLE tempTable (
    id INT64,
    name STRING
);
```

**Importante:** Variables de tabla no existen en BigQuery. Usar TEMP TABLE o CTEs.

### 5. Funciones de Fecha

| SQL Server | BigQuery |
|------------|----------|
| GETDATE() | CURRENT_TIMESTAMP() |
| GETUTCDATE() | CURRENT_TIMESTAMP() |
| DATEADD(day, n, date) | DATE_ADD(date, INTERVAL n DAY) |
| DATEDIFF(day, d1, d2) | DATE_DIFF(d2, d1, DAY) |
| YEAR(date) | EXTRACT(YEAR FROM date) |
| EOMONTH(date) | LAST_DAY(date) |

### 6. Funciones de String

| SQL Server | BigQuery |
|------------|----------|
| LEN(str) | LENGTH(str) |
| SUBSTRING(str, pos, len) | SUBSTR(str, pos, len) |
| CHARINDEX(find, str) | STRPOS(str, find) |
| ISNULL(val, default) | IFNULL(val, default) |
| NEWID() | GENERATE_UUID() |

### 7. Control de Flujo

#### IF Statements

**SQL Server:**
```sql
IF @condition = 1
BEGIN
    -- código
END
ELSE
BEGIN
    -- código alternativo
END
```

**BigQuery:**
```sql
IF condition = 1 THEN
    -- código
ELSE
    -- código alternativo
END IF;
```

#### WHILE Loops

**SQL Server:**
```sql
WHILE @counter < 10
BEGIN
    -- código
    SET @counter = @counter + 1;
END
```

**BigQuery:**
```sql
-- WHILE existe pero limitado
WHILE counter < 10 DO
    -- código
    SET counter = counter + 1;
END WHILE;
```

**Importante:** Evita loops en BigQuery. Prefiere operaciones de conjunto (CTEs recursivos).

### 8. Cursores

**SQL Server:** Soporta cursores completamente

**BigQuery:** 
- ⚠ Cursores NO soportados en stored procedures
- Alternativas: CTEs, operaciones de conjunto, ARRAY functions

### 9. Transacciones

**SQL Server:**
```sql
BEGIN TRANSACTION;
    -- operaciones
COMMIT TRANSACTION;
```

**BigQuery:**
- ⚠ BEGIN TRANSACTION NO soportado en stored procedures
- Alternativa: BEGIN/EXCEPTION/END para manejo de errores
- Las operaciones DML son atómicas por defecto

### 10. OUTPUT Clause

**SQL Server:**
```sql
INSERT INTO Table (col1, col2)
OUTPUT INSERTED.id, INSERTED.name
VALUES (1, 'test');
```

**BigQuery:**
- ⚠ OUTPUT NO soportado directamente
- Alternativa: Usar sentencias separadas para insertar y luego consultar

### 11. TOP vs LIMIT

**SQL Server:**
```sql
SELECT TOP 100 * FROM Table;
```

**BigQuery:**
```sql
SELECT * FROM Table LIMIT 100;
```

### 12. Variables del Sistema

| SQL Server | BigQuery |
|------------|----------|
| @@ROWCOUNT | @@row_count (en scripts) |
| @@ERROR | EXCEPTION en BEGIN/END |
| @@IDENTITY | No directo, usar RETURNING |

## Patrones de Conversión Comunes

### Patrón 1: Procedimiento Simple de Consulta

**SQL Server:**
```sql
CREATE PROCEDURE dbo.GetOrders
    @customerId INT
AS
BEGIN
    SELECT * FROM Orders
    WHERE CustomerId = @customerId;
END
```

**BigQuery:**
```sql
CREATE OR REPLACE PROCEDURE `project.dataset.GetOrders`(
    customerId INT64
)
BEGIN
    SELECT * FROM `project.dataset.Orders`
    WHERE CustomerId = customerId;
END;
```

### Patrón 2: Procedimiento con Variable Temporal

**SQL Server:**
```sql
CREATE PROCEDURE dbo.ProcessData
AS
BEGIN
    DECLARE @tempData TABLE (
        id INT,
        value DECIMAL(10,2)
    );
    
    INSERT INTO @tempData
    SELECT id, amount FROM Sales;
    
    SELECT * FROM @tempData;
END
```

**BigQuery:**
```sql
CREATE OR REPLACE PROCEDURE `project.dataset.ProcessData`()
BEGIN
    CREATE TEMP TABLE tempData AS
    SELECT id, amount as value FROM `project.dataset.Sales`;
    
    SELECT * FROM tempData;
END;
```

### Patrón 3: Procedimiento con INSERT/UPDATE

**SQL Server:**
```sql
CREATE PROCEDURE dbo.UpdateStatus
    @orderId INT,
    @newStatus VARCHAR(50)
AS
BEGIN
    UPDATE Orders
    SET Status = @newStatus,
        ModifiedDate = GETDATE()
    WHERE OrderId = @orderId;
    
    SELECT @@ROWCOUNT as RowsAffected;
END
```

**BigQuery:**
```sql
CREATE OR REPLACE PROCEDURE `project.dataset.UpdateStatus`(
    orderId INT64,
    newStatus STRING
)
BEGIN
    DECLARE rowsAffected INT64;
    
    UPDATE `project.dataset.Orders`
    SET Status = newStatus,
        ModifiedDate = CURRENT_TIMESTAMP()
    WHERE OrderId = orderId;
    
    -- No hay @@ROWCOUNT directo, alternativa:
    SET rowsAffected = (
        SELECT COUNT(*)
        FROM `project.dataset.Orders`
        WHERE OrderId = orderId AND Status = newStatus
    );
    
    SELECT rowsAffected;
END;
```

## Checklist de Conversión

Para cada stored procedure, verifica:

- [ ] Cambiar `@variable` a `variable`
- [ ] Convertir tipos de datos (INT → INT64, VARCHAR → STRING)
- [ ] Actualizar nombres de tablas a formato BigQuery (backticks)
- [ ] Convertir funciones (GETDATE → CURRENT_TIMESTAMP, etc.)
- [ ] Cambiar variables de tabla a TEMP TABLE
- [ ] Reemplazar TOP con LIMIT
- [ ] Convertir ISNULL a IFNULL
- [ ] Actualizar IF/WHILE sintaxis
- [ ] Eliminar/reemplazar OUTPUT clauses
- [ ] Eliminar transacciones o reemplazar con manejo de excepciones
- [ ] Reemplazar cursores con operaciones de conjunto
- [ ] Agregar backticks a nombres de proyecto.dataset.tabla
- [ ] Probar el procedimiento en BigQuery

## Recursos Adicionales

- [BigQuery Stored Procedures Documentation](https://cloud.google.com/bigquery/docs/procedures)
- [BigQuery SQL Reference](https://cloud.google.com/bigquery/docs/reference/standard-sql/query-syntax)
- [Migration Guide - Microsoft SQL Server to BigQuery](https://cloud.google.com/architecture/dw2bq/dw-bq-migration-overview)

## Soporte y Consultas

Para dudas específicas sobre la conversión, consulta:
1. El reporte de dependencias generado: `docs/dependencies_report.md`
2. El reporte de conversión: `bigquery/conversion_report.txt`
3. Los archivos de mapeo: `mappings/`


