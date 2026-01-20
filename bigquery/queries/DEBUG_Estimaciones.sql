-- ==================================================================================
-- DEBUG: Verificar si hay remisiones/estimaciones en el rango de fechas
-- ==================================================================================

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');

SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- 1. Ver si hay datos en OpeSch_OpeTraPlanCargaRemisionEstimacion
SELECT 
  '1. Total en OpeTraPlanCargaRemisionEstimacion' as paso,
  COUNT(*) as total_registros
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion`;

-- 2. Ver si hay movimientos de entrada/salida relacionados
SELECT 
  '2. Total en OpeTraMovEntSal' as paso,
  COUNT(*) as total_registros,
  COUNT(DISTINCT idFactura) as facturas_distintas
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal`
WHERE clamotivoEntrada = 1;

-- 3. Ver si hay detalle de facturas relacionadas
SELECT 
  '3. Facturas asociadas a remisiones' as paso,
  COUNT(DISTINCT pro.idfacturanueva) as total_facturas
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
  ON est.claubicacionventa = mov.claubicacion 
  AND est.idviajeventa = mov.idviaje 
  AND clamotivoEntrada = 1
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
  ON mov.idmoventsal = movdet.idmoventsal 
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
  ON det.remisionalfanumerico = mov.idfacturaalfanumerico 
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
  ON det.folioproforma = pro.idproforma;

-- 4. Ver muestra de datos (primeras 10 filas)
SELECT 
  '4. Muestra de remisiones' as paso,
  est.idviajeVenta,
  est.IdViajeEstimacion,
  mov.idfacturaalfanumerico as remision,
  pro.idfacturanueva as factura_final
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
  ON est.claubicacionventa = mov.claubicacion 
  AND est.idviajeventa = mov.idviaje 
  AND clamotivoEntrada = 1
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
  ON mov.idmoventsal = movdet.idmoventsal 
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
  ON det.remisionalfanumerico = mov.idfacturaalfanumerico 
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
  ON det.folioproforma = pro.idproforma
WHERE pro.idfacturanueva IS NOT NULL
LIMIT 10;

