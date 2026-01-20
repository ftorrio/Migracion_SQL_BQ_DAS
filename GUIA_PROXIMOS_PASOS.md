# Guía de Próximos Pasos - Migración SQL Server a BigQuery

## ✅ Estado Actual: CONVERSIÓN COMPLETADA

Todos los stored procedures han sido:
- ✅ Extraídos desde SQL Server
- ✅ Convertidos a sintaxis BigQuery
- ✅ Mapeados con las tablas correctas
- ✅ Corregidos automáticamente (hints eliminados, sintaxis ajustada)

---

## 📋 Procedimientos Críticos para Revisar (Orden de Prioridad)

### 🔴 ALTA PRIORIDAD - Requieren Ajustes Manuales

Estos procedimientos tienen construcciones que no se pueden convertir automáticamente:

#### 1. `IngetekInforme_SimuladorFechasPago_SP` (3,829 líneas)
- **Ubicación**: `bigquery/dbo/IngetekInforme_SimuladorFechasPago_SP_bq.sql`
- **Problemas**:
  - ⚠️ WHILE loops - Convertir a CTEs recursivos o lógica basada en conjuntos
  - ⚠️ TOP clauses - Agregar LIMIT al final de queries
- **Acción**: Revisar y reescribir loops

#### 2. `Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2` (1,957 líneas)
- **Ubicación**: `bigquery/dbo/Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2_bq.sql`
- **Problemas**:
  - ⚠️ WHILE loops
- **Acción**: Convertir lógica iterativa a operaciones de conjunto

#### 3. `Ingetek_SimuladorFechasPago_Pagos_SP_Paso3` (1,383 líneas)
- **Ubicación**: `bigquery/dbo/Ingetek_SimuladorFechasPago_Pagos_SP_Paso3_bq.sql`
- **Problemas**:
  - ⚠️ WHILE loops
- **Acción**: Reestructurar lógica

#### 4. `Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto` (241 líneas)
- **Ubicación**: `bigquery/dbo/Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto_bq.sql`
- **Problemas**:
  - ⚠️ WHILE loops
- **Acción**: Simplificar lógica

#### 5. `CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel` (379 líneas)
- **Ubicación**: `bigquery/Carsch/CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel_bq.sql`
- **Problemas**:
  - ⚠️ OUTPUT clause - Reemplazar con consulta separada
  - ⚠️ TOP clause
- **Acción**: Remover OUTPUT, agregar LIMIT

---

### 🟡 MEDIA PRIORIDAD - Verificación Requerida

#### 6. `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1` (1,607 líneas)
- **Ubicación**: `bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql`
- **Problemas**:
  - ⚠️ TOP clauses
  - Tablas temporales (ya convertidas a TEMP TABLE)
- **Acción**: Agregar LIMIT, verificar temp tables

#### 7-11. Otros procedimientos del Simulador
- `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago`
- `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA`
- `CarObtenFactAnticipadas`
- Resto de procedimientos Paso1_X

---

### 🟢 BAJA PRIORIDAD - Solo Verificar

#### 12-15. Procedimientos Simples
- **`Obtenerproyecto`** - Simple SELECT, ya corregido ✅
- **`Ingetek_SimuladorFechasPago_RMA_SP_Paso4`** - INSERT/SELECT simple
- **`Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5`**
- **`Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1`**

---

### ⚫ NO MIGRAR - Procedimientos de Sistema

Estos NO deben ser desplegados a BigQuery:
- `sp_alterdiagram`, `sp_creatediagram`, `sp_dropdiagram`
- `sp_helpdiagrams`, `sp_helpdiagramdefinition`
- `sp_renamediagram`, `sp_upgraddiagrams`
- `sp_BlitzWho` (herramienta de diagnóstico de SQL Server)

---

## 🔧 Ajustes Manuales Comunes

### 1. Convertir WHILE Loops

**SQL Server (Antes):**
```sql
WHILE @counter < @maxValue
BEGIN
    -- proceso iterativo
    SET @counter = @counter + 1
END
```

**BigQuery (Después - Opción 1: WHILE limitado):**
```sql
WHILE counter < maxValue DO
    -- proceso
    SET counter = counter + 1;
END WHILE;
```

**BigQuery (Después - Opción 2: CTEs recursivos - RECOMENDADO):**
```sql
WITH RECURSIVE iterations AS (
    SELECT 1 as counter
    UNION ALL
    SELECT counter + 1
    FROM iterations
    WHERE counter < maxValue
)
SELECT * FROM iterations;
```

### 2. Agregar LIMIT en lugar de TOP

**SQL Server (Antes):**
```sql
SELECT TOP 100 * FROM tabla
```

**BigQuery (Después):**
```sql
SELECT * FROM `deasol-prj-sandbox.sandbox.tabla`
LIMIT 100
```

### 3. Reemplazar OUTPUT Clause

**SQL Server (Antes):**
```sql
INSERT INTO tabla (col1, col2)
OUTPUT INSERTED.id, INSERTED.name
VALUES (1, 'test')
```

**BigQuery (Después):**
```sql
-- Opción 1: Insertar y luego consultar
INSERT INTO `deasol-prj-sandbox.sandbox.tabla` (col1, col2)
VALUES (1, 'test');

SELECT id, name 
FROM `deasol-prj-sandbox.sandbox.tabla`
WHERE col1 = 1 AND col2 = 'test';

-- Opción 2: Usar variable
DECLARE last_id INT64;
INSERT INTO `deasol-prj-sandbox.sandbox.tabla` (col1, col2)
VALUES (1, 'test');
SET last_id = (SELECT MAX(id) FROM `deasol-prj-sandbox.sandbox.tabla`);
```

