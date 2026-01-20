-- ==================================================================================
-- QUERY COMPLETO - Ingetek SimuladorFechasPago FacturaEmbarque
-- ==================================================================================
-- Versión: QUERY EJECUTABLE (no stored procedure)
-- Origen: Todas las tablas en dfor-prj-prod
-- Resultado: Tablas temporales + SELECT finales
--
-- USO: Copia y pega este script completo en BigQuery y ejecútalo
--      Ajusta los parámetros en la sección DECLARE
-- ==================================================================================

-- ============================================================================
-- PARÁMETROS (Ajusta estos valores según necesites)
-- ============================================================================
DECLARE claempresa INT64 DEFAULT NULL;
DECLARE Cuc INT64 DEFAULT NULL;
DECLARE ClaCuenta INT64 DEFAULT NULL;
DECLARE claProyecto INT64 DEFAULT NULL;
DECLARE fechaIni TIMESTAMP DEFAULT TIMESTAMP('2021-01-01');
DECLARE fechaFin TIMESTAMP DEFAULT TIMESTAMP('2026-01-01');
DECLARE VerResultSet INT64 DEFAULT 1;  -- 1 = muestra resultados, 0 = normal

-- Inicializar fechas
IF fechaIni IS NULL THEN
  SET fechaIni = TIMESTAMP('1900-01-01');
END IF;

IF fechaFin IS NULL THEN
  SET fechaFin = TIMESTAMP('2026-01-01');
END IF;

SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY);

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
  FechaCaptura TIMESTAMP, fechaBaseFabricacion TIMESTAMP, FechaPromesaOriginal TIMESTAMP, 
  FechaPromesaActual TIMESTAMP, FechaNecesitaCliente TIMESTAMP,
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

CREATE TEMP TABLE FacturaEmbarque_tbl (
  fechaFactura TIMESTAMP, idfacturaAlfanumerico STRING(200), idFactura INT64, csc INT64, 
  claestatus INT64, valorEstatus STRING(200), rfcEmisor STRING(140), rfcCliente STRING(140), 
  uuid STRING(500), claformaPago INT64, NombreFormaPago STRING, DiasPlazoNormal INT64, 
  fechavenceNormal TIMESTAMP, diasPlazoConf INT64, FechaVenceConf TIMESTAMP, 
  kilosSurtidos FLOAT64, impFactura FLOAT64, ClaMoneda INT64, 
  claClienteUnico INT64, NombreRazonSocial STRING, claclienteCuenta INT64, nomclienteCuenta STRING, 
  ClaProyecto INT64, NomProyecto STRING, FechaPedidoCliente TIMESTAMP, FechaBaseFabricacion TIMESTAMP, 
  IdFabricacion INT64, claPais INT64, 
  ImpSubTotal FLOAT64, ImpDescto FLOAT64, ImpCargoFlete FLOAT64, ImpCargoFinanciero FLOAT64, 
  ImpDppp FLOAT64, ImpSubTotal2 FLOAT64, ImpIva FLOAT64, ImpTotalMn FLOAT64, ImpTotalDlls FLOAT64, 
  TipoCambio FLOAT64, TipoCambioConvenido FLOAT64, PctIva FLOAT64,
  InteresMoratorio FLOAT64, DescontarDppp FLOAT64, ImpBaseComision FLOAT64, ImpSugeComision FLOAT64, 
  ImpDesctoConf FLOAT64, PctDesctoPpp FLOAT64, ImpDescuentoEspecial FLOAT64, 
  claPedidoCliente STRING(50), KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, 
  FechaNecesitaCliente TIMESTAMP, FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP,
  claubicacion INT64, nombreubicacion STRING, claconsignado INT64, nomConsignado STRING, 
  idviaje INT64, EsRetieneIVA INT64, Tipo STRING(50), claEmpresa INT64,
  FechaPod TIMESTAMP, ImporteFlete FLOAT64, MonedaFlete INT64, tipoCambioFlete FLOAT64,
  claubicacionOrigen INT64, NombreUbicacionOrigen STRING,
  CantidadSurtida FLOAT64, CantidadSurtidaServicios FLOAT64, KilosSurtidosServicios FLOAT64
);

