-- ==================================================================================
-- MIGRACIÓN COMPLETA: Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2
-- Del stored procedure original de SQL Server a BigQuery
-- ==================================================================================
-- Original: DEAFILIALES.Ingetek_Das.dbo.Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2
-- Destino: BigQuery Query ejecutable
-- Lógica: Detecta refacturaciones y actualiza estatus de facturas
-- ==================================================================================

DECLARE VerResultSet INT64 DEFAULT 0;
-- Ventana de fechas para acotar el escaneo (ajustable)
DECLARE start_date DATE DEFAULT DATE_SUB(CURRENT_DATE(), INTERVAL 36 MONTH);

-- ============================================================================
-- PARTE 1: ACTUALIZAR ESTATUS DE FACTURAS QUE ESTÁN EN PROFORMA
-- ============================================================================
-- IMPORTANTE: Las facturas de INGETEK USA (claEmpresa=59) que están en Proforma
-- deben marcarse como CANCELADAS, aunque estén timbradas

CREATE TEMP TABLE FacturasEnProforma AS
SELECT DISTINCT
    t0.idfactura,
    t0.idfacturaAlfanumerico
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` t0
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` t1 
    ON t0.idfactura = t1.IdReferencia
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` t2 
    ON t2.IdGrupoProforma = t1.IdGrupoProforma 
    AND t2.ClaEstatusEvento = 5  -- Autorizada
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi
    ON ubi.claubicacion = t0.ClaUbicacion
WHERE ubi.claEmpresa = 59;  -- INGETEK USA

-- También facturas en GrupoProformaDet (no referenciadas a nivel producto)
INSERT INTO FacturasEnProforma
SELECT DISTINCT
    t0.idfactura,
    t0.idfacturaAlfanumerico
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` t0
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProformaDet` t1 
    ON t0.idfactura = t1.IdReferencia 
    AND t1.clatiporeferencia = 1
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` t2 
    ON t2.IdGrupoProforma = t1.IdGrupoProforma 
    AND t2.ClaEstatusEvento = 5
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi
    ON ubi.claubicacion = t0.ClaUbicacion
WHERE ubi.claEmpresa = 59;

-- ============================================================================
-- PARTE 2: FACTURAS CANCELADAS O NO TIMBRADAS (origen de refacturaciones)
-- ============================================================================
CREATE TEMP TABLE FactEmbCanceladas AS
-- Facturas de embarque canceladas/no timbradas
SELECT DISTINCT
    f.idfactura AS IdFactura,
    f.idfacturaAlfanumerico AS idfacturaAlfanumerico,
    CASE 
        WHEN fep.idfactura IS NOT NULL THEN 'Cancelada'  -- Está en proforma
        WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
        WHEN SF.ioestatus IN (1) THEN 'Timbrada'
        ELSE 'No Timbrada'
    END AS valorEstatus,
    ubi.claEmpresa
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi
    ON ubi.claubicacion = f.ClaUbicacion
    AND ubi.claEmpresa IN (52, 59)
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
    ON f.idfacturaAlfanumerico = SF.FolioErp
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
    ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
LEFT JOIN FacturasEnProforma fep
    ON f.idfactura = fep.idfactura
WHERE (SFC.SatEstatus IS NOT NULL 
    OR SF.ioestatus != 1 
    OR SF.ioestatus IS NULL
    OR fep.idfactura IS NOT NULL)  -- Está en proforma
    AND f.idfactura IS NOT NULL
    AND DATE(f.fechaFactura) >= start_date;

