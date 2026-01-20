DECLARE max_niveles INT64 DEFAULT 200;

WITH RECURSIVE
  FacturasEnProforma AS (
    SELECT DISTINCT t0.idfactura
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` t0
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` t1
      ON t0.idfactura = t1.IdReferencia
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` t2
      ON t2.IdGrupoProforma = t1.IdGrupoProforma
      AND t2.ClaEstatusEvento = 5

    UNION DISTINCT

    SELECT DISTINCT t0.idfactura
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` t0
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProformaDet` t1
      ON t0.idfactura = t1.IdReferencia
      AND t1.claTipoReferencia = 1
    INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` t2
      ON t2.IdGrupoProforma = t1.IdGrupoProforma
      AND t2.ClaEstatusEvento = 5
  ),

  FacturasOrigen AS (
    SELECT DISTINCT
      fr.idFactura,
      fr.idfacturaAlfanumerico,
      fr.ValorEstatus,
      ubi.claEmpresa,
      f.claCliente AS claClienteCuenta,
      cu.nombreRazonSocial AS nomclienteCuenta,
      f.kilosSurtidos,
      f.impFactura,
      f.ImpIva,
      f.ClaMoneda,
      f.fechaFactura
    FROM `deasol-prj-sandbox.status_03_gold_layer_comercial.Factura_Remision` fr
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
      ON fr.idFactura = f.idFactura
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion` ubi
      ON f.ClaUbicacion = ubi.claUbicacion
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta` cc
      ON f.claCliente = cc.claClienteCuenta
    LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico` cu
      ON cc.claClienteUnico = cu.claClienteUnico
    WHERE fr.ValorEstatus IN ('Cancelada', 'No Timbrada') 
      AND fr.idFactura IS NOT NULL
  ),

  RelacionesRefacturas AS (
    SELECT DISTINCT
      pd.IdReferencia AS IdFacturaAnterior,
      f.IdFactura AS IdFacturaNueva,
      f.IdFacturaAlfanumerico AS FolioNuevo,
      p.claProyecto,
      f.kilosSurtidos AS KilosNuevo,
      f.impFactura AS ImporteNuevo,
      f.ImpIva AS IvaNuevo,
      f.ClaMoneda AS MonedaNuevo,
      f.fechaFactura AS FechaNuevo,
      'Factura Ligada' AS TipoRefactura
    FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet` pd
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` p
      ON pd.IdGrupoProforma = p.IdGrupoProforma
      AND pd.IdProforma = p.IdProforma
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraGrupoProforma` gp
      ON pd.IdGrupoProforma = gp.IdGrupoProforma
      AND gp.ClaTipoGrupoProforma = 1
    JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
      ON p.IdFacturaNueva = f.IdFactura
  ),

  FacturaEstatus AS (
    SELECT
      idFactura,
      ValorEstatus
    FROM (
      SELECT
        f.idFactura,
        CASE
          WHEN fep.idfactura IS NOT NULL THEN 'Cancelada'
          WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada'
          WHEN SF.ioestatus IN (1) THEN 'Timbrada'
          ELSE 'No Timbrada'
        END AS ValorEstatus,
        ROW_NUMBER() OVER (
          PARTITION BY f.idFactura
          ORDER BY f.fechaFactura DESC
        ) AS rn
      FROM `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` f
      LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado` SF
        ON f.idfacturaAlfanumerico = SF.FolioErp
      LEFT JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados` SFC
        ON SF.Csc = SFC.csc
        AND SFC.ioestatus = 3
      LEFT JOIN FacturasEnProforma fep
        ON f.idFactura = fep.idfactura
    )
    WHERE rn = 1
  ),

  CadenaCompleta AS (
    -- Nivel inicial (ancla)
    SELECT
      fo.idFactura AS IdFacturaOrigen,
      fo.idfacturaAlfanumerico AS FolioOrigen,
      fo.ValorEstatus AS EstatusFacturaOrigen,
      r.IdFacturaNueva,
      r.FolioNuevo,
      r.claProyecto,
      fo.claEmpresa,
      fo.claClienteCuenta,
      fo.nomclienteCuenta,
      fo.kilosSurtidos AS KilosOrigen,
      fo.impFactura AS ImporteOrigen,
      fo.ImpIva AS IvaOrigen,
      fo.ClaMoneda AS MonedaOrigen,
      fo.fechaFactura AS FechaOrigen,
      r.KilosNuevo,
      r.ImporteNuevo,
      r.IvaNuevo,
      r.MonedaNuevo,
      r.FechaNuevo,
      r.TipoRefactura,
      1 AS Nivel,
      ARRAY[CAST(fo.idFactura AS STRING)] AS CaminoFacturasStr,
      ARRAY[fo.idFactura] AS CaminoFacturasInt
    FROM FacturasOrigen fo
    JOIN RelacionesRefacturas r
      ON fo.idFactura = r.IdFacturaAnterior

    UNION ALL

    -- Paso recursivo
    SELECT
      cc.IdFacturaOrigen,
      cc.FolioOrigen,
      cc.EstatusFacturaOrigen,
      r.IdFacturaNueva,
      r.FolioNuevo,
      r.claProyecto,
      cc.claEmpresa,
      cc.claClienteCuenta,
      cc.nomclienteCuenta,
      cc.KilosOrigen,
      cc.ImporteOrigen,
      cc.IvaOrigen,
      cc.MonedaOrigen,
      cc.FechaOrigen,
      r.KilosNuevo,
      r.ImporteNuevo,
      r.IvaNuevo,
      r.MonedaNuevo,
      r.FechaNuevo,
      r.TipoRefactura,
      cc.Nivel + 1,
      ARRAY_CONCAT(cc.CaminoFacturasStr, [CAST(r.IdFacturaNueva AS STRING)]),
      ARRAY_CONCAT(cc.CaminoFacturasInt, [r.IdFacturaNueva])
    FROM CadenaCompleta cc
    JOIN RelacionesRefacturas r
      ON cc.IdFacturaNueva = r.IdFacturaAnterior
    WHERE
      cc.Nivel < max_niveles
      AND NOT r.IdFacturaNueva IN UNNEST(cc.CaminoFacturasInt)
  ),

  ResultadoFinal AS (
    SELECT
      *,
      COUNT(*) OVER (PARTITION BY IdFacturaOrigen, IdFacturaNueva) AS VecesRefacturado,
      ARRAY_TO_STRING(CaminoFacturasStr, '->') AS RutaCompleta
    FROM (
      SELECT
        *,
        ROW_NUMBER() OVER (
          PARTITION BY IdFacturaOrigen, IdFacturaNueva, Nivel
          ORDER BY FechaNuevo DESC
        ) AS rn
      FROM CadenaCompleta
    )
    WHERE rn = 1
  )

SELECT
  rf.Nivel AS NivelRefacturacion,
  rf.TipoRefactura,
  rf.IdFacturaOrigen,
  rf.FolioOrigen,
  rf.EstatusFacturaOrigen,
  rf.KilosOrigen,
  rf.ImporteOrigen,
  rf.IvaOrigen,
  rf.MonedaOrigen,
  rf.FechaOrigen,
  rf.IdFacturaNueva,
  rf.FolioNuevo,
  ef.ValorEstatus AS EstatusFacturaNueva,
  rf.KilosNuevo,
  rf.ImporteNuevo,
  rf.IvaNuevo,
  rf.MonedaNuevo,
  rf.FechaNuevo,
  rf.VecesRefacturado,
  rf.claProyecto,
  rf.claEmpresa,
  rf.claClienteCuenta,
  rf.nomclienteCuenta,
  rf.RutaCompleta
FROM ResultadoFinal rf
LEFT JOIN FacturaEstatus ef
  ON rf.IdFacturaNueva = ef.idFactura
ORDER BY rf.IdFacturaOrigen, rf.Nivel;