CREATE TEMP TABLE FacturaEmbarque_Articulo_tbl (
  fechaFactura TIMESTAMP, idfacturaAlfanumerico STRING(200), idFactura INT64, csc INT64, 
  claestatus INT64, valorEstatus STRING(200), rfcEmisor STRING(140), rfcCliente STRING(140), 
  uuid STRING(500), claformaPago INT64, NombreFormaPago STRING, DiasPlazoNormal INT64, 
  fechavenceNormal TIMESTAMP, diasPlazoConf INT64, FechaVenceConf TIMESTAMP, 
  impFactura FLOAT64, ClaMoneda INT64, 
  claClienteUnico INT64, NombreRazonSocial STRING, claclienteCuenta INT64, nomclienteCuenta STRING, 
  ClaProyecto INT64, NomProyecto STRING, FechaPedidoCliente TIMESTAMP, FechaBaseFabricacion TIMESTAMP, 
  IdFabricacion INT64, NumRenglonFabricacion INT64, CantSurtida FLOAT64, KilosSurtidos FLOAT64, 
  claArticulo INT64, ClaveArticulo STRING(150), NomArticulo STRING(250), PesoTeorico FLOAT64, Multiplo INT64,
  claPais INT64, ImpSubTotal FLOAT64, ImpDescto FLOAT64, ImpCargoFlete FLOAT64, 
  ImpCargoFinanciero FLOAT64, ImpDppp FLOAT64, ImpSubTotal2 FLOAT64, ImpIva FLOAT64, 
  ImpTotalMn FLOAT64, ImpTotalDlls FLOAT64, TipoCambio FLOAT64, TipoCambioConvenido FLOAT64, PctIva FLOAT64,
  InteresMoratorio FLOAT64, DescontarDppp FLOAT64, ImpBaseComision FLOAT64, ImpSugeComision FLOAT64, 
  ImpDesctoConf FLOAT64, PctDesctoPpp FLOAT64, ImpDescuentoEspecial FLOAT64, 
  claPedidoCliente STRING(50), KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, 
  FechaNecesitaCliente TIMESTAMP, idviaje INT64, EsRetieneIVA INT64, Tipo STRING(50),
  PrecioExporta FLOAT64, PrecioVentaBase FLOAT64, PrecioExportaDlls FLOAT64, 
  PrecioConfidencial FLOAT64, PrecioUnitarioFactura FLOAT64, 
  claUbicacion INT64, NomUbicacion STRING, ClaEmpresa INT64, 
  CantidadSurtidaServicios FLOAT64, KilosSurtidosServicios FLOAT64,
  FechaPod TIMESTAMP, ImporteFlete FLOAT64, MonedaFlete INT64, TipoCambioFlete FLOAT64,
  claubicacionOrigen INT64, NombreUbicacionOrigen STRING
);

CREATE TEMP TABLE RemisionEstimacion_tbl (
  ClaClienteUnico INT64, NombreRazonSocial STRING, ClaClienteCuenta INT64, NomClienteCuenta STRING,
  idfactura INT64, idfacturaalfanumerico STRING, impfactura FLOAT64, kilossurtidos FLOAT64, 
  remisionEstimacionalfanumerico STRING, idremisionEstimacion INT64, fechaentsal TIMESTAMP, 
  claproyecto INT64, claarticulo INT64, nomarticulo STRING, clavearticulo STRING, nomunidad STRING, 
  pesoembarcado FLOAT64, idFabricacion INT64, ClaPedidoCliente STRING(50), PrecioLista FLOAT64, 
  KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, idviajeVenta INT64, idviaje INT64, 
  claConsignado INT64, NomConsignado STRING, ClaUbicacion INT64, NombreUbicacion STRING, 
  claMoneda INT64, esRetieneIVA INT64, cantSurtidaAcero FLOAT64, KgsSurtidosAcero FLOAT64,
  FechaPedidoCliente TIMESTAMP, FechaFactura TIMESTAMP, 
  cantSurtidaServicios FLOAT64, KgsSurtidosServicios FLOAT64, PrecioEntrega FLOAT64,
  fechaPod TIMESTAMP, FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP,
  fechabaseFabricacion TIMESTAMP, fechaNecesita TIMESTAMP, ImporteCalculado FLOAT64,
  valorEstatus STRING, ClaEstatus INT64, rfcEmisor STRING, rfcCliente STRING, UUID STRING, 
  csc INT64, NomProyecto STRING
);

