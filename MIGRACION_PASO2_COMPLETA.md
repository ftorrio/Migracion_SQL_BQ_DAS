# 📋 Migración del Stored Procedure Paso2 - COMPLETA

## 🎯 STORED PROCEDURE MIGRADO

**Original**: `Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2`  
**Nuevo Query**: `Ingetek_Refacturacion_PASO2_COMPLETO.sql`

---

## 🔑 LÓGICA CLAVE DEL PROCEDIMIENTO ORIGINAL

### **1. Actualización de Estatus** ⭐ CRÍTICO
```sql
-- Marca como CANCELADAS las facturas que están en Proforma
-- Aunque estén TIMBRADAS en FESCH
```

**Por qué es importante**: Una factura puede estar timbrada en el SAT pero si está en una proforma (siendo refacturada), se considera **CANCELADA** para efectos internos.

### **2. Detección de Refacturaciones**
Usa WHILE loops para detectar múltiples niveles de refacturación.

### **3. Cálculo de Porcentajes**
Calcula porcentajes de presencia de kilos en cada nivel.

---

## 📊 LO QUE HACE EL QUERY MIGRADO

### **PARTE 1: Identificar Facturas en Proforma**
Crea tabla temporal `FacturasEnProforma` con:
- Facturas en `VtaTraProformaDet.IdReferencia`
- Facturas en `VtaTraGrupoProformaDet.IdReferencia`

**Estas facturas se marcan como CANCELADAS** (aunque FESCH diga Timbrada)

### **PARTE 2: Facturas Canceladas**
Identifica facturas que:
- Están canceladas en FESCH, O
- Están en Proforma (Parte 1), O
- No están timbradas

### **PARTE 3: Detectar Refacturaciones**
Sigue la cadena de refacturaciones hasta 4 niveles.

**Con estatus CORRECTO**:
- Verifica si está en Proforma
- Verifica estatus en FESCH
- **Prioriza Proforma** sobre FESCH

### **PARTE 4: Resultado Final**
Une toda la información con remisiones QS, proyecto, cliente, CXC.

---

## ✅ DIFERENCIAS CLAVE CON EL QUERY ANTERIOR

### **Query Anterior** (`Ingetek_Refact_3NIVELES.sql`):
- ❌ NO verificaba si factura está en Proforma
- ❌ Solo usaba estatus de FESCH
- ❌ Podía marcar facturas canceladas como "Timbradas"

### **Query Nuevo** (`Ingetek_Refacturacion_PASO2_COMPLETO.sql`):
- ✅ **Verifica si está en Proforma** (lógica del SP original)
- ✅ **Prioriza Proforma** sobre FESCH para estatus
- ✅ **Estatus correcto** siempre

---

## 🎯 POR QUÉ ESTO RESUELVE EL PROBLEMA

**Problema**: Facturas directas con remisiones

**Causa**: El query anterior no verificaba si la factura estaba en Proforma

**Solución**: El nuevo query:
1. Identifica facturas en Proforma
2. Las marca como Canceladas
3. Las encuentra en la cadena de refacturación
4. Las clasifica correctamente como parte de una refacturación

---

## 🚀 USO

**Ejecuta**: `Ingetek_Refacturacion_PASO2_COMPLETO.sql`

**Tiempo**: 3-5 minutos

**Resultado**: Refacturaciones con lógica correcta del stored procedure original

---

## 📋 COLUMNAS DEL RESULTADO

- IdFacturaOrigen, FolioOrigen, EstatusOrigen
- TipoOrigen (Directa/Estimación)
- RemisionesOrigen, KilosRemisionOrigen
- VecesRefacturado (1-4)
- CadenaRefacturaciones
- **FacturaFinal** (la vigente)
- **EstatusFacturaFinal** (estatus correcto)
- TipoFacturaFinal
- RemisionesFacturaFinal
- Proyecto, Cliente, CXC

---

**ESTE es el query correcto basado en la lógica del stored procedure original.** ✅

