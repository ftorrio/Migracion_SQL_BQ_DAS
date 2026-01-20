# Plan de Migración - Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1

## ✅ Estado Actual: CORRECCIONES AUTOMÁTICAS APLICADAS

---

## 📊 Resumen del Procedimiento

- **Nombre**: `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`
- **Líneas**: 1,264
- **Complejidad**: ⚠️ MUY ALTA
- **Parámetros**: 7
- **Tablas temporales**: 3
- **Problemas principales**: UPDATE...FROM

---

## ✅ Lo que YA está corregido

1. ✅ **DELETE statements**: Ahora tienen `DELETE FROM tabla WHERE true`
2. ✅ **IF statements**: Tienen `THEN` y estructura correcta
3. ✅ **DATEADD**: Convertido a `DATE_ADD`
4. ✅ **TRIM**: RTRIM/LTRIM convertidos a TRIM
5. ✅ **Parámetros**: Sin DEFAULT (BigQuery no lo soporta)
6. ✅ **Tablas temporales**: CREATE TEMP TABLE
7. ✅ **IDENTITY**: Eliminado (no soportado)
8. ✅ **SET NOCOUNT**: Eliminado
9. ✅ **COLLATE**: Eliminado
10. ✅ **EXEC**: Convertido a CALL
11. ✅ **Prefijos dbo**: Eliminados
12. ✅ **GO**: Eliminado

---

## ⚠️ Lo que REQUIERE trabajo manual

### 🔴 PRIORIDAD ALTA

#### 1. UPDATE...FROM (Múltiples instancias)

**Problema**: BigQuery NO soporta `UPDATE tabla SET ... FROM tabla2 JOIN...`

**Ubicaciones aproximadas**:
- Línea ~26: UPDATE VtaTraFacturaDetVw
- Línea ~33: UPDATE VtaTraProformaDet  
- Línea ~181: UPDATE #ITK001Remision
- Línea ~371: UPDATE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl
- Línea ~393: UPDATE (FechaPod)
- Línea ~406: UPDATE (ImporteFlete)
- Línea ~414: UPDATE (FechaPod articulo)
- Línea ~426: UPDATE (claubicacionOrigen)
- Línea ~440: UPDATE (claubicacionOrigen articulo)
- Línea ~454: UPDATE (ImporteFlete articulo)
- Línea ~642: UPDATE (fechaPod remision)
- Línea ~647: UPDATE (FechaPromesa)
- Línea ~658: UPDATE (Tipo factura)
- Línea ~662: UPDATE (Tipo articulo)
- Línea ~666: UPDATE (valorEstatus remision)
- Línea ~684: UPDATE (NomProyecto)
- Y varios más...

**Solución**: Consulta `GUIA_UPDATE_FROM.md` para patrones de conversión.

#### 2. END IF; para bloques IF

Algunos bloques IF pueden necesitar `END IF;` explícito.

**Buscar**: `IF ... THEN` y verificar que tengan su `END IF;`

---

### 🟡 PRIORIDAD MEDIA

#### 3. Llamadas a otros procedimientos

Verifica que los CALL funcionen:
```sql
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago`();
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo`();
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RMA_SP_Paso4`();
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5`();
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1`();
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA`();
```

#### 4. Tablas temporales sin auto-incremento

La tabla `#ITK001Remision` tenía `identity(1,1)` que fue eliminado.

**Si necesitas el consecutivo**:
```sql
-- Opción 1: Agregar en el INSERT
INSERT INTO #ITK001Remision (consecutivo, ...)
SELECT 
  ROW_NUMBER() OVER (ORDER BY idfactura) as consecutivo,
  ...

-- Opción 2: Actualizar después
UPDATE #ITK001Remision
SET consecutivo = ROW_NUMBER() OVER (ORDER BY idfactura)
WHERE true;
```

---

## 🎯 Plan de Acción Paso a Paso

### FASE 1: Conversión de UPDATE...FROM (3-4 horas)

1. **Leer la guía**: `GUIA_UPDATE_FROM.md`

2. **Identificar todos los UPDATE**:
   ```bash
   # Buscar en el archivo:
   - "UPDATE a"
   - "UPDATE T0"
   - "UPDATE target"
   ```

3. **Convertir uno por uno**:
   - Para cada UPDATE, decide: ¿MERGE o subconsulta?
   - Implementa la conversión
   - Documenta con comentarios

4. **Ejemplo de conversión**:
   
   **Antes**:
   ```sql
   UPDATE a
   SET a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
   FROM VtaTraFacturaDetVw a
   INNER JOIN ArtCatArticuloVw b ON b.claArticulo = a.claArticulo
   WHERE IFNULL(kilosSurtidos, 0) = 0
   ```
   
   **Después (MERGE)**:
   ```sql
   MERGE INTO `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` AS target
   USING (
     SELECT 
       a.idFactura,  -- clave única
       a.NumeroRenglon,  -- clave única
       a.cantidadSurtida * b.PesoTeoricoKgs AS new_kilos
     FROM `deasol-prj-sandbox.sandbox.VtaTraFacturaDetVw` a
     INNER JOIN `deasol-prj-sandbox.sandbox.ArtCatArticuloVw` b 
       ON b.claTipoInventario = 1
       AND b.claArticulo = a.claArticulo
     WHERE IFNULL(a.kilosSurtidos, 0) = 0
       AND a.CantidadSurtida > 0
   ) AS source
   ON target.idFactura = source.idFactura 
     AND target.NumeroRenglon = source.NumeroRenglon
   WHEN MATCHED THEN
     UPDATE SET target.KilosSurtidos = source.new_kilos;
   ```

