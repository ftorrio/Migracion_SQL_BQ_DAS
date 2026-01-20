-- Histórico LIGERO: usa tabla de enlaces (old -> new) para cadenas de refacturación
-- Mucho menos JOINs: única evaluación de estatus final y datos de factura final

DECLARE start_date DATE DEFAULT DATE_SUB(CURRENT_DATE(), INTERVAL 24 MONTH);

-- 1) Proforma: facturas en proforma (para cancelar)
CREATE TEMP TABLE FacturasEnProforma AS
SELECT DISTINCT t0.idfactura, t0.idfacturaAlfanumerico
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` t0
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` t1 ON t0.idfactura = t1.IdReferencia
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` t2 ON t2.IdGrupoProforma = t1.IdGrupoProforma AND t2.ClaEstatusEvento = 5
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi ON ubi.claubicacion = t0.ClaUbicacion
WHERE ubi.claEmpresa = 59;

INSERT INTO FacturasEnProforma
SELECT DISTINCT t0.idfactura, t0.idfacturaAlfanumerico
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` t0
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProformaDet` t1 ON t0.idfactura = t1.IdReferencia AND t1.clatiporeferencia = 1
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` t2 ON t2.IdGrupoProforma = t1.IdGrupoProforma AND t2.ClaEstatusEvento = 5
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi ON ubi.claubicacion = t0.ClaUbicacion
WHERE ubi.claEmpresa = 59;

-- 2) Origen: facturas canceladas/no timbradas a partir de start_date
CREATE TEMP TABLE FactEmbCanceladas AS
SELECT DISTINCT
  f.idfactura AS IdFactura,
  f.idfacturaAlfanumerico AS idfacturaAlfanumerico,
  CASE WHEN fep.idfactura IS NOT NULL THEN 'Cancelada'
       WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada'
       WHEN SF.ioestatus IN (1) THEN 'Timbrada' ELSE 'No Timbrada' END AS valorEstatus
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF ON f.idfacturaAlfanumerico = SF.FolioErp
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
LEFT JOIN FacturasEnProforma fep ON f.idfactura = fep.idfactura
WHERE (SFC.SatEstatus IS NOT NULL OR SF.ioestatus != 1 OR SF.ioestatus IS NULL OR fep.idfactura IS NOT NULL)
  AND f.idfactura IS NOT NULL
  AND DATE(f.fechaFactura) >= start_date;

