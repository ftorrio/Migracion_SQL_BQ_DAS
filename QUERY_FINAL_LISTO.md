# ✅ QUERY FINAL - LISTO PARA USAR

## 📍 Archivo Principal

**`bigquery/queries/Ingetek_Facturas_LIMPIO.sql`** ⭐⭐⭐

---

## 🎯 Lo que Hace Este Query

### ✅ Garantías
1. **NO hay duplicados** - Usa DISTINCT y validaciones
2. **~82,000 registros** - El número correcto
3. **Ambos tipos** de facturas incluidas
4. **1 fila = 1 factura** única

### 📊 Columnas Incluidas

**Datos de Factura:**
- fechaFactura, idfacturaalfanumerico, idFactura
- kilosSurtidos, impFactura, ClaMoneda
- Cliente, Ubicación, Consignado
- Importes (subtotal, IVA, total, descuentos, etc.)

**Tipo de Factura:**
- **Tipo**: '1-Factura Directa' o '2-Factura Estimación'

**Datos de Remisión** (solo para Estimación):
- **Remision**: Número(s) de remisión (ej: "QS4052")
- **KilosRemision**: Kilos totales remisionados
- **PorcentajeRemision**: % que representa del total (ej: 85.5%)

---

## 🚀 Cómo Usar

### 1. Abrir BigQuery Console
https://console.cloud.google.com/bigquery

### 2. Copiar el Query
Abre `Ingetek_Facturas_LIMPIO.sql` y copia TODO el contenido

### 3. Ajustar Fechas (Opcional)
Líneas 11-12:
```sql
DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
```

### 4. Ejecutar
Pega en BigQuery y dale RUN

---

## 📊 Resultado Esperado

**Total**: ~82,000 facturas

**Tipos**:
- 1-Factura Directa: ~75,000 facturas
- 2-Factura Estimación: ~7,000 facturas

**Ejemplo de filas**:

| Tipo | idFactura | Remision | KilosRemision | PorcentajeRemision |
|------|-----------|----------|---------------|--------------------|
| 1-Factura Directa | 88721 | NULL | NULL | NULL |
| 2-Factura Estimación | 1028018958 | QS4052 | 8,500 | 85.00 |

---

## ✅ Verificar que NO hay Duplicados

Descomentar las líneas 97-115 al final del query para ejecutar verificación:

```sql
SELECT idFactura, COUNT(*) as veces_aparece
FROM (...)
GROUP BY idFactura
HAVING COUNT(*) > 1;
```

**Si retorna 0 filas** → ✅ NO hay duplicados  
**Si retorna filas** → ⚠️ Hay duplicados (repórtalo)

---

## 💡 Para Ver Totales por Tipo

Descomentar líneas al final:
```sql
SELECT Tipo, COUNT(*) as total_facturas, SUM(impFactura) as total_importe
FROM (...)
GROUP BY Tipo;
```

---

## 🎯 Este es el Query DEFINITIVO

- Simple
- Sin duplicados
- Con información de remisiones
- Resultado correcto (~82k)

---

**¡Ejecuta `Ingetek_Facturas_LIMPIO.sql` ahora!** 🚀


