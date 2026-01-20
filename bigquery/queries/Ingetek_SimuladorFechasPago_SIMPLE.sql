-- ==================================================================================
-- QUERY SIMPLE - Solo facturas únicas (1 fila por factura)
-- Incluye Directas + Estimación - Total esperado: ~82,000 registros
-- ==================================================================================

-- PARÁMETROS
DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- ============================================================================
-- RESULTADO: FACTURAS ÚNICAS
-- ============================================================================
WITH 
-- Identificar cuáles facturas son de estimación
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
),

-- Todas las facturas con su tipo
TodasFacturas AS (
  SELECT
    CAST(f.fechaFactura AS TIMESTAMP) AS fechaFactura,
    f.idfacturaalfanumerico,
    f.idFactura,
    f.cscCfdi as csc,
    f.claformaPago,
    fp.NombreFormaPago,
    f.DiasPlazoNormal,
    CAST(f.fechavenceNormal AS TIMESTAMP) AS fechavenceNormal,
    f.diasPlazoConf,
    CAST(f.FechaVenceConf AS TIMESTAMP) AS FechaVenceConf,
    f.kilosSurtidos,
    f.impFactura,
    f.ClaMoneda,
    cte.claClienteUnico,
    cte.nombreRazonSocial,
    cta.claclienteCuenta,
    cta.nomclienteCuenta,
    f.ClaUbicacion,
    ubi.NombreUbicacion,
    f.claConsignado,
    cons.nombreconsignado,
    f.idviaje,
    f.EsRetieneIva,
    -- Determinar el tipo basado en si está en IDsFacturasEstimacion
    CASE 
      WHEN ids.idfactura IS NOT NULL THEN '2-Factura Estimación'
      ELSE '1-Factura Directa'
    END AS Tipo,
    ubi.claEmpresa,
    f.IdFabricacion,
    f.claPais,
    f.ImpSubTotal, f.ImpDescto, f.ImpCargoFlete, f.ImpCargoFinanciero, 
    f.ImpDppp, f.ImpSubTotal2, f.ImpIva, f.ImpTotalMn, f.ImpTotalDlls, 
    f.TipoCambio, f.TipoCambioConvenido, f.PctIva,
    f.InteresMoratorio, f.DescontarDppp, f.ImpBaseComision, 
    f.ImpSugeComision, f.ImpDesctoConf, f.PctDesctoPpp, f.ImpDescuentoEspecial
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
  LEFT JOIN IDsFacturasEstimacion ids ON ids.idfactura = f.idFactura
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cta 
    ON cta.claClienteCuenta = f.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cte 
    ON cte.claclienteUnico = cta.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi 
    ON ubi.claubicacion = f.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` cons 
    ON cons.claconsignado = f.ClaConsignado
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` fp 
    ON fp.claFormaPago = f.claFormaPago
  WHERE CAST(f.fechaFactura AS TIMESTAMP) >= fechaIni
    AND CAST(f.fechaFactura AS TIMESTAMP) < fechaFin
    AND ubi.claEmpresa IN (52, 59)
)

-- RESULTADO: 1 fila por factura
SELECT * FROM TodasFacturas
ORDER BY Tipo, idFactura;

-- Para ver totales (descomentar):
-- SELECT Tipo, COUNT(*) as total_facturas, SUM(impFactura) as total_importe
-- FROM TodasFacturas
-- GROUP BY Tipo;


