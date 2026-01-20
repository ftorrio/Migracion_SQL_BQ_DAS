# Guía: Convertir UPDATE...FROM de SQL Server a BigQuery

## Problema

SQL Server permite esta sintaxis:
```sql
UPDATE a
SET a.column = b.value
FROM table1 a
INNER JOIN table2 b ON a.id = b.id
WHERE condition
```

**BigQuery NO soporta esta sintaxis.** Debes usar MERGE o UPDATE con subconsultas.

---

## Solución 1: MERGE (Recomendado para JOINs complejos)

### Patrón General:

```sql
MERGE INTO `proyecto.dataset.tabla_destino` AS target
USING (
  SELECT 
    key_column,
    value_column1,
    value_column2
  FROM `proyecto.dataset.tabla_origen` origen
  INNER JOIN `proyecto.dataset.tabla_auxiliar` aux ON origen.id = aux.id
  WHERE condition
) AS source
ON target.key_column = source.key_column
WHEN MATCHED THEN
  UPDATE SET 
    target.column1 = source.value_column1,
    target.column2 = source.value_column2;
```

### Ejemplo Real del Procedimiento:

**SQL Server (Original):**
```sql
UPDATE a
SET a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
FROM `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` a
INNER JOIN `deasol-prj-sandbox.sandbox.ArtCatArticuloVw` b 
  ON b.claTipoInventario = 1
  AND b.claArticulo = a.claArticulo
WHERE IFNULL(kilosSurtidos, 0) = 0
  AND CantidadSurtida > 0
```

**BigQuery (Convertido con MERGE):**
```sql
MERGE INTO `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` AS target
USING (
  SELECT 
    a.id_or_unique_key,  -- ⚠️ Necesitas una clave única
    a.cantidadSurtida * b.PesoTeoricoKgs AS new_kilos
  FROM `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` a
  INNER JOIN `deasol-prj-sandbox.sandbox.ArtCatArticuloVw` b 
    ON b.claTipoInventario = 1
    AND b.claArticulo = a.claArticulo
  WHERE IFNULL(a.kilosSurtidos, 0) = 0
    AND a.CantidadSurtida > 0
) AS source
ON target.id_or_unique_key = source.id_or_unique_key
WHEN MATCHED THEN
  UPDATE SET target.KilosSurtidos = source.new_kilos;
```

---

## Solución 2: UPDATE con Subconsulta (Para casos simples)

### Patrón General:

```sql
UPDATE `proyecto.dataset.tabla`
SET column = (
  SELECT value
  FROM `proyecto.dataset.tabla_origen`
  WHERE tabla_origen.key = tabla.key
  LIMIT 1
)
WHERE EXISTS (
  SELECT 1
  FROM `proyecto.dataset.tabla_origen`
  WHERE tabla_origen.key = tabla.key
);
```

### Ejemplo:

```sql
UPDATE `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` target
SET KilosSurtidos = (
  SELECT target.cantidadSurtida * b.PesoTeoricoKgs
  FROM `deasol-prj-sandbox.sandbox.ArtCatArticuloVw` b
  WHERE b.claTipoInventario = 1
    AND b.claArticulo = target.claArticulo
  LIMIT 1
)
WHERE IFNULL(KilosSurtidos, 0) = 0
  AND CantidadSurtida > 0
  AND EXISTS (
    SELECT 1
    FROM `deasol-prj-sandbox.sandbox.ArtCatArticuloVw` b
    WHERE b.claTipoInventario = 1
      AND b.claArticulo = target.claArticulo
  );
```

---

## Solución 3: Tabla Temporal + UPDATE (Más legible)

```sql
-- 1. Crear tabla temporal con los valores calculados
CREATE TEMP TABLE temp_updates AS
SELECT 
  a.unique_key,
  a.cantidadSurtida * b.PesoTeoricoKgs AS new_kilos
FROM `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` a
INNER JOIN `deasol-prj-sandbox.sandbox.ArtCatArticuloVw` b 
  ON b.claTipoInventario = 1
  AND b.claArticulo = a.claArticulo
WHERE IFNULL(a.kilosSurtidos, 0) = 0
  AND a.CantidadSurtida > 0;

-- 2. Actualizar desde la temporal
UPDATE `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` target
SET KilosSurtidos = (
  SELECT new_kilos
  FROM temp_updates
  WHERE temp_updates.unique_key = target.unique_key
)
WHERE unique_key IN (SELECT unique_key FROM temp_updates);
```