CREATE TEMP TABLE RemisionEstimacion_SIN_Articulo_tbl (
  ClaClienteUnico INT64, NombreRazonSocial STRING, ClaClienteCuenta INT64, NomClienteCuenta STRING,
  idfactura INT64, idfacturaalfanumerico STRING, impfactura FLOAT64, kilossurtidos FLOAT64, 
  remisionEstimacionalfanumerico STRING, idremisionEstimacion INT64, fechaentsal TIMESTAMP, 
  claproyecto INT64, pesoembarcado FLOAT64, idFabricacion INT64, ClaPedidoCliente STRING(50), 
  KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, idviajeVenta INT64, idviaje INT64, 
  claConsignado INT64, NomConsignado STRING, ClaUbicacion INT64, NombreUbicacion STRING, 
  claMoneda INT64, esRetieneIVA INT64, cantSurtidaAcero FLOAT64, KgsSurtidosAcero FLOAT64,
  FechaPedidoCliente TIMESTAMP, FechaFactura TIMESTAMP, cantSurtidaServicios FLOAT64, 
  KilosSurtidosServicios FLOAT64,
  fechaPod TIMESTAMP, FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP,
  fechabaseFabricacion TIMESTAMP, fechaNecesita TIMESTAMP,
  valorEstatus STRING, ClaEstatus INT64, rfcEmisor STRING, rfcCliente STRING, UUID STRING, 
  csc INT64, NomProyecto STRING, ImporteFlete FLOAT64, MonedaFlete INT64, TipoCambioFlete FLOAT64
);

CREATE TEMP TABLE Fabricaciones_tbl (
  idFabricacion INT64, claCliente INT64, ClaProyecto INT64, claubicacion INT64, 
  CantidadPedida FLOAT64, KgsPedidosFabricacion FLOAT64, CantidadSurtida FLOAT64, KgsSurtidosFabricacion FLOAT64, 
  FechaCaptura TIMESTAMP, fechaBaseFabricacion TIMESTAMP, FechaPromesaOriginal TIMESTAMP, 
  FechaPromesaActual TIMESTAMP, FechaNecesitaCliente TIMESTAMP, ClaPedidoCliente STRING(50), 
  FechaPedidoCliente TIMESTAMP, ClaArticulo INT64, NumeroRenglon INT64, PrecioLista FLOAT64, 
  claConsignado INT64, claListaPrecio INT64, PrecioEntrega FLOAT64, claEstatusFabricacion INT64, 
  NomEstatusFabricacion STRING(50), claveArticulo STRING(150), nomArticulo STRING(250),
  PrecioUnitario FLOAT64, PrecioConfidencial FLOAT64, ClaClienteUnico INT64, clafamilia INT64, 
  ClaMarca INT64, claEstatusFabricacionEnc INT64, NomEstatusFabricacionEnc STRING(50),
  EsPesoNorma INT64, EsAceptaFabAntes INT64, EsAceptaParcialidad INT64, DiasPlazoConfidencial INT64, 
  FechaUltimaMod TIMESTAMP, ClaMedioEmbarque INT64, TipoPuntoFinEmb INT64, PorcentajeIva INT64, 
  EsRetieneIva INT64, ClaCiudad INT64, ClaAgente INT64, EsSurtirSinExcederse INT64,
  nombrerazonsocial STRING, ClaFormaPago INT64, NombreFormaPago STRING, NomProyecto STRING, 
  NombreUbicacion STRING, nombreconsignado STRING, obsVentas STRING(500)
);

