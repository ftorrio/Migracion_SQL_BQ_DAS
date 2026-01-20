# 📘 Explicación Completa: QS, QH y Refacturaciones

## 🔄 FLUJO COMPLETO DE NEGOCIO

---

### 📦 ESCENARIO 1: Factura Directa Simple

```
Cliente pide material
    ↓
Se fabrica
    ↓
Se factura directamente (Ej: F233309)
    ↓
Tipo: "1-Factura Directa"
Remisiones QS: Ninguna
```

---

### 📦 ESCENARIO 2: Factura de Estimación (QH) desde Remisiones (QS)

```
1. Cliente pide material
    ↓
2. Se fabrica
    ↓
3. Se REMISIONA físicamente (QS4990, QS4999, QS5093...)
   - Cada QS = Entrega física de material
   - Se registra en OpeSch_OpeTraMovEntSal
   - Cada QS tiene kilos embarcados
    ↓
4. Se FACTURA basado en esas remisiones
   - Factura QH19447 (Estimación)
   - Tipo: "2-Factura Estimación"
   - Remisiones QS: "QS4990, QS4999, QS5093"
```

**Características**:
- ✅ Factura **QH** = Factura de **Estimación**
- ✅ Viene de remisiones **QS**
- ✅ Una factura QH puede tener **múltiples QS**

---

### 🔄 ESCENARIO 3: Factura Cancelada y Refacturada

```
1. Se factura QH19447 (viene de QS4990)
    ↓
2. QH19447 se CANCELA (error, cambio, etc.)
    ↓
3. Se crea PROFORMA (documento intermedio)
    ↓
4. Se genera factura nueva QH19448 (refacturación)
   - Reemplaza a QH19447
   - Mantiene las mismas remisiones QS
```

**En el sistema**:
- QH19447: `ValorEstatus = 'Cancelada'`
- QH19448: `ValorEstatus = 'Timbrada'`
- Proforma: Conecta QH19447 → QH19448

---

### 🔄 ESCENARIO 4: Cadena de Refacturaciones Múltiples

```
Remisiones: QS5093 (entrega física)
    ↓
Factura 1: QH19448 → CANCELADA
    ↓ (refacturación)
Factura 2: QH19449 → CANCELADA
    ↓ (refacturación)
Factura 3: QH19450 → TIMBRADA ✓ (VIGENTE)
```

**En el query verías**:
- `IdFacturaOrigen = QH19448`
- `RutaCompleta = "QH19448->QH19449->QH19450"`
- `FacturaFinal = QH19450`
- `FacturaFinal_Estatus = 'Timbrada'` ✓
- `Remisiones QS = "QS5093"`

---

## 📊 COLUMNAS DEL QUERY EXPLICADAS

### **FACTURA ORIGINAL** (La que se canceló)
| Columna | Qué Significa |
|---------|---------------|
| `IdFacturaOrigen` | ID de la factura cancelada (ej: QH19447) |
| `FolioOrigen` | Folio (ej: "QH19447") |
| `EstatusFacturaOrigen` | Siempre "Cancelada" o "No Timbrada" |
| `TipoFacturaOrigen` | Si es QH, QS, o Directa |

### **REMISIONES QS** (Si la factura viene de remisiones)
| Columna | Qué Significa |
|---------|---------------|
| `remisionesQS` | Lista de QS (ej: "QS4990, QS4999") |
| `KilosQS` | Total de kilos remisionados |
| `ValorQS` | Valor de esos kilos |

### **REFACTURACIÓN**
| Columna | Qué Significa |
|---------|---------------|
| `NivelRefacturacion` | Cuántas veces se refacturó (1, 2, 3...) |
| `TipoRefactura` | "Ligada" o "Sin Ligar" |
| `CadenaRefacturaciones` | Ruta completa: "A->B->C" |

### **FACTURA FINAL** (La refacturación)
| Columna | Qué Significa |
|---------|---------------|
| `FacturaFinal_ID` | ID de la nueva factura |
| `FacturaFinal_Folio` | Folio nuevo (ej: QH19450) |
| `FacturaFinal_Estatus` | **Timbrada** ✓ / Cancelada / No Timbrada |
| `FacturaFinal_Tipo` | Si es QH, QS, o Directa |

### **ANÁLISIS**
| Columna | Qué Significa |
|---------|---------------|
| `EstadoFinal` | ¿Está vigente o sigue cancelada? |

---

## 🎯 CÓMO INTERPRETAR LOS RESULTADOS

### ✅ **Factura Vigente (Bueno)**
```
EstatusFacturaOrigen: Cancelada
FacturaFinal_Estatus: Timbrada ✓
EstadoFinal: "Refacturada y vigente ✓"
```
→ **Usar `FacturaFinal_ID`** (es la factura activa)

### ⚠️ **Cadena Incompleta (Necesita seguir refacturando)**
```
EstatusFacturaOrigen: Cancelada
FacturaFinal_Estatus: Cancelada
EstadoFinal: "Refacturada pero aún cancelada"
```
→ Buscar si hay un **nivel superior** (nivel 2, 3...)

### ❌ **Cancelada Sin Refacturar**
```
EstatusFacturaOrigen: Cancelada
No aparece en el query de refacturaciones
```
→ Factura perdida/cancelada definitivamente

---

## 💡 CASOS DE USO REALES

### **Caso 1: Encontrar factura vigente de una QH cancelada**

```sql
-- Buscar QH19447
WHERE FolioOrigen = 'QH19447'
ORDER BY Nivel DESC
LIMIT 1

-- Si FacturaFinal_Estatus = 'Timbrada':
--   → Usar FacturaFinal_ID (es la vigente)
```

### **Caso 2: Ver todas las refacturaciones de un proyecto**

```sql
WHERE ClaProyecto = 12345
ORDER BY FechaOrigen, Nivel
```

### **Caso 3: Facturas QH que vienen de QS específica**

```sql
WHERE remisionesQS LIKE '%QS4990%'
```

---

## 🎯 QUERY RECOMENDADO PARA TU CASO

**Archivo**: `Ingetek_COMPLETO_QS_QH_Refact.sql`

**Muestra**:
- ✅ Remisiones QS originales
- ✅ Facturas QH (estimación)
- ✅ Si fueron canceladas
- ✅ Cuál es la factura final vigente
- ✅ Toda la cadena de refacturaciones

---

**Ejecuta ese query y verás el ciclo completo: QS → QH → Refacturaciones** 🔄