---

## UPDATE...FROM en el Procedimiento Paso1

El procedimiento tiene múltiples UPDATE...FROM. Aquí está la lista:

### UPDATE #1 (línea ~26):
```sql
UPDATE a
SET a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
FROM VtaTraFacturaDetVw a
INNER JOIN ArtCatArticuloVw b ...
```

### UPDATE #2 (línea ~33):
```sql
UPDATE a
SET a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
FROM VtaTraProformaDet a
INNER JOIN ArtCatArticuloVw b ...
```

### UPDATE #3 (línea ~181):
```sql
UPDATE T0
SET T0.valorEstatus = ..., T0.ClaEstatus = ...
FROM #ITK001Remision T0
LEFT JOIN conn_encabezado SF ...
```

**Y varios más...**

---

## Estrategia Recomendada para Paso1

1. **Identificar todos los UPDATE...FROM** (buscar "UPDATE a", "UPDATE T0")

2. **Para cada uno, decidir:**
   - ¿Es simple (1 JOIN)? → Usar UPDATE con subconsulta
   - ¿Es complejo (múltiples JOINs)? → Usar MERGE
   - ¿Muchos campos a actualizar? → Usar tabla temporal + UPDATE

3. **Revisar claves únicas:**
   - MERGE requiere una clave única para el ON
   - Si no hay clave única, usar combinación de columnas

4. **Probar cada UPDATE individualmente** antes de ejecutar el procedimiento completo

---

## Ejemplo Completo de Conversión

### Original (SQL Server):
```sql
UPDATE a
SET a.ImporteFlete = b.importePagarFinal,
    a.MonedaFlete = b.ClaMoneda,
    a.tipoCambioFlete = b.tipoCambio
FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
INNER JOIN Ingetek_SimuladorFechasPago_TabularPago b 
  ON b.claTipoTabular = 1
  AND b.claubicacion = a.claubicacion
  AND b.idviaje = a.idViaje
```

### Convertido (BigQuery - MERGE):
```sql
MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` AS target
USING `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularPago` AS source
ON source.claTipoTabular = 1
  AND source.claubicacion = target.claubicacion
  AND source.idviaje = target.idViaje
WHEN MATCHED THEN
  UPDATE SET 
    target.ImporteFlete = source.importePagarFinal,
    target.MonedaFlete = source.ClaMoneda,
    target.tipoCambioFlete = source.tipoCambio;
```

---

## Herramientas

### Buscar todos los UPDATE...FROM:
```bash
# En el archivo SQL, buscar:
grep -n "UPDATE [a-zA-Z]" archivo.sql
grep -n "FROM.*INNER JOIN" archivo.sql
```

### En el procedimiento Paso1:
Los UPDATE...FROM están aproximadamente en estas líneas:
- Línea 26-32: UPDATE VtaTraFacturaDetVw
- Línea 33-37: UPDATE VtaTraProformaDet
- Línea 181-196: UPDATE #ITK001Remision (estatus)
- Línea 371-384: UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl
- Línea 393-403: UPDATE (FechaPod)
- Línea 406-413: UPDATE (ImporteFlete)
- Y más...

---

## Checklist de Conversión

Para cada UPDATE...FROM:

- [ ] Identificar tabla destino y alias
- [ ] Identificar tabla(s) origen y JOINs
- [ ] Identificar columnas que se actualizan
- [ ] Identificar condición WHERE
- [ ] Determinar clave única para MERGE
- [ ] Convertir a MERGE o UPDATE con subconsulta
- [ ] Probar la conversión individualmente
- [ ] Documentar el cambio con comentarios

---

## Próximo Paso

1. Ejecuta: `py -3 scripts/fix_update_from.py`
   - Esto comentará los UPDATE...FROM existentes
   - Agregará plantillas de conversión

2. Revisa cada UPDATE comentado
3. Elige el patrón adecuado (MERGE o UPDATE con subquery)
4. Implementa la conversión
5. Prueba cada uno antes de continuar

---

*Última actualización: Octubre 2025*