-- ============================================================================
-- CARGAR DATOS DE FABRICACIÓN
-- ============================================================================
INSERT INTO ITK002FabricacionDet
SELECT
  a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
  b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs, 
  b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs, 
  CAST(a.FechaCaptura AS TIMESTAMP), CAST(a.fechaBaseFabricacion AS TIMESTAMP), 
  CAST(a.FechaPromesaOriginal AS TIMESTAMP), CAST(a.FechaPromesaActual AS TIMESTAMP), 
  CAST(a.FechaNecesitaCliente AS TIMESTAMP),
  a.ClaPedidoCliente, CAST(a.FechaPedidoCliente AS TIMESTAMP), 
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
  CAST(b.FechaUltimaMod AS TIMESTAMP), a.ClaMedioEmbarque, a.TipoPuntoFinEmb, 
  CAST(a.PorcentajeIva AS INT64), CAST(a.EsRetieneIva AS INT64),
  a.ClaCiudad, a.ClaAgente, a.obsVenta
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion` a
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet` b ON b.idFabricacion = a.idFabricacion
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` c ON c.claUbicacion = a.claUbicacion AND c.claEmpresa IN (52,59)
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo` d ON d.ClaTipoInventario = 1 AND d.ClaArticulo = b.ClaArticulo;

INSERT INTO ITK002FabricacionEnc
SELECT
  a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
  SUM(a.KgsPedidosFabricacion), SUM(a.KgsSurtidosFabricacion), 
  CAST(a.FechaCaptura AS TIMESTAMP), CAST(a.fechaBaseFabricacion AS TIMESTAMP), CAST(a.FechaPromesaOriginal AS TIMESTAMP), CAST(a.FechaPromesaActual AS TIMESTAMP), CAST(a.FechaNecesitaCliente AS TIMESTAMP),
  a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas
FROM ITK002FabricacionDet a
GROUP BY a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 
  CAST(a.FechaCaptura AS TIMESTAMP), CAST(a.fechaBaseFabricacion AS TIMESTAMP), CAST(a.FechaPromesaOriginal AS TIMESTAMP), CAST(a.FechaPromesaActual AS TIMESTAMP), CAST(a.FechaNecesitaCliente AS TIMESTAMP),
  a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas;

-- ============================================================================
-- CARGAR FACTURAS
-- ============================================================================
INSERT INTO ITK001Remision (
  idfactura, idfacturaAlfanumerico, csc, fechaPedidoCliente, fechaBaseFabricacion, 
  claProyecto, claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, 
  FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual
)
SELECT DISTINCT
  idfactura, idfacturaalfanumerico, b.cscCfdi, 
  CAST(c.fechaPedidoCliente AS TIMESTAMP), CAST(c.fechaBaseFabricacion AS TIMESTAMP), 
  c.claProyecto, c.ClaPedidoCliente, c.KgsPedidosFabricacion, c.KgsSurtidosFabricacion, 
  CAST(c.FechaNecesitaCliente AS TIMESTAMP), CAST(c.FechaPromesaOriginal AS TIMESTAMP), 
  CAST(c.FechaPromesaActual AS TIMESTAMP)
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` a
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b ON b.claCliente = a.claClienteCuenta
INNER JOIN ITK002FabricacionEnc c ON c.idfabricacion = b.idFabricacion 
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` d ON d.claubicacion = c.claUbicacion
WHERE d.claEmpresa IN (52,59)
  AND IFNULL(Cuc,-1) IN (-1, a.claClienteUnico) 
  AND IFNULL(ClaCuenta,-1) IN (-1, a.claClienteCuenta)
  AND IFNULL(claProyecto,-1) IN (-1, c.claProyecto)
  AND CAST(b.fechafactura AS TIMESTAMP) >= fechaIni 
  AND CAST(b.fechaFactura AS TIMESTAMP) < fechaFin;