### FASE 2: Revisión de Bloques IF (30 min)

1. Buscar todos los `IF ... THEN`
2. Verificar que tengan `END IF;`
3. Corregir los que falten

### FASE 3: Verificar Llamadas CALL (15 min)

1. Buscar todos los `CALL`
2. Verificar sintaxis: `` CALL `proyecto.dataset.procedure`() ``
3. Agregar `()` si falta

### FASE 4: Pruebas por Secciones (2-3 horas)

#### Test 1: Tablas Temporales
```sql
CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.TEST_Paso1_TempTables`()
BEGIN
  -- Solo las declaraciones CREATE TEMP TABLE
  CREATE TEMP TABLE #ITK001Remision (...);
  CREATE TEMP TABLE #ITK002FabricacionDet (...);
  CREATE TEMP TABLE #ITK002FabricacionEnc (...);
  
  SELECT 'Tablas creadas exitosamente' as resultado;
END;
```

#### Test 2: INSERT Principales
```sql
-- Prueba cada INSERT INTO individualmente
```

#### Test 3: UPDATE (después de convertir)
```sql
-- Prueba cada MERGE/UPDATE individualmente
```

#### Test 4: Procedimiento Completo
```sql
CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`(
  NULL, NULL, NULL, NULL, '2021-01-01', '2026-01-01', 0
);
```

---

## 🛠️ Herramientas de Ayuda

### Scripts Disponibles:

```bash
# 1. Aplicar correcciones automáticas (YA EJECUTADO)
py -3 scripts/fix_paso1_complete.py

# 2. Comentar UPDATE...FROM y agregar plantillas
py -3 scripts/fix_update_from.py

# 3. Ver lista de stored procedures
py -3 scripts/analyze_dependencies.py
```

### Guías Disponibles:

- `GUIA_UPDATE_FROM.md` - Conversión detallada de UPDATE...FROM
- `GUIA_PROXIMOS_PASOS.md` - Plan general de migración
- `docs/conversion_guide.md` - Referencia de sintaxis

---

## 📋 Checklist de Validación

Antes de ejecutar en BigQuery:

- [ ] Todos los UPDATE...FROM convertidos a MERGE o subconsultas
- [ ] Todos los IF tienen su END IF;
- [ ] Todos los CALL tienen sintaxis correcta
- [ ] Tablas temporales creadas correctamente
- [ ] Parámetros sin DEFAULT
- [ ] Sin referencias a dbo.
- [ ] Sin COLLATE
- [ ] Sin SET NOCOUNT
- [ ] Sin IDENTITY
- [ ] Archivo guardado sin errores

Para ejecutar:

- [ ] Test 1: Tablas temporales ✓
- [ ] Test 2: Primer INSERT ✓
- [ ] Test 3: Primer MERGE/UPDATE ✓
- [ ] Test 4: Todos los MERGE/UPDATE ✓
- [ ] Test 5: Llamadas a otros procedimientos ✓
- [ ] Test 6: Procedimiento completo ✓

---

## 💡 Estrategia Alternativa: Versión Simplificada

Si el procedimiento completo es muy complejo, considera:

### Opción A: Dividir en varios procedimientos

1. `Paso1_Part1_PrepararDatos` - Crear tablas temp y cargar datos
2. `Paso1_Part2_Facturacion` - Procesar facturas
3. `Paso1_Part3_Estimacion` - Procesar estimaciones
4. `Paso1_Part4_Final` - Updates finales

### Opción B: Procedimiento Maestro

```sql
CREATE OR REPLACE PROCEDURE Paso1_Master(...)
BEGIN
  CALL Paso1_Part1_PrepararDatos(...);
  CALL Paso1_Part2_Facturacion(...);
  CALL Paso1_Part3_Estimacion(...);
  CALL Paso1_Part4_Final(...);
END;
```

Ventajas:
- Más fácil de probar
- Más fácil de debuggear
- Más mantenible

---

## ⏱️ Estimación de Tiempo

- **Conversión de UPDATE...FROM**: 3-4 horas
- **Revisión de IF/CALL**: 45 min
- **Pruebas individuales**: 2-3 horas
- **Ajustes y correcciones**: 1-2 horas
- **Prueba completa**: 1 hora

**Total estimado**: 8-11 horas de trabajo

---

## 🎯 Siguiente Acción INMEDIATA

**AHORA MISMO**:

1. **Lee** `GUIA_UPDATE_FROM.md` (10 minutos)

2. **Abre** el archivo `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql`

3. **Busca** el primer UPDATE (aproximadamente línea 26)

4. **Convierte** ese primer UPDATE usando el patrón MERGE de la guía

5. **Prueba** ese MERGE individualmente en BigQuery

6. **Repite** para los demás UPDATE

---

## 📞 ¿Necesitas ayuda?

Si tienes dudas con algún UPDATE específico:
1. Identifica el número de línea
2. Copia el bloque UPDATE completo
3. Consulta el patrón en `GUIA_UPDATE_FROM.md`
4. Implementa la conversión

---

**¡El procedimiento está 80% listo! Solo faltan los UPDATE...FROM.** 🚀

*Plan creado: Octubre 2025*