-- 3) Enlaces (solo relación factura_anterior -> factura_nueva), ya filtrado por gp autorizado
CREATE TEMP TABLE Links AS
SELECT DISTINCT pd.IdReferencia AS fact_old_id, pro.IdFacturaNueva AS fact_new_id
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd
JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` gp ON pd.IdGrupoProforma = gp.IdGrupoProforma
JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON pd.IdProforma = pro.IdProforma
WHERE gp.ClaTipoGrupoProforma = 1 AND gp.ClaEstatusEvento = 5;

-- 4) Cadenas de hasta 20 niveles (solo con la tabla Links, mucho más ligera)
CREATE TEMP TABLE Cadenas AS
SELECT
  f1.IdFactura AS Fact1_ID,
  l1.fact_new_id AS Fact2_ID,
  l2.fact_new_id AS Fact3_ID,
  l3.fact_new_id AS Fact4_ID,
  l4.fact_new_id AS Fact5_ID,
  l5.fact_new_id AS Fact6_ID,
  l6.fact_new_id AS Fact7_ID,
  l7.fact_new_id AS Fact8_ID,
  l8.fact_new_id AS Fact9_ID,
  l9.fact_new_id AS Fact10_ID,
  l10.fact_new_id AS Fact11_ID,
  l11.fact_new_id AS Fact12_ID,
  l12.fact_new_id AS Fact13_ID,
  l13.fact_new_id AS Fact14_ID,
  l14.fact_new_id AS Fact15_ID,
  l15.fact_new_id AS Fact16_ID,
  l16.fact_new_id AS Fact17_ID,
  l17.fact_new_id AS Fact18_ID,
  l18.fact_new_id AS Fact19_ID,
  l19.fact_new_id AS Fact20_ID,
  l20.fact_new_id AS Fact21_ID
FROM FactEmbCanceladas f1
LEFT JOIN Links l1  ON f1.IdFactura = l1.fact_old_id
LEFT JOIN Links l2  ON l1.fact_new_id = l2.fact_old_id
LEFT JOIN Links l3  ON l2.fact_new_id = l3.fact_old_id
LEFT JOIN Links l4  ON l3.fact_new_id = l4.fact_old_id
LEFT JOIN Links l5  ON l4.fact_new_id = l5.fact_old_id
LEFT JOIN Links l6  ON l5.fact_new_id = l6.fact_old_id
LEFT JOIN Links l7  ON l6.fact_new_id = l7.fact_old_id
LEFT JOIN Links l8  ON l7.fact_new_id = l8.fact_old_id
LEFT JOIN Links l9  ON l8.fact_new_id = l9.fact_old_id
LEFT JOIN Links l10 ON l9.fact_new_id = l10.fact_old_id
LEFT JOIN Links l11 ON l10.fact_new_id = l11.fact_old_id
LEFT JOIN Links l12 ON l11.fact_new_id = l12.fact_old_id
LEFT JOIN Links l13 ON l12.fact_new_id = l13.fact_old_id
LEFT JOIN Links l14 ON l13.fact_new_id = l14.fact_old_id
LEFT JOIN Links l15 ON l14.fact_new_id = l15.fact_old_id
LEFT JOIN Links l16 ON l15.fact_new_id = l16.fact_old_id
LEFT JOIN Links l17 ON l16.fact_new_id = l17.fact_old_id
LEFT JOIN Links l18 ON l17.fact_new_id = l18.fact_old_id
LEFT JOIN Links l19 ON l18.fact_new_id = l19.fact_old_id
LEFT JOIN Links l20 ON l19.fact_new_id = l20.fact_old_id;

-- 5) Factura final por origen
CREATE TEMP TABLE Finales AS
SELECT
  f1.IdFactura AS Fact1_ID,
  COALESCE(c.Fact21_ID, c.Fact20_ID, c.Fact19_ID, c.Fact18_ID, c.Fact17_ID, c.Fact16_ID, c.Fact15_ID, c.Fact14_ID,
           c.Fact13_ID, c.Fact12_ID, c.Fact11_ID, c.Fact10_ID, c.Fact9_ID, c.Fact8_ID, c.Fact7_ID, c.Fact6_ID,
           c.Fact5_ID, c.Fact4_ID, c.Fact3_ID, c.Fact2_ID) AS FactFinal_ID
FROM FactEmbCanceladas f1
LEFT JOIN Cadenas c ON f1.IdFactura = c.Fact1_ID;

-- 6) Escribe tabla final (reemplaza)
CREATE OR REPLACE TABLE `deasol-prj-sandbox.status_03_gold_layer_comercial.refacturas`
PARTITION BY DATE(FechaFacturaFinal)
CLUSTER BY IdFacturaOrigen, FacturaFinal AS
SELECT DISTINCT
  f1.IdFactura AS IdFacturaOrigen,
  f1.idfacturaAlfanumerico AS FolioOrigen,
  f1.valorEstatus AS EstatusOrigen,
  CAST(fct1.fechaFactura AS TIMESTAMP) AS FechaOrigen,
  fct1.kilosSurtidos AS KilosOrigen,
  fct1.impFactura AS ImporteOrigen,
  CASE WHEN qs1.idfactura IS NOT NULL THEN '2-Factura Estimación (QH)' ELSE '1-Factura Directa' END AS TipoOrigen,
  qs1.remisionesQS AS RemisionesOrigen,
  qs1.kilosQS AS KilosRemisionOrigen,
  -- Veces refacturado
  CASE 
    WHEN fin.FactFinal_ID IS NULL THEN NULL
    WHEN c.Fact21_ID IS NOT NULL THEN 20 WHEN c.Fact20_ID IS NOT NULL THEN 19 WHEN c.Fact19_ID IS NOT NULL THEN 18 WHEN c.Fact18_ID IS NOT NULL THEN 17
    WHEN c.Fact17_ID IS NOT NULL THEN 16 WHEN c.Fact16_ID IS NOT NULL THEN 15 WHEN c.Fact15_ID IS NOT NULL THEN 14 WHEN c.Fact14_ID IS NOT NULL THEN 13
    WHEN c.Fact13_ID IS NOT NULL THEN 12 WHEN c.Fact12_ID IS NOT NULL THEN 11 WHEN c.Fact11_ID IS NOT NULL THEN 10 WHEN c.Fact10_ID IS NOT NULL THEN 9
    WHEN c.Fact9_ID IS NOT NULL THEN 8 WHEN c.Fact8_ID IS NOT NULL THEN 7 WHEN c.Fact7_ID IS NOT NULL THEN 6 WHEN c.Fact6_ID IS NOT NULL THEN 5
    WHEN c.Fact5_ID IS NOT NULL THEN 4 WHEN c.Fact4_ID IS NOT NULL THEN 3 WHEN c.Fact3_ID IS NOT NULL THEN 2 WHEN c.Fact2_ID IS NOT NULL THEN 1 ELSE NULL END AS VecesRefacturado,
  -- Cadena (hasta 10/20 según aplique)
  CASE 
    WHEN c.Fact10_ID IS NOT NULL THEN f1.idfacturaAlfanumerico || ' → ' || (SELECT STRING_AGG(CAST(fid AS STRING), ' → ') FROM UNNEST([c.Fact2_ID,c.Fact3_ID,c.Fact4_ID,c.Fact5_ID,c.Fact6_ID,c.Fact7_ID,c.Fact8_ID,c.Fact9_ID,c.Fact10_ID]) fid)
    WHEN c.Fact5_ID  IS NOT NULL THEN f1.idfacturaAlfanumerico || ' → ' || (SELECT STRING_AGG(CAST(fid AS STRING), ' → ') FROM UNNEST([c.Fact2_ID,c.Fact3_ID,c.Fact4_ID,c.Fact5_ID]) fid)
    WHEN c.Fact4_ID  IS NOT NULL THEN f1.idfacturaAlfanumerico || ' → ' || (SELECT STRING_AGG(CAST(fid AS STRING), ' → ') FROM UNNEST([c.Fact2_ID,c.Fact3_ID,c.Fact4_ID]) fid)
    WHEN c.Fact3_ID  IS NOT NULL THEN f1.idfacturaAlfanumerico || ' → ' || (SELECT STRING_AGG(CAST(fid AS STRING), ' → ') FROM UNNEST([c.Fact2_ID,c.Fact3_ID]) fid)
    WHEN c.Fact2_ID  IS NOT NULL THEN f1.idfacturaAlfanumerico || ' → ' || CAST(c.Fact2_ID AS STRING)
    ELSE NULL END AS CadenaRefacturaciones,
  -- Factura final y datos
  ffin.idfacturaAlfanumerico AS FacturaFinal,
  CASE WHEN ffinal_en_proforma.idfactura IS NOT NULL THEN 'Cancelada'
       WHEN SFCF.SatEstatus IS NOT NULL THEN 'Cancelada'
       WHEN SFF.ioestatus IN (1) THEN 'Timbrada' ELSE 'No Timbrada' END AS EstatusFacturaFinal,
  CAST(ffin.fechaFactura AS TIMESTAMP) AS FechaFacturaFinal,
  ffin.kilosSurtidos AS KilosFacturaFinal,
  ffin.impFactura AS ImporteFacturaFinal,
  CASE WHEN qsf.idfactura IS NOT NULL THEN '2-Factura Estimación (QH)' ELSE '1-Factura Directa' END AS TipoFacturaFinal,
  qsf.remisionesQS AS RemisionesFacturaFinal,
  qsf.kilosQS AS KilosRemisionFacturaFinal,
  -- Proyecto y cliente
  proy.ClaProyecto,
  proy.NomProyecto,
  cu.nombreRazonSocial,
  -- CXC
  cxc.kilos_reales AS Kilos_CXC,
  cxc.nombre_movimiento_cartera,
  -- EstadoFinal amigable
  CASE WHEN (CASE WHEN ffinal_en_proforma.idfactura IS NOT NULL THEN 'Cancelada' WHEN SFCF.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SFF.ioestatus IN (1) THEN 'Timbrada' ELSE 'No Timbrada' END) = 'Timbrada' THEN 'Vigente ✓'
       WHEN (CASE WHEN ffinal_en_proforma.idfactura IS NOT NULL THEN 'Cancelada' WHEN SFCF.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SFF.ioestatus IN (1) THEN 'Timbrada' ELSE 'No Timbrada' END) = 'Cancelada' THEN 'Cancelada (puede haber nivel 21+)'
       ELSE 'No Timbrada' END AS EstadoFinal
FROM FactEmbCanceladas f1
LEFT JOIN Cadenas c ON c.Fact1_ID = f1.IdFactura
LEFT JOIN Finales fin ON fin.Fact1_ID = f1.IdFactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fct1 ON fct1.idfactura = f1.IdFactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` ffin ON ffin.idfactura = fin.FactFinal_ID
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SFF ON ffin.idfacturaAlfanumerico = SFF.FolioErp
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFCF ON SFF.Csc = SFCF.csc AND SFCF.ioestatus = 3
LEFT JOIN FacturasEnProforma ffinal_en_proforma ON ffinal_en_proforma.idfactura = fin.FactFinal_ID
-- QS origen
LEFT JOIN (
  SELECT fact.idfactura, STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS, SUM(movdet.PesoEmbarcado) AS kilosQS
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet ON mov.idmoventsal = movdet.idmoventsal
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det ON det.remisionalfanumerico = mov.idfacturaalfanumerico
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON det.folioproforma = pro.idproforma
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact ON pro.idfacturanueva = fact.idfactura
  WHERE fact.idfactura IS NOT NULL AND DATE(fact.fechaFactura) >= start_date
  GROUP BY fact.idfactura
) qs1 ON qs1.idfactura = f1.IdFactura
-- QS final
LEFT JOIN (
  SELECT fact.idfactura, STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS, SUM(movdet.PesoEmbarcado) AS kilosQS
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet ON mov.idmoventsal = movdet.idmoventsal
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det ON det.remisionalfanumerico = mov.idfacturaalfanumerico
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON det.folioproforma = pro.idproforma
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact ON pro.idfacturanueva = fact.idfactura
  WHERE fact.idfactura IS NOT NULL AND DATE(fact.fechaFactura) >= start_date
  GROUP BY fact.idfactura
) qsf ON qsf.idfactura = fin.FactFinal_ID
-- Proyecto y cliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` fab ON fab.idFabricacion = fct1.IdFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy ON proy.claProyecto = COALESCE(fab.ClaProyecto)
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc ON cc.claClienteCuenta = fct1.claCliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu ON cu.claclienteUnico = cc.claClienteUnico
-- CXC
LEFT JOIN (
  SELECT factura_alfanumerica, MAX(nombre_movimiento_cartera) AS nombre_movimiento_cartera, SUM(kilos_reales) AS kilos_reales
  FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
  WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
  GROUP BY factura_alfanumerica
) cxc ON cxc.factura_alfanumerica = ffin.idfacturaAlfanumerico;