### 4. Variables de Tabla ya Convertidas

Las variables de tabla `@tabla TABLE` ya fueron convertidas a `CREATE TEMP TABLE`.

**Verificar que:**
- Los nombres sean válidos
- La sintaxis sea correcta
- Se eliminen al final del procedimiento si es necesario

---

## 🧪 Plan de Pruebas

### Fase 1: Pruebas Individuales

Para cada stored procedure:

1. **Copiar el código** desde `bigquery/[schema]/[nombre]_bq.sql`

2. **Abrir BigQuery Console**: https://console.cloud.google.com/bigquery

3. **Seleccionar proyecto**: `deasol-prj-sandbox`

4. **Ejecutar el CREATE PROCEDURE**:
   ```sql
   -- Pegar el código del archivo _bq.sql
   CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.NombreProcedure`(...)
   BEGIN
     -- ...
   END;
   ```

5. **Verificar errores de sintaxis**

6. **Probar ejecución** (solo si no tiene efectos secundarios):
   ```sql
   CALL `deasol-prj-sandbox.sandbox.NombreProcedure`(parámetros);
   ```

7. **Comparar resultados** con SQL Server (mismos parámetros)

### Fase 2: Orden de Pruebas Sugerido

1. ✅ `Obtenerproyecto` (más simple)
2. ✅ `Ingetek_SimuladorFechasPago_RMA_SP_Paso4`
3. ✅ `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo`
4. ⚠️ `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5`
5. ⚠️ `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`
6. 🔴 `Ingetek_SimuladorFechasPago_Pagos_SP_Paso3`
7. 🔴 `Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2`
8. 🔴 `IngetekInforme_SimuladorFechasPago_SP` (último, más complejo)

### Fase 3: Pruebas de Integración

1. Ejecutar secuencia completa de procedimientos
2. Verificar que los datos fluyan correctamente
3. Validar resultados finales vs SQL Server

---

## 📊 Checklist de Validación

### Para cada Stored Procedure:

- [ ] El procedure se crea sin errores en BigQuery
- [ ] Los parámetros son correctos (nombres y tipos)
- [ ] Todas las tablas existen en BigQuery
- [ ] Los nombres de tablas son correctos (backticks)
- [ ] No hay hints de SQL Server (WITH NOLOCK, etc.)
- [ ] WHILE loops convertidos o reescritos
- [ ] TOP convertido a LIMIT
- [ ] OUTPUT clauses removidos/reemplazados
- [ ] Variables de tabla convertidas a TEMP TABLE
- [ ] El procedure ejecuta sin errores
- [ ] Los resultados coinciden con SQL Server

---

## 🚀 Deployment

### Opción 1: Manual (Recomendado para primeras pruebas)

Para cada procedure:
1. Abrir BigQuery Console
2. Copiar código del archivo `_bq.sql`
3. Ejecutar
4. Validar

### Opción 2: Script de Deployment (Después de validar manualmente)

```bash
# Dry run (simular sin cambios)
py -3 scripts/deploy_to_bigquery.py --dry-run

# Deployment real (solo después de validar)
py -3 scripts/deploy_to_bigquery.py
```

**⚠️ IMPORTANTE**: 
- Configurar credenciales de BigQuery primero
- Hacer dry-run antes del deployment real
- Validar cada procedure manualmente antes del deployment masivo

---

## 📁 Archivos Importantes

### Archivos de Referencia:
- `RESUMEN_MIGRACION.md` - Resumen completo del proyecto
- `bigquery/conversion_report.txt` - Reporte de conversión automática
- `docs/dependencies_report.md` - Análisis de dependencias
- `docs/conversion_guide.md` - Guía de conversión T-SQL a BigQuery

### Stored Procedures Convertidos:
- `bigquery/dbo/*.sql` - 21 procedimientos
- `bigquery/Carsch/*.sql` - 2 procedimientos

### Scripts Útiles:
- `scripts/main_migration.py` - Proceso completo
- `scripts/fix_bigquery_procedures.py` - Correcciones finales
- `scripts/deploy_to_bigquery.py` - Deployment
- `scripts/verify_setup.py` - Verificar configuración

---

## 💡 Recomendaciones

1. **Empezar por los procedimientos simples** para familiarizarte con BigQuery
2. **Documentar cada ajuste manual** que hagas
3. **Crear copias de respaldo** antes de modificar
4. **Validar con datos de prueba** antes de usar datos reales
5. **Considerar crear un ambiente de QA** en BigQuery antes de producción

---

## 📞 Recursos y Ayuda

### Documentación:
- [BigQuery Stored Procedures](https://cloud.google.com/bigquery/docs/procedures)
- [BigQuery SQL Reference](https://cloud.google.com/bigquery/docs/reference/standard-sql/query-syntax)
- [Migration Guide SQL Server to BigQuery](https://cloud.google.com/architecture/dw2bq/dw-bq-migration-overview)

### Archivos del Proyecto:
- `docs/conversion_guide.md` - Patrones de conversión
- `mappings/function_mappings.yaml` - Funciones T-SQL vs BigQuery

---

## ✨ Próximo Paso Inmediato

**ACCIÓN REQUERIDA:**

1. ✅ **Revisar** `bigquery/dbo/Obtenerproyecto_bq.sql` (el más simple)
2. ✅ **Probarlo en BigQuery Console**
3. ✅ **Una vez funcione**, continuar con los demás en orden de complejidad

---

*Actualizado: 25 de Octubre, 2025*
*Proyecto: Migración Ingetek_Das SQL Server → BigQuery*
*Estado: LISTO PARA PRUEBAS Y VALIDACIÓN*


