-- ==================================================================================
-- QUERY CON REFACTURACIONES - Muestra factura nueva si fue cancelada
-- ==================================================================================

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');

IF fechaIni IS NULL THEN SET fechaIni = TIMESTAMP('1900-01-01'); END IF;
IF fechaFin IS NULL THEN SET fechaFin = TIMESTAMP('2026-01-01'); END IF;
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- ============================================================================
-- CTEs (igual que antes)
-- ============================================================================
WITH
ITK002FabricacionDet AS (
    SELECT 
        a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
        b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs as KgsPedidosFabricacion, 
        b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs as KgsSurtidosFabricacion, 
        CAST(a.FechaCaptura AS TIMESTAMP) AS FechaCaptura, 
        CAST(a.fechaBaseFabricacion AS TIMESTAMP) AS fechaBaseFabricacion, 
        CAST(a.FechaPromesaOriginal AS TIMESTAMP) AS FechaPromesaOriginal, 
        CAST(a.FechaPromesaActual AS TIMESTAMP) AS FechaPromesaActual, 
        CAST(a.FechaNecesitaCliente AS TIMESTAMP) AS FechaNecesitaCliente, 
        a.ClaPedidoCliente, 
        CAST(a.FechaPedidoCliente AS TIMESTAMP) AS FechaPedidoCliente, 
        b.ClaArticulo, b.NumeroRenglon, b.PrecioLista, a.claConsignado, 
        b.ClaListaPrecio, b.PrecioEntrega, b.ClaEstatusFabricacion,
        CASE 
            WHEN b.claEstatusFabricacion = 3 THEN 'Cancelada' 
            WHEN b.claEstatusFabricacion = 6 THEN 'Surtido Total' 
            WHEN b.claEstatusFabricacion = 4 THEN 'Pendiente Total' 
            WHEN b.claEstatusFabricacion = 5 THEN 'Surtido Parcial' 
            ELSE 'Otro' 
        END AS NomEstatusFabricacion,
        d.claveArticulo, d.nomArticulo, PrecioUnitario, PrecioConfidencial, 
        a.ClaEstatusFabricacion as claEstatusFabricacionEnc,
        CASE 
            WHEN a.claEstatusFabricacion = 3 THEN 'Cancelada' 
            WHEN a.claEstatusFabricacion = 6 THEN 'Surtido Total' 
            WHEN a.claEstatusFabricacion = 4 THEN 'Pendiente Total' 
            WHEN a.claEstatusFabricacion = 5 THEN 'Surtido Parcial' 
            ELSE 'Otro' 
        END AS NomEstatusFabricacionEnc
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b 
        ON b.idFabricacion = a.idFabricacion
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c 
        ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d 
        ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo
),

ITK002FabricacionEnc AS (
    SELECT 
        a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
        SUM(a.KgsPedidosFabricacion) as KgsPedidosFabricacion, 
        SUM(a.KgsSurtidosFabricacion) as KgsSurtidosFabricacion, 
        a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, 
        a.FechaPromesaActual, a.FechaNecesitaCliente, a.ClaPedidoCliente, 
        a.fechaPedidoCliente, a.claConsignado
    FROM ITK002FabricacionDet a
    GROUP BY 
        a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
        a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, 
        a.FechaPromesaActual, a.FechaNecesitaCliente, a.ClaPedidoCliente, 
        a.fechaPedidoCliente, a.claConsignado
),

ITK001Remision AS (
    SELECT DISTINCT 
        b.idfactura, b.idfacturaalfanumerico, b.cscCfdi as csc
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` a
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b 
        ON b.claCliente = a.claClienteCuenta
    INNER JOIN ITK002FabricacionEnc c ON c.idfabricacion = b.idFabricacion
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` d 
        ON d.claubicacion = c.claUbicacion
    WHERE d.claEmpresa IN (52,59)
        AND CAST(b.fechafactura AS TIMESTAMP) >= fechaIni 
        AND CAST(b.fechaFactura AS TIMESTAMP) < fechaFin
),

