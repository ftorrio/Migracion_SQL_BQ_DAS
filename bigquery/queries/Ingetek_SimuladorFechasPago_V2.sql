-- ==================================================================================
-- QUERY COMPLETO - Ingetek SimuladorFechasPago FacturaEmbarque
-- VERSIÓN 2 - CORREGIDA - Incluye Directas + Estimación (~82k registros)
-- ==================================================================================

-- PARÁMETROS
DECLARE claempresa INT64 DEFAULT NULL;
DECLARE Cuc INT64 DEFAULT NULL;
DECLARE ClaCuenta INT64 DEFAULT NULL;
DECLARE claProyecto INT64 DEFAULT NULL;
DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');

-- Inicializar
IF fechaIni IS NULL THEN SET fechaIni = TIMESTAMP('1900-01-01'); END IF;
IF fechaFin IS NULL THEN SET fechaFin = TIMESTAMP('2026-01-01'); END IF;
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- ============================================================================
-- RESULTADO: TODAS LAS FACTURAS
-- ============================================================================
WITH 
-- CTE 1: Fabricaciones base
Fabricaciones AS (
  SELECT
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
    b.NumeroRenglon, b.ClaArticulo,
    b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs AS KgsPedidosFabricacion, 
    b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs AS KgsSurtidosFabricacion, 
    CAST(a.FechaCaptura AS TIMESTAMP) AS FechaCaptura,
    CAST(a.fechaBaseFabricacion AS TIMESTAMP) AS fechaBaseFabricacion,
    CAST(a.FechaPromesaOriginal AS TIMESTAMP) AS FechaPromesaOriginal,
    CAST(a.FechaPromesaActual AS TIMESTAMP) AS FechaPromesaActual,
    CAST(a.FechaNecesitaCliente AS TIMESTAMP) AS FechaNecesitaCliente,
    a.ClaPedidoCliente, 
    CAST(a.FechaPedidoCliente AS TIMESTAMP) AS FechaPedidoCliente,
    b.PrecioLista, a.claConsignado, b.ClaListaPrecio, b.PrecioEntrega,
    d.claveArticulo, d.nomArticulo, d.PesoTeoricoKgs, d.ClaFamilia
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b ON b.idFabricacion = a.idFabricacion
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo
),

-- CTE 2: IDs de Facturas de ESTIMACIÓN (identificar primero)
IDsFacturasEstimacion AS (
  SELECT DISTINCT
    fact.idfactura
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
    ON est.claubicacionventa = mov.claubicacion 
    AND est.idviajeventa = mov.idviaje 
    AND clamotivoEntrada = 1
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
    ON mov.idmoventsal = movdet.idmoventsal 
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
    ON det.remisionalfanumerico = mov.idfacturaalfanumerico 
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
    ON det.folioproforma = pro.idproforma
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
    ON pro.idfacturanueva = fact.idfactura
  WHERE fact.idfactura IS NOT NULL
    AND CAST(fact.fechaFactura AS TIMESTAMP) >= fechaIni
    AND CAST(fact.fechaFactura AS TIMESTAMP) < fechaFin
),

-- CTE 3: Facturas DIRECTAS (excluir las de estimación)
FacturasDirectas AS (
  SELECT DISTINCT
    CAST(b.fechaFactura AS TIMESTAMP) AS fechaFactura,
    b.idfacturaalfanumerico,
    b.idFactura,
    b.cscCfdi as csc,
    e.claClienteUnico,
    e.nombreRazonSocial,
    aa.claclienteCuenta,
    aa.nomclienteCuenta,
    IFNULL(g.ClaProyecto, fab.ClaProyecto) AS ClaProyecto,
    g.NomProyecto,
    b.kilosSurtidos,
    b.impFactura,
    b.ClaMoneda,
    c.NombreFormaPago,
    b.ClaUbicacion,
    j.NombreUbicacion,
    b.claConsignado,
    k.nombreconsignado,
    b.idviaje,
    '1-Factura Directa' AS Tipo,
    j.claEmpresa,
    fab.FechaPedidoCliente,
    fab.KgsPedidosFabricacion,
    fab.KgsSurtidosFabricacion
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa ON aa.claClienteCuenta = b.claCliente
  LEFT JOIN Fabricaciones fab ON fab.idFabricacion = b.idFabricacion
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c ON c.claFormaPago = b.claFormaPago
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e ON e.claclienteUnico = aa.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g ON g.claproyecto = fab.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j ON j.claubicacion = b.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k ON k.claconsignado = b.ClaConsignado
  WHERE IFNULL(Cuc,-1) IN (-1, aa.claClienteUnico)
    AND IFNULL(ClaCuenta,-1) IN (-1, aa.claClienteCuenta)
    AND CAST(b.fechafactura AS TIMESTAMP) >= fechaIni
    AND CAST(b.fechaFactura AS TIMESTAMP) < fechaFin
    AND b.idFactura NOT IN (SELECT idfactura FROM IDsFacturasEstimacion)
),

-- CTE 4: Facturas de ESTIMACIÓN
FacturasEstimacion AS (
  SELECT DISTINCT
    CAST(fact.fechaFactura AS TIMESTAMP) AS fechaFactura,
    fact.idfacturaalfanumerico,
    fact.idFactura,
    fact.cscCfdi as csc,
    e.claClienteUnico,
    e.nombreRazonSocial,
    aa.claclienteCuenta,
    aa.nomclienteCuenta,
    IFNULL(g.ClaProyecto, fab.ClaProyecto) AS ClaProyecto,
    g.NomProyecto,
    fact.kilosSurtidos,
    fact.impFactura,
    fact.ClaMoneda,
    c.NombreFormaPago,
    fact.ClaUbicacion,
    j.NombreUbicacion,
    fact.claConsignado,
    k.nombreconsignado,
    fact.idviaje,
    '2-Factura Estimación' AS Tipo,
    j.claEmpresa,
    fab.FechaPedidoCliente,
    fab.KgsPedidosFabricacion,
    fab.KgsSurtidosFabricacion
  FROM IDsFacturasEstimacion ids
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
    ON fact.idFactura = ids.idfactura
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa 
    ON aa.claClienteCuenta = fact.claCliente
  LEFT JOIN Fabricaciones fab 
    ON fab.idFabricacion = fact.idFabricacion
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c 
    ON c.claFormaPago = fact.claFormaPago
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e 
    ON e.claclienteUnico = aa.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g 
    ON g.claproyecto = fab.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j 
    ON j.claubicacion = fact.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k 
    ON k.claconsignado = fact.ClaConsignado
)

-- RESULTADO FINAL: UNION de ambas
SELECT * FROM FacturasDirectas
UNION ALL
SELECT * FROM FacturasEstimacion
ORDER BY Tipo, idFactura;

-- Para ver totales por tipo (descomentar):
-- SELECT Tipo, COUNT(*) as total_facturas, SUM(impFactura) as total_importe
-- FROM (SELECT * FROM FacturasDirectas UNION ALL SELECT * FROM FacturasEstimacion)
-- GROUP BY Tipo;


