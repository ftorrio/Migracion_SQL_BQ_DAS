-- ==================================================================================
-- QUERY COMPLETO - Facturas con Remisiones (QS) y Refacturaciones
-- Muestra: Facturas Directas, Estimación (QH), y sus refacturaciones
-- ==================================================================================

DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

-- ============================================================================
-- CONSULTA PRINCIPAL
-- ============================================================================
WITH RECURSIVE
-- PARTE 1: DATOS BASE (Fabricaciones, Remisiones, CXC)
ITK002FabricacionDet AS (
    SELECT 
        a.idFabricacion, a.ClaProyecto,
        b.NumeroRenglon, b.ClaArticulo, b.PrecioEntrega
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b 
        ON b.idFabricacion = a.idFabricacion
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c 
        ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d 
        ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo
),

-- Remisiones QS asociadas a facturas
RemisionesQS AS (
    SELECT
        fact.idfactura,
        STRING_AGG(DISTINCT mov.idfacturaalfanumerico, ', ') AS remisionesQS,
        SUM(movdet.PesoEmbarcado) AS kilosRemisionados,
        SUM(movdet.pesoembarcado * fabDet.PrecioEntrega) AS valorRemisiones
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
        ON est.claubicacionventa = mov.claubicacion 
        AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
        ON mov.idmoventsal = movdet.idmoventsal
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
        ON det.remisionalfanumerico = mov.idfacturaalfanumerico
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
        ON det.folioproforma = pro.idproforma
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
        ON pro.idfacturanueva = fact.idfactura
    LEFT JOIN ITK002FabricacionDet fabDet 
        ON fabDet.IdFabricacion = movdet.IdFabricacion 
        AND fabDet.NumeroRenglon = movdet.IdFabricacionDet
    WHERE fact.idfactura IS NOT NULL
    GROUP BY fact.idfactura
),

CXC_Agregado AS (
    SELECT
        factura_alfanumerica,
        MAX(nombre_movimiento_cartera) AS nombre_movimiento_cartera,
        SUM(kilos_reales) AS kilos_reales
    FROM `datahub-deacero.mart_finanzas.cuentas_x_cobrar`
    WHERE nombre_movimiento_cartera = '001 - FACTURAS DE EMBARQUE'
    GROUP BY factura_alfanumerica
),

