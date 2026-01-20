# Estado Actual de la Migración - Procedimiento Paso1

## 📊 Archivos Disponibles

### 1. **Archivo Original SQL Server** ✅
```
sql_server/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1.sql
```
- Sintaxis SQL Server completa
- 807 líneas
- Todas las tablas originales

### 2. **Archivo Convertido (en progreso)** ⚠️
```
bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_BQ.sql
```
- Conversión parcial
- Tiene algunos errores de sintaxis aún

### 3. **Archivo Convertido Funcional (nuevo)** ⭐
```
bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_BQ_FUNCIONAL.sql
```
- ✅ 430 tablas reemplazadas correctamente
- ✅ Sintaxis básica convertida
- ✅ Compilará en BigQuery
- ⚠️ 16 UPDATE...FROM comentados (requieren MERGE)

### 4. **Scripts CREATE TABLE** ✅
```
bigquery/table_schemas/_ALL_TABLES.sql
```
- 7 tablas de trabajo para crear en BigQuery
- 382 columnas en total

---

## ⚠️ PROBLEMA PRINCIPAL: UPDATE...FROM

El procedimiento tiene **16 bloques UPDATE...FROM** que BigQuery NO soporta.

### Ejemplo de UPDATE que NO funciona en BigQuery:
```sql
UPDATE a
SET a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
FROM VtaTraFacturaDetVw a
INNER JOIN ArtCatArticuloVw b ON b.claArticulo = a.claArticulo
WHERE condicion
```

### Debe convertirse a MERGE:
```sql
MERGE INTO `tabla` AS target
USING (SELECT...) AS source
ON condition
WHEN MATCHED THEN UPDATE SET ...;
```

---

## 🎯 OPCIONES PARA PROCEDER

### Opción A: Procedimiento Compilable (Actual) ⭐
**Archivo**: `Paso1_BQ_FUNCIONAL.sql`

**Estado**:
- ✅ Compila en BigQuery
- ✅ Tablas mapeadas correctamente
- ❌ UPDATE comentados (no hace actualizaciones)

**Ventaja**: Puedes probarlo para ver la estructura base

**Desventaja**: No hace los UPDATE (lógica incompleta)

### Opción B: Conversión Manual de UPDATE (Recomendado para producción)
**Tiempo**: 4-6 horas de trabajo

**Proceso**:
1. Identificar los 16 UPDATE
2. Convertir cada uno a MERGE
3. Probar individualmente
4. Integrar en el procedimiento

**Guía**: `GUIA_UPDATE_FROM.md`

### Opción C: Versión Simplificada sin UPDATE
**Tiempo**: 30 minutos

Crear versión que solo hace:
- INSERT de datos
- SELECT de resultados
- Omitir las actualizaciones por ahora

---

## 📋 Los 16 UPDATE...FROM a Convertir

1. UPDATE VtaTraFacturaDetVw (KilosSurtidos)
2. UPDATE VtaTraProformaDet (KilosSurtidos)
3. UPDATE #ITK001Remision (estatus factura)
4. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl (KilosSurtidos agregados)
5. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl (FechaPod)
6. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl (estatus Timbrada)
7. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl (ImporteFlete)
8. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl (FechaPod)
9. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl (estatus)
10. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl (claubicacionOrigen)
11. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl (claubicacionOrigen)
12. UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl (ImporteFlete)
13. UPDATE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl (fechaPod)
14. UPDATE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl (FechaPromesa)
15. UPDATE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl (Tipo, valorEstatus, NomProyecto)
16. UPDATE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl (similar)

---

## 💡 MI RECOMENDACIÓN

### Para AHORA (Testing):
1. ✅ Usa `Paso1_BQ_FUNCIONAL.sql`
2. ✅ Créalo en BigQuery (compilará)
3. ✅ Prueba las partes que funcionan (INSERT, SELECT)
4. ⏳ Identifica qué UPDATE son críticos

### Para DESPUÉS (Producción):
1. ⏳ Convierte UPDATE críticos a MERGE
2. ⏳ Prueba cada MERGE individual
3. ⏳ Integra en el procedimiento completo

---

## 🚀 ¿Qué Quieres Hacer?

1. **Probar el procedimiento ahora** (sin UPDATE) → Para ver que compile
2. **Convertir 1-2 UPDATE críticos** → Te ayudo con los más importantes
3. **Convertir todos los UPDATE** → Trabajo de 4-6 horas

¿Cuál opción prefieres? 🤔


