-- Verificar si las remisiones se están cargando en el query principal

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- Crear tabla temporal de fabricación (igual que en el query principal)
CREATE TEMP TABLE ITK002FabricacionDet AS
SELECT
  a.idFabricacion, b.NumeroRenglon, b.ClaArticulo,
  b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs AS KgsPedidosFabricacion,
  b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs AS KgsSurtidosFabricacion,
  a.claCliente, a.ClaProyecto, b.PrecioEntrega, a.ClaPedidoCliente,
  CAST(a.FechaPedidoCliente AS TIMESTAMP) AS FechaPedidoCliente
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b ON b.idFabricacion = a.idFabricacion
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo;

-- Ahora verificar el query de remisiones
SELECT 
  'Remisiones con facturas' as tipo,
  COUNT(*) as total_registros,
  COUNT(DISTINCT fact.idfactura) as facturas_distintas
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
  ON est.claubicacionventa = mov.claubicacion 
  AND est.idviajeventa = mov.idviaje 
  AND clamotivoEntrada = 1
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
  ON mov.idmoventsal = movdet.idmoventsal 
  AND mov.claubicacion = movdet.claubicacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
  ON det.remisionalfanumerico = mov.idfacturaalfanumerico 
  AND det.ClaArticulo = movdet.ClaArticulo
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
  ON det.folioproforma = pro.idproforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
  ON pro.idfacturanueva = fact.idfactura
LEFT JOIN ITK002FabricacionDet fabDet 
  ON fabDet.IdFabricacion = movdet.IdFabricacion 
  AND fabdet.NumeroRenglon = movdet.IdFabricacionDet
WHERE fact.idfactura IS NOT NULL;

-- Muestra de facturas que deberían aparecer como estimación
SELECT 
  'Facturas de estimación' as tipo,
  fact.idfactura,
  fact.idfacturaalfanumerico,
  mov.idfacturaalfanumerico as remision,
  CAST(fact.fechaFactura AS TIMESTAMP) as fechaFactura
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
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
  ON pro.idfacturanueva = fact.idfactura
WHERE fact.idfactura IS NOT NULL
  AND CAST(fact.fechaFactura AS TIMESTAMP) >= TIMESTAMP('2021-01-01')
  AND CAST(fact.fechaFactura AS TIMESTAMP) < TIMESTAMP('2026-01-01')
LIMIT 20;