FacturaEstatus AS (
    SELECT 
        T0.idfactura, T0.idfacturaAlfanumerico, T0.csc,
        CASE 
            WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
            WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
            ELSE 'No Timbrada' 
        END AS valorEstatus,
        CASE 
            WHEN SFC.SatEstatus IS NOT NULL THEN SFC.ioestatus 
            ELSE SF.ioestatus 
        END AS ClaEstatus,
        TRIM(SF.rfcEmisor) as rfcEmisor, 
        TRIM(SF.rfcCliente) as rfcCliente, 
        SF.UUID
    FROM ITK001Remision T0
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
        ON T0.idfacturaAlfanumerico = SF.FolioErp
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
        ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
),

RemisionDetalle AS (
    SELECT 
        *, 
        SUM(ValorDeRemision) OVER (PARTITION BY idfactura) as TotalValorRemisionesEnFactura
    FROM (
        SELECT 
            fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, 
            fact.kilossurtidos, mov.idfacturaalfanumerico as remision, 
            MAX(CAST(fact.FechaFactura AS TIMESTAMP)) as FechaFactura, 
            fabDet.ClaProyecto, 
            SUM(movdet.pesoembarcado) AS KilosDeRemision, 
            SUM(movdet.pesoembarcado * fabDet.PrecioEntrega) AS ValorDeRemision, 
            fact.claformaPago
        FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
        LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
            ON est.claubicacionventa = mov.claubicacion 
            AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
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
            AND fabDet.NumeroRenglon = movdet.IdFabricacionDet
        WHERE fact.idfactura IS NOT NULL
        GROUP BY 
            fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, 
            fact.kilossurtidos, mov.idfacturaalfanumerico, fabDet.ClaProyecto, 
            fact.claformaPago
    ) AS SubQuery
),

CXC_Agregado AS (
    SELECT
        factura_alfanumerica,
        MAX(nombre_movimiento_cartera) AS nombre_movimiento_cartera,
        MAX(nombre_grupo_movimiento_cartera) AS nombre_grupo_movimiento_cartera,
        MAX(nombre_tipo_movimiento) AS nombre_tipo_movimiento,
        SUM(kilos_reales) AS kilos_reales
    FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
    WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
    GROUP BY factura_alfanumerica
),

-- *** NUEVO CTE: Detectar Refacturaciones ***
Refacturaciones AS (
    SELECT DISTINCT
        pro_cancelada.idfacturaanterior AS factura_cancelada,
        pro_nueva.idfacturanueva AS factura_refacturada,
        CAST(fact_nueva.fechaFactura AS TIMESTAMP) AS fecha_refacturacion
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProforma` pro_cancelada
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProforma` pro_nueva
        ON pro_cancelada.idproforma = pro_nueva.idproforma
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact_nueva
        ON pro_nueva.idfacturanueva = fact_nueva.idfactura
    WHERE pro_cancelada.idfacturaanterior IS NOT NULL
        AND pro_nueva.idfacturanueva IS NOT NULL
        AND pro_cancelada.idfacturaanterior != pro_nueva.idfacturanueva
)

