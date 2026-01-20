# 🔍 Solución: Facturas Directas con Remisiones

## ⚠️ PROBLEMA IDENTIFICADO

Algunas facturas marcadas como "1-Factura Directa" tienen valores en:
- `remisionesQS`
- `kilosQS`  
- `PorcentajeQS`

Cuando NO deberían tenerlos.

---

## 🔎 POSIBLES CAUSAS

### **Causa 1: Error en el LEFT JOIN**
El `LEFT JOIN RemisionesQS` está trayendo datos para facturas que no deberían tener remisiones.

### **Causa 2: Factura es realmente de Estimación**
La factura SÍ tiene remisiones pero está mal clasificada como "Directa".

### **Causa 3: Duplicados en RemisionesQS**
El CTE está generando filas para facturas que no corresponden.

---

## ✅ SOLUCIÓN

### **Opción 1: Validar con DEBUG**
Ejecuta `DEBUG_Factura_Directa_Con_Remision.sql` con el número de factura problemática.

**Si retorna filas**: La factura SÍ tiene remisiones → Debe ser tipo "2-Factura Estimación (QH)"

**Si retorna 0 filas**: Hay un error en el JOIN → Necesitamos ajustar el CTE RemisionesQS

### **Opción 2: Filtrar NULL en el SELECT**
Cambiar el query para que solo muestre remisionesQS si el Tipo es Estimación:

```sql
CASE 
    WHEN Tipo = '2-Factura Estimación (QH)' THEN qs.remisionesQS
    ELSE NULL
END AS remisionesQS
```

### **Opción 3: Limpiar el CTE RemisionesQS**
Asegurar que RemisionesQS solo incluya facturas que realmente son de estimación.

---

## 🚀 ACCIÓN INMEDIATA

1. **Dime el número** de una factura directa que tiene remisiones
2. **Ejecuto** el query de DEBUG
3. **Identificamos** la causa exacta
4. **Corregimos** el query

---

**¿Cuál es el número de factura que ves como Directa pero tiene remisiones?** 🔍

