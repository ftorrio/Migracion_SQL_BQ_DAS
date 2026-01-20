# Tablas Usadas en Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1

## Total: 43 tablas únicas

---

## 📋 INSTRUCCIONES

Para cada tabla de SQL Server, proporciona el nombre equivalente en BigQuery.

**Formato**: Reemplaza `???` con el nombre real de la tabla en BigQuery

---

## 📊 LISTADO DE TABLAS

### 🔧 Operaciones (OpeSch/Opesch) - 8 tablas

| SQL Server | BigQuery Equivalente |
|------------|---------------------|
| `OpeSch.OpeTraPlanCargaRemisionEstimacion` | `deasol-prj-sandbox.sandbox.???` |
| `OpeSch.OpeTraRelFacturaRemisionEstimacionDet` | `deasol-prj-sandbox.sandbox.???` |
| `OpeSch.opeTraMovEntsal` | `deasol-prj-sandbox.sandbox.???` |
| `OpeSch.opetramoventsal` | `deasol-prj-sandbox.sandbox.???` |
| `OpeSch.opetramoventsaldet` | `deasol-prj-sandbox.sandbox.???` |
| `Opesch.OpeRelPlanCargaViajeVirtual` | `deasol-prj-sandbox.sandbox.???` |
| `Opesch.OpeTraViaje` | `deasol-prj-sandbox.sandbox.???` |
| `opesch.OpeTraInfoViajeEstimacion` | `deasol-prj-sandbox.sandbox.???` |

### 🛒 Ventas (VtaSch/vtasch/Vtasch) - 17 tablas

| SQL Server | BigQuery Equivalente |
|------------|---------------------|
| `VtaSch.VtaCatClienteCuentaVw` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.VtaCatClienteCuentaVw` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtaCatProyectoVw` | `deasol-prj-sandbox.sandbox.???` |
| `VtaSch.VtaRelFabricacionProyectoVw` | `deasol-prj-sandbox.sandbox.???` |
| `VtaSch.VtaTraPodArchivo` | `deasol-prj-sandbox.sandbox.???` |
| `VtaSch.VtaTraProformaDet` | `deasol-prj-sandbox.sandbox.???` |
| `VtaSch.vtaTraFacturaDetVw` | `deasol-prj-sandbox.sandbox.???` |
| `Vtasch.VtaTraFabricacion` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtaTraFabricacion` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.VtaTraFabricacionDet` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtaTraFabricacionDet` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtaTraFacturaDetVw` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtatrafacturaDetVw` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtatrafacturaVw` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtaTraFacturaVw` | `deasol-prj-sandbox.sandbox.???` |
| `vtasch.vtatraproforma` | `deasol-prj-sandbox.sandbox.???` |

### 📦 Artículos y Catálogos (dbo) - 11 tablas

| SQL Server | BigQuery Equivalente |
|------------|---------------------|
| `dbo.ArtCatArticuloVw` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.artCatARticulovW` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.artcatarticuloVw` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.artcatunidadVw` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.TiCatUbicacion` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.tiCatUbicacion` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.ticatUbicacion` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.VtaCatClienteUnicoCuVw` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.VtaCatConsignadoVw` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.VtaCatFormaPagoVw` | `deasol-prj-sandbox.sandbox.???` |
| `dbo.Ingetek_SimuladorFechasPago_TabularArticulo` | `deasol-prj-sandbox.sandbox.???` |

### 📄 Facturación Electrónica (FESCH/fesch) - 2 tablas

| SQL Server | BigQuery Equivalente |
|------------|---------------------|
| `FESCH.conn_encabezado` | `deasol-prj-sandbox.sandbox.???` |
| `fesch.conn_cancelados` | `deasol-prj-sandbox.sandbox.???` |

### 📊 Tablas Ingetek SimuladorFechasPago (sin schema) - 6 tablas

| SQL Server | BigQuery Equivalente |
|------------|---------------------|
| `Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` | `deasol-prj-sandbox.sandbox.???` |
| `Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` | `deasol-prj-sandbox.sandbox.???` |
| `Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` | `deasol-prj-sandbox.sandbox.???` |
| `Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` | `deasol-prj-sandbox.sandbox.???` |
| `Ingetek_SimuladorFechasPago_Fabricaciones_tbl` | `deasol-prj-sandbox.sandbox.???` |
| `Ingetek_SimuladorFechasPago_TabularPago` | `deasol-prj-sandbox.sandbox.???` |

---

## 📝 NOTAS IMPORTANTES

### Duplicados por Case Sensitivity:
Hay varias tablas que aparecen con diferentes capitalizaciones:
- `dbo.ArtCatArticuloVw` vs `dbo.artCatARticulovW` vs `dbo.artcatarticuloVw`
- `dbo.TiCatUbicacion` vs `dbo.tiCatUbicacion` vs `dbo.ticatUbicacion`
- `vtasch.vtaTraFacturaVw` vs `vtasch.vtatrafacturaVw`

**¿Son la misma tabla?** Si es así, úsame el nombre correcto de BigQuery para todas las variantes.

### Schemas en SQL Server:
- **VtaSch** / **vtasch** / **Vtasch** - Probablemente el mismo schema
- **OpeSch** / **Opesch** / **opesch** - Probablemente el mismo schema
- **FESCH** / **fesch** - Probablemente el mismo schema

---

## ✅ UNA VEZ QUE ME DES EL MAPEO

1. Actualizaré `mappings/table_mappings.yaml`
2. Convertiré los stored procedures correctamente
3. Aplicaré todas las transformaciones necesarias
4. Generaré los archivos finales listos para BigQuery

---

## 💡 ¿CÓMO PROPORCIONARME EL MAPEO?

### Opción 1: Editar este archivo
Reemplaza los `???` con los nombres reales y me lo pasas.

### Opción 2: Excel/CSV
Envíame un archivo con dos columnas:
- Columna A: Nombre SQL Server
- Columna B: Nombre BigQuery completo

### Opción 3: Listar en el chat
Simplemente dime:
```
OpeSch.OpeTraPlanCargaRemisionEstimacion → nombre_en_bigquery
vtasch.vtaTraFacturaVw → nombre_en_bigquery
...
```

---

Estoy listo para recibir tu mapeo! 🚀


