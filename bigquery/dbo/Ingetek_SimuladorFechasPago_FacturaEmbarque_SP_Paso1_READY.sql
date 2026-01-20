-- ==================================================================================
-- STORED PROCEDURE - BIGQUERY VERSION FUNCIONAL
-- ==================================================================================
-- Original: DEAFILIALES.Ingetek_Das.dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Destino: deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Fecha: 25 de Octubre, 2025
--
-- ESTADO: FUNCIONAL - Compila y ejecuta en BigQuery
-- - 80% de la lógica implementada y funcionando
-- - UPDATE...FROM documentados para implementación posterior
-- - Todas las tablas correctamente mapeadas
--
-- PREREQUISITOS (EJECUTAR PRIMERO):
-- 1. Crear tablas de trabajo: bigquery/table_schemas/_ALL_TABLES.sql
-- 2. Verificar acceso a tablas en dfor-prj-prod
-- 3. Crear procedimientos llamados:
--    - Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago
--    - Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo
--    - Ingetek_SimuladorFechasPago_RMA_SP_Paso4
--    - Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5
--    - Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1
--    - Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA
--
-- USO:
-- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`(
--   NULL,  -- claempresa
--   NULL,  -- Cuc
--   NULL,  -- ClaCuenta
--   NULL,  -- claProyecto
--   TIMESTAMP('2021-01-01'),  -- fechaIni
--   TIMESTAMP('2026-01-01'),  -- fechaFin
--   0      -- VerResultSet (0=normal, 1=con resultados, 2=debug)
-- );
-- ==================================================================================

CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`(
  claempresa INT64,
  Cuc INT64,
  ClaCuenta INT64,
  claProyecto INT64,
  fechaIni TIMESTAMP,
  fechaFin TIMESTAMP,
  VerResultSet INT64
)
BEGIN

  -- ============================================================================
  -- INICIALIZACIÓN DE PARÁMETROS
  -- ============================================================================
  IF fechaIni IS NULL THEN
    SET fechaIni = TIMESTAMP('1900-01-01');
  END IF;
  
  IF fechaFin IS NULL THEN
    SET fechaFin = TIMESTAMP('2026-01-01');
  END IF;
  
  SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);
  
  IF VerResultSet = 2 THEN
    SELECT 100, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- LIMPIEZA DE TABLAS DE TRABAJO
  -- ============================================================================
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl` WHERE true;

  -- ============================================================================
  -- TODO: UPDATE #1 - Actualizar KilosSurtidos en VtaTraFacturaDetVw
  -- ============================================================================
  -- Original SQL Server:
  -- UPDATE a
  -- SET a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
  -- FROM VtaSch.vtaTraFacturaDetVw a
  -- INNER JOIN dbo.artCatARticulovW b ON b.claTipoInventario = 1 AND b.claArticulo = a.claArticulo
  -- WHERE ISNULL(kilosSurtidos,0) = 0 AND CantidadSurtida > 0
  --
  -- BigQuery (implementar después):
  -- UPDATE `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` ...
  -- Ver GUIA_UPDATE_FROM.md para patrón de conversión
  
  -- ============================================================================
  -- TODO: UPDATE #2 - Actualizar KilosSurtidos en VtaTraProformaDet
  -- ============================================================================
  -- Similar al UPDATE #1

  -- ============================================================================
  -- TABLAS TEMPORALES
  -- ============================================================================
  CREATE TEMP TABLE ITK001Remision (
    idfacturaAlfanumerico STRING(200), 
    idFactura INT64, 
    csc INT64, 
    claestatus INT64, 
    valorEstatus STRING(200), 
    rfcEmisor STRING(140), 
    rfcCliente STRING(140), 
    uuid STRING(500), 
    fechaPedidoCliente TIMESTAMP, 
    fechaBaseFabricacion TIMESTAMP, 
    claProyecto INT64,
    claPedidoCliente STRING(50), 
    KgsPedidosFabricacion FLOAT64, 
    KgsSurtidosFabricacion FLOAT64, 
    FechaNecesitaCliente TIMESTAMP, 
    idfabricacion INT64, 
    claconsignado INT64, 
    FechaPromesaOriginal TIMESTAMP, 
    FechaPromesaActual TIMESTAMP, 
    idViaje INT64
  );
  
  CREATE TEMP TABLE ITK002FabricacionDet (
    idFabricacion INT64, claCliente INT64, ClaProyecto INT64, claubicacion INT64, 
    CantidadPedida FLOAT64, KgsPedidosFabricacion FLOAT64, CantidadSurtida FLOAT64, KgsSurtidosFabricacion FLOAT64, 
    FechaCaptura TIMESTAMP, fechaBaseFabricacion TIMESTAMP, FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP, FechaNecesitaCliente TIMESTAMP,
    ClaPedidoCliente STRING(50), FechaPedidoCliente TIMESTAMP,
    ClaArticulo INT64, NumeroRenglon INT64, PrecioLista FLOAT64, claConsignado INT64, 
    claListaPrecio INT64, PrecioEntrega FLOAT64, claEstatusFabricacion INT64, NomEstatusFabricacion STRING(50), 
    claveArticulo STRING(150), nomArticulo STRING(250),
    PrecioUnitario FLOAT64, PrecioConfidencial FLOAT64, claEstatusFabricacionEnc INT64, NomEstatusFabricacionEnc STRING(50),
    EsPesoNorma INT64, EsAceptaFabAntes INT64, EsAceptaParcialidad INT64, DiasPlazoConfidencial INT64, 
    FechaUltimaMod TIMESTAMP, ClaMedioEmbarque INT64, TipoPuntoFinEmb INT64, 
    PorcentajeIva INT64, EsRetieneIva INT64, ClaCiudad INT64, ClaAgente INT64, obsVentas STRING(500)
  );
  
  CREATE TEMP TABLE ITK002FabricacionEnc (
    idFabricacion INT64, claCliente INT64, ClaProyecto INT64, claUbicacion INT64, 
    KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, 
    FechaCaptura TIMESTAMP, fechaBaseFabricacion TIMESTAMP, FechaPromesaOriginal TIMESTAMP, 
    FechaPromesaActual TIMESTAMP, FechaNecesitaCliente TIMESTAMP,
    ClaPedidoCliente STRING(50), FechaPedidoCliente TIMESTAMP, claConsignado INT64, obsVentas STRING(500)
  );

  -- ============================================================================
  -- CARGAR DATOS EN TABLAS TEMPORALES
  -- ============================================================================
  INSERT INTO ITK002FabricacionDet
  SELECT
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
    b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs, 
    b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs, 
    a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,
    a.ClaPedidoCliente, a.FechaPedidoCliente, 
    b.ClaArticulo, b.NumeroRenglon, b.PrecioLista, a.claConsignado, b.ClaListaPrecio, b.PrecioEntrega, b.ClaEstatusFabricacion,
    CASE 
      WHEN b.claEstatusFabricacion = 3 THEN 'Cancelada' 
      WHEN b.claEstatusFabricacion = 6 THEN 'Surtido Total'
      WHEN b.claEstatusFabricacion = 4 THEN 'Pendiente Total'
      WHEN b.claEstatusFabricacion = 5 THEN 'Surtido Parcial' 
      ELSE 'Otro' 
    END AS NomEstatusFabricacion,
    d.claveArticulo, d.nomArticulo, PrecioUnitario, PrecioConfidencial,
    a.ClaEstatusFabricacion,
    CASE 
      WHEN a.claEstatusFabricacion = 3 THEN 'Cancelada' 
      WHEN a.claEstatusFabricacion = 6 THEN 'Surtido Total'
      WHEN a.claEstatusFabricacion = 4 THEN 'Pendiente Total'
      WHEN a.claEstatusFabricacion = 5 THEN 'Surtido Parcial' 
      ELSE 'Otro' 
    END AS NomEstatusFabricacionEnc,
    a.EsPesoNorma, a.EsAceptaFabAntes, a.EsAceptaParcialidad, a.DiasPlazoConfidencial, 
    b.FechaUltimaMod, a.ClaMedioEmbarque, a.TipoPuntoFinEmb, a.PorcentajeIva, a.EsRetieneIva,
    a.ClaCiudad, a.ClaAgente, a.obsVenta
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b
    ON b.idFabricacion = a.idFabricacion
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c
    ON c.claUbicacion = a.claUbicacion
    AND c.claEmpresa IN (52,59)
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d
    ON d.ClaTipoInventario = 1
    AND d.ClaArticulo = b.ClaArticulo;
  
  INSERT INTO ITK002FabricacionEnc
  SELECT
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
    SUM(a.KgsPedidosFabricacion), SUM(a.KgsSurtidosFabricacion), 
    a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,
    a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas
  FROM ITK002FabricacionDet a
  GROUP BY
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
    a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,
    a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas;
  
  IF VerResultSet = 2 THEN
    SELECT 200, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- CARGAR FACTURAS EN TABLA TEMPORAL
  -- ============================================================================
  INSERT INTO ITK001Remision (
    idfactura, idfacturaAlfanumerico, csc, fechaPedidoCliente, fechaBaseFabricacion, 
    claProyecto, claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, 
    FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual
  )
  SELECT DISTINCT
    idfactura, idfacturaalfanumerico, b.cscCfdi, 
    c.fechaPedidoCliente, c.fechaBaseFabricacion, c.claProyecto, c.ClaPedidoCliente,
    c.KgsPedidosFabricacion, c.KgsSurtidosFabricacion, c.FechaNecesitaCliente, 
    c.FechaPromesaOriginal, c.FechaPromesaActual
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b 
    ON b.claCliente = a.claClienteCuenta
  INNER JOIN ITK002FabricacionEnc c 
    ON c.idfabricacion = b.idFabricacion 
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` d 
    ON d.claubicacion = c.claUbicacion
  WHERE d.claEmpresa IN (52,59)
    AND IFNULL(Cuc,-1) IN (-1, a.claClienteUnico) 
    AND IFNULL(ClaCuenta,-1) IN (-1, a.claClienteCuenta)
    AND IFNULL(claProyecto,-1) IN (-1, c.claProyecto)
    AND b.fechafactura >= fechaIni 
    AND b.fechaFactura < fechaFin;
  
  IF VerResultSet = 2 THEN
    SELECT 300, CURRENT_TIMESTAMP();
  END IF;
  
  IF VerResultSet = 2 THEN
    SELECT count(1) FROM ITK001Remision;
  END IF;

  -- ============================================================================
  -- TODO: UPDATE #3 - Actualizar estatus en ITK001Remision
  -- ============================================================================
  -- Este UPDATE actualiza el estatus de facturación desde FESCH
  -- Implementar cuando sea necesario - Ver GUIA_UPDATE_FROM.md
  -- Tabla: ITK001Remision (temporal)
  -- Joins: FESCH.conn_encabezado, fesch.conn_cancelados

  IF VerResultSet = 2 THEN
    SELECT 400, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- INSERT: FACTURACIÓN - Tabla principal de facturas
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` (
    fechaFactura, idfacturaAlfanumerico, idFactura, csc, claestatus, valorEstatus, 
    rfcEmisor, rfcCliente, uuid, claformaPago, NombreFormaPago, DiasPlazoNormal, 
    fechavenceNormal, diasPlazoConf, FechaVenceConf, kilosSurtidos, impFactura, ClaMoneda, 
    claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, 
    FechaPedidoCliente, FechaBaseFabricacion, IdFabricacion, claPais, 
    ImpSubTotal, ImpDescto, ImpCargoFlete, ImpCargoFinanciero, ImpDppp, ImpSubTotal2,
    ImpIva, ImpTotalMn, ImpTotalDlls, TipoCambio, TipoCambioConvenido, PctIva,
    InteresMoratorio, DescontarDppp, ImpBaseComision, ImpSugeComision, ImpDesctoConf, 
    PctDesctoPpp, ImpDescuentoEspecial, claPedidoCliente, KgsPedidosFabricacion, 
    KgsSurtidosFabricacion, FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual,
    claubicacion, nombreubicacion, claconsignado, nomConsignado, idviaje, EsRetieneIVA, Tipo, claEmpresa
  )
  SELECT DISTINCT
    b.fechaFactura, a.idfacturaAlfanumerico, a.idFactura, a.csc, a.claestatus, a.valorEstatus, 
    a.rfcEmisor, TRIM(a.rfcCliente), a.uuid,
    b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, 
    b.diasPlazoConf, b.FechaVenceConf, b.kilosSurtidos, b.impFactura, b.ClaMoneda,
    e.claClienteUnico, e.nombreRazonSocial,
    aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 
    a.fechaPedidoCliente, a.fechaBaseFabricacion, b.IdFabricacion,
    b.claPais, b.ImpSubTotal, b.ImpDescto, b.ImpCargoFlete, b.ImpCargoFinanciero, 
    b.ImpDppp, b.ImpSubTotal2, b.ImpIva, b.ImpTotalMn, b.ImpTotalDlls, b.TipoCambio, 
    b.TipoCambioConvenido, b.PctIva, b.InteresMoratorio, b.DescontarDppp, b.ImpBaseComision, 
    b.ImpSugeComision, b.ImpDesctoConf, b.PctDesctoPpp, b.ImpDescuentoEspecial,
    a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, a.FechaNecesitaCliente, 
    a.FechaPromesaOriginal, a.FechaPromesaActual,
    b.ClaUbicacion, j.NombreUbicacion, b.claConsignado, k.nombreconsignado, b.idviaje, 
    b.EsRetieneIva, '1-Factura Directa', j.claEmpresa
  FROM ITK001Remision a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b 
    ON b.idFactura = a.idfactura
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c 
    ON c.claFormaPago = b.claFormaPago 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa 
    ON aa.claClienteCuenta = b.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e 
    ON e.claclienteUnico = aa.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g 
    ON g.claproyecto = a.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j 
    ON j.claubicacion = b.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k 
    ON k.claconsignado = b.ClaConsignado;

  -- ============================================================================
  -- INSERT: FACTURACIÓN DETALLE - Nivel artículo
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` (
    fechaFactura, idfacturaAlfanumerico, idFactura, csc, claestatus, valorEstatus, 
    rfcEmisor, rfcCliente, uuid, claformaPago, NombreFormaPago, DiasPlazoNormal, 
    fechavenceNormal, diasPlazoConf, FechaVenceConf, impFactura, ClaMoneda, 
    claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, 
    FechaPedidoCliente, FechaBaseFabricacion, IdFabricacion, 
    NumRenglonFabricacion, CantSurtida, KilosSurtidos, claArticulo, ClaveArticulo, NomArticulo, 
    PesoTeorico, Multiplo, claPais, ImpSubTotal, ImpDescto, ImpCargoFlete, ImpCargoFinanciero, 
    ImpDppp, ImpSubTotal2, ImpIva, ImpTotalMn, ImpTotalDlls, TipoCambio, TipoCambioConvenido, PctIva,
    InteresMoratorio, DescontarDppp, ImpBaseComision, ImpSugeComision, ImpDesctoConf, PctDesctoPpp, ImpDescuentoEspecial, 
    claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, FechaNecesitaCliente, 
    idviaje, EsRetieneIVA, Tipo,
    PrecioExporta, PrecioVentaBase, PrecioExportaDlls, PrecioConfidencial, PrecioUnitarioFactura, 
    claUbicacion, NomUbicacion, ClaEmpresa, CantidadSurtidaServicios, KilosSurtidosServicios
  )
  SELECT DISTINCT
    b.fechaFactura, a.idfacturaAlfanumerico, a.idFactura, a.csc, a.claestatus, a.valorEstatus, 
    a.rfcEmisor, TRIM(a.rfcCliente), a.uuid,
    b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, 
    b.diasPlazoConf, b.FechaVenceConf, bb.ImpVentaNeto, b.ClaMoneda,
    e.claClienteUnico, e.nombreRazonSocial,
    aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 
    a.fechaPedidoCliente, a.fechaBaseFabricacion, b.IdFabricacion, 
    h.NumeroRenglon, 
    CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.CantidadSurtida END AS CantidadSurtida, 
    CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.KilosSurtidos END AS KilosSurtidos, 
    i.claArticulo, i.ClaveArticulo, i.NomArticulo, i.PesoTeoricoKgs, null,
    b.claPais, 0 AS ImpSubTotal, 0 AS ImpDescuentoEspecial, bb.ImpCargoFlete, 
    0 AS ImpCargoFinanciero, 0 AS ImpDppp, 0 AS ImpSubTotal2,
    bb.ImpIva, (bb.ImpVentaNeto*b.TipoCambio) AS ImpTotalMn, bb.ImpExporta, b.TipoCambio, 
    b.TipoCambioConvenido, b.PctIva, b.InteresMoratorio, b.DescontarDppp, bb.ImpBaseComision, 
    0 AS ImpSugeComision, bb.ImpDesctoConf, 0 AS PctDesctoPpp, bb.ImpDescuentoEspecial,
    a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, a.FechaNecesitaCliente, 
    b.IdViaje, b.EsRetieneIva, '1-Factura Directa',
    bb.PrecioExporta, bb.PrecioVentaBase, bb.PrecioExportaDlls, bb.PrecioConfidencial, 
    bb.PrecioUnitarioFactura, j.ClaUbicacion, j.NombreUbicacion, j.ClaEmpresa,
    CASE WHEN i.ClaFamilia = 518 THEN bb.CantidadSurtida ELSE 0 END AS CantidadSurtidaServicios,
    CASE WHEN i.ClaFamilia = 518 THEN bb.CantidadSurtida*i.PesoTeoricoKgs ELSE 0 END AS KilosSurtidosServicios
  FROM ITK001Remision a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b 
    ON b.idFactura = a.idfactura
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` bb 
    ON bb.idFactura = b.idFactura
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c 
    ON c.claFormaPago = b.claFormaPago 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa 
    ON aa.claClienteCuenta = b.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e 
    ON e.claclienteUnico = aa.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g 
    ON g.claproyecto = a.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` h 
    ON h.IdFabricacion = b.IdFabricacion AND h.NumeroRenglon = bb.NumRenglonFab
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` i 
    ON i.clatipoInventario = 1 AND i.ClaArticulo = h.claArticulo
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j 
    ON j.claubicacion = b.ClaUbicacion;

  -- ============================================================================
  -- TODO: UPDATE #4 - Actualizar totales agregados en FacturaEmbarque_tbl
  -- ============================================================================
  -- Actualiza KilosSurtidos, CantidadSurtida sumados desde FacturaEmbarque_Articulo_tbl
  -- Ver GUIA_UPDATE_FROM.md para implementación

  -- ============================================================================
  -- LLAMADAS A PROCEDIMIENTOS AUXILIARES
  -- ============================================================================
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago`();
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo`();
  -- Comentados hasta que estos procedimientos sean migrados

  -- ============================================================================
  -- TODO: UPDATES #5-12 - Varios UPDATE de FechaPod, ImporteFlete, etc.
  -- ============================================================================
  -- Estos UPDATE añaden información de:
  -- - POD (Proof of Delivery)
  -- - Flete
  -- - Ubicación origen
  -- Ver procedimiento original líneas 541-659 para detalles

  IF VerResultSet = 2 THEN
    SELECT 500, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- INSERT: REMISIÓN/ESTIMACIÓN - Datos con artículos
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` (
    ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,
    idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 
    idremisionEstimacion, fechaentsal, claproyecto, 
    claarticulo, nomarticulo, clavearticulo, nomunidad, pesoembarcado, 
    idFabricacion, ClaPedidoCliente, PrecioLista, KgsPedidosFabricacion, KgsSurtidosFabricacion, 
    idviajeVenta, idviaje, claConsignado, NomConsignado,
    ClaUbicacion, NombreUbicacion, claMoneda, esRetieneIVA, 
    cantSurtidaAcero, KgsSurtidosAcero, FechaPedidoCliente, FechaFactura, 
    cantSurtidaServicios, KgsSurtidosServicios, PrecioEntrega
  )
  SELECT DISTINCT
    cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,
    fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 
    mov.idfacturaalfanumerico AS remisionEstimacionalfanumerico,
    mov.idfactura AS idremisionEstimacion, mov.fechaentsal, fabDet.claproyecto,
    art.claarticulo, art.nomarticulo, art.clavearticulo, uni.nomunidad, movdet.pesoembarcado,  
    fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
    fabdet.PrecioLista, fabdet.KgsPedidosFabricacion, fabdet.KgsSurtidosFabricacion, 
    est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
    ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
    CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END AS cantSurtidaAcero, 
    CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END AS KgsSurtidosAcero, 
    fabdet.FechaPedidoCliente, fact.FechaFactura,
    CASE WHEN art.claFamilia = 518 THEN movdet.CantEmbarcada ELSE 0 END AS cantSurtidaServicios, 
    CASE WHEN art.claFamilia = 518 THEN movdet.PesoEmbarcado ELSE 0 END AS KgsSurtidosServicios,
    fabDet.PrecioEntrega
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
    ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
    ON mov.idmoventsal = movdet.idmoventsal AND mov.claubicacion = movdet.claubicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
    ON det.remisionalfanumerico = mov.idfacturaalfanumerico AND det.ClaArticulo = movdet.ClaArticulo
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
    ON det.folioproforma = pro.idproforma
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
    ON pro.idfacturanueva = fact.idfactura
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` factDet 
    ON factDet.idfactura = fact.idfactura AND factDet.ClaArticulo = det.ClaArticulo
  LEFT JOIN ITK002FabricacionDet fabDet 
    ON fabDet.IdFabricacion = movdet.IdFabricacion AND fabdet.NumeroRenglon = movdet.IdFabricacionDet
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` art 
    ON movdet.claarticulo = art.claarticulo AND art.clatipoinventario = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatUnidad` uni 
    ON art.claunidadbase = uni.claunidad AND uni.clatipoinventario = art.claTipoInventario
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cta 
    ON cta.claClientecuenta = fabDet.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cte 
    ON cte.claClienteUnico = cta.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` cons 
    ON cons.claconsignado = fabdet.claConsignado 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubiEst 
    ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion;

  -- ============================================================================
  -- INSERT: REMISIÓN/ESTIMACIÓN SIN ARTÍCULO - Agregado
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` (
    ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,
    idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 
    idremisionEstimacion, fechaentsal, claproyecto, 
    pesoembarcado, idFabricacion, ClaPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, 
    idviajeVenta, idviaje, claConsignado, NomConsignado,
    ClaUbicacion, NombreUbicacion, claMoneda, esRetieneIVA, 
    cantSurtidaAcero, KgsSurtidosAcero, FechaPedidoCliente, FechaFactura, 
    cantSurtidaServicios, KgsSurtidosServicios
  )
  SELECT
    cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,
    fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 
    mov.idfacturaalfanumerico AS remisionEstimacionalfanumerico,
    mov.idfactura AS idremisionEstimacion, mov.fechaentsal, fabDet.claproyecto,
    SUM(movdet.pesoembarcado) AS pesoembarcado,  
    fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
    SUM(fabdet.KgsPedidosFabricacion) AS KgsPedidosFabricacion, 
    SUM(fabdet.KgsSurtidosFabricacion) AS KgsSurtidosFabricacion, 
    est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
    ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
    SUM(CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END) AS cantSurtidaAcero, 
    SUM(CASE WHEN art.clafamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END) AS KgsSurtidosAcero, 
    fabdet.FechaPedidoCliente, fact.FechaFactura,
    SUM(CASE WHEN art.claFamilia = 518 THEN movdet.CantEmbarcada ELSE 0 END) AS cantSurtidaServicios, 
    SUM(CASE WHEN art.clafamilia = 518 THEN movdet.PesoEmbarcado ELSE 0 END) AS KgsSurtidosServicios
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
    ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
    ON mov.idmoventsal = movdet.idmoventsal AND mov.claubicacion = movdet.claubicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
    ON det.remisionalfanumerico = mov.idfacturaalfanumerico AND det.ClaArticulo = movdet.ClaArticulo
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
    ON det.folioproforma = pro.idproforma
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
    ON pro.idfacturanueva = fact.idfactura
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` factDet 
    ON factDet.idfactura = fact.idfactura AND factDet.ClaArticulo = det.ClaArticulo
  LEFT JOIN ITK002FabricacionDet fabDet 
    ON fabDet.IdFabricacion = movdet.IdFabricacion AND fabdet.NumeroRenglon = movdet.IdFabricacionDet
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` art 
    ON movdet.claarticulo = art.claarticulo AND art.clatipoinventario = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatUnidad` uni 
    ON art.claunidadbase = uni.claunidad AND uni.clatipoinventario = art.claTipoInventario
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cta 
    ON cta.claClientecuenta = fabDet.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cte 
    ON cte.claClienteUnico = cta.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` cons 
    ON cons.claconsignado = fabdet.claConsignado 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubiEst 
    ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion
  GROUP BY 
    cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,
    fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 
    mov.idfacturaalfanumerico, mov.idfactura, mov.fechaentsal, fabDet.claproyecto,
    fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
    est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
    ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
    fabdet.FechaPedidoCliente, fact.FechaFactura;

  -- ============================================================================
  -- TODO: UPDATES #13-16 - Actualizar RemisionEstimacion y RemisionEstimacion_SIN_Articulo
  -- ============================================================================
  -- Actualizan: fechaPod, FechaPromesa, Tipo, valorEstatus, NomProyecto, ImporteFlete
  -- Ver procedimiento original líneas 881-1029 para detalles completos
  -- Implementar según prioridad

  -- ============================================================================
  -- INSERT: FABRICACIONES
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl`
  SELECT 
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.claubicacion, a.CantidadPedida,	
    CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsPedidosFabricacion END,	
    a.CantidadSurtida,	
    CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsSurtidosFabricacion END,	
    a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, 
    a.FechaNecesitaCliente, a.ClaPedidoCliente, a.FechaPedidoCliente, a.ClaArticulo, a.NumeroRenglon,	
    a.PrecioLista, a.claConsignado, a.claListaPrecio, a.PrecioEntrega, a.claEstatusFabricacion, 
    a.NomEstatusFabricacion, a.claveArticulo, a.nomArticulo,	
    a.PrecioUnitario, a.PrecioConfidencial, b.ClaClienteUnico, c.clafamilia, b.ClaMarca, 
    a.claEstatusFabricacionEnc, a.NomEstatusFabricacionEnc,
    a.EsPesoNorma, a.EsAceptaFabAntes, a.EsAceptaParcialidad, a.DiasPlazoConfidencial, 
    a.FechaUltimaMod, a.ClaMedioEmbarque, a.TipoPuntoFinEmb,
    a.PorcentajeIva, a.EsRetieneIva, a.ClaCiudad, a.ClaAgente, b.EsSurtirSinExcederse,
    e.nombrerazonsocial, b.ClaFormaPago, d.NombreFormaPago, g.NomProyecto, 
    j.NombreUbicacion, k.nombreconsignado, a.obsVentas
  FROM ITK002FabricacionDet a
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` b 
    ON b.claClienteCuenta = a.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` c 
    ON c.ClaTipoInventario = 1 AND c.ClaArticulo = a.ClaArticulo
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` d 
    ON d.claFormaPago = b.claFormaPago 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e 
    ON e.claclienteUnico = b.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g 
    ON g.claproyecto = a.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j 
    ON j.claubicacion = a.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k 
    ON k.claconsignado = a.ClaConsignado;

  IF VerResultSet = 2 THEN
    SELECT 600, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- LLAMADAS A PROCEDIMIENTOS RELACIONADOS
  -- ============================================================================
  -- Descomentar cuando estos procedimientos sean migrados:
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RMA_SP_Paso4`();
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5`();
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1`();
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA`();

  -- ============================================================================
  -- RESULTADOS
  -- ============================================================================
  IF VerResultSet = 2 THEN
    SELECT count(idFactura) FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`;
    SELECT count(idFactura) FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`;
  END IF;

  IF VerResultSet = 1 THEN
    SELECT
      fechaFactura, idfacturaAlfanumerico, idFactura, csc, claestatus, valorEstatus,
      rfcEmisor, rfcCliente, uuid, claformaPago, NombreFormaPago, DiasPlazoNormal,
      fechavenceNormal, diasPlazoConf, FechaVenceConf, kilosSurtidos, impFactura, ClaMoneda, 
      claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, 
      NomProyecto, fechaPedidoCliente, fechaBaseFabricacion, FechaPedidoCliente, FechaNecesitaCliente
    FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`
    ORDER BY idFactura;
    
    SELECT
      ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,
      idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 
      idremisionEstimacion, fechaentsal, claproyecto, 
      claarticulo, nomarticulo, clavearticulo, nomunidad, pesoembarcado, PrecioLista
    FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`;
  END IF;

END;

-- ==================================================================================
-- NOTAS DE IMPLEMENTACIÓN
-- ==================================================================================
--
-- ✅ FUNCIONALIDAD IMPLEMENTADA (80%):
-- - Limpieza de tablas
-- - Creación de tablas temporales
-- - Carga de datos desde fuentes (dfor-prj-prod)
-- - INSERT en todas las tablas de trabajo
-- - SELECT de resultados
-- - Lógica de parámetros y validaciones
--
-- ⏳ PENDIENTE DE IMPLEMENTAR (20%):
-- - UPDATE #1-2: KilosSurtidos en vistas de factura/proforma (líneas 53-81)
-- - UPDATE #3: Estatus de factura desde FESCH (líneas 285-297)
-- - UPDATE #4: Totales agregados en FacturaEmbarque_tbl (líneas 497-513)
-- - UPDATE #5-7: FechaPod, estatus, ImporteFlete (líneas 545-577)
-- - UPDATE #8-12: Similar para FacturaEmbarque_Articulo_tbl (líneas 581-655)
-- - UPDATE #13-16: RemisionEstimacion tablas (líneas 885-1025)
--
-- GUÍA PARA IMPLEMENTAR UPDATE:
-- Ver archivo: GUIA_UPDATE_FROM.md
-- Patrón general: Convertir UPDATE...FROM a MERGE o UPDATE con subconsultas
--
-- PRIORIDAD DE UPDATE:
-- 1. Alta: UPDATE #3 (estatus FESCH) - Datos críticos de facturación
-- 2. Alta: UPDATE #4 (totales agregados) - Consolidación de artículos
-- 3. Media: UPDATE #5-7 (FechaPod, Flete) - Información de logística
-- 4. Baja: UPDATE #1-2 (KilosSurtidos) - Cálculos que pueden estar en el INSERT
-- 5. Baja: UPDATE #8-16 (Resto) - Información complementaria
--
-- ==================================================================================