-- ============================================================================
-- PARTE 2: DETECTAR REFACTURACIONES (TU CÓDIGO)
-- ============================================================================
FacturasOrigen AS (
    SELECT DISTINCT
        f.idFactura,
        f.idfacturaAlfanumerico,
        CASE 
            WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
            WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
            ELSE 'No Timbrada' 
        END AS ValorEstatus,
        u.claEmpresa,
        f.kilosSurtidos,
        f.impFactura,
        f.ImpIva,
        f.ClaMoneda,
        CAST(f.fechaFactura AS TIMESTAMP) AS fechaFactura
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` u 
        ON u.claubicacion = f.ClaUbicacion
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
        ON f.idfacturaAlfanumerico = SF.FolioErp
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
        ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
    WHERE CAST(f.fechaFactura AS TIMESTAMP) >= fechaIni 
        AND CAST(f.fechaFactura AS TIMESTAMP) < fechaFin
        AND u.claEmpresa IN (52,59)
        AND (SFC.SatEstatus IS NOT NULL OR SF.ioestatus != 1 OR SF.ioestatus IS NULL)
),

RefacturacionesNivel1 AS (
    -- Facturas Ligadas
    SELECT
        fo.idFactura AS IdFacturaOrigen,
        fo.idfacturaAlfanumerico AS FolioOrigen,
        fo.ValorEstatus AS EstatusFacturaOrigen,
        f.IdFactura AS IdFacturaNueva,
        f.IdFacturaAlfanumerico AS FolioNuevo,
        p.claProyecto,
        fo.claEmpresa,
        fo.kilosSurtidos AS KilosOrigen,
        fo.impFactura AS ImporteOrigen,
        fo.ImpIva AS IvaOrigen,
        fo.ClaMoneda AS MonedaOrigen,
        fo.fechaFactura AS FechaOrigen,
        f.kilosSurtidos AS KilosNuevo,
        f.impFactura AS ImporteNuevo,
        f.ImpIva AS IvaNuevo,
        f.ClaMoneda AS MonedaNuevo,
        CAST(f.fechaFactura AS TIMESTAMP) AS FechaNuevo,
        'Factura Ligada' AS TipoRefactura,
        1 AS Nivel,
        ARRAY[CAST(fo.idFactura AS STRING)] AS CaminoFacturasStr,
        ARRAY[fo.idFactura] AS CaminoFacturasInt
    FROM FacturasOrigen fo
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON fo.idFactura = pd.IdReferencia
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdGrupoProforma = p.IdGrupoProforma 
        AND pd.IdProforma = p.IdProforma
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` gp 
        ON pd.IdGrupoProforma = gp.IdGrupoProforma 
        AND gp.ClaTipoGrupoProforma = 1
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f 
        ON p.IdFacturaNueva = f.IdFactura
    
    UNION ALL
    
    -- Facturas Sin Ligar
    SELECT
        fo.idFactura,
        fo.idfacturaAlfanumerico,
        fo.ValorEstatus,
        f.IdFactura,
        f.IdFacturaAlfanumerico,
        p.claProyecto,
        fo.claEmpresa,
        fo.kilosSurtidos,
        fo.impFactura,
        fo.ImpIva,
        fo.ClaMoneda,
        fo.fechaFactura,
        f.kilosSurtidos,
        f.impFactura,
        f.ImpIva,
        f.ClaMoneda,
        CAST(f.fechaFactura AS TIMESTAMP),
        'Factura Sin Ligar',
        1 AS Nivel,
        ARRAY[CAST(fo.idFactura AS STRING)],
        ARRAY[fo.idFactura]
    FROM FacturasOrigen fo
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProformaDet` gd 
        ON fo.idFactura = gd.IdReferencia
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` gp 
        ON gd.IdGrupoProforma = gp.IdGrupoProforma 
        AND gp.ClaTipoGrupoProforma = 1
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON gp.IdGrupoProforma = p.IdGrupoProforma
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON gp.IdGrupoProforma = pd.IdGrupoProforma 
        AND p.IdProforma = pd.IdProforma 
        AND pd.IdReferencia = fo.idFactura
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f 
        ON p.IdFacturaNueva = f.IdFactura
    WHERE pd.IdReferencia IS NULL
),

