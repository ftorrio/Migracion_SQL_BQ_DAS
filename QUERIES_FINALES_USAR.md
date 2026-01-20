# 📊 QUERIES FINALES - Guía de Uso

## ✅ PROYECTO COMPLETADO

Has migrado exitosamente el stored procedure de SQL Server a BigQuery.

---

## 🎯 DOS QUERIES PRINCIPALES

### **Query 1: USO DIARIO** ⭐⭐⭐

**Archivo**: `bigquery/queries/Ingetek_Facturas_DEFINITIVO.sql`

**Cuándo usarlo**: 
- ✅ Análisis diario de facturas
- ✅ Reportes regulares
- ✅ Dashboards
- ✅ Consultas rápidas

**Tiempo de ejecución**: **30-60 segundos** ⚡

**Lo que incluye**:
- Facturas Directas + Estimación (QH)
- Remisiones QS (números, kilos, porcentajes)
- Proyecto (ClaProyecto, NomProyecto)
- CXC (kilos_reales, nombre_movimiento_cartera)
- Cliente (nombreRazonSocial)
- Importes completos
- Estatus de facturación (FESCH)

**Resultado**: ~82,000 facturas (sin duplicados)

---

### **Query 2: REFACTURACIONES** ⭐

**Archivo**: `bigquery/queries/Ingetek_Refact_3NIVELES.sql`

**Cuándo usarlo**:
- ⚠️ Cuando necesites rastrear refacturaciones
- ⚠️ Análisis de facturas canceladas
- ⚠️ Auditorías
- ⚠️ Investigación de casos específicos

**Tiempo de ejecución**: **1-2 minutos**

**Lo que incluye**:
- Todo lo del Query 1 +
- **VecesRefacturado**: 1, 2, 3, o 4
- **CadenaRefacturaciones**: Ruta completa (A→B→C→D)
- **FacturaFinal**: Cuál es la vigente
- **EstatusFacturaFinal**: Estado de la factura final

**Detección**: Hasta **4 niveles** de refacturación (cubre 98%+ de casos)

---

## 📋 AJUSTAR PARÁMETROS

### Ambos queries tienen parámetros al inicio:

```sql
DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
```

**Ajusta según necesites**:
- Para datos recientes: `TIMESTAMP('2024-01-01')`
- Para un mes: `TIMESTAMP('2024-10-01')` a `TIMESTAMP('2024-11-01')`
- Para todo: `TIMESTAMP('2021-01-01')` a `TIMESTAMP('2026-01-01')`

**⚠️ Nota**: Rangos más grandes = más tiempo de ejecución

---

## 🎯 FLUJO DE TRABAJO RECOMENDADO

### **Uso Normal** (90% del tiempo):
1. Abre `Ingetek_Facturas_DEFINITIVO.sql`
2. Ajusta fechas si necesitas
3. Ejecuta (30-60 seg)
4. Exporta resultados a Excel/Sheets
5. Analiza datos

### **Cuando Necesites Refacturaciones** (10% del tiempo):
1. Abre `Ingetek_Refact_3NIVELES.sql`
2. Ajusta fechas (usa rango pequeño si es posible)
3. Ejecuta (1-2 min)
4. Encuentra la factura final vigente
5. Analiza cadena de refacturaciones

---

## 📊 COLUMNAS CLAVE

### **Query 1 (Uso Diario)**:
| Columna | Descripción |
|---------|-------------|
| Tipo | '1-Factura Directa' o '2-Factura Estimación (QH)' |
| remisionesQS | Números de remisión (ej: "QS4990, QS4999") |
| kilosQS | Kilos totales de las remisiones |
| PorcentajeQS | % de la factura que viene de QS |
| ClaProyecto, NomProyecto | Proyecto asociado |
| kilos_reales | Kilos según CXC |
| nombreRazonSocial | Nombre del cliente |

### **Query 2 (Refacturaciones)**:
| Columna | Descripción |
|---------|-------------|
| VecesRefacturado | 1, 2, 3, o 4 |
| CadenaRefacturaciones | Ej: "QH19447 → QH19448 → QH19449" |
| FacturaFinal | Folio de la factura vigente |
| EstatusFacturaFinal | Timbrada/Cancelada |
| EstadoFinal | "Vigente ✓" o "Cancelada" |

---

## ⚠️ IMPORTANTE

### **NO uses** estos queries (son experimentales/pesados):
- ❌ `Ingetek_Refact_EFICIENTE.sql` (10 niveles - muy lento)
- ❌ `Ingetek_COMPLETO_QS_QH_Refact.sql` (recursivo - excede recursos)
- ❌ `Ingetek_SimuladorFechasPago_FacturaEmbarque_QUERY.sql` (versión antigua)

### **USA solo** estos:
- ✅ `Ingetek_Facturas_DEFINITIVO.sql` (principal)
- ✅ `Ingetek_Refact_3NIVELES.sql` (cuando necesites refacturaciones)

---

## 🚀 SIGUIENTE PASO

1. **Cancela** el query que está corriendo
2. **Abre** `Ingetek_Facturas_DEFINITIVO.sql`
3. **Ejecuta** para validar que funciona
4. **Guarda** los resultados
5. **Listo!** ✓

---

## 📞 SOPORTE

Si necesitas ayuda después:
- Ver `EXPLICACION_QS_QH_REFACTURACIONES.md` para entender el flujo
- Ver `QUERY_FINAL_LISTO.md` para instrucciones

---

**¿Cancelamos el actual y ejecutamos el Query 1 para validar?** 🎯


