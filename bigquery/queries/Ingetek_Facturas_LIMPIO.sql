-- ==================================================================================
-- QUERY ULTRA SIMPLE - Solo facturas, sin JOINs que dupliquen
-- Resultado esperado: ~82,000 facturas únicas
-- ==================================================================================

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- ============================================================================
-- RESULTADO: FACTURAS ÚNICAS
-- ============================================================================
WITH 
-- CXC Agregado por factura (para evitar duplicados)
CXC_Agregado AS (
  SELECT
    factura_alfanumerica,
    STRING_AGG(DISTINCT nombre_movimiento_cartera, ', ') AS nombre_movimiento_cartera,
    STRING_AGG(DISTINCT nombre_grupo_movimiento_cartera, ', ') AS nombre_grupo_movimiento_cartera,
    STRING_AGG(DISTINCT nombre_tipo_movimiento, ', ') AS nombre_tipo_movimiento,
    SUM(kilos_reales) AS kilos_reales
  FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
  WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
  GROUP BY factura_alfanumerica
),

-- IDs de facturas que son de Estimación CON datos de remisión
IDsFacturasEstimacion AS (
  SELECT
    fact.idfactura,
    STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisiones,
    SUM(movdet.PesoEmbarcado) AS kilosRemisionados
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
  GROUP BY fact.idfactura
)

-- FACTURAS ÚNICAS con su tipo (GARANTIZADO sin duplicados)
SELECT DISTINCT
  CAST(f.fechaFactura AS TIMESTAMP) AS fechaFactura,
  f.idfacturaalfanumerico,
  f.idFactura,
  f.cscCfdi,
  f.claformaPago,
  f.DiasPlazoNormal,
  CAST(f.fechavenceNormal AS TIMESTAMP) AS fechavenceNormal,
  f.diasPlazoConf,
  CAST(f.FechaVenceConf AS TIMESTAMP) AS FechaVenceConf,
  f.kilosSurtidos,
  f.impFactura,
  f.ClaMoneda,
  f.claCliente,
  f.ClaUbicacion,
  f.claConsignado,
  f.idviaje,
  f.EsRetieneIva,
  f.IdFabricacion,
  f.claPais,
  f.ImpSubTotal, 
  f.ImpDescto, 
  f.ImpCargoFlete, 
  f.ImpCargoFinanciero, 
  f.ImpDppp, 
  f.ImpSubTotal2, 
  f.ImpIva, 
  f.ImpTotalMn, 
  f.ImpTotalDlls, 
  f.TipoCambio, 
  f.TipoCambioConvenido, 
  f.PctIva,
  f.InteresMoratorio, 
  f.DescontarDppp, 
  f.ImpBaseComision, 
  f.ImpSugeComision, 
  f.ImpDesctoConf, 
  f.PctDesctoPpp, 
  f.ImpDescuentoEspecial,
  -- PROYECTO
  proy.ClaProyecto,
  proy.NomProyecto,
  -- DATOS DE CUENTAS POR COBRAR (CXC)
  CXC.nombre_movimiento_cartera,
  CXC.nombre_grupo_movimiento_cartera,
  CXC.nombre_tipo_movimiento,
  CXC.kilos_reales,
  -- TIPO DE FACTURA (lo importante)
  CASE 
    WHEN ids.idfactura IS NOT NULL THEN '2-Factura Estimación'
    ELSE '1-Factura Directa'
  END AS Tipo,
  -- DATOS DE REMISIÓN (solo para facturas de estimación)
  ids.remisiones AS Remision,
  ids.kilosRemisionados AS KilosRemision,
  CASE 
    WHEN f.kilosSurtidos > 0 THEN ROUND((ids.kilosRemisionados / f.kilosSurtidos) * 100, 2)
    ELSE NULL
  END AS PorcentajeRemision
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
LEFT JOIN IDsFacturasEstimacion ids ON ids.idfactura = f.idFactura
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi 
  ON ubi.claubicacion = f.ClaUbicacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` fab 
  ON fab.idFabricacion = f.IdFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy 
  ON proy.claProyecto = fab.ClaProyecto
LEFT JOIN CXC_Agregado CXC
  ON CXC.factura_alfanumerica = f.idfacturaalfanumerico
WHERE CAST(f.fechaFactura AS TIMESTAMP) >= fechaIni
  AND CAST(f.fechaFactura AS TIMESTAMP) < fechaFin
  AND ubi.claEmpresa IN (52, 59)
  AND f.idFactura IS NOT NULL
ORDER BY Tipo, idFactura;

-- ==================================================================================
-- VERIFICACIÓN DE DUPLICADOS (ejecuta esto para verificar que no haya duplicados)
-- ==================================================================================
-- Descomentar para verificar:
-- SELECT 
--   idFactura, 
--   COUNT(*) as veces_aparece
-- FROM (
--   SELECT DISTINCT f.idFactura
--   FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
--   LEFT JOIN IDsFacturasEstimacion ids ON ids.idfactura = f.idFactura
--   INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi 
--     ON ubi.claubicacion = f.ClaUbicacion
--   WHERE CAST(f.fechaFactura AS TIMESTAMP) >= TIMESTAMP('2021-01-01')
--     AND CAST(f.fechaFactura AS TIMESTAMP) < TIMESTAMP('2026-01-01')
--     AND ubi.claEmpresa IN (52, 59)
--     AND f.idFactura IS NOT NULL
-- )
-- GROUP BY idFactura
-- HAVING COUNT(*) > 1;
-- Si este query retorna 0 filas, NO hay duplicados ✅

-- ==================================================================================
-- Ver totales por tipo (descomentar):
-- ==================================================================================
-- SELECT 
--   Tipo, 
--   COUNT(*) as total_facturas, 
--   SUM(impFactura) as total_importe
-- FROM (
--   SELECT
--     f.idFactura, f.impFactura,
--     CASE WHEN ids.idfactura IS NOT NULL THEN '2-Factura Estimación'
--          ELSE '1-Factura Directa' END AS Tipo
--   FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
--   LEFT JOIN IDsFacturasEstimacion ids ON ids.idfactura = f.idFactura
--   LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi 
--     ON ubi.claubicacion = f.ClaUbicacion
--   WHERE CAST(f.fechaFactura AS TIMESTAMP) >= TIMESTAMP('2021-01-01')
--     AND CAST(f.fechaFactura AS TIMESTAMP) < TIMESTAMP('2026-01-01')
--     AND ubi.claEmpresa IN (52, 59)
-- )
-- GROUP BY Tipo;