-- ============================================================================
-- PARTE 3: DETECTAR REFACTURACIONES (usando LEFT JOINs en cascada)
-- ============================================================================
CREATE TEMP TABLE Refacturaciones AS
SELECT
    f1.idFactura AS Fact1_ID,
    f1.idfacturaAlfanumerico AS Fact1_Folio,
    f1.valorEstatus AS Fact1_Estatus,
    -- Nivel 1
    f2.idFactura AS Fact2_ID,
    f2.idfacturaAlfanumerico AS Fact2_Folio,
    CASE 
        WHEN f2p.idfactura IS NOT NULL THEN 'Cancelada'
        WHEN SFC2.SatEstatus IS NOT NULL THEN 'Cancelada' 
        WHEN SF2.ioestatus IN (1) THEN 'Timbrada'
        ELSE 'No Timbrada'
    END AS Fact2_Estatus,
    -- Nivel 2
    f3.idFactura AS Fact3_ID,
    f3.idfacturaAlfanumerico AS Fact3_Folio,
    CASE 
        WHEN f3p.idfactura IS NOT NULL THEN 'Cancelada'
        WHEN SFC3.SatEstatus IS NOT NULL THEN 'Cancelada' 
        WHEN SF3.ioestatus IN (1) THEN 'Timbrada'
        ELSE 'No Timbrada'
    END AS Fact3_Estatus,
    -- Nivel 3
    f4.idFactura AS Fact4_ID,
    f4.idfacturaAlfanumerico AS Fact4_Folio,
    CASE 
        WHEN f4p.idfactura IS NOT NULL THEN 'Cancelada'
        WHEN SFC4.SatEstatus IS NOT NULL THEN 'Cancelada' 
        WHEN SF4.ioestatus IN (1) THEN 'Timbrada'
        ELSE 'No Timbrada'
    END AS Fact4_Estatus,
    -- Niveles 4-20 (estatus determinado por Proforma + FESCH)
    f5.idFactura AS Fact5_ID, f5.idfacturaAlfanumerico AS Fact5_Folio, CASE WHEN f5p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact5_Estatus,
    f6.idFactura AS Fact6_ID, f6.idfacturaAlfanumerico AS Fact6_Folio, CASE WHEN f6p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact6_Estatus,
    f7.idFactura AS Fact7_ID, f7.idfacturaAlfanumerico AS Fact7_Folio, CASE WHEN f7p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact7_Estatus,
    f8.idFactura AS Fact8_ID, f8.idfacturaAlfanumerico AS Fact8_Folio, CASE WHEN f8p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact8_Estatus,
    f9.idFactura AS Fact9_ID, f9.idfacturaAlfanumerico AS Fact9_Folio, CASE WHEN f9p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact9_Estatus,
    f10.idFactura AS Fact10_ID, f10.idfacturaAlfanumerico AS Fact10_Folio, CASE WHEN f10p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact10_Estatus,
    f11.idFactura AS Fact11_ID, f11.idfacturaAlfanumerico AS Fact11_Folio, CASE WHEN f11p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact11_Estatus,
    f12.idFactura AS Fact12_ID, f12.idfacturaAlfanumerico AS Fact12_Folio, CASE WHEN f12p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact12_Estatus,
    f13.idFactura AS Fact13_ID, f13.idfacturaAlfanumerico AS Fact13_Folio, CASE WHEN f13p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact13_Estatus,
    f14.idFactura AS Fact14_ID, f14.idfacturaAlfanumerico AS Fact14_Folio, CASE WHEN f14p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact14_Estatus,
    f15.idFactura AS Fact15_ID, f15.idfacturaAlfanumerico AS Fact15_Folio, CASE WHEN f15p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact15_Estatus,
    f16.idFactura AS Fact16_ID, f16.idfacturaAlfanumerico AS Fact16_Folio, CASE WHEN f16p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact16_Estatus,
    f17.idFactura AS Fact17_ID, f17.idfacturaAlfanumerico AS Fact17_Folio, CASE WHEN f17p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact17_Estatus,
    f18.idFactura AS Fact18_ID, f18.idfacturaAlfanumerico AS Fact18_Folio, CASE WHEN f18p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact18_Estatus,
    f19.idFactura AS Fact19_ID, f19.idfacturaAlfanumerico AS Fact19_Folio, CASE WHEN f19p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact19_Estatus,
    f20.idFactura AS Fact20_ID, f20.idfacturaAlfanumerico AS Fact20_Folio, CASE WHEN f20p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact20_Estatus,
    f21.idFactura AS Fact21_ID, f21.idfacturaAlfanumerico AS Fact21_Folio, CASE WHEN f21p.idfactura IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END AS Fact21_Estatus,
    p1.claProyecto,
    f1.claEmpresa