-- ============================================================================
-- CONSULTA PRINCIPAL CON REFACTURACIONES
-- ============================================================================
-- 1. Facturas Directas
SELECT
    CAST(b.fechaFactura AS TIMESTAMP) AS fechaFactura, 
    ROW_NUMBER() OVER (ORDER BY b.idfactura) as consecutivo, 
    b.idfacturaAlfanumerico, 
    b.idFactura, 
    fe.csc, 
    fe.claestatus, 
    fe.valorEstatus, 
    fe.rfcEmisor, 
    fe.rfcCliente, 
    fe.uuid,
    b.claformaPago, 
    fp.NombreFormaPago,
    b.DiasPlazoNormal,
    CAST(b.fechavenceNormal AS TIMESTAMP) AS fechavenceNormal,
    b.diasPlazoConf,
    CAST(b.FechaVenceConf AS TIMESTAMP) AS FechaVenceConf,
    b.impFactura,
    b.kilosSurtidos as KilosTOTALFactura, 
    '1-Factura Directa' as Tipo,
    cc.claClienteCuenta, 
    cu.nombreRazonSocial, 
    proy.ClaProyecto, 
    proy.NomProyecto,
    CAST(NULL AS STRING) as Remision,
    CAST(NULL AS FLOAT64) as KilosDeRemision,
    CAST(NULL AS FLOAT64) as ValorDeRemision,
    CAST(NULL AS STRING) as PorcentajeEntreRemisiones,
    CAST(NULL AS STRING) as PorcentajeDelTotalFactura,
    CAST(NULL AS STRING) as PorcentajeKilos,
    -- CAMPOS CXC
    CXC.nombre_movimiento_cartera,
    CXC.nombre_grupo_movimiento_cartera,
    CXC.nombre_tipo_movimiento,
    CXC.kilos_reales,
    -- *** CAMPOS DE REFACTURACIÓN ***
    CASE 
        WHEN refact.factura_refacturada IS NOT NULL THEN 'Sí'
        ELSE 'No'
    END AS FueRefacturada,
    refact.factura_refacturada AS FacturaFinal,
    refact.fecha_refacturacion AS FechaRefacturacion,
    -- Campos adicionales
    b.ClaUbicacion, b.claConsignado, b.idviaje, b.EsRetieneIva, b.claPais,
    b.ImpSubTotal, b.ImpDescto, b.ImpCargoFlete, b.ImpCargoFinanciero, 
    b.ImpDppp, b.ImpSubTotal2, b.ImpIva, b.ImpTotalMn, b.ImpTotalDlls, 
    b.TipoCambio, b.TipoCambioConvenido, b.PctIva,
    b.InteresMoratorio, b.DescontarDppp, b.ImpBaseComision, 
    b.ImpSugeComision, b.ImpDesctoConf, b.PctDesctoPpp, b.ImpDescuentoEspecial
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b
INNER JOIN ITK001Remision a ON b.idFactura = a.idfactura
LEFT JOIN FacturaEstatus fe ON a.idfactura = fe.idfactura
LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` fp 
    ON b.claformaPago = fp.claFormaPago
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc 
    ON b.claCliente = cc.claClienteCuenta
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu 
    ON cc.claClienteUnico = cu.claClienteUnico
LEFT JOIN ITK002FabricacionEnc fab ON b.idFabricacion = fab.idFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy 
    ON fab.ClaProyecto = proy.claProyecto
LEFT JOIN CXC_Agregado as CXC
    ON CXC.factura_alfanumerica = b.idfacturaAlfanumerico
-- *** JOIN PARA REFACTURACIONES ***
LEFT JOIN Refacturaciones refact
    ON refact.factura_cancelada = b.idFactura
WHERE b.idfactura NOT IN (
    SELECT DISTINCT idfactura 
    FROM RemisionDetalle 
    WHERE idfactura IS NOT NULL
)

UNION ALL

-- 2. Facturas de Remisión/Estimación
SELECT
    det.FechaFactura, 
    ROW_NUMBER() OVER (ORDER BY det.idfactura) + 500000 as consecutivo, 
    det.idfacturaalfanumerico, 
    det.idfactura, 
    fe.csc, 
    fe.claestatus, 
    fe.valorEstatus, 
    fe.rfcEmisor, 
    fe.rfcCliente, 
    fe.uuid,
    det.claformaPago, 
    fp.NombreFormaPago,
    CAST(NULL AS INT64) AS DiasPlazoNormal,
    CAST(NULL AS TIMESTAMP) AS fechavenceNormal,
    CAST(NULL AS INT64) AS diasPlazoConf,
    CAST(NULL AS TIMESTAMP) AS FechaVenceConf,
    det.impfactura,
    det.kilossurtidos as KilosTOTALFactura, 
    '2-Factura Estimación' as Tipo,
    cc.claClienteCuenta, 
    cu.nombreRazonSocial, 
    proy.ClaProyecto, 
    proy.NomProyecto,
    det.remision as Remision,
    det.KilosDeRemision,
    det.ValorDeRemision,
    FORMAT("%.2f %%", (det.ValorDeRemision / NULLIF(det.TotalValorRemisionesEnFactura, 0)) * 100) as PorcentajeEntreRemisiones,
    FORMAT("%.2f %%", (det.ValorDeRemision / NULLIF(det.impfactura, 0)) * 100) as PorcentajeDelTotalFactura,
    FORMAT("%.2f %%", (det.KilosDeRemision / NULLIF(det.kilossurtidos, 0)) * 100) as PorcentajeKilos,
    -- CAMPOS CXC
    CXC.nombre_movimiento_cartera,
    CXC.nombre_grupo_movimiento_cartera,
    CXC.nombre_tipo_movimiento,
    CXC.kilos_reales,
    -- *** CAMPOS DE REFACTURACIÓN ***
    CASE 
        WHEN refact.factura_refacturada IS NOT NULL THEN 'Sí'
        ELSE 'No'
    END AS FueRefacturada,
    refact.factura_refacturada AS FacturaFinal,
    refact.fecha_refacturacion AS FechaRefacturacion,
    -- Campos adicionales (NULL para estimación)
    CAST(NULL AS INT64) AS ClaUbicacion,
    CAST(NULL AS INT64) AS claConsignado,
    CAST(NULL AS INT64) AS idviaje,
    CAST(NULL AS INT64) AS EsRetieneIva,
    CAST(NULL AS INT64) AS claPais,
    CAST(NULL AS FLOAT64) AS ImpSubTotal,
    CAST(NULL AS FLOAT64) AS ImpDescto,
    CAST(NULL AS FLOAT64) AS ImpCargoFlete,
    CAST(NULL AS FLOAT64) AS ImpCargoFinanciero,
    CAST(NULL AS FLOAT64) AS ImpDppp,
    CAST(NULL AS FLOAT64) AS ImpSubTotal2,
    CAST(NULL AS FLOAT64) AS ImpIva,
    CAST(NULL AS FLOAT64) AS ImpTotalMn,
    CAST(NULL AS FLOAT64) AS ImpTotalDlls,
    CAST(NULL AS FLOAT64) AS TipoCambio,
    CAST(NULL AS FLOAT64) AS TipoCambioConvenido,
    CAST(NULL AS FLOAT64) AS PctIva,
    CAST(NULL AS FLOAT64) AS InteresMoratorio,
    CAST(NULL AS FLOAT64) AS DescontarDppp,
    CAST(NULL AS FLOAT64) AS ImpBaseComision,
    CAST(NULL AS FLOAT64) AS ImpSugeComision,
    CAST(NULL AS FLOAT64) AS ImpDesctoConf,
    CAST(NULL AS FLOAT64) AS PctDesctoPpp,
    CAST(NULL AS FLOAT64) AS ImpDescuentoEspecial
FROM RemisionDetalle det
LEFT JOIN FacturaEstatus fe ON det.idfactura = fe.idfactura
LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` fp 
    ON det.claformaPago = fp.claFormaPago
LEFT JOIN ITK002FabricacionEnc fab ON det.idFactura = fab.idFabricacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc 
    ON fab.claCliente = cc.claClienteCuenta
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu 
    ON cc.claClienteUnico = cu.claClienteUnico
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy 
    ON det.ClaProyecto = proy.claProyecto
LEFT JOIN CXC_Agregado as CXC
    ON CXC.factura_alfanumerica = det.idfacturaalfanumerico
-- *** JOIN PARA REFACTURACIONES ***
LEFT JOIN Refacturaciones refact
    ON refact.factura_cancelada = det.idfactura

ORDER BY idFactura, Remision;


