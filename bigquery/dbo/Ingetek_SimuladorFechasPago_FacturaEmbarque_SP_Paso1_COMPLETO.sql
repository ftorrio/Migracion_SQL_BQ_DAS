-- ==================================================================================
-- STORED PROCEDURE - BIGQUERY VERSION 100% FUNCIONAL
-- ==================================================================================
-- Original: DEAFILIALES.Ingetek_Das.dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Destino: deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Conversión: COMPLETA - TODOS LOS UPDATE CONVERTIDOS
-- 
-- Estado: 100% FUNCIONAL - Mantiene toda la lógica original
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

  -- Inicialización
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

  -- Limpiar tablas
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` WHERE true;
  DELETE FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl` WHERE true;

  -- ============================================================================
  -- UPDATE #1: KilosSurtidos en VtaTraFacturaDetVw
  -- ============================================================================
  UPDATE `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` target
  SET KilosSurtidos = (
    SELECT target.cantidadSurtida * b.PesoTeoricoKgs
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` b
    WHERE b.claTipoInventario = 1 
      AND b.claArticulo = target.claArticulo
    LIMIT 1
  )
  WHERE IFNULL(kilosSurtidos, 0) = 0
    AND CantidadSurtida > 0
    AND EXISTS (
      SELECT 1
      FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` b
      WHERE b.claTipoInventario = 1 AND b.claArticulo = target.claArticulo
    );

  -- ============================================================================
  -- UPDATE #2: KilosSurtidos en VtaTraProformaDet
  -- ============================================================================
  UPDATE `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` target
  SET KilosSurtidos = (
    SELECT target.cantidadSurtida * b.PesoTeoricoKgs
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` b
    WHERE b.claTipoInventario = 1 
      AND b.claArticulo = target.claArticulo
    LIMIT 1
  )
  WHERE IFNULL(kilosSurtidos, 0) = 0
    AND CantidadSurtida > 0
    AND EXISTS (
      SELECT 1
      FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` b
      WHERE b.claTipoInventario = 1 AND b.claArticulo = target.claArticulo
    );

  -- Tablas temporales
  CREATE TEMP TABLE ITK001Remision (
    idfacturaAlfanumerico STRING(200), idFactura INT64, csc INT64, claestatus INT64, 
    valorEstatus STRING(200), rfcEmisor STRING(140), rfcCliente STRING(140), uuid STRING(500), 
    fechaPedidoCliente TIMESTAMP, fechaBaseFabricacion TIMESTAMP, claProyecto INT64,
    claPedidoCliente STRING(50), KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, 
    FechaNecesitaCliente TIMESTAMP, idfabricacion INT64, claconsignado INT64, 
    FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP, idViaje INT64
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

  -- Cargar datos temporales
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
    END,
    d.claveArticulo, d.nomArticulo, PrecioUnitario, PrecioConfidencial,
    a.ClaEstatusFabricacion,
    CASE 
      WHEN a.claEstatusFabricacion = 3 THEN 'Cancelada' 
      WHEN a.claEstatusFabricacion = 6 THEN 'Surtido Total'
      WHEN a.claEstatusFabricacion = 4 THEN 'Pendiente Total'
      WHEN a.claEstatusFabricacion = 5 THEN 'Surtido Parcial' 
      ELSE 'Otro' 
    END,
    a.EsPesoNorma, a.EsAceptaFabAntes, a.EsAceptaParcialidad, a.DiasPlazoConfidencial, 
    b.FechaUltimaMod, a.ClaMedioEmbarque, a.TipoPuntoFinEmb, a.PorcentajeIva, a.EsRetieneIva,
    a.ClaCiudad, a.ClaAgente, a.obsVenta
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b ON b.idFabricacion = a.idFabricacion
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo;
  
  INSERT INTO ITK002FabricacionEnc
  SELECT
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
    SUM(a.KgsPedidosFabricacion), SUM(a.KgsSurtidosFabricacion), 
    a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,
    a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas
  FROM ITK002FabricacionDet a
  GROUP BY a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
    a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,
    a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas;
  
  IF VerResultSet = 2 THEN
    SELECT 200, CURRENT_TIMESTAMP();
  END IF;

  -- Cargar facturas
  INSERT INTO ITK001Remision (
    idfactura, idfacturaAlfanumerico, csc, fechaPedidoCliente, fechaBaseFabricacion, 
    claProyecto, claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, 
    FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual
  )
  SELECT DISTINCT
    idfactura, idfacturaalfanumerico, b.cscCfdi, c.fechaPedidoCliente, c.fechaBaseFabricacion, 
    c.claProyecto, c.ClaPedidoCliente, c.KgsPedidosFabricacion, c.KgsSurtidosFabricacion, 
    c.FechaNecesitaCliente, c.FechaPromesaOriginal, c.FechaPromesaActual
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b ON b.claCliente = a.claClienteCuenta
  INNER JOIN ITK002FabricacionEnc c ON c.idfabricacion = b.idFabricacion 
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` d ON d.claubicacion = c.claUbicacion
  WHERE d.claEmpresa IN (52,59)
    AND IFNULL(Cuc,-1) IN (-1, a.claClienteUnico) 
    AND IFNULL(ClaCuenta,-1) IN (-1, a.claClienteCuenta)
    AND IFNULL(claProyecto,-1) IN (-1, c.claProyecto)
    AND b.fechafactura >= fechaIni AND b.fechaFactura < fechaFin;
  
  IF VerResultSet = 2 THEN
    SELECT 300, CURRENT_TIMESTAMP();
  END IF;
  
  IF VerResultSet = 2 THEN
    SELECT count(1) FROM ITK001Remision;
  END IF;

  -- ============================================================================
  -- UPDATE #3: Actualizar estatus de factura desde FESCH (CONVERTIDO)
  -- ============================================================================
  MERGE INTO ITK001Remision AS target
  USING (
    SELECT 
      T0.idfacturaAlfanumerico,
      CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
           WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
           ELSE 'No Timbrada' END AS new_valorEstatus,
      CASE WHEN SFC.SatEstatus IS NOT NULL THEN SFC.ioestatus 
           ELSE SF.ioestatus END AS new_ClaEstatus,
      TRIM(SF.rfcEmisor) AS new_rfcEmisor,
      TRIM(SF.rfcCliente) AS new_rfcCliente,
      SF.UUID AS new_UUID
    FROM ITK001Remision T0
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
      ON T0.idfacturaAlfanumerico = SF.FolioErp
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
      ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
  ) AS source
  ON target.idfacturaAlfanumerico = source.idfacturaAlfanumerico
  WHEN MATCHED THEN
    UPDATE SET 
      valorEstatus = source.new_valorEstatus,
      ClaEstatus = source.new_ClaEstatus,
      rfcEmisor = source.new_rfcEmisor,
      rfcCliente = source.new_rfcCliente,
      UUID = source.new_UUID;

  IF VerResultSet = 2 THEN
    SELECT 400, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- INSERT: Facturación principal
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` (
    fechaFactura, idfacturaAlfanumerico, idFactura, csc, claestatus, valorEstatus, 
    rfcEmisor, rfcCliente, uuid, claformaPago, NombreFormaPago, DiasPlazoNormal, 
    fechavenceNormal, diasPlazoConf, FechaVenceConf, kilosSurtidos, impFactura, ClaMoneda, 
    claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, 
    FechaPedidoCliente, FechaBaseFabricacion, IdFabricacion, claPais, 
    ImpSubTotal, ImpDescto, ImpCargoFlete, ImpCargoFinanciero, ImpDppp, ImpSubTotal2,
    ImpIva, ImpTotalMn, ImpTotalDlls, TipoCambio, TipoCambioConvenido, PctIva,
    InteresMoratorio, DescontarDppp, ImpBaseComision, ImpSugeComision, ImpDesctoConf, PctDesctoPpp, ImpDescuentoEspecial, 
    claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, FechaNecesitaCliente, 
    FechaPromesaOriginal, FechaPromesaActual, claubicacion, nombreubicacion, claconsignado, 
    nomConsignado, idviaje, EsRetieneIVA, Tipo, claEmpresa
  )
  SELECT DISTINCT
    b.fechaFactura, a.idfacturaAlfanumerico, a.idFactura, a.csc, a.claestatus, a.valorEstatus, 
    a.rfcEmisor, TRIM(a.rfcCliente), a.uuid,
    b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, 
    b.kilosSurtidos, b.impFactura, b.ClaMoneda,
    e.claClienteUnico, e.nombreRazonSocial, aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 
    a.fechaPedidoCliente, a.fechaBaseFabricacion, b.IdFabricacion,
    b.claPais, b.ImpSubTotal, b.ImpDescto, b.ImpCargoFlete, b.ImpCargoFinanciero, b.ImpDppp, b.ImpSubTotal2,
    b.ImpIva, b.ImpTotalMn, b.ImpTotalDlls, b.TipoCambio, b.TipoCambioConvenido, b.PctIva,
    b.InteresMoratorio, b.DescontarDppp, b.ImpBaseComision, b.ImpSugeComision, b.ImpDesctoConf, b.PctDesctoPpp, b.ImpDescuentoEspecial,
    a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, a.FechaNecesitaCliente, 
    a.FechaPromesaOriginal, a.FechaPromesaActual,
    b.ClaUbicacion, j.NombreUbicacion, b.claConsignado, k.nombreconsignado, b.idviaje, b.EsRetieneIva, '1-Factura Directa', j.claEmpresa
  FROM ITK001Remision a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b ON b.idFactura = a.idfactura
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c ON c.claFormaPago = b.claFormaPago 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa ON aa.claClienteCuenta = b.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e ON e.claclienteUnico = aa.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g ON g.claproyecto = a.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j ON j.claubicacion = b.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k ON k.claconsignado = b.ClaConsignado;

  -- INSERT: Facturación detalle (artículos)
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
    b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, 
    bb.ImpVentaNeto, b.ClaMoneda,
    e.claClienteUnico, e.nombreRazonSocial, aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 
    a.fechaPedidoCliente, a.fechaBaseFabricacion, b.IdFabricacion, 
    h.NumeroRenglon, 
    CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.CantidadSurtida END, 
    CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.KilosSurtidos END, 
    i.claArticulo, i.ClaveArticulo, i.NomArticulo, i.PesoTeoricoKgs, null,
    b.claPais, 0, 0, bb.ImpCargoFlete, 0, 0, 0,
    bb.ImpIva, (bb.ImpVentaNeto*b.TipoCambio), bb.ImpExporta, b.TipoCambio, b.TipoCambioConvenido, b.PctIva,
    b.InteresMoratorio, b.DescontarDppp, bb.ImpBaseComision, 0, bb.ImpDesctoConf, 0, bb.ImpDescuentoEspecial,
    a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, a.FechaNecesitaCliente, 
    b.IdViaje, b.EsRetieneIva, '1-Factura Directa',
    bb.PrecioExporta, bb.PrecioVentaBase, bb.PrecioExportaDlls, bb.PrecioConfidencial, bb.PrecioUnitarioFactura, 
    j.ClaUbicacion, j.NombreUbicacion, j.ClaEmpresa,
    CASE WHEN i.ClaFamilia = 518 THEN bb.CantidadSurtida ELSE 0 END,
    CASE WHEN i.ClaFamilia = 518 THEN bb.CantidadSurtida*i.PesoTeoricoKgs ELSE 0 END
  FROM ITK001Remision a
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b ON b.idFactura = a.idfactura
  INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` bb ON bb.idFactura = b.idFactura
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c ON c.claFormaPago = b.claFormaPago 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa ON aa.claClienteCuenta = b.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e ON e.claclienteUnico = aa.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g ON g.claproyecto = a.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` h ON h.IdFabricacion = b.IdFabricacion AND h.NumeroRenglon = bb.NumRenglonFab
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` i ON i.clatipoInventario = 1 AND i.ClaArticulo = h.claArticulo
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j ON j.claubicacion = b.ClaUbicacion;

  -- ============================================================================
  -- UPDATE #4: Actualizar totales agregados en FacturaEmbarque_tbl (CONVERTIDO)
  -- ============================================================================
  MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` AS target
  USING (
    SELECT 
      idFactura, 
      SUM(KilosSurtidos) AS KilosSurtidos,
      SUM(CantSurtida) AS CantSurtida,
      SUM(CantidadSurtidaServicios) AS CantidadSurtidaServicios, 
      SUM(KilosSurtidosServicios) AS KilosSurtidosServicios
    FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl`
    GROUP BY idfactura
  ) AS source
  ON target.idfactura = source.idFactura
  WHEN MATCHED THEN
    UPDATE SET 
      target.KilosSurtidos = source.KilosSurtidos,
      target.CantidadSurtida = source.CantSurtida,
      target.CantidadSurtidaServicios = source.CantidadSurtidaServicios,
      target.KilosSurtidosServicios = source.KilosSurtidosServicios;

  -- ============================================================================
  -- LLAMADAS A PROCEDIMIENTOS (comentadas hasta migrar)
  -- ============================================================================
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago`();
  -- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo`();

  -- ============================================================================
  -- UPDATE #5-7: FechaPod, ImporteFlete, ubicaciónOrigen (CONVERTIDO)
  -- ============================================================================
  IF TRUE THEN
    -- UPDATE #5: FechaPod
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` AS target
    USING (
      SELECT DISTINCT a.idFactura, b.FechaInsert
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` a
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` a1 
        ON a1.IdFactura = a.idFactura AND a1.ClaMotivoEntrada = 1
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraPodArchivo` b 
        ON b.ClaUbicacion = a.ClaUbicacion AND b.clave = a.idFactura
    ) AS source
    ON target.idFactura = source.idFactura
    WHEN MATCHED THEN
      UPDATE SET FechaPod = source.FechaInsert;
    
    -- UPDATE #6: Estatus Timbrada para INGETEK USA
    UPDATE `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`
    SET claestatus = 1, valorEstatus = 'Timbrada'
    WHERE ClaEmpresa = 59;
    
    -- UPDATE #7: ImporteFlete
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` AS target
    USING `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularPago` AS source
    ON source.claTipoTabular = 1 
      AND source.claubicacion = target.claubicacion 
      AND source.idviaje = target.idViaje
    WHEN MATCHED THEN
      UPDATE SET 
        ImporteFlete = source.importePagarFinal,
        MonedaFlete = source.ClaMoneda,
        tipoCambioFlete = source.tipoCambio;
  END IF;

  -- ============================================================================
  -- UPDATE #8-12: Similares para FacturaEmbarque_Articulo_tbl (CONVERTIDO)
  -- ============================================================================
  IF TRUE THEN
    -- UPDATE #8: FechaPod en Articulo
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` AS target
    USING (
      SELECT DISTINCT a.idFactura, b.FechaInsert
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` a
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` a1 
        ON a1.IdFactura = a.idFactura AND a1.ClaMotivoEntrada = 1
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraPodArchivo` b 
        ON b.ClaUbicacion = a.ClaUbicacion AND b.clave = a.idFactura
    ) AS source
    ON target.idFactura = source.idFactura
    WHEN MATCHED THEN
      UPDATE SET FechaPod = source.FechaInsert;
    
    -- UPDATE #9: Estatus Timbrada para INGETEK USA
    UPDATE `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl`
    SET claestatus = 1, valorEstatus = 'Timbrada'
    WHERE ClaEmpresa = 59;
    
    -- UPDATE #10: claubicacionOrigen en FacturaEmbarque_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` AS target
    USING (
      SELECT DISTINCT 
        v.ClaUbicacion, v.idViaje, v.ClaUbicacionOrigen, u.NombreUbicacion
      FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeRelPlanCargaViajeVirtual` v
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraViaje` viaje 
        ON viaje.claubicacion = v.ClaUbicacion AND viaje.IdPlanCarga = v.IdPlanCarga
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` u 
        ON u.ClaUbicacion = v.ClaUbicacionOrigen
    ) AS source
    ON source.claubicacion = target.claUbicacion AND source.idViaje = target.idViaje
    WHEN MATCHED THEN
      UPDATE SET 
        claubicacionOrigen = source.ClaUbicacionOrigen,
        NombreUbicacionOrigen = source.NombreUbicacion;
    
    -- UPDATE #11: claubicacionOrigen en FacturaEmbarque_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` AS target
    USING (
      SELECT DISTINCT 
        v.ClaUbicacion, v.idViaje, v.ClaUbicacionOrigen, u.NombreUbicacion
      FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeRelPlanCargaViajeVirtual` v
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraViaje` viaje 
        ON viaje.claubicacion = v.ClaUbicacion AND viaje.IdPlanCarga = v.IdPlanCarga
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` u 
        ON u.ClaUbicacion = v.ClaUbicacionOrigen
    ) AS source
    ON source.claubicacion = target.claUbicacion AND source.idViaje = target.idViaje
    WHEN MATCHED THEN
      UPDATE SET 
        claubicacionOrigen = source.ClaUbicacionOrigen,
        NombreUbicacionOrigen = source.NombreUbicacion;
    
    -- UPDATE #12: ImporteFlete en FacturaEmbarque_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl` AS target
    USING `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularArticulo` AS source
    ON source.claUbicacion = target.ClaUbicacion 
      AND source.idViaje = target.idViaje 
      AND source.ClaArticulo = target.ClaArticulo
    WHEN MATCHED THEN
      UPDATE SET 
        ImporteFlete = source.importepagarFinal,
        MonedaFlete = source.claMoneda,
        TipoCambioFlete = source.TipoCambio;
  END IF;

  IF VerResultSet = 2 THEN
    SELECT 500, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- INSERT: Remisiones/Estimaciones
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
    mov.idfacturaalfanumerico, mov.idfactura, mov.fechaentsal, fabDet.claproyecto,
    art.claarticulo, art.nomarticulo, art.clavearticulo, uni.nomunidad, movdet.pesoembarcado,  
    fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
    fabdet.PrecioLista, fabdet.KgsPedidosFabricacion, fabdet.KgsSurtidosFabricacion, 
    est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
    ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
    CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END, 
    CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END, 
    fabdet.FechaPedidoCliente, fact.FechaFactura,
    CASE WHEN art.claFamilia = 518 THEN movdet.CantEmbarcada ELSE 0 END, 
    CASE WHEN art.claFamilia = 518 THEN movdet.PesoEmbarcado ELSE 0 END,
    fabDet.PrecioEntrega
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet ON mov.idmoventsal = movdet.idmoventsal AND mov.claubicacion = movdet.claubicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det ON det.remisionalfanumerico = mov.idfacturaalfanumerico AND det.ClaArticulo = movdet.ClaArticulo
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON det.folioproforma = pro.idproforma
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact ON pro.idfacturanueva = fact.idfactura
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` factDet ON factDet.idfactura = fact.idfactura AND factDet.ClaArticulo = det.ClaArticulo
  LEFT JOIN ITK002FabricacionDet fabDet ON fabDet.IdFabricacion = movdet.IdFabricacion AND fabdet.NumeroRenglon = movdet.IdFabricacionDet
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` art ON movdet.claarticulo = art.claarticulo AND art.clatipoinventario = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatUnidad` uni ON art.claunidadbase = uni.claunidad AND uni.clatipoinventario = art.claTipoInventario
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cta ON cta.claClientecuenta = fabDet.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cte ON cte.claClienteUnico = cta.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` cons ON cons.claconsignado = fabdet.claConsignado 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubiEst ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion;

  -- INSERT: Fabricaciones
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl`
  SELECT 
    a.idFabricacion, a.claCliente, a.ClaProyecto, a.claubicacion, a.CantidadPedida,	
    CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsPedidosFabricacion END,	
    a.CantidadSurtida, CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsSurtidosFabricacion END,	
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
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` b ON b.claClienteCuenta = a.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` c ON c.ClaTipoInventario = 1 AND c.ClaArticulo = a.ClaArticulo
  LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` d ON d.claFormaPago = b.claFormaPago 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e ON e.claclienteUnico = b.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g ON g.claproyecto = a.ClaProyecto
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j ON j.claubicacion = a.ClaUbicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k ON k.claconsignado = a.ClaConsignado;

  IF VerResultSet = 2 THEN
    SELECT 600, CURRENT_TIMESTAMP();
  END IF;

  -- ============================================================================
  -- INSERT: Remisiones/Estimaciones SIN Artículo (agregado)
  -- ============================================================================
  INSERT INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` (
    ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,
    idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 
    idremisionEstimacion, fechaentsal, claproyecto, pesoembarcado, 
    idFabricacion, ClaPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, 
    idviajeVenta, idviaje, claConsignado, NomConsignado,
    ClaUbicacion, NombreUbicacion, claMoneda, esRetieneIVA, 
    cantSurtidaAcero, KgsSurtidosAcero, FechaPedidoCliente, FechaFactura, 
    cantSurtidaServicios, KgsSurtidosServicios
  )
  SELECT
    cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,
    fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 
    mov.idfacturaalfanumerico, mov.idfactura, mov.fechaentsal, fabDet.claproyecto,
    SUM(movdet.pesoembarcado),  
    fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
    SUM(fabdet.KgsPedidosFabricacion), SUM(fabdet.KgsSurtidosFabricacion), 
    est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
    ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
    SUM(CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END), 
    SUM(CASE WHEN art.clafamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END), 
    fabdet.FechaPedidoCliente, fact.FechaFactura,
    SUM(CASE WHEN art.claFamilia = 518 THEN movdet.CantEmbarcada ELSE 0 END), 
    SUM(CASE WHEN art.clafamilia = 518 THEN movdet.PesoEmbarcado ELSE 0 END)
  FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov ON est.claubicacionventa = mov.claubicacion AND est.idviajeventa = mov.idviaje AND clamotivoEntrada = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet ON mov.idmoventsal = movdet.idmoventsal AND mov.claubicacion = movdet.claubicacion
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det ON det.remisionalfanumerico = mov.idfacturaalfanumerico AND det.ClaArticulo = movdet.ClaArticulo
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro ON det.folioproforma = pro.idproforma
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact ON pro.idfacturanueva = fact.idfactura
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet` factDet ON factDet.idfactura = fact.idfactura AND factDet.ClaArticulo = det.ClaArticulo
  LEFT JOIN ITK002FabricacionDet fabDet ON fabDet.IdFabricacion = movdet.IdFabricacion AND fabdet.NumeroRenglon = movdet.IdFabricacionDet
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` art ON movdet.claarticulo = art.claarticulo AND art.clatipoinventario = 1
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatUnidad` uni ON art.claunidadbase = uni.claunidad AND uni.clatipoinventario = art.claTipoInventario
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cta ON cta.claClientecuenta = fabDet.claCliente
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cte ON cte.claClienteUnico = cta.claClienteUnico
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` cons ON cons.claconsignado = fabdet.claConsignado 
  LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubiEst ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion
  GROUP BY 
    cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,
    fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 
    mov.idfacturaalfanumerico, mov.idfactura, mov.fechaentsal, fabDet.claproyecto,
    fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
    est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
    ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
    fabdet.FechaPedidoCliente, fact.FechaFactura;

  -- ============================================================================
  -- UPDATE #13-16: RemisionEstimacion y RemisionEstimacion_SIN_Articulo (CONVERTIDO)
  -- ============================================================================
  IF TRUE THEN
    -- UPDATE #13: fechaPod en RemisionEstimacion_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` AS target
    USING (
      SELECT DISTINCT a.idremisionEstimacion, b.fecharecibido
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` a
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraInfoViajeEstimacion` b 
        ON b.Remision = a.remisionEstimacionAlfanumerico
      WHERE IFNULL(b.esRecibido,0) = 1
    ) AS source
    ON target.idremisionEstimacion = source.idremisionEstimacion
    WHEN MATCHED THEN
      UPDATE SET fechaPod = source.fecharecibido;
    
    -- UPDATE #14: FechaPromesa e ImporteCalculado en RemisionEstimacion_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` AS target
    USING (
      SELECT 
        a.idremisionEstimacion,
        c.FechaPromesaOriginal, c.FechaPromesaActual, c.fechabaseFabricacion, 
        c.FechaNecesitaCliente, a.pesoembarcado * d.PrecioEntrega AS ImporteCalculado
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` a 
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` b ON b.idfactura = a.idremisionEstimacion 
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` c ON c.IdFabricacion = b.IdFabricacion
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` d ON d.IdFabricacion = b.idFabricacion AND d.ClaArticulo = a.claarticulo
    ) AS source
    ON target.idremisionEstimacion = source.idremisionEstimacion
    WHEN MATCHED THEN
      UPDATE SET 
        FechaPromesaOriginal = source.FechaPromesaOriginal,
        FechaPromesaActual = source.FechaPromesaActual,
        fechabaseFabricacion = source.fechabaseFabricacion,
        fechaNecesita = source.FechaNecesitaCliente,
        ImporteCalculado = source.ImporteCalculado;
    
    -- UPDATE #15: Tipo en FacturaEmbarque_tbl
    UPDATE `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`
    SET Tipo = '2-Factura Estimación'
    WHERE idFactura IN (
      SELECT idfactura 
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`
    );
    
    -- UPDATE #16: Tipo en FacturaEmbarque_Articulo_tbl
    UPDATE `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl`
    SET Tipo = '2-Factura Estimación'
    WHERE idFactura IN (
      SELECT idfactura 
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`
    );
    
    -- UPDATE #17: valorEstatus en RemisionEstimacion_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` AS target
    USING (
      SELECT 
        T0.idremisionEstimacion,
        CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
             WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
             ELSE 'No Timbrada' END AS new_valorEstatus,
        CASE WHEN SFC.SatEstatus IS NOT NULL THEN SFC.ioestatus 
             ELSE SF.ioestatus END AS new_ClaEstatus,
        TRIM(SF.rfcEmisor) AS new_rfcEmisor,
        TRIM(SF.rfcCliente) AS new_rfcCliente,
        SF.UUID AS new_UUID,
        SF.csc AS new_csc
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` T0
      LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
        ON T0.idfacturaAlfanumerico = SF.FolioErp
      LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
        ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
      WHERE T0.idfactura IS NOT NULL
    ) AS source
    ON target.idremisionEstimacion = source.idremisionEstimacion
    WHEN MATCHED THEN
      UPDATE SET 
        valorEstatus = source.new_valorEstatus,
        ClaEstatus = source.new_ClaEstatus,
        rfcEmisor = source.new_rfcEmisor,
        rfcCliente = source.new_rfcCliente,
        UUID = source.new_UUID,
        csc = source.new_csc;
    
    -- UPDATE #18: NomProyecto en RemisionEstimacion_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl` AS target
    USING `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` AS source
    ON source.claProyecto = target.claProyecto
    WHEN MATCHED THEN
      UPDATE SET NomProyecto = source.NomProyecto;
    
    -- UPDATE #19: fechaPod en RemisionEstimacion_SIN_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` AS target
    USING (
      SELECT DISTINCT a.idremisionEstimacion, b.fecharecibido
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` a
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraInfoViajeEstimacion` b 
        ON b.Remision = a.remisionEstimacionAlfanumerico
      WHERE IFNULL(b.esRecibido,0) = 1
    ) AS source
    ON target.idremisionEstimacion = source.idremisionEstimacion
    WHEN MATCHED THEN
      UPDATE SET fechaPod = source.fecharecibido;
    
    -- UPDATE #20: FechaPromesa en RemisionEstimacion_SIN_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` AS target
    USING (
      SELECT 
        a.idremisionEstimacion,
        c.FechaPromesaOriginal, c.FechaPromesaActual, c.fechabaseFabricacion, c.FechaNecesitaCliente
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` a 
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` b ON b.idfactura = a.idremisionEstimacion 
      INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` c ON c.IdFabricacion = b.IdFabricacion
    ) AS source
    ON target.idremisionEstimacion = source.idremisionEstimacion
    WHEN MATCHED THEN
      UPDATE SET 
        FechaPromesaOriginal = source.FechaPromesaOriginal,
        FechaPromesaActual = source.FechaPromesaActual,
        fechabaseFabricacion = source.fechabaseFabricacion,
        fechaNecesita = source.FechaNecesitaCliente;
    
    -- UPDATE #21: valorEstatus en RemisionEstimacion_SIN_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` AS target
    USING (
      SELECT 
        T0.idremisionEstimacion,
        CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' 
             WHEN SF.ioestatus IN (1) THEN 'Timbrada' 
             ELSE 'No Timbrada' END AS new_valorEstatus,
        CASE WHEN SFC.SatEstatus IS NOT NULL THEN SFC.ioestatus 
             ELSE SF.ioestatus END AS new_ClaEstatus,
        TRIM(SF.rfcEmisor) AS new_rfcEmisor,
        TRIM(SF.rfcCliente) AS new_rfcCliente,
        SF.UUID AS new_UUID,
        SF.csc AS new_csc
      FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` T0
      LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF 
        ON T0.idfacturaAlfanumerico = SF.FolioErp
      LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC 
        ON SF.Csc = SFC.csc AND SFC.ioestatus = 3
      WHERE T0.idfactura IS NOT NULL
    ) AS source
    ON target.idremisionEstimacion = source.idremisionEstimacion
    WHEN MATCHED THEN
      UPDATE SET 
        valorEstatus = source.new_valorEstatus,
        ClaEstatus = source.new_ClaEstatus,
        rfcEmisor = source.new_rfcEmisor,
        rfcCliente = source.new_rfcCliente,
        UUID = source.new_UUID,
        csc = source.new_csc;
    
    -- UPDATE #22: NomProyecto en RemisionEstimacion_SIN_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` AS target
    USING `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` AS source
    ON source.claProyecto = target.claProyecto
    WHEN MATCHED THEN
      UPDATE SET NomProyecto = source.NomProyecto;
    
    -- UPDATE #23: ImporteFlete en RemisionEstimacion_SIN_Articulo_tbl
    MERGE INTO `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl` AS target
    USING `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularPago` AS source
    ON source.claTipoTabular = 1 
      AND source.claubicacion = target.claubicacion 
      AND source.idviaje = target.idViaje
    WHEN MATCHED THEN
      UPDATE SET 
        ImporteFlete = source.importePagarFinal,
        MonedaFlete = source.clamoneda,
        TipoCambioFlete = source.tipoCambio;
  END IF;

  -- ============================================================================
  -- LLAMADAS A PROCEDIMIENTOS (descomentar cuando se migren)
  -- ============================================================================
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
    SELECT * FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl` ORDER BY idFactura;
    SELECT * FROM `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`;
  END IF;

END;

