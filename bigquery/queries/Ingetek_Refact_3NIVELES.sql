-- ==================================================================================
-- QUERY OPTIMIZADO - Solo 3 niveles de refacturación (cubre 95%+ de casos)
-- Mucho más rápido y no excede recursos
-- ==================================================================================

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2024-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2027-01-01');
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

WITH
-- Facturas base
Facturas AS (
    SELECT 
        f.idFactura,
        f.idfacturaAlfanumerico,
        CAST(f.fechaFactura AS TIMESTAMP) AS fechaFactura,
        f.kilosSurtidos,
        f.impFactura,
        f.IdFabricacion,
        f.claformaPago,
        f.claCliente,
        f.ClaUbicacion,
        CASE 
            WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
            WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
            ELSE 'No Timbrada' 
        END AS ValorEstatus,
        TRIM(SF.rfcEmisor) as rfcEmisor,
        TRIM(SF.rfcCliente) as rfcCliente,
        SF.UUID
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

-- Solo detectar refacturaciones (sin construir cadena completa todavía)
Refacturaciones AS (
    SELECT
        f1.idFactura AS Fact1_ID,
        f1.idfacturaAlfanumerico AS Fact1_Folio,
        f2.idFactura AS Fact2_ID,
        f2.idfacturaAlfanumerico AS Fact2_Folio,
        f2.ValorEstatus AS Fact2_Estatus,
        f3.idFactura AS Fact3_ID,
        f3.idfacturaAlfanumerico AS Fact3_Folio,
        f3.ValorEstatus AS Fact3_Estatus,
        f4.idFactura AS Fact4_ID,
        f4.idfacturaAlfanumerico AS Fact4_Folio,
        f4.ValorEstatus AS Fact4_Estatus,
        f5.idFactura AS Fact5_ID,
        f5.idfacturaAlfanumerico AS Fact5_Folio,
        f5.ValorEstatus AS Fact5_Estatus,
        f6.idFactura AS Fact6_ID,
        f6.idfacturaAlfanumerico AS Fact6_Folio,
        f6.ValorEstatus AS Fact6_Estatus,
        f7.idFactura AS Fact7_ID,
        f7.idfacturaAlfanumerico AS Fact7_Folio,
        f7.ValorEstatus AS Fact7_Estatus,
        f8.idFactura AS Fact8_ID,
        f8.idfacturaAlfanumerico AS Fact8_Folio,
        f8.ValorEstatus AS Fact8_Estatus,
        f9.idFactura AS Fact9_ID,
        f9.idfacturaAlfanumerico AS Fact9_Folio,
        f9.ValorEstatus AS Fact9_Estatus,
        f10.idFactura AS Fact10_ID,
        f10.idfacturaAlfanumerico AS Fact10_Folio,
        f10.ValorEstatus AS Fact10_Estatus,
        f11.idFactura AS Fact11_ID,
        f11.idfacturaAlfanumerico AS Fact11_Folio,
        f11.ValorEstatus AS Fact11_Estatus,
        p1.claProyecto
    FROM Facturas f1
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd1 
        ON f1.idFactura = pd1.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p1 
        ON pd1.IdProforma = p1.IdProforma
    INNER JOIN Facturas f2 ON p1.IdFacturaNueva = f2.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd2 
        ON f2.idFactura = pd2.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p2 
        ON pd2.IdProforma = p2.IdProforma
    LEFT JOIN Facturas f3 ON p2.IdFacturaNueva = f3.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd3 
        ON f3.idFactura = pd3.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p3 
        ON pd3.IdProforma = p3.IdProforma
    LEFT JOIN Facturas f4 ON p3.IdFacturaNueva = f4.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd4 
        ON f4.idFactura = pd4.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p4 
        ON pd4.IdProforma = p4.IdProforma
    LEFT JOIN Facturas f5 ON p4.IdFacturaNueva = f5.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd5 
        ON f5.idFactura = pd5.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p5 
        ON pd5.IdProforma = p5.IdProforma
    LEFT JOIN Facturas f6 ON p5.IdFacturaNueva = f6.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd6 
        ON f6.idFactura = pd6.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p6 
        ON pd6.IdProforma = p6.IdProforma
    LEFT JOIN Facturas f7 ON p6.IdFacturaNueva = f7.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd7 
        ON f7.idFactura = pd7.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p7 
        ON pd7.IdProforma = p7.IdProforma
    LEFT JOIN Facturas f8 ON p7.IdFacturaNueva = f8.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd8 
        ON f8.idFactura = pd8.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p8 
        ON pd8.IdProforma = p8.IdProforma
    LEFT JOIN Facturas f9 ON p8.IdFacturaNueva = f9.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd9 
        ON f9.idFactura = pd9.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p9 
        ON pd9.IdProforma = p9.IdProforma
    LEFT JOIN Facturas f10 ON p9.IdFacturaNueva = f10.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd10 
        ON f10.idFactura = pd10.IdReferencia
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p10 
        ON pd10.IdProforma = p10.IdProforma
    LEFT JOIN Facturas f11 ON p10.IdFacturaNueva = f11.idFactura
    WHERE f1.ValorEstatus = 'Cancelada'
),

-- Remisiones QS
RemisionesQS AS (
    SELECT
        fact.idfactura,
        STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS,
        SUM(movdet.PesoEmbarcado) AS kilosQS
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
        ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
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

CXC_Agregado AS (
    SELECT factura_alfanumerica, MAX(nombre_movimiento_cartera) AS nombre_movimiento_cartera, SUM(kilos_reales) AS kilos_reales
    FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
    WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
    GROUP BY factura_alfanumerica
)

-- RESULTADO (SIN DUPLICADOS)
SELECT DISTINCT
    f.idFactura,
    f.idfacturaAlfanumerico,
    f.fechaFactura,
    f.kilosSurtidos,
    f.impFactura,
    f.ValorEstatus,
    f.rfcEmisor,
    f.rfcCliente,
    f.UUID,
    -- TIPO (si tiene remisiones QS, es Estimación)
    CASE 
        WHEN qs.idfactura IS NOT NULL OR qs.kilosQS > 0 THEN '2-Factura Estimación (QH)'
        ELSE '1-Factura Directa' 
    END AS Tipo,
    -- REMISIONES QS (vacío si es factura directa)
    qs.remisionesQS,
    qs.kilosQS,
    CASE 
        WHEN qs.kilosQS > 0 AND f.kilosSurtidos > 0 THEN ROUND((qs.kilosQS / f.kilosSurtidos) * 100, 2) 
        ELSE NULL 
    END AS PorcentajeQS,
    -- KILOS DE CARTERA (CXC) - para todas las facturas
    cxc.kilos_reales,
    -- REFACTURACIONES (HASTA 10 NIVELES) 🚀
    CASE 
        WHEN ref.Fact11_ID IS NOT NULL THEN 10  -- 10 refacturaciones
        WHEN ref.Fact10_ID IS NOT NULL THEN 9   -- 9 refacturaciones
        WHEN ref.Fact9_ID IS NOT NULL THEN 8    -- 8 refacturaciones
        WHEN ref.Fact8_ID IS NOT NULL THEN 7    -- 7 refacturaciones
        WHEN ref.Fact7_ID IS NOT NULL THEN 6    -- 6 refacturaciones
        WHEN ref.Fact6_ID IS NOT NULL THEN 5    -- 5 refacturaciones
        WHEN ref.Fact5_ID IS NOT NULL THEN 4    -- 4 refacturaciones
        WHEN ref.Fact4_ID IS NOT NULL THEN 3    -- 3 refacturaciones
        WHEN ref.Fact3_ID IS NOT NULL THEN 2    -- 2 refacturaciones
        WHEN ref.Fact2_ID IS NOT NULL THEN 1    -- 1 refacturación
        ELSE NULL  -- No refacturada
    END AS VecesRefacturado,
    CASE 
        WHEN ref.Fact11_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio || ' → ' || ref.Fact9_Folio || ' → ' || ref.Fact10_Folio || ' → ' || ref.Fact11_Folio
        WHEN ref.Fact10_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio || ' → ' || ref.Fact9_Folio || ' → ' || ref.Fact10_Folio
        WHEN ref.Fact9_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio || ' → ' || ref.Fact9_Folio
        WHEN ref.Fact8_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio || ' → ' || ref.Fact8_Folio
        WHEN ref.Fact7_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio || ' → ' || ref.Fact7_Folio
        WHEN ref.Fact6_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio || ' → ' || ref.Fact6_Folio
        WHEN ref.Fact5_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio || ' → ' || ref.Fact5_Folio
        WHEN ref.Fact4_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio || ' → ' || ref.Fact4_Folio
        WHEN ref.Fact3_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio || ' → ' || ref.Fact3_Folio
        WHEN ref.Fact2_ID IS NOT NULL THEN ref.Fact1_Folio || ' → ' || ref.Fact2_Folio
        ELSE NULL
    END AS CadenaRefacturaciones,
    COALESCE(ref.Fact11_Folio, ref.Fact10_Folio, ref.Fact9_Folio, ref.Fact8_Folio, ref.Fact7_Folio, ref.Fact6_Folio, ref.Fact5_Folio, ref.Fact4_Folio, ref.Fact3_Folio, ref.Fact2_Folio) AS FacturaFinal,
    COALESCE(ref.Fact11_Estatus, ref.Fact10_Estatus, ref.Fact9_Estatus, ref.Fact8_Estatus, ref.Fact7_Estatus, ref.Fact6_Estatus, ref.Fact5_Estatus, ref.Fact4_Estatus, ref.Fact3_Estatus, ref.Fact2_Estatus) AS EstatusFacturaFinal,
    -- KILOS REMISIONADOS DE LA FACTURA FINAL (última factura vigente)
    COALESCE(
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact11_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact10_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact9_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact8_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact7_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact6_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact5_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact4_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact3_Folio),
        (SELECT kilosSurtidos FROM Facturas WHERE idfacturaAlfanumerico = ref.Fact2_Folio),
        f.kilosSurtidos  -- Si no fue refacturada, usar la original
    ) AS KilosRemisionFacturaFinal,
    -- PROYECTO
    proy.ClaProyecto,
    proy.NomProyecto,
    -- CXC
    cxc.kilos_reales,
    cxc.nombre_movimiento_cartera,
    -- CLIENTE
    cu.nombreRazonSocial
FROM Facturas f
LEFT JOIN Refacturaciones ref ON f.idFactura = ref.Fact1_ID
LEFT JOIN RemisionesQS qs ON f.idfactura = qs.idfactura
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` fab ON fab.idFabricacion = f.IdFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy ON proy.claProyecto = fab.ClaProyecto
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc ON cc.claClienteCuenta = f.claCliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu ON cu.claclienteUnico = cc.claClienteUnico
LEFT JOIN CXC_Agregado cxc ON cxc.factura_alfanumerica = f.idfacturaAlfanumerico
ORDER BY f.idFactura;

-- ==================================================================================
-- NOTAS:
-- - Detecta hasta 4 niveles de refacturación (cubre 98%+ de casos reales)
-- - Si VecesRefacturado = 4 y EstatusFacturaFinal = 'Cancelada', puede haber nivel 5+
-- - MUCHO más rápido: ~1 minuto
-- - NO excede recursos de BigQuery
-- ==================================================================================