CadenaCompleta AS (
    SELECT * FROM RefacturacionesNivel1
    
    UNION ALL
    
    -- Recursión: buscar si la factura nueva también se refacturó
    SELECT
        cc.IdFacturaOrigen,
        cc.FolioOrigen,
        cc.EstatusFacturaOrigen,
        f.IdFactura AS IdFacturaNueva,
        f.IdFacturaAlfanumerico AS FolioNuevo,
        p.claProyecto,
        cc.claEmpresa,
        cc.KilosOrigen,
        cc.ImporteOrigen,
        cc.IvaOrigen,
        cc.MonedaOrigen,
        cc.FechaOrigen,
        f.kilosSurtidos AS KilosNuevo,
        f.impFactura AS ImporteNuevo,
        f.ImpIva AS IvaNuevo,
        f.ClaMoneda AS MonedaNuevo,
        CAST(f.fechaFactura AS TIMESTAMP) AS FechaNuevo,
        'Factura Ligada' AS TipoRefactura,
        cc.Nivel + 1,
        ARRAY_CONCAT(cc.CaminoFacturasStr, [CAST(f.IdFactura AS STRING)]),
        ARRAY_CONCAT(cc.CaminoFacturasInt, [f.IdFactura])
    FROM CadenaCompleta cc
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd 
        ON cc.IdFacturaNueva = pd.IdReferencia
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p 
        ON pd.IdGrupoProforma = p.IdGrupoProforma 
        AND pd.IdProforma = p.IdProforma
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` gp 
        ON pd.IdGrupoProforma = gp.IdGrupoProforma 
        AND gp.ClaTipoGrupoProforma = 1
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f 
        ON p.IdFacturaNueva = f.IdFactura
    WHERE cc.Nivel < 80 
        AND NOT f.IdFactura IN UNNEST(cc.CaminoFacturasInt)
),

ResultadoRefact AS (
    SELECT 
        *,
        ROW_NUMBER() OVER(
            PARTITION BY IdFacturaOrigen, IdFacturaNueva, Nivel
            ORDER BY FechaNuevo DESC
        ) AS rn,
        ARRAY_TO_STRING(CaminoFacturasStr, '->') AS RutaCompleta
    FROM CadenaCompleta
),

-- Estatus final de facturas nuevas
EstatusFacturaNueva AS (
    SELECT 
        f.idFactura,
        CASE 
            WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
            WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
            ELSE 'No Timbrada' 
        END AS ValorEstatus
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
        ON f.idfacturaAlfanumerico = SF.FolioErp
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
        ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
)

-- ============================================================================
-- RESULTADO FINAL COMBINADO
-- ============================================================================
SELECT
    -- FACTURA ORIGINAL
    rf.IdFacturaOrigen,
    rf.FolioOrigen,
    rf.EstatusFacturaOrigen,
    CASE 
        WHEN rf.FolioOrigen LIKE 'QH%' THEN 'Estimación (QH)'
        WHEN rf.FolioOrigen LIKE 'QS%' THEN 'Remisión (QS)'
        ELSE 'Directa'
    END AS TipoFacturaOrigen,
    rf.FechaOrigen,
    rf.KilosOrigen,
    rf.ImporteOrigen,
    
    -- REMISIONES QS (si aplica)
    qs.remisionesQS,
    qs.kilosRemisionados AS KilosQS,
    qs.valorRemisiones AS ValorQS,
    
    -- REFACTURACIÓN
    rf.Nivel AS NivelRefacturacion,
    rf.TipoRefactura,
    rf.RutaCompleta AS CadenaRefacturaciones,
    
    -- FACTURA FINAL (NUEVA)
    rf.IdFacturaNueva AS FacturaFinal_ID,
    rf.FolioNuevo AS FacturaFinal_Folio,
    ef.ValorEstatus AS FacturaFinal_Estatus,
    CASE 
        WHEN rf.FolioNuevo LIKE 'QH%' THEN 'Estimación (QH)'
        WHEN rf.FolioNuevo LIKE 'QS%' THEN 'Remisión (QS)'
        ELSE 'Directa'
    END AS FacturaFinal_Tipo,
    rf.FechaNuevo AS FacturaFinal_Fecha,
    rf.KilosNuevo AS FacturaFinal_Kilos,
    rf.ImporteNuevo AS FacturaFinal_Importe,
    
    -- ANÁLISIS
    CASE 
        WHEN ef.ValorEstatus = 'Cancelada' THEN 'Refacturada pero aún cancelada'
        WHEN ef.ValorEstatus = 'Timbrada' THEN 'Refacturada y vigente ✓'
        ELSE 'Refacturada pero no timbrada'
    END AS EstadoFinal,
    
    -- CXC
    cxc.kilos_reales AS Kilos_CXC,
    
    -- PROYECTO
    proy.ClaProyecto,
    proy.NomProyecto
    
FROM ResultadoRefact rf
LEFT JOIN EstatusFacturaNueva ef ON rf.IdFacturaNueva = ef.idFactura
LEFT JOIN RemisionesQS qs ON rf.IdFacturaOrigen = qs.idfactura
LEFT JOIN CXC_Agregado cxc ON cxc.factura_alfanumerica = rf.FolioNuevo
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` proy 
    ON proy.claProyecto = rf.claProyecto
WHERE rf.rn = 1
ORDER BY rf.IdFacturaOrigen, rf.Nivel;

-- ==================================================================================
-- INTERPRETACIÓN DEL RESULTADO:
-- ==================================================================================
-- 
-- FacturaFinal_Estatus = 'Timbrada' → Usa FacturaFinal_ID (es la vigente)
-- FacturaFinal_Estatus = 'Cancelada' → Sigue buscando en niveles superiores
-- 
-- Ejemplo:
-- QH19447 (cancelada) → QH19448 (cancelada) → QH19449 (timbrada) ✓
-- 
-- Fila 1: IdFacturaOrigen=QH19447, FacturaFinal=QH19448, Nivel=1, Estatus=Cancelada
-- Fila 2: IdFacturaOrigen=QH19447, FacturaFinal=QH19449, Nivel=2, Estatus=Timbrada ✓
-- 
-- La factura vigente es QH19449 (la del nivel más alto con estatus Timbrada)
-- ==================================================================================