-- Actualizar estatus desde FESCH usando MERGE
MERGE INTO ITK001Remision AS target
USING (
  SELECT DISTINCT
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

-- ============================================================================
-- PROCESAR FACTURAS Y ARTÍCULOS
-- ============================================================================
INSERT INTO FacturaEmbarque_tbl (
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
  CAST(b.fechaFactura AS TIMESTAMP), a.idfacturaAlfanumerico, a.idFactura, a.csc, a.claestatus, a.valorEstatus, 
  a.rfcEmisor, TRIM(a.rfcCliente), a.uuid,
  b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, CAST(b.fechavenceNormal AS TIMESTAMP), b.diasPlazoConf, CAST(b.FechaVenceConf AS TIMESTAMP), 
  b.kilosSurtidos, b.impFactura, b.ClaMoneda,
  e.claClienteUnico, e.nombreRazonSocial, aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 
  a.fechaPedidoCliente, CAST(a.fechaBaseFabricacion AS TIMESTAMP), b.IdFabricacion,
  b.claPais, b.ImpSubTotal, b.ImpDescto, b.ImpCargoFlete, b.ImpCargoFinanciero, b.ImpDppp, b.ImpSubTotal2,
  b.ImpIva, b.ImpTotalMn, b.ImpTotalDlls, b.TipoCambio, b.TipoCambioConvenido, b.PctIva,
  b.InteresMoratorio, b.DescontarDppp, b.ImpBaseComision, b.ImpSugeComision, b.ImpDesctoConf, b.PctDesctoPpp, b.ImpDescuentoEspecial,
  a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, CAST(a.FechaNecesitaCliente AS TIMESTAMP), 
  CAST(a.FechaPromesaOriginal AS TIMESTAMP), CAST(a.FechaPromesaActual AS TIMESTAMP),
  b.ClaUbicacion, j.NombreUbicacion, b.claConsignado, k.nombreconsignado, b.idviaje, b.EsRetieneIva, '1-Factura Directa', j.claEmpresa
FROM ITK001Remision a
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` b ON b.idFactura = a.idfactura
LEFT JOIN `dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago` c ON c.claFormaPago = b.claFormaPago 
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` aa ON aa.claClienteCuenta = b.claCliente
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` e ON e.claclienteUnico = aa.claClienteUnico
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto` g ON g.claproyecto = a.ClaProyecto
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` j ON j.claubicacion = b.ClaUbicacion
LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado` k ON k.claconsignado = b.ClaConsignado;

INSERT INTO FacturaEmbarque_Articulo_tbl (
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
  CAST(b.fechaFactura AS TIMESTAMP), a.idfacturaAlfanumerico, a.idFactura, a.csc, a.claestatus, a.valorEstatus, 
  a.rfcEmisor, TRIM(a.rfcCliente), a.uuid,
  b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, CAST(b.fechavenceNormal AS TIMESTAMP), b.diasPlazoConf, CAST(b.FechaVenceConf AS TIMESTAMP), 
  bb.ImpVentaNeto, b.ClaMoneda,
  e.claClienteUnico, e.nombreRazonSocial, aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 
  a.fechaPedidoCliente, CAST(a.fechaBaseFabricacion AS TIMESTAMP), b.IdFabricacion, 
  h.NumeroRenglon, 
  CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.CantidadSurtida END, 
  CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.KilosSurtidos END, 
  i.claArticulo, i.ClaveArticulo, i.NomArticulo, i.PesoTeoricoKgs, null,
  b.claPais, 0, 0, bb.ImpCargoFlete, 0, 0, 0,
  bb.ImpIva, (bb.ImpVentaNeto*b.TipoCambio), bb.ImpExporta, b.TipoCambio, b.TipoCambioConvenido, b.PctIva,
  b.InteresMoratorio, b.DescontarDppp, bb.ImpBaseComision, 0, bb.ImpDesctoConf, 0, bb.ImpDescuentoEspecial,
  a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, CAST(a.FechaNecesitaCliente AS TIMESTAMP), 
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

-- Actualizar totales
UPDATE FacturaEmbarque_tbl target
SET 
  kilosSurtidos = (SELECT SUM(KilosSurtidos) FROM FacturaEmbarque_Articulo_tbl WHERE idFactura = target.idFactura),
  CantidadSurtida = (SELECT SUM(CantSurtida) FROM FacturaEmbarque_Articulo_tbl WHERE idFactura = target.idFactura),
  CantidadSurtidaServicios = (SELECT SUM(CantidadSurtidaServicios) FROM FacturaEmbarque_Articulo_tbl WHERE idFactura = target.idFactura),
  KilosSurtidosServicios = (SELECT SUM(KilosSurtidosServicios) FROM FacturaEmbarque_Articulo_tbl WHERE idFactura = target.idFactura)
WHERE EXISTS (SELECT 1 FROM FacturaEmbarque_Articulo_tbl WHERE idFactura = target.idFactura);

-- ============================================================================
-- PROCESAR REMISIONES/ESTIMACIONES
-- ============================================================================
INSERT INTO RemisionEstimacion_tbl (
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
  mov.idfacturaalfanumerico, mov.idfactura, CAST(mov.fechaentsal AS TIMESTAMP), fabDet.claproyecto,
  art.claarticulo, art.nomarticulo, art.clavearticulo, uni.nomunidad, movdet.pesoembarcado,  
  fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
  fabdet.PrecioLista, fabdet.KgsPedidosFabricacion, fabdet.KgsSurtidosFabricacion, 
  est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, 
  ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
  CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END, 
  CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END, 
  CAST(fabdet.FechaPedidoCliente AS TIMESTAMP), CAST(fact.FechaFactura AS TIMESTAMP),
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

INSERT INTO Fabricaciones_tbl
SELECT 
  a.idFabricacion, a.claCliente, a.ClaProyecto, a.claubicacion, a.CantidadPedida,	
  CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsPedidosFabricacion END,	
  a.CantidadSurtida, CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsSurtidosFabricacion END,	
  CAST(a.FechaCaptura AS TIMESTAMP), CAST(a.fechaBaseFabricacion AS TIMESTAMP), CAST(a.FechaPromesaOriginal AS TIMESTAMP), CAST(a.FechaPromesaActual AS TIMESTAMP), 
  CAST(a.FechaNecesitaCliente AS TIMESTAMP), a.ClaPedidoCliente, CAST(a.FechaPedidoCliente AS TIMESTAMP), a.ClaArticulo, a.NumeroRenglon,	
  a.PrecioLista, a.claConsignado, a.claListaPrecio, a.PrecioEntrega, a.claEstatusFabricacion, 
  a.NomEstatusFabricacion, a.claveArticulo, a.nomArticulo,	
  a.PrecioUnitario, a.PrecioConfidencial, b.ClaClienteUnico, c.clafamilia, b.ClaMarca, 
  a.claEstatusFabricacionEnc, a.NomEstatusFabricacionEnc,
  a.EsPesoNorma, a.EsAceptaFabAntes, a.EsAceptaParcialidad, a.DiasPlazoConfidencial, 
  CAST(a.FechaUltimaMod AS TIMESTAMP), a.ClaMedioEmbarque, a.TipoPuntoFinEmb,
  CAST(a.PorcentajeIva AS INT64), CAST(a.EsRetieneIva AS INT64), a.ClaCiudad, a.ClaAgente, b.EsSurtirSinExcederse,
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

-- ============================================================================
-- MARCAR FACTURAS DE ESTIMACIÓN
-- ============================================================================
-- Primero verificar cuántas remisiones hay
-- SELECT 'Remisiones encontradas:', COUNT(*) FROM RemisionEstimacion_tbl;

-- Cambiar el tipo de las facturas que son de estimación (no directas)
UPDATE FacturaEmbarque_tbl
SET Tipo = '2-Factura Estimación'
WHERE idFactura IN (
  SELECT DISTINCT idfactura 
  FROM RemisionEstimacion_tbl
  WHERE idfactura IS NOT NULL
);

UPDATE FacturaEmbarque_Articulo_tbl
SET Tipo = '2-Factura Estimación'
WHERE idFactura IN (
  SELECT DISTINCT idfactura 
  FROM RemisionEstimacion_tbl
  WHERE idfactura IS NOT NULL
);

-- ============================================================================
-- RESULTADO FINAL - UNA SOLA TABLA CON AMBOS TIPOS
-- ============================================================================
-- Esta tabla incluirá:
-- - Facturas Directas (Tipo = '1-Factura Directa')
-- - Facturas de Estimación (Tipo = '2-Factura Estimación')

SELECT 
  *,
  CASE 
    WHEN Tipo = '2-Factura Estimación' THEN 'ESTIMACIÓN'
    ELSE 'DIRECTA'
  END AS TipoFactura
FROM FacturaEmbarque_tbl 
ORDER BY Tipo, idFactura;

-- Opción 2: Detalle por artículo (descomentar si necesitas)
-- SELECT * FROM FacturaEmbarque_Articulo_tbl ORDER BY idFactura, NumRenglonFabricacion;

-- Opción 3: Remisiones (descomentar si necesitas)
-- SELECT * FROM RemisionEstimacion_tbl;

-- Opción 4: Fabricaciones (descomentar si necesitas)
-- SELECT * FROM Fabricaciones_tbl;