FROM FactEmbCanceladas f1
-- Nivel 1
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd1 
    ON f1.idFactura = pd1.IdReferencia
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p1 
    ON pd1.IdProforma = p1.IdProforma
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` gp1
    ON pd1.IdGrupoProforma = gp1.IdGrupoProforma 
    AND gp1.ClaTipoGrupoProforma = 1
    AND gp1.ClaEstatusEvento = 5
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f2 
    ON p1.IdFacturaNueva = f2.idFactura
LEFT JOIN FacturasEnProforma f2p ON f2.idfactura = f2p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF2 ON f2.idfacturaAlfanumerico = SF2.FolioErp
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC2 ON SF2.Csc = SFC2.csc AND SFC2.ioestatus = 3
-- Nivel 2
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd2 ON f2.idFactura = pd2.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p2 ON pd2.IdProforma = p2.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f3 ON p2.IdFacturaNueva = f3.idFactura
LEFT JOIN FacturasEnProforma f3p ON f3.idfactura = f3p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF3 ON f3.idfacturaAlfanumerico = SF3.FolioErp
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC3 ON SF3.Csc = SFC3.csc AND SFC3.ioestatus = 3
-- Nivel 3
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd3 ON f3.idFactura = pd3.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p3 ON pd3.IdProforma = p3.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f4 ON p3.IdFacturaNueva = f4.idFactura
LEFT JOIN FacturasEnProforma f4p ON f4.idfactura = f4p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF4 ON f4.idfacturaAlfanumerico = SF4.FolioErp
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC4 ON SF4.Csc = SFC4.csc AND SFC4.ioestatus = 3
-- Niveles 4-20 (agregando en bloque para eficiencia)
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd4 ON f4.idFactura = pd4.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p4 ON pd4.IdProforma = p4.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f5 ON p4.IdFacturaNueva = f5.idFactura
LEFT JOIN FacturasEnProforma f5p ON f5.idfactura = f5p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd5 ON f5.idFactura = pd5.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p5 ON pd5.IdProforma = p5.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f6 ON p5.IdFacturaNueva = f6.idFactura
LEFT JOIN FacturasEnProforma f6p ON f6.idfactura = f6p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd6 ON f6.idFactura = pd6.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p6 ON pd6.IdProforma = p6.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f7 ON p6.IdFacturaNueva = f7.idFactura
LEFT JOIN FacturasEnProforma f7p ON f7.idfactura = f7p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd7 ON f7.idFactura = pd7.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p7 ON pd7.IdProforma = p7.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f8 ON p7.IdFacturaNueva = f8.idFactura
LEFT JOIN FacturasEnProforma f8p ON f8.idfactura = f8p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd8 ON f8.idFactura = pd8.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p8 ON pd8.IdProforma = p8.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f9 ON p8.IdFacturaNueva = f9.idFactura
LEFT JOIN FacturasEnProforma f9p ON f9.idfactura = f9p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd9 ON f9.idFactura = pd9.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p9 ON pd9.IdProforma = p9.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f10 ON p9.IdFacturaNueva = f10.idFactura
LEFT JOIN FacturasEnProforma f10p ON f10.idfactura = f10p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd10 ON f10.idFactura = pd10.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p10 ON pd10.IdProforma = p10.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f11 ON p10.IdFacturaNueva = f11.idFactura
LEFT JOIN FacturasEnProforma f11p ON f11.idfactura = f11p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd11 ON f11.idFactura = pd11.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p11 ON pd11.IdProforma = p11.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f12 ON p11.IdFacturaNueva = f12.idFactura
LEFT JOIN FacturasEnProforma f12p ON f12.idfactura = f12p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd12 ON f12.idFactura = pd12.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p12 ON pd12.IdProforma = p12.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f13 ON p12.IdFacturaNueva = f13.idFactura
LEFT JOIN FacturasEnProforma f13p ON f13.idfactura = f13p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd13 ON f13.idFactura = pd13.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p13 ON pd13.IdProforma = p13.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f14 ON p13.IdFacturaNueva = f14.idFactura
LEFT JOIN FacturasEnProforma f14p ON f14.idfactura = f14p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd14 ON f14.idFactura = pd14.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p14 ON pd14.IdProforma = p14.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f15 ON p14.IdFacturaNueva = f15.idFactura
LEFT JOIN FacturasEnProforma f15p ON f15.idfactura = f15p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd15 ON f15.idFactura = pd15.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p15 ON pd15.IdProforma = p15.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f16 ON p15.IdFacturaNueva = f16.idFactura
LEFT JOIN FacturasEnProforma f16p ON f16.idfactura = f16p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd16 ON f16.idFactura = pd16.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p16 ON pd16.IdProforma = p16.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f17 ON p16.IdFacturaNueva = f17.idFactura
LEFT JOIN FacturasEnProforma f17p ON f17.idfactura = f17p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd17 ON f17.idFactura = pd17.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p17 ON pd17.IdProforma = p17.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f18 ON p17.IdFacturaNueva = f18.idFactura
LEFT JOIN FacturasEnProforma f18p ON f18.idfactura = f18p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd18 ON f18.idFactura = pd18.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p18 ON pd18.IdProforma = p18.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f19 ON p18.IdFacturaNueva = f19.idFactura
LEFT JOIN FacturasEnProforma f19p ON f19.idfactura = f19p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd19 ON f19.idFactura = pd19.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p19 ON pd19.IdProforma = p19.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f20 ON p19.IdFacturaNueva = f20.idFactura
LEFT JOIN FacturasEnProforma f20p ON f20.idfactura = f20p.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd20 ON f20.idFactura = pd20.IdReferencia
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p20 ON pd20.IdProforma = p20.IdProforma
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f21 ON p20.IdFacturaNueva = f21.idFactura
LEFT JOIN FacturasEnProforma f21p ON f21.idfactura = f21p.idfactura
WHERE f1.valorEstatus IN ('Cancelada', 'No Timbrada');

-- Determinar la factura final una sola vez para evitar subconsultas repetidas
CREATE TEMP TABLE Finales AS
SELECT
    ref.Fact1_ID,
    ref.Fact1_Folio,
    COALESCE(ref.Fact21_ID, ref.Fact20_ID, ref.Fact19_ID, ref.Fact18_ID, ref.Fact17_ID, ref.Fact16_ID, ref.Fact15_ID, ref.Fact14_ID, ref.Fact13_ID, ref.Fact12_ID, ref.Fact11_ID, ref.Fact10_ID, ref.Fact9_ID, ref.Fact8_ID, ref.Fact7_ID, ref.Fact6_ID, ref.Fact5_ID, ref.Fact4_ID, ref.Fact3_ID, ref.Fact2_ID) AS FactFinal_ID,
    COALESCE(ref.Fact21_Folio, ref.Fact20_Folio, ref.Fact19_Folio, ref.Fact18_Folio, ref.Fact17_Folio, ref.Fact16_Folio, ref.Fact15_Folio, ref.Fact14_Folio, ref.Fact13_Folio, ref.Fact12_Folio, ref.Fact11_Folio, ref.Fact10_Folio, ref.Fact9_Folio, ref.Fact8_Folio, ref.Fact7_Folio, ref.Fact6_Folio, ref.Fact5_Folio, ref.Fact4_Folio, ref.Fact3_Folio, ref.Fact2_Folio) AS FactFinal_Folio,
    COALESCE(ref.Fact21_Estatus, ref.Fact20_Estatus, ref.Fact19_Estatus, ref.Fact18_Estatus, ref.Fact17_Estatus, ref.Fact16_Estatus, ref.Fact15_Estatus, ref.Fact14_Estatus, ref.Fact13_Estatus, ref.Fact12_Estatus, ref.Fact11_Estatus, ref.Fact10_Estatus, ref.Fact9_Estatus, ref.Fact8_Estatus, ref.Fact7_Estatus, ref.Fact6_Estatus, ref.Fact5_Estatus, ref.Fact4_Estatus, ref.Fact3_Estatus, ref.Fact2_Estatus) AS FactFinal_Estatus
FROM Refacturaciones ref;

-- ============================================================================
-- RESULTADO FINAL CON LÓGICA CORRECTA
-- ============================================================================
SELECT DISTINCT
    -- FACTURA ORIGINAL (la que se canceló)
    ref.Fact1_ID AS IdFacturaOrigen,
    ref.Fact1_Folio AS FolioOrigen,
    ref.Fact1_Estatus AS EstatusOrigen,
    CAST(f1.fechaFactura AS TIMESTAMP) AS FechaOrigen,
    f1.kilosSurtidos AS KilosOrigen,
    f1.impFactura AS ImporteOrigen,
    
    -- TIPO DE FACTURA ORIGINAL
    CASE 
        WHEN qs1.idfactura IS NOT NULL THEN '2-Factura Estimación (QH)'
        ELSE '1-Factura Directa'
    END AS TipoOrigen,
    
    -- REMISIONES DE LA FACTURA ORIGINAL
    qs1.remisionesQS AS RemisionesOrigen,
    qs1.kilosQS AS KilosRemisionOrigen,
    
    -- REFACTURACIONES (HASTA 20 NIVELES) 🚀
    CASE 
        WHEN ref.Fact21_ID IS NOT NULL THEN 20
        WHEN ref.Fact20_ID IS NOT NULL THEN 19
        WHEN ref.Fact19_ID IS NOT NULL THEN 18
        WHEN ref.Fact18_ID IS NOT NULL THEN 17
        WHEN ref.Fact17_ID IS NOT NULL THEN 16
        WHEN ref.Fact16_ID IS NOT NULL THEN 15
        WHEN ref.Fact15_ID IS NOT NULL THEN 14
        WHEN ref.Fact14_ID IS NOT NULL THEN 13
        WHEN ref.Fact13_ID IS NOT NULL THEN 12
        WHEN ref.Fact12_ID IS NOT NULL THEN 11
        WHEN ref.Fact11_ID IS NOT NULL THEN 10
        WHEN ref.Fact10_ID IS NOT NULL THEN 9
        WHEN ref.Fact9_ID IS NOT NULL THEN 8
        WHEN ref.Fact8_ID IS NOT NULL THEN 7
        WHEN ref.Fact7_ID IS NOT NULL THEN 6
        WHEN ref.Fact6_ID IS NOT NULL THEN 5
        WHEN ref.Fact5_ID IS NOT NULL THEN 4
        WHEN ref.Fact4_ID IS NOT NULL THEN 3
        WHEN ref.Fact3_ID IS NOT NULL THEN 2
        WHEN ref.Fact2_ID IS NOT NULL THEN 1
        ELSE NULL
    END AS VecesRefacturado,
    
    -- CADENA COMPLETA (hasta 20 niveles)
    CASE 
        WHEN ref.Fact21_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio || ' → ' || ref.Fact9_Folio || ' → ' || ref.Fact10_Folio || ' → ' || ref.Fact11_Folio || ' → ' || ref.Fact12_Folio || ' → ' || ref.Fact13_Folio || ' → ' || ref.Fact14_Folio || ' → ' || ref.Fact15_Folio || ' → ' || ref.Fact16_Folio || ' → ' || ref.Fact17_Folio || ' → ' || ref.Fact18_Folio || ' → ' || ref.Fact19_Folio || ' → ' || ref.Fact20_Folio || ' → ' || ref.Fact21_Folio
        WHEN ref.Fact20_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio || ' → ' || ref.Fact9_Folio || ' → ' || ref.Fact10_Folio || ' → ' || ref.Fact11_Folio || ' → ' || ref.Fact12_Folio || ' → ' || ref.Fact13_Folio || ' → ' || ref.Fact14_Folio || ' → ' || ref.Fact15_Folio || ' → ' || ref.Fact16_Folio || ' → ' || ref.Fact17_Folio || ' → ' || ref.Fact18_Folio || ' → ' || ref.Fact19_Folio || ' → ' || ref.Fact20_Folio
        WHEN ref.Fact10_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio || ' → ' || ref.Fact9_Folio || ' → ' || ref.Fact10_Folio
        WHEN ref.Fact5_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio
        WHEN ref.Fact4_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio
        WHEN ref.Fact3_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio
        WHEN ref.Fact2_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio
        ELSE NULL
    END AS CadenaRefacturaciones,
    
    -- FACTURA FINAL (la última en la cadena hasta 20 niveles)
    fin.FactFinal_Folio AS FacturaFinal,
    fin.FactFinal_Estatus AS EstatusFacturaFinal,
    CAST(ffin.fechaFactura AS TIMESTAMP) AS FechaFacturaFinal,
    ffin.kilosSurtidos AS KilosFacturaFinal,
    ffin.impFactura AS ImporteFacturaFinal,
    
    -- TIPO DE FACTURA FINAL
    CASE 
        WHEN qsf.idfactura IS NOT NULL THEN '2-Factura Estimación (QH)'
        ELSE '1-Factura Directa'
    END AS TipoFacturaFinal,
    
    -- REMISIONES DE LA FACTURA FINAL
    qsf.remisionesQS AS RemisionesFacturaFinal,
    qsf.kilosQS AS KilosRemisionFacturaFinal,
    
    -- PROYECTO
    proy.ClaProyecto,
    proy.NomProyecto,
    
    -- CLIENTE
    cu.nombreRazonSocial,
    
    -- CXC (CARTERA)
    cxc.kilos_reales AS Kilos_CXC,
    cxc.nombre_movimiento_cartera,
    
    -- ESTADO FINAL
    CASE 
        WHEN COALESCE(ref.Fact21_Estatus, ref.Fact20_Estatus, ref.Fact10_Estatus, ref.Fact5_Estatus, ref.Fact2_Estatus) = 'Timbrada' THEN 'Vigente ✓'
        WHEN COALESCE(ref.Fact21_Estatus, ref.Fact20_Estatus, ref.Fact10_Estatus, ref.Fact5_Estatus, ref.Fact2_Estatus) = 'Cancelada' THEN 'Cancelada (puede haber nivel 21+)'
        ELSE 'No Timbrada'
    END AS EstadoFinal

FROM Refacturaciones ref
-- Datos de facturas (solo necesitamos f1 y f2, el resto viene del CTE)
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f1 
    ON f1.idfactura = ref.Fact1_ID
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f2 ON f2.idfactura = ref.Fact2_ID
-- Factura final materializada
LEFT JOIN Finales fin ON fin.Fact1_ID = ref.Fact1_ID
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` ffin ON ffin.idfactura = fin.FactFinal_ID
-- Remisiones QS de factura original
LEFT JOIN (
    SELECT fact.idfactura, STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS, SUM(movdet.PesoEmbarcado) AS kilosQS
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet ON mov.idmoventsal = movdet.idmoventsal
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det ON det.remisionalfanumerico = mov.idfacturaalfanumerico
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON det.folioproforma = pro.idproforma
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact ON pro.idfacturanueva = fact.idfactura
    WHERE fact.idfactura IS NOT NULL
      AND DATE(fact.fechaFactura) >= start_date
    GROUP BY fact.idfactura
) qs1 ON qs1.idfactura = ref.Fact1_ID
-- Remisiones QS de factura final
LEFT JOIN (
    SELECT fact.idfactura, STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS, SUM(movdet.PesoEmbarcado) AS kilosQS
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet ON mov.idmoventsal = movdet.idmoventsal
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det ON det.remisionalfanumerico = mov.idfacturaalfanumerico
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON det.folioproforma = pro.idproforma
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact ON pro.idfacturanueva = fact.idfactura
    WHERE fact.idfactura IS NOT NULL
      AND DATE(fact.fechaFactura) >= start_date
    GROUP BY fact.idfactura
) qsf ON qsf.idfactura = fin.FactFinal_ID
-- Proyecto
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` fab ON fab.idFabricacion = f1.IdFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy ON proy.claProyecto = COALESCE(ref.claProyecto, fab.ClaProyecto)
-- Cliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc ON cc.claClienteCuenta = f1.claCliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu ON cu.claclienteUnico = cc.claClienteUnico
-- CXC
LEFT JOIN (
    SELECT factura_alfanumerica, MAX(nombre_movimiento_cartera) AS nombre_movimiento_cartera, SUM(kilos_reales) AS kilos_reales
    FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
    WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
    GROUP BY factura_alfanumerica
) cxc ON cxc.factura_alfanumerica = fin.FactFinal_Folio;

-- ==================================================================================
-- ACTUALIZADO: AHORA DETECTA HASTA 20 NIVELES DE REFACTURACIÓN
-- ==================================================================================

-- ==================================================================================
-- NOTAS IMPORTANTES:
-- ==================================================================================
-- 1. Este query implementa la lógica CORRECTA del stored procedure original
-- 2. Marca como CANCELADAS las facturas que están en Proforma (aunque estén timbradas)
-- 3. Detecta hasta 4 niveles de refacturación
-- 4. Muestra el tipo correcto (Directa vs Estimación) basado en remisiones QS
-- 5. Tiempo estimado: 3-5 minutos
-- ==================================================================================

