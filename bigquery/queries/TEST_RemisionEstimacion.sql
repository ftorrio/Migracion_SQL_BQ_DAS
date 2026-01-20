-- TEST: Verificar si hay datos de Remisión/Estimación
-- Ejecuta este query primero para ver si existen remisiones

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');

-- Tabla temporal para fabricación
CREATE TEMP TABLE ITK002FabricacionDet AS
SELECT
  a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
  b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs AS KgsPedidosFabricacion, 
  b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs AS KgsSurtidosFabricacion, 
  CAST(a.FechaCaptura AS TIMESTAMP) AS FechaCaptura, 
  CAST(a.fechaBaseFabricacion AS TIMESTAMP) AS fechaBaseFabricacion, 
  CAST(a.FechaPromesaOriginal AS TIMESTAMP) AS FechaPromesaOriginal, 
  CAST(a.FechaPromesaActual AS TIMESTAMP) AS FechaPromesaActual, 
  CAST(a.FechaNecesitaCliente AS TIMESTAMP) AS FechaNecesitaCliente,
  a.ClaPedidoCliente, CAST(a.FechaPedidoCliente AS TIMESTAMP) AS FechaPedidoCliente, 
  b.ClaArticulo, b.NumeroRenglon, b.PrecioLista, a.claConsignado, 
  b.ClaListaPrecio, b.PrecioEntrega
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b 
  ON b.idFabricacion = a.idFabricacion
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c 
  ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d 
  ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo;

-- Ver si hay datos de Remisión/Estimación
SELECT 
  'Total Remisiones/Estimaciones' as tipo,
  COUNT(DISTINCT est.IdPlanCargaRemisionEstimacion) as total_remisiones,
  COUNT(DISTINCT mov.idfactura) as total_facturas_remision,
  COUNT(DISTINCT fact.idfactura) as total_facturas_finales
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
  AND fabdet.NumeroRenglon = movdet.IdFabricacionDet;


