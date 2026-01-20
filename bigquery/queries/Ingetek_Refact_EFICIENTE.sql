-- ==================================================================================
-- QUERY EFICIENTE - Refacturaciones SIN Recursión Pesada
-- Muestra solo el nivel inmediato de refacturación (no cadenas largas)
-- ==================================================================================

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2024-01-01');  -- Solo 1 año
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2025-01-01');
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- ============================================================================
-- VERSIÓN SIMPLE - Solo 1 nivel de refacturación
-- ============================================================================
WITH
-- Facturas base
Facturas AS (
    SELECT 
        f.idFactura,
        f.idfacturaAlfanumerico,
        CAST(f.fechaFactura AS TIMESTAMP) AS fechaFactura,
        f.kilosSurtidos,
        f.impFactura,
        f.ImpIva,
        f.ClaMoneda,
        f.IdFabricacion,
        f.claformaPago,
        f.claCliente,
        f.ClaUbicacion,
        f.claConsignado,
        f.idviaje,
        -- Estatus
        CASE 
            WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
            WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
            ELSE 'No Timbrada' 
        END AS ValorEstatus,
        TRIM(SF.rfcEmisor) as rfcEmisor,
        TRIM(SF.rfcCliente) as rfcCliente,
        SF.UUID,
        SF.Csc as csc
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
        ON f.idfacturaAlfanumerico = SF.FolioErp
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
        ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` u 
        ON u.claubicacion = f.ClaUbicacion
    WHERE CAST(f.fechaFactura AS TIMESTAMP) >= fechaIni 
        AND CAST(f.fechaFactura AS TIMESTAMP) < fechaFin
        AND u.claEmpresa IN (52,59)
),

-- Refacturación Nivel 1
RefactNivel1 AS (
    SELECT
        fOrigen.idFactura AS IdOrigen,
        fOrigen.idfacturaAlfanumerico AS FolioOrigen,
        fNueva.idFactura AS IdNivel1,
        fNueva.idfacturaAlfanumerico AS FolioNivel1,
        fNueva.ValorEstatus AS EstatusNivel1,
        p.claProyecto
    FROM Facturas fOrigen
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON fOrigen.idFactura = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas fNueva 
        ON p.IdFacturaNueva = fNueva.idFactura
    WHERE fOrigen.ValorEstatus = 'Cancelada'
),

-- Refacturación Nivel 2 (si la del nivel 1 también se canceló)
RefactNivel2 AS (
    SELECT
        r1.IdOrigen,
        r1.FolioOrigen,
        r1.IdNivel1,
        r1.FolioNivel1,
        f2.idFactura AS IdNivel2,
        f2.idfacturaAlfanumerico AS FolioNivel2,
        f2.ValorEstatus AS EstatusNivel2,
        p.claProyecto
    FROM RefactNivel1 r1
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON r1.IdNivel1 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f2 
        ON p.IdFacturaNueva = f2.idFactura
    WHERE r1.EstatusNivel1 = 'Cancelada'
),

-- Refacturación Nivel 3 (si la del nivel 2 también se canceló)
RefactNivel3 AS (
    SELECT
        r2.IdOrigen,
        r2.FolioOrigen,
        r2.IdNivel1,
        r2.IdNivel2,
        f3.idFactura AS IdNivel3,
        f3.idfacturaAlfanumerico AS FolioNivel3,
        f3.ValorEstatus AS EstatusNivel3,
        p.claProyecto
    FROM RefactNivel2 r2
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON r2.IdNivel2 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f3 
        ON p.IdFacturaNueva = f3.idFactura
    WHERE r2.EstatusNivel2 = 'Cancelada'
),

-- Refacturación Nivel 4
RefactNivel4 AS (
    SELECT
        r3.IdOrigen,
        r3.FolioOrigen,
        r3.IdNivel1,
        r3.IdNivel2,
        r3.IdNivel3,
        f4.idFactura AS IdNivel4,
        f4.idfacturaAlfanumerico AS FolioNivel4,
        f4.ValorEstatus AS EstatusNivel4,
        p.claProyecto
    FROM RefactNivel3 r3
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON r3.IdNivel3 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f4 
        ON p.IdFacturaNueva = f4.idFactura
    WHERE r3.EstatusNivel3 = 'Cancelada'
),

-- Refacturación Nivel 5
RefactNivel5 AS (
    SELECT
        r4.IdOrigen,
        r4.FolioOrigen,
        r4.IdNivel1,
        r4.IdNivel2,
        r4.IdNivel3,
        r4.IdNivel4,
        f5.idFactura AS IdNivel5,
        f5.idfacturaAlfanumerico AS FolioNivel5,
        f5.ValorEstatus AS EstatusNivel5,
        p.claProyecto
    FROM RefactNivel4 r4
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON r4.IdNivel4 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f5 
        ON p.IdFacturaNueva = f5.idFactura
    WHERE r4.EstatusNivel4 = 'Cancelada'
),

-- Refacturación Nivel 6
RefactNivel6 AS (
    SELECT r5.IdOrigen, r5.FolioOrigen, r5.IdNivel1, r5.IdNivel2, r5.IdNivel3, r5.IdNivel4, r5.IdNivel5,
        f6.idFactura AS IdNivel6, f6.idfacturaAlfanumerico AS FolioNivel6, f6.ValorEstatus AS EstatusNivel6, p.claProyecto
    FROM RefactNivel5 r5
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd ON r5.IdNivel5 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f6 ON p.IdFacturaNueva = f6.idFactura
    WHERE r5.EstatusNivel5 = 'Cancelada'
),

-- Refacturación Nivel 7
RefactNivel7 AS (
    SELECT r6.IdOrigen, r6.FolioOrigen, r6.IdNivel1, r6.IdNivel2, r6.IdNivel3, r6.IdNivel4, r6.IdNivel5, r6.IdNivel6,
        f7.idFactura AS IdNivel7, f7.idfacturaAlfanumerico AS FolioNivel7, f7.ValorEstatus AS EstatusNivel7, p.claProyecto
    FROM RefactNivel6 r6
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd ON r6.IdNivel6 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f7 ON p.IdFacturaNueva = f7.idFactura
    WHERE r6.EstatusNivel6 = 'Cancelada'
),

-- Refacturación Nivel 8
RefactNivel8 AS (
    SELECT r7.IdOrigen, r7.FolioOrigen, r7.IdNivel1, r7.IdNivel2, r7.IdNivel3, r7.IdNivel4, r7.IdNivel5, r7.IdNivel6, r7.IdNivel7,
        f8.idFactura AS IdNivel8, f8.idfacturaAlfanumerico AS FolioNivel8, f8.ValorEstatus AS EstatusNivel8, p.claProyecto
    FROM RefactNivel7 r7
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd ON r7.IdNivel7 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f8 ON p.IdFacturaNueva = f8.idFactura
    WHERE r7.EstatusNivel7 = 'Cancelada'
),

-- Refacturación Nivel 9
RefactNivel9 AS (
    SELECT r8.IdOrigen, r8.FolioOrigen, r8.IdNivel1, r8.IdNivel2, r8.IdNivel3, r8.IdNivel4, r8.IdNivel5, r8.IdNivel6, r8.IdNivel7, r8.IdNivel8,
        f9.idFactura AS IdNivel9, f9.idfacturaAlfanumerico AS FolioNivel9, f9.ValorEstatus AS EstatusNivel9, p.claProyecto
    FROM RefactNivel8 r8
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd ON r8.IdNivel8 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f9 ON p.IdFacturaNueva = f9.idFactura
    WHERE r8.EstatusNivel8 = 'Cancelada'
),

-- Refacturación Nivel 10
RefactNivel10 AS (
    SELECT r9.IdOrigen, r9.FolioOrigen, r9.IdNivel1, r9.IdNivel2, r9.IdNivel3, r9.IdNivel4, r9.IdNivel5, r9.IdNivel6, r9.IdNivel7, r9.IdNivel8, r9.IdNivel9,
        f10.idFactura AS IdNivel10, f10.idfacturaAlfanumerico AS FolioNivel10, f10.ValorEstatus AS EstatusNivel10, p.claProyecto
    FROM RefactNivel9 r9
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd ON r9.IdNivel9 = pd.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p ON pd.IdProforma = p.IdProforma
    INNER JOIN Facturas f10 ON p.IdFacturaNueva = f10.idFactura
    WHERE r9.EstatusNivel9 = 'Cancelada'
),

-- Consolidar todas las refacturaciones (ACTUALIZADO hasta nivel 10)
TodasRefacturaciones AS (
    -- Nivel 1
    SELECT 
        IdOrigen,
        FolioOrigen,
        IdNivel1 AS FacturaFinal_ID,
        FolioNivel1 AS FacturaFinal_Folio,
        EstatusNivel1 AS FacturaFinal_Estatus,
        1 AS VecesRefacturado,
        FolioOrigen || ' → ' || FolioNivel1 AS CadenaRefacturaciones,
        claProyecto
    FROM RefactNivel1
    WHERE IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel2)
    
    UNION ALL
    
    -- Nivel 2
    SELECT 
        IdOrigen,
        FolioOrigen,
        IdNivel2,
        FolioNivel2,
        EstatusNivel2,
        2 AS VecesRefacturado,
        FolioOrigen || ' → ' || FolioNivel1 || ' → ' || FolioNivel2,
        claProyecto
    FROM RefactNivel2
    WHERE IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel3)
    
    UNION ALL
    
    -- Nivel 3
    SELECT 
        r3.IdOrigen,
        r3.FolioOrigen,
        r3.IdNivel3,
        r3.FolioNivel3,
        r3.EstatusNivel3,
        3 AS VecesRefacturado,
        r3.FolioOrigen || ' → ' || r2.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3,
        r3.claProyecto
    FROM RefactNivel3 r3
    INNER JOIN RefactNivel2 r2 ON r3.IdOrigen = r2.IdOrigen
    WHERE r3.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel4)
    
    UNION ALL
    
    -- Nivel 4
    SELECT 
        r4.IdOrigen,
        r4.FolioOrigen,
        r4.IdNivel4,
        r4.FolioNivel4,
        r4.EstatusNivel4,
        4 AS VecesRefacturado,
        r4.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4,
        r4.claProyecto
    FROM RefactNivel4 r4
    INNER JOIN RefactNivel3 r3 ON r4.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r4.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r4.IdOrigen = r1.IdOrigen
    WHERE r4.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel5)
    
    UNION ALL
    
    -- Nivel 5
    SELECT 
        r5.IdOrigen,
        r5.FolioOrigen,
        r5.IdNivel5,
        r5.FolioNivel5,
        r5.EstatusNivel5,
        5 AS VecesRefacturado,
        r5.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4 || ' → ' || r5.FolioNivel5,
        r5.claProyecto
    FROM RefactNivel5 r5
    INNER JOIN RefactNivel4 r4 ON r5.IdOrigen = r4.IdOrigen
    INNER JOIN RefactNivel3 r3 ON r5.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r5.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r5.IdOrigen = r1.IdOrigen
    WHERE r5.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel6)
    
    UNION ALL
    
    -- Nivel 6
    SELECT r6.IdOrigen, r6.FolioOrigen, r6.IdNivel6, r6.FolioNivel6, r6.EstatusNivel6, 6 AS VecesRefacturado,
        r6.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4 || ' → ' || r5.FolioNivel5 || ' → ' || r6.FolioNivel6, r6.claProyecto
    FROM RefactNivel6 r6
    INNER JOIN RefactNivel5 r5 ON r6.IdOrigen = r5.IdOrigen
    INNER JOIN RefactNivel4 r4 ON r6.IdOrigen = r4.IdOrigen
    INNER JOIN RefactNivel3 r3 ON r6.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r6.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r6.IdOrigen = r1.IdOrigen
    WHERE r6.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel7)
    
    UNION ALL
    
    -- Nivel 7
    SELECT r7.IdOrigen, r7.FolioOrigen, r7.IdNivel7, r7.FolioNivel7, r7.EstatusNivel7, 7 AS VecesRefacturado,
        r7.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4 || ' → ' || r5.FolioNivel5 || ' → ' || r6.FolioNivel6 || ' → ' || r7.FolioNivel7, r7.claProyecto
    FROM RefactNivel7 r7
    INNER JOIN RefactNivel6 r6 ON r7.IdOrigen = r6.IdOrigen
    INNER JOIN RefactNivel5 r5 ON r7.IdOrigen = r5.IdOrigen
    INNER JOIN RefactNivel4 r4 ON r7.IdOrigen = r4.IdOrigen
    INNER JOIN RefactNivel3 r3 ON r7.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r7.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r7.IdOrigen = r1.IdOrigen
    WHERE r7.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel8)
    
    UNION ALL
    
    -- Nivel 8
    SELECT r8.IdOrigen, r8.FolioOrigen, r8.IdNivel8, r8.FolioNivel8, r8.EstatusNivel8, 8 AS VecesRefacturado,
        r8.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4 || ' → ' || r5.FolioNivel5 || ' → ' || r6.FolioNivel6 || ' → ' || r7.FolioNivel7 || ' → ' || r8.FolioNivel8, r8.claProyecto
    FROM RefactNivel8 r8
    INNER JOIN RefactNivel7 r7 ON r8.IdOrigen = r7.IdOrigen
    INNER JOIN RefactNivel6 r6 ON r8.IdOrigen = r6.IdOrigen
    INNER JOIN RefactNivel5 r5 ON r8.IdOrigen = r5.IdOrigen
    INNER JOIN RefactNivel4 r4 ON r8.IdOrigen = r4.IdOrigen
    INNER JOIN RefactNivel3 r3 ON r8.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r8.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r8.IdOrigen = r1.IdOrigen
    WHERE r8.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel9)
    
    UNION ALL
    
    -- Nivel 9
    SELECT r9.IdOrigen, r9.FolioOrigen, r9.IdNivel9, r9.FolioNivel9, r9.EstatusNivel9, 9 AS VecesRefacturado,
        r9.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4 || ' → ' || r5.FolioNivel5 || ' → ' || r6.FolioNivel6 || ' → ' || r7.FolioNivel7 || ' → ' || r8.FolioNivel8 || ' → ' || r9.FolioNivel9, r9.claProyecto
    FROM RefactNivel9 r9
    INNER JOIN RefactNivel8 r8 ON r9.IdOrigen = r8.IdOrigen
    INNER JOIN RefactNivel7 r7 ON r9.IdOrigen = r7.IdOrigen
    INNER JOIN RefactNivel6 r6 ON r9.IdOrigen = r6.IdOrigen
    INNER JOIN RefactNivel5 r5 ON r9.IdOrigen = r5.IdOrigen
    INNER JOIN RefactNivel4 r4 ON r9.IdOrigen = r4.IdOrigen
    INNER JOIN RefactNivel3 r3 ON r9.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r9.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r9.IdOrigen = r1.IdOrigen
    WHERE r9.IdOrigen NOT IN (SELECT IdOrigen FROM RefactNivel10)
    
    UNION ALL
    
    -- Nivel 10
    SELECT r10.IdOrigen, r10.FolioOrigen, r10.IdNivel10, r10.FolioNivel10, r10.EstatusNivel10, 10 AS VecesRefacturado,
        r10.FolioOrigen || ' → ' || r1.FolioNivel1 || ' → ' || r2.FolioNivel2 || ' → ' || r3.FolioNivel3 || ' → ' || r4.FolioNivel4 || ' → ' || r5.FolioNivel5 || ' → ' || r6.FolioNivel6 || ' → ' || r7.FolioNivel7 || ' → ' || r8.FolioNivel8 || ' → ' || r9.FolioNivel9 || ' → ' || r10.FolioNivel10, r10.claProyecto
    FROM RefactNivel10 r10
    INNER JOIN RefactNivel9 r9 ON r10.IdOrigen = r9.IdOrigen
    INNER JOIN RefactNivel8 r8 ON r10.IdOrigen = r8.IdOrigen
    INNER JOIN RefactNivel7 r7 ON r10.IdOrigen = r7.IdOrigen
    INNER JOIN RefactNivel6 r6 ON r10.IdOrigen = r6.IdOrigen
    INNER JOIN RefactNivel5 r5 ON r10.IdOrigen = r5.IdOrigen
    INNER JOIN RefactNivel4 r4 ON r10.IdOrigen = r4.IdOrigen
    INNER JOIN RefactNivel3 r3 ON r10.IdOrigen = r3.IdOrigen
    INNER JOIN RefactNivel2 r2 ON r10.IdOrigen = r2.IdOrigen
    INNER JOIN RefactNivel1 r1 ON r10.IdOrigen = r1.IdOrigen
),

-- Remisiones QS (agregadas por factura)
RemisionesQS AS (
    SELECT
        fact.idfactura,
        STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS,
        SUM(movdet.PesoEmbarcado) AS kilosQS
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
),

-- CXC Agregado
CXC_Agregado AS (
    SELECT
        factura_alfanumerica,
        MAX(nombre_movimiento_cartera) AS nombre_movimiento_cartera,
        SUM(kilos_reales) AS kilos_reales
    FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
    WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
    GROUP BY factura_alfanumerica
)

-- ============================================================================
-- RESULTADO: Facturas con refacturación simple (1 nivel)
-- ============================================================================
SELECT
    -- FACTURA ORIGINAL
    f.idFactura,
    f.idfacturaAlfanumerico,
    f.fechaFactura,
    f.kilosSurtidos,
    f.impFactura,
    f.ValorEstatus,
    f.rfcEmisor,
    f.rfcCliente,
    f.UUID,
    
    -- TIPO
    CASE 
        WHEN qs.idfactura IS NOT NULL THEN '2-Factura Estimación (QH)'
        ELSE '1-Factura Directa'
    END AS Tipo,
    
    -- REMISIONES QS
    qs.remisionesQS,
    qs.kilosQS,
    CASE 
        WHEN f.kilosSurtidos > 0 THEN ROUND((qs.kilosQS / f.kilosSurtidos) * 100, 2)
        ELSE NULL
    END AS PorcentajeQS,
    
    -- REFACTURACIÓN (hasta 3 niveles)
    CASE 
        WHEN ref.FacturaFinal_ID IS NOT NULL THEN 'Sí'
        ELSE 'No'
    END AS FueRefacturada,
    ref.VecesRefacturado,
    ref.CadenaRefacturaciones,
    ref.FacturaFinal_Folio AS FacturaFinal,
    ref.FacturaFinal_Estatus AS EstatusFacturaFinal,
    CASE 
        WHEN ref.FacturaFinal_Estatus = 'Timbrada' THEN 'Vigente ✓'
        WHEN ref.FacturaFinal_Estatus = 'Cancelada' AND ref.VecesRefacturado = 10 THEN 'Cancelada (puede haber nivel 11+) ⚠️'
        WHEN ref.FacturaFinal_Estatus = 'Cancelada' THEN 'Cancelada'
        ELSE NULL
    END AS EstadoFinal,
    
    -- PROYECTO
    proy.ClaProyecto,
    proy.NomProyecto,
    
    -- CXC
    cxc.kilos_reales AS Kilos_CXC,
    cxc.nombre_movimiento_cartera,
    
    -- CLIENTE
    cu.nombreRazonSocial

FROM Facturas f
LEFT JOIN TodasRefacturaciones ref ON f.idFactura = ref.IdOrigen
LEFT JOIN RemisionesQS qs ON f.idfactura = qs.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` fab 
    ON fab.idFabricacion = f.IdFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy 
    ON proy.claProyecto = fab.ClaProyecto
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc 
    ON cc.claClienteCuenta = f.claCliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu 
    ON cu.claclienteUnico = cc.claClienteUnico
LEFT JOIN CXC_Agregado cxc 
    ON cxc.factura_alfanumerica = f.idfacturaAlfanumerico
ORDER BY f.idFactura;

-- ==================================================================================
-- NOTAS:
-- - Este query es MUCHO más rápido (sin recursión pesada)
-- - Solo muestra 1 nivel de refacturación
-- - Si una factura tiene cadena larga (A→B→C→D), solo muestra A→B
-- - Para cadenas completas, ejecutar el query recursivo con rango pequeño
-- ==================================================================================

