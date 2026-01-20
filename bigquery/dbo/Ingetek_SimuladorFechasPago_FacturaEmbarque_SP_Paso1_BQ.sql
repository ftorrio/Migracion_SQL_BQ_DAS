-- ============================================================================
-- STORED PROCEDURE CONVERTIDO A BIGQUERY
-- ============================================================================
-- Original: dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Destino: deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Fecha conversión: 2025-10-25
--
-- IMPORTANTE - PASOS ANTES DE USAR:
-- 1. Crear las tablas de trabajo en BigQuery (ver bigquery/table_schemas/)
-- 2. Crear la vista: VtaSch.VtaRelFabricacionProyectoVw (está comentada)
-- 3. Convertir UPDATE...FROM a MERGE (están comentados)
-- 4. Ajustar EXEC a CALL con sintaxis correcta
-- 5. Probar en secciones antes de ejecutar completo
--
-- NOTAS DE CONVERSIÓN:
-- - Tablas mapeadas: 31 de 32
-- - Vista pendiente: VtaSch.VtaRelFabricacionProyectoVw (comentada)
-- - UPDATE...FROM: Requieren conversión manual a MERGE
-- - Tablas temporales: Ya sin IDENTITY
-- ============================================================================


--CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`(); claempresa = NULL, Cuc = NULL, ClaCuenta = NULL, claProyecto = NULL, fechaIni = '20210101', fechaFin = '20260101', VerResultSet = 0

--'Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1'

--select count(1) from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl

CREATE OR REPLACE PROCEDURE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1

	claempresa		INT64 = NULL,

	Cuc			INT64 = NULL,

	ClaCuenta		INT64 = NULL,

	claProyecto	INT64 = NULL,

	fechaIni		TIMESTAMP = NULL,

	fechaFin		TIMESTAMP = NULL,

	VerResultSet	INT64 = 0

BEGIN	



				DELETE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl

		DELETE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl

		DELETE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl

		DELETE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl

		DELETE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl

		

		--le pongo de vuelta sus "kilogramos a las claves que comercial les esconde el dato"

		
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - update a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		set a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		from dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		inner join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		on b.claTipoInventario = 1 and b.claArticulo = a.claArticulo
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		where IFNULL(kilosSurtidos,0) = 0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		and CantidadSurtida > 0
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




		
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - update a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		set a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		from dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraProformaDet a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		inner join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		on b.claTipoInventario = 1 and b.claArticulo = a.claArticulo
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		where IFNULL(kilosSurtidos,0) = 0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		and CantidadSurtida > 0
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




		IF fechaIni IS NULL THEN
    SET fechaIni = '19000101';
  END IF;

		IF fechaFin IS NULL THEN
    SET fechaFin = '20260101'--CURRENT_TIMESTAMP();
  END IF;



		SET fechaFin = DATE_ADD(fechaFin, INTERVAL 1 DAY) ;



IF VerResultSet = 2 THEN
    SELECT 100, CURRENT_TIMESTAMP();
  END IF;



		--		CREATE TEMP TABLE #ITK001Remision

		(consecutivo INT64, 

		idfacturaAlfanumerico STRING(200), idFactura INT64, csc INT64, claestatus INT64, 

		valorEstatus STRING(200), rfcEmisor STRING(140), rfcCliente STRING(140), uuid STRING(500), 

		fechaPedidoCliente TIMESTAMP, fechaBaseFabricacion TIMESTAMP, claProyecto INT64,

		claPedidoCliente STRING(50), KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, FechaNecesitaCliente TIMESTAMP, idfabricacion INT64, claconsignado INT64, 

		FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP, idViaje INT64)



		--		CREATE TEMP TABLE #ITK002FabricacionDet

				(idFabricacion INT64, claCliente INT64, ClaProyecto INT64, claubicacion INT64, 

				CantidadPedida FLOAT64, KgsPedidosFabricacion FLOAT64, CantidadSurtida FLOAT64, KgsSurtidosFabricacion FLOAT64, 

				 FechaCaptura TIMESTAMP, fechaBaseFabricacion TIMESTAMP, FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP, FechaNecesitaCliente TIMESTAMP,

				 ClaPedidoCliente STRING(50), FechaPedidoCliente TIMESTAMP,

				 ClaArticulo INT64, NumeroRenglon INT64, PrecioLista FLOAT64, claConsignado INT64, 

				 claListaPrecio INT64, PrecioEntrega FLOAT64, claEstatusFabricacion INT64, NomEstatusFabricacion STRING(50), claveArticulo STRING(150), nomArticulo STRING(250),

				 PrecioUnitario FLOAT64 ,PrecioConfidencial FLOAT64, claEstatusFabricacionEnc INT64, NomEstatusFabricacionEnc STRING(50),

				EsPesoNorma INT64, EsAceptaFabAntes INT64, EsAceptaParcialidad INT64, DiasPlazoConfidencial INT64, FechaUltimaMod TIMESTAMP, ClaMedioEmbarque INT64, TipoPuntoFinEmb INT64, 

				PorcentajeIva INT64, EsRetieneIva INT64, ClaCiudad INT64, ClaAgente INT64, obsVentas STRING(500))



		--		CREATE TEMP TABLE #ITK002FabricacionEnc

				(idFabricacion INT64, claCliente INT64, ClaProyecto INT64, claUbicacion INT64, 

				 KgsPedidosFabricacion FLOAT64, KgsSurtidosFabricacion FLOAT64, 

				 FechaCaptura TIMESTAMP, fechaBaseFabricacion TIMESTAMP, FechaPromesaOriginal TIMESTAMP, FechaPromesaActual TIMESTAMP, FechaNecesitaCliente TIMESTAMP,

				 ClaPedidoCliente STRING(50), FechaPedidoCliente TIMESTAMP, claConsignado INT64, obsVentas STRING(500) )







			insert into #ITK002FabricacionDet

			SELECT	a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, b.CantidadPedida, b.CantidadPedida*d.PesoTeoricoKgs, b.CantidadSurtida, b.CantidadSurtida*d.PesoTeoricoKgs, 

					a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,

					a.ClaPedidoCliente, a.FechaPedidoCliente, 

					b.ClaArticulo, b.NumeroRenglon, b.PrecioLista, a.claConsignado, b.ClaListaPrecio, b.PrecioEntrega, b.ClaEstatusFabricacion,

					NomEstatusFabricacion = CASE	WHEN b.claEstatusFabricacion = 3 THEN 'Cancelada' 

													WHEN b.claEstatusFabricacion = 6 THEN 'Surtido Total'

													WHEN b.claEstatusFabricacion = 4 THEN 'Pendiente Total'

													WHEN b.claEstatusFabricacion = 5 THEN 'Surtido Parcial' ELSE 'Otro' END,

					d.claveArticulo, d.nomArticulo, PrecioUnitario, PrecioConfidencial,

					a.ClaEstatusFabricacion,

					NomEstatusFabricacion = CASE	WHEN a.claEstatusFabricacion = 3 THEN 'Cancelada' 

													WHEN a.claEstatusFabricacion = 6 THEN 'Surtido Total'

													WHEN a.claEstatusFabricacion = 4 THEN 'Pendiente Total'

													WHEN a.claEstatusFabricacion = 5 THEN 'Surtido Parcial' ELSE 'Otro' END,

					a.EsPesoNorma, a.EsAceptaFabAntes, a.EsAceptaParcialidad, a.DiasPlazoConfidencial, b.FechaUltimaMod, a.ClaMedioEmbarque, a.TipoPuntoFinEmb, a.PorcentajeIva, a.EsRetieneIva,

					a.ClaCiudad, a.ClaAgente, a.obsVenta

			FROM dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion a 

			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet b

			ON b.idFabricacion = a.idFabricacion

			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion c

			ON c.claUbicacion = a.claUbicacion

			AND c.claEmpresa IN (52,59) --= IFNULL(claempresa, c.claEmpresa)

			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo d

			ON d.ClaTipoInventario = 1

			and d.ClaArticulo = b.ClaArticulo

		

		insert into #ITK002FabricacionEnc

		select	 a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 

				 SUM(a.KgsPedidosFabricacion), SUM(a.KgsSurtidosFabricacion), 

				 a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,

				 a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas

		from #ITK002FabricacionDet a

		GROUP BY  a.idFabricacion, a.claCliente, a.ClaProyecto, a.ClaUbicacion, 

				  a.FechaCaptura, a.fechaBaseFabricacion, a.FechaPromesaOriginal, a.FechaPromesaActual, a.FechaNecesitaCliente,

				  a.ClaPedidoCliente, a.fechaPedidoCliente, a.claConsignado, obsVentas 



IF VerResultSet = 2 THEN
    SELECT 200, CURRENT_TIMESTAMP();
  END IF;



		insert into #ITK001Remision (idfactura, idfacturaAlfanumerico, csc, fechaPedidoCliente, fechaBaseFabricacion, claProyecto, claPedidoCliente,

					KgsPedidosFabricacion, KgsSurtidosFabricacion, FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual)

		--SELECT distinct idfactura, idfacturaalfanumerico from #Origen

		SELECT distinct idfactura, idfacturaalfanumerico, b.cscCfdi, c.fechaPedidoCliente, c.fechaBaseFabricacion, c.claProyecto, c.ClaPedidoCliente,

					c.KgsPedidosFabricacion, c.KgsSurtidosFabricacion, c.FechaNecesitaCliente, c.FechaPromesaOriginal, c.FechaPromesaActual

		from dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta a

		inner join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura b on b.claCliente = a.claClienteCuenta

		inner join #ITK002FabricacionEnc c on c.idfabricacion = b.idFabricacion 

		inner join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion d on d.claubicacion = c.claUbicacion

		where 

			d.claEmpresa IN (52,59) AND --= IFNULL(claempresa, d.claEmpresa) AND

			IFNULL(Cuc,-1) IN (-1,a.claClienteUnico) 

		and IFNULL(ClaCuenta,-1) IN (-1,a.claClienteCuenta)

		and IFNULL(claProyecto,-1) IN (-1,c.claProyecto)

		AND b.fechafactura >= fechaIni AND b.fechaFactura < fechaFin 

		--AND b.KilosSurtidos > 0 --Para que considere las facturas realizados por importe y no por toneladas



IF VerResultSet = 2 THEN
    SELECT 300, CURRENT_TIMESTAMP();
  END IF;



		IF VerResultSet = 2

			select count(1) from #ITK001Remision

		-------------------------------------------------------------------------------------------------------------

		----Carga de Estatus Factura----



		
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE	T0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		SET		T0.valorEstatus	= (	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	),
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL THEN	SFC.ioestatus ELSE SF.ioestatus  END	),
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				T0.rfcEmisor = TRIM(SF.rfcEmisor), T0.rfcCliente = TRIM(SF.rfcCliente), T0.UUID = SF.UUID
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		FROM	#ITK001Remision T0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		LEFT JOIN	dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado SF ON T0.idfacturaAlfanumerico = SF.FolioErp
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		LEFT JOIN	dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados SFC ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




IF VerResultSet = 2 THEN
    SELECT 400, CURRENT_TIMESTAMP();
  END IF;



		-------------------facturacion

		INSERT INTO deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl

			(fechaFactura, 		consecutivo,	idfacturaAlfanumerico,	idFactura,	csc,	claestatus,	valorEstatus,	rfcEmisor,	rfcCliente,	uuid,

				claformaPago,	NombreFormaPago,	DiasPlazoNormal,	fechavenceNormal,	diasPlazoConf,	FechaVenceConf,	kilosSurtidos,	impFactura,	ClaMoneda, 

				claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, FechaPedidoCliente, FechaBaseFabricacion,

				IdFabricacion, claPais, ImpSubTotal	,ImpDescto	,ImpCargoFlete	,ImpCargoFinanciero	,ImpDppp	,ImpSubTotal2	

				,ImpIva	,ImpTotalMn	,ImpTotalDlls	,TipoCambio	, TipoCambioConvenido	,PctIva	

				,InteresMoratorio	,DescontarDppp	,ImpBaseComision	,ImpSugeComision	,ImpDesctoConf	,PctDesctoPpp, ImpDescuentoEspecial, 

				claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual,

				claubicacion, nombreubicacion, claconsignado, nomConsignado, idviaje, EsRetieneIVA, Tipo, claEmpresa)

		SELECT	DISTINCT

				b.fechaFactura,  a.consecutivo, a.idfacturaAlfanumerico,a.idFactura,a.csc,	a.claestatus,a.valorEstatus,a.rfcEmisor,TRIM(a.rfcCliente), a.uuid,

				b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, 

				(b.fechavenceNormal) AS fechavenceNormal, 

				b.diasPlazoConf, 

				(b.FechaVenceConf), 

				b.kilosSurtidos, b.impFactura, b.ClaMoneda

				,e.claClienteUnico, e.nombreRazonSocial,

				aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 

				a.fechaPedidoCliente, a.fechaBaseFabricacion,

				b.IdFabricacion, --h.NumRenglon, h.claArticulo, i.ClaveArticulo, i.NomArticulo, i.PesoTeoricoKgs

				

				b.claPais, b.ImpSubTotal	,b.ImpDescto	,b.ImpCargoFlete	,b.ImpCargoFinanciero	,b.ImpDppp	,b.ImpSubTotal2	

				,b.ImpIva	,b.ImpTotalMn	,b.ImpTotalDlls	,b.TipoCambio	, b.TipoCambioConvenido	,b.PctIva	

				,b.InteresMoratorio	,b.DescontarDppp	,b.ImpBaseComision	,b.ImpSugeComision	,b.ImpDesctoConf	,b.PctDesctoPpp, b.ImpDescuentoEspecial,

				a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, a.FechaNecesitaCliente, a.FechaPromesaOriginal, a.FechaPromesaActual,

				b.ClaUbicacion, j.NombreUbicacion, b.claConsignado, k.nombreconsignado, b.idviaje, b.EsRetieneIva, '1-Factura Directa', j.claEmpresa

		from #ITK001Remision a

		inner join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura b on b.idFactura = a.idfactura

		left join dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago c on c.claFormaPago = b.claFormaPago 

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta aa on aa.claClienteCuenta = b.claCliente

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico e on e.claclienteUnico = aa.claClienteUnico

		--left join VtaSch.VtaRelFabricacionProyectoVw f on f.IdFabricacion = b.idfabricacion

		left join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto g on g.claproyecto = a.ClaProyecto

		--left join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet h on h.IdFabricacion = b.IdFabricacion

		--left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo i on i.clatipoInventario = 1 and i.ClaArticulo = h.claArticulo

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion j on j.claubicacion = b.ClaUbicacion

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado k on k.claconsignado = b.ClaConsignado

		





------------------ES INEFICIENTE PERO REPITO EL CALCULO AHORA A NIVEL DETALLE, LO DEJO ASI TEMPORALMENTE PARA PODER COMPRAR CONTRA EL CALCULO INICIAL

		--delete deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl

		INSERT INTO deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl

			(fechaFactura, 		consecutivo,	idfacturaAlfanumerico,	idFactura,	csc,	claestatus,	valorEstatus,	rfcEmisor,	rfcCliente,	uuid,

				claformaPago,	NombreFormaPago,	DiasPlazoNormal,	fechavenceNormal,	diasPlazoConf,	FechaVenceConf,	impFactura,	ClaMoneda, 

				claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, FechaPedidoCliente, FechaBaseFabricacion,

				IdFabricacion, 

				

				NumRenglonFabricacion,	CantSurtida,	KilosSurtidos, claArticulo, ClaveArticulo,	NomArticulo,	PesoTeorico,	Multiplo,



				claPais, ImpSubTotal	,ImpDescto	,ImpCargoFlete	,ImpCargoFinanciero	,ImpDppp	,ImpSubTotal2	

				,ImpIva	,ImpTotalMn	,ImpTotalDlls	,TipoCambio	, TipoCambioConvenido	,PctIva	

				,InteresMoratorio	,DescontarDppp	,ImpBaseComision	,ImpSugeComision	,ImpDesctoConf	,PctDesctoPpp, ImpDescuentoEspecial, 

				claPedidoCliente, KgsPedidosFabricacion, KgsSurtidosFabricacion, FechaNecesitaCliente, idviaje, EsRetieneIVA, Tipo,

				PrecioExporta, PrecioVentaBase, PrecioExportaDlls, PrecioConfidencial, PrecioUnitarioFactura, claUbicacion, NomUbicacion, ClaEmpresa,

				CantidadSurtidaServicios, 

				KilosSurtidosServicios)

		SELECT	DISTINCT

				b.fechaFactura,  a.consecutivo, a.idfacturaAlfanumerico,a.idFactura, a.csc,	a.claestatus,a.valorEstatus,a.rfcEmisor,TRIM(a.rfcCliente), a.uuid,

				b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, 

				(b.fechavenceNormal) AS fechavenceNormal, 

				b.diasPlazoConf, 

				(b.FechaVenceConf), 

				bb.ImpVentaNeto, b.ClaMoneda

				,e.claClienteUnico, e.nombreRazonSocial,

				aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto, 

				a.fechaPedidoCliente, a.fechaBaseFabricacion,

				b.IdFabricacion, 

				

				h.NumeroRenglon, 

				CantidadSurtida = CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.CantidadSurtida END, 

				KilosSurtidos	= CASE WHEN i.ClaFamilia = 518 THEN 0 ELSE bb.KilosSurtidos END, 

				

				i.claArticulo, i.ClaveArticulo, i.NomArticulo, i.PesoTeoricoKgs, null,



				b.claPais, ImpSubTotal=0, ImpDescuentoEspecial=0, bb.ImpCargoFlete	,ImpCargoFinanciero=0	,ImpDppp=0,ImpSubTotal2=0

				,bb.ImpIva	,ImpTotalMn=(bb.ImpVentaNeto*b.TipoCambio)	,bb.ImpExporta,b.TipoCambio	, b.TipoCambioConvenido	,b.PctIva	

				,b.InteresMoratorio	,b.DescontarDppp	,bb.ImpBaseComision	,ImpSugeComision=0,bb.ImpDesctoConf	,PctDesctoPpp=0, bb.ImpDescuentoEspecial,

				a.claPedidoCliente, a.KgsPedidosFabricacion, a.KgsSurtidosFabricacion, a.FechaNecesitaCliente, b.IdViaje, b.EsRetieneIva, '1-Factura Directa',

				bb.PrecioExporta, bb.PrecioVentaBase, bb.PrecioExportaDlls, bb.PrecioConfidencial, bb.PrecioUnitarioFactura, j.ClaUbicacion, j.NombreUbicacion, j.ClaEmpresa,

				CantidadSurtidaServicios= CASE WHEN i.ClaFamilia = 518 THEN bb.CantidadSurtida ELSE 0 END,

				KilosSurtidosServicios	= CASE WHEN i.ClaFamilia = 518 THEN bb.CantidadSurtida*i.PesoTeoricoKgs ELSE 0 END /*bb.KilosSurtidos*/

		from #ITK001Remision a

		inner join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura b on b.idFactura = a.idfactura

		INNer join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet bb on bb.idFactura = b.idFactura

		left join dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago c on c.claFormaPago = b.claFormaPago 

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta aa on aa.claClienteCuenta = b.claCliente

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico e on e.claclienteUnico = aa.claClienteUnico

		--left join VtaSch.VtaRelFabricacionProyectoVw f on f.IdFabricacion = b.idfabricacion

		left join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto g on g.claproyecto = a.ClaProyecto

		left join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet h on h.IdFabricacion = b.IdFabricacion and h.NumeroRenglon = bb.NumRenglonFab

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo i on i.clatipoInventario = 1 and i.ClaArticulo = h.claArticulo

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion j on j.claubicacion = b.ClaUbicacion





		
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		SET a.KilosSurtidos				= b.KilosSurtidos,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			a.CantidadSurtida			= b.CantSurtida,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			a.CantidadSurtidaServicios	= b.CantidadSurtidaServicios, 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			a.KilosSurtidosServicios	= b.KilosSurtidosServicios
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		INNER JOIN (SELECT idFactura, KilosSurtidos=SUM(KilosSurtidos), CantSurtida=SUM(CantSurtida), CantidadSurtidaServicios= SUM(CantidadSurtidaServicios), KilosSurtidosServicios=SUM(KilosSurtidosServicios) 				
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 					FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl b GROUP BY idfactura) b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		on b.idFactura = a.idfactura
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		------------------------------------------------------------
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 		-----------------------TABULAR PAGO------------------------------
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns


		CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago`();

		------------------------------------------------------------

		------------------------------------------------------------



		------------------------------------------------------------

		-----------------------TABULAR ARTICULO------------------------------

		CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo`();

		------------------------------------------------------------

		------------------------------------------------------------



		IF TRUE THEN

			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			Set FechaPod = b.FechaInsert
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal a1 on a1.IdFactura = a.idFactura and a1.ClaMotivoEntrada = 1
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraPodArchivo b on b.ClaUbicacion = a.ClaUbicacion and b.clave = a.idFactura
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			Set claestatus = 1, valorEstatus = 'Timbrada'
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			WHERE ClaEmpresa = 59 -- INGETEK USA	
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET a.ImporteFlete = b.importePagarFinal,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				a.MonedaFlete = b.ClaMoneda,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				a.tipoCambioFlete = b.tipoCambio
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularPago b on b.claTipoTabular = 1 /*viaje*/ and b.claubicacion = a.claubicacion and b.idviaje = a.idViaje
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			Set FechaPod = b.FechaInsert
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal a1 on a1.IdFactura = a.idFactura and a1.ClaMotivoEntrada = 1
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraPodArchivo b on b.ClaUbicacion = a.ClaUbicacion and b.clave = a.idFactura
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			Set claestatus = 1, valorEstatus = 'Timbrada'
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			WHERE ClaEmpresa = 59 -- INGETEK USA	
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET a.claubicacionOrigen = b.ClaUbicacionOrigen, a.NombreUbicacionOrigen = c.NombreUbicacion
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN  (SELECT DISTINCT a.ClaUbicacion, b.idViaje, a.ClaUbicacionOrigen, a.IdViajeOrigen
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 						FROM dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeRelPlanCargaViajeVirtual a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 						INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraViaje b ON b.claubicacion = a.ClaUbicacion AND b.IdPlanCarga = a.IdPlanCarga) b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			ON b.claubicacion = a.claUbicacion AND b.idViaje = a.idViaje
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion c ON c.ClaUbicacion = b.claubicacionOrigen
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET a.claubicacionOrigen = b.ClaUbicacionOrigen, a.NombreUbicacionOrigen = c.NombreUbicacion
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN  (SELECT DISTINCT a.ClaUbicacion, b.idViaje, a.ClaUbicacionOrigen, a.IdViajeOrigen
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 						FROM dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeRelPlanCargaViajeVirtual a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 						INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraViaje b ON b.claubicacion = a.ClaUbicacion AND b.IdPlanCarga = a.IdPlanCarga) b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			ON b.claubicacion = a.claUbicacion AND b.idViaje = a.idViaje
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion c ON c.ClaUbicacion = b.claubicacionOrigen
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET ImporteFlete = b.importepagarFinal,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				MonedaFlete = b.claMoneda,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				TipoCambioFlete = b.TipoCambio
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join deasol-prj-sandbox.sandbox.deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularArticulo b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			on b.claUbicacion = a.ClaUbicacion
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			and b.idViaje = a.idViaje
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			and b.ClaArticulo = a.ClaArticulo
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns

  END IF;
IF VerResultSet = 2 THEN
    SELECT 500, CURRENT_TIMESTAMP();
  END IF;





		-----------------Estimacion

		--drop table deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl

		--select * from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl

		--DELETE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl

		Insert into deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl

			(ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,

			 idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 

			 idremisionEstimacion, fechaentsal, claproyecto, 

			 claarticulo, nomarticulo, clavearticulo, nomunidad, pesoembarcado, 

			 idFabricacion, ClaPedidoCliente, PrecioLista, KgsPedidosFabricacion, KgsSurtidosFabricacion, idviajeVenta, idviaje, claConsignado, NomConsignado,

			 ClaUbicacion, NombreUbicacion, claMoneda, esRetieneIVA, cantSurtidaAcero, KgsSurtidosAcero,FechaPedidoCliente, FechaFactura, cantSurtidaServicios, KgsSurtidosServicios,

			 PrecioEntrega)

		SELECT DISTINCT

			--QH

			cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,

			fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 

			--QS

			mov.idfacturaalfanumerico as remisionEstimacionalfanumerico,

			mov.idfactura as idremisionEstimacion, mov.fechaentsal, fabDet.claproyecto,

			--QSDET

			art.claarticulo, art.nomarticulo, art.clavearticulo, uni.nomunidad, movdet.pesoembarcado,  

			--ENCABEZADO FABRICACION

			fabdet.idFabricacion, fabdet.ClaPedidoCliente, 

			--DETALLE DE FABRICACION VENTA

			fabdet.PrecioLista, fabdet.KgsPedidosFabricacion, fabdet.KgsSurtidosFabricacion, 

			--ENCABEZADO DE VIAJE, FACTURA, FABRICACION

			est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 

			

			cantSurtidaAcero=CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END, 

			KgsSurtidosAcero=CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END, 

			fabdet.FechaPedidoCliente, fact.FechaFactura,

			cantSurtidaServicios=CASE WHEN art.claFamilia = 518 then movdet.CantEmbarcada ELSE 0 END, 

			KgsSurtidosServicios=CASE WHEN art.claFamilia = 518 then movdet.PesoEmbarcado ELSE 0 END,

			fabDet.PrecioEntrega

		--select pro.idfacturanueva, fact.*

		FROM  dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion est

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal mov on est.claubicacionventa = mov.claubicacion and est.idviajeventa = mov.idviaje and clamotivoEntrada = 1

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet movdet on mov.idmoventsal = movdet.idmoventsal and mov.claubicacion = movdet.claubicacion

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet det on det.remisionalfanumerico = mov.idfacturaalfanumerico and det.ClaArticulo = movdet.ClaArticulo --AND det.cantSurtida > 0

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma pro on det.folioproforma = pro.idproforma

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura fact on pro.idfacturanueva = fact.idfactura

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet factDet on factDet.idfactura = fact.idfactura and factDet.ClaArticulo = det.ClaArticulo

		LEFT JOIN #ITK002FabricacionDet fabDet on fabDet.IdFabricacion = movdet.IdFabricacion and fabdet.NumeroRenglon = movdet.IdFabricacionDet

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo art on movdet.claarticulo = art.claarticulo and art.clatipoinventario = 1

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatUnidad uni on art.claunidadbase = uni.claunidad and uni.clatipoinventario = art.claTipoInventario

		LEFT JOIN  dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta cta ON cta.claClientecuenta = fabDet.claCliente

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico cte ON cte.claClienteUnico = cta.claClienteUnico

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado cons ON cons.claconsignado = fabdet.claConsignado 

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion ubiEst ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion



		Insert into deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl

			(ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,

			 idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 

			 idremisionEstimacion, fechaentsal, claproyecto, 

			 --claarticulo, nomarticulo, clavearticulo, nomunidad, 

			 pesoembarcado, 

			 idFabricacion, ClaPedidoCliente, /*PrecioLista,*/ KgsPedidosFabricacion, KgsSurtidosFabricacion, idviajeVenta, idviaje, claConsignado, NomConsignado,

			 ClaUbicacion, NombreUbicacion, claMoneda, esRetieneIVA, cantSurtidaAcero, KgsSurtidosAcero,FechaPedidoCliente, FechaFactura, cantSurtidaServicios, KgsSurtidosServicios)

		SELECT

			--QH

			cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,

			fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 

			--QS

			mov.idfacturaalfanumerico as remisionEstimacionalfanumerico,

			mov.idfactura as idremisionEstimacion, mov.fechaentsal, fabDet.claproyecto,

			--QSDET

			--null,null,null,null/*art.claarticulo, art.nomarticulo, art.clavearticulo, uni.nomunidad*/, 

			pesoembarcado=SUM(movdet.pesoembarcado),  

			--ENCABEZADO FABRICACION

			fabdet.idFabricacion, fabdet.ClaPedidoCliente, 

			--DETALLE DE FABRICACION VENTA

			--null/*fabdet.PrecioLista*/, 

			KgsPedidosFabricacion=SUM(fabdet.KgsPedidosFabricacion), KgsSurtidosFabricacion=SUM(fabdet.KgsSurtidosFabricacion), 

			--ENCABEZADO DE VIAJE, FACTURA, FABRICACION

			est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 



			cantSurtidaAcero= SUM(CASE WHEN art.claFamilia = 518 THEN 0 ELSE movdet.CantEmbarcada END), 

			KgsSurtidosAcero= SUM(CASE WHEN art.clafamilia = 518 THEN 0 ELSE movdet.PesoEmbarcado END), 

			fabdet.FechaPedidoCliente, fact.FechaFactura,

			cantSurtidaServicios= SUM(CASE WHEN art.claFamilia = 518 THEN movdet.CantEmbarcada ELSE 0 END), 

			KgsSurtidosServicios= SUM(CASE WHEN art.clafamilia = 518 THEN movdet.PesoEmbarcado ELSE 0 END)



		--select pro.idfacturanueva, fact.*

		FROM  dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion est

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal mov on est.claubicacionventa = mov.claubicacion and est.idviajeventa = mov.idviaje and clamotivoEntrada = 1

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet movdet on mov.idmoventsal = movdet.idmoventsal and mov.claubicacion = movdet.claubicacion

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet det on det.remisionalfanumerico = mov.idfacturaalfanumerico and det.ClaArticulo = movdet.ClaArticulo --AND det.cantSurtida > 0

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma pro on det.folioproforma = pro.idproforma

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura fact on pro.idfacturanueva = fact.idfactura

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFacturaDet factDet on factDet.idfactura = fact.idfactura and factDet.ClaArticulo = det.ClaArticulo

		LEFT JOIN #ITK002FabricacionDet fabDet on fabDet.IdFabricacion = movdet.IdFabricacion and fabdet.NumeroRenglon = movdet.IdFabricacionDet

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo art on movdet.claarticulo = art.claarticulo and art.clatipoinventario = 1

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatUnidad uni on art.claunidadbase = uni.claunidad and uni.clatipoinventario = art.claTipoInventario

		LEFT JOIN  dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta cta ON cta.claClientecuenta = fabDet.claCliente

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico cte ON cte.claClienteUnico = cta.claClienteUnico

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado cons ON cons.claconsignado = fabdet.claConsignado 

		LEFT JOIN dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion ubiEst ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion

		GROUP BY 

				cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,

				fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 

				mov.idfacturaalfanumerico,

				mov.idfactura, mov.fechaentsal, fabDet.claproyecto,

				fabdet.idFabricacion, fabdet.ClaPedidoCliente, 

				est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 

				fabdet.FechaPedidoCliente, fact.FechaFactura



		IF 1=1 ---UPDATES DE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl

		BEGIN

			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a SET a.fechaPod = b.fecharecibido 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraInfoViajeEstimacion b on b.Remision = remisionEstimacionAlfanumerico
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			WHERE IFNULL(b.esRecibido,0) = 1 
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET	FechaPromesaOriginal = c.FechaPromesaOriginal, FechaPromesaActual = c.FechaPromesaActual, fechabaseFabricacion = c.fechabaseFabricacion, 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				fechaNecesita = c.FechaNecesitaCliente, ImporteCalculado = a.pesoembarcado * d.PrecioEntrega
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl a 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal b on b.idfactura = a.idremisionEstimacion 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion c ON c.IdFabricacion = b.IdFabricacion
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacionDet d ON d.IdFabricacion = b.idFabricacion AND d.ClaArticulo = a.claarticulo
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a SET Tipo = '2-Factura Estimación'
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl b on b.idfactura = a.idFactura
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a SET Tipo = '2-Factura Estimación'
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl b on b.idfactura = a.idFactura
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE	T0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET		T0.valorEstatus	= (	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	),
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 					T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL THEN	SFC.ioestatus ELSE SF.ioestatus  END	),
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 					T0.rfcEmisor = TRIM(SF.rfcEmisor), T0.rfcCliente = TRIM(SF.rfcCliente), T0.UUID = SF.UUID, T0.csc = SF.csc
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM	deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl T0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			LEFT JOIN	dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado SF ON T0.idfacturaAlfanumerico = SF.FolioErp
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			LEFT JOIN	dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados SFC ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			where t0.idfactura is not null
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE A SET a.NomProyecto = b.NomProyecto
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto b ON b.claProyecto = a.claProyecto
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns

  END IF;
		IF 1=1 ---UPDATES DE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl

		BEGIN

			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a SET a.fechaPod = b.fecharecibido 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			inner join dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraInfoViajeEstimacion b on b.Remision = remisionEstimacionAlfanumerico
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			WHERE IFNULL(b.esRecibido,0) = 1 
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET	FechaPromesaOriginal = c.FechaPromesaOriginal, FechaPromesaActual = c.FechaPromesaActual, fechabaseFabricacion = c.fechabaseFabricacion, fechaNecesita = c.FechaNecesitaCliente--, ImporteCalculado = a.kilossurtidos * d.PrecioEntrega
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal b on b.idfactura = a.idremisionEstimacion 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraFabricacion c ON c.IdFabricacion = b.IdFabricacion
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE	T0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET		T0.valorEstatus	= (	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	),
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 					T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL THEN	SFC.ioestatus ELSE SF.ioestatus  END	),
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 					T0.rfcEmisor = TRIM(SF.rfcEmisor), T0.rfcCliente = TRIM(SF.rfcCliente), T0.UUID = SF.UUID, T0.csc = SF.csc
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM	deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl T0
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			LEFT JOIN	dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_encabezado SF ON T0.idfacturaAlfanumerico = SF.FolioErp
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			LEFT JOIN	dfor-prj-prod.dlabsbd01_kraken_abt.FESCH_conn_cancelados SFC ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			where t0.idfactura is not null
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE A SET a.NomProyecto = b.NomProyecto
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto b ON b.claProyecto = a.claProyecto
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns




			
-- ⚠️ UPDATE...FROM not supported in BigQuery
-- TODO: Convert to MERGE - UPDATE a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			SET a.ImporteFlete = b.importePagarFinal,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				a.MonedaFlete = b.clamoneda,
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 				a.TipoCambioFlete = b.tipoCambio
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			INNER JOIN deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularPago b
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			on b.claTipoTabular = 1 --viaje
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			and b.claubicacion = a.claubicacion
-- TODO: Convert to MERGE - 
-- TODO: Convert to MERGE - 			and b.idviaje = a.idViaje
-- ⚠️ See GUIA_UPDATE_FROM.md for conversion patterns

  END IF;
		INSERT INTO deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl

		SELECT 

			a.idFabricacion,	a.claCliente,	a.ClaProyecto,	a.claubicacion,	a.CantidadPedida,	

			CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsPedidosFabricacion END,	

			a.CantidadSurtida,	

			CASE WHEN c.claFamilia = 518 THEN 0 ELSE a.KgsSurtidosFabricacion END,	

			a.FechaCaptura,	

			a.fechaBaseFabricacion,	a.FechaPromesaOriginal,	a.FechaPromesaActual,	a.FechaNecesitaCliente,	a.ClaPedidoCliente,	a.FechaPedidoCliente,	a.ClaArticulo,	a.NumeroRenglon,	

			a.PrecioLista,	a.claConsignado,	a.claListaPrecio,	a.PrecioEntrega,	a.claEstatusFabricacion,	a.NomEstatusFabricacion,	a.claveArticulo,	a.nomArticulo,	

			a.PrecioUnitario, a.PrecioConfidencial, b.ClaClienteUnico, c.clafamilia, b.ClaMarca, a.claEstatusFabricacionEnc,	a.NomEstatusFabricacionEnc,

			a.EsPesoNorma, a.EsAceptaFabAntes, a.EsAceptaParcialidad, a.DiasPlazoConfidencial, a.FechaUltimaMod, a.ClaMedioEmbarque, a.TipoPuntoFinEmb,

			a.PorcentajeIva, a.EsRetieneIva, a.ClaCiudad, a.ClaAgente, b.EsSurtirSinExcederse,

			e.nombrerazonsocial, b.ClaFormaPago, d.NombreFormaPago, g.NomProyecto, j.NombreUbicacion, k.nombreconsignado, a.obsVentas

		FROM #ITK002FabricacionDet a

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteCuenta b on b.claClienteCuenta = a.claCliente

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_ArtCatArticulo c on c.ClaTipoInventario = 1 and c.ClaArticulo = a.ClaArticulo

		left join dfor-prj-prod.deadwh_dwhfinanzas_abt.dbo_DwhVtaCatFormaPago d on d.claFormaPago = b.claFormaPago 

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatClienteUnico e on e.claclienteUnico = b.claClienteUnico

		left join dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaTraControlProyecto g on g.claproyecto = a.ClaProyecto

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_TiCatUbicacion j on j.claubicacion = a.ClaUbicacion

		left join dfor-prj-prod.dlabsbd01_kraken_abt.dbo_VtaCatConsignado k on k.claconsignado = a.ClaConsignado





IF VerResultSet = 2 THEN
    SELECT 600, CURRENT_TIMESTAMP();
  END IF;



	------------------------------------------------------------

	----------------------------RMA-----------------------------

	CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RMA_SP_Paso4`();

	------------------------------------------------------------

	------------------------------------------------------------



	------------------------------------------------------------

	----------------------PROYECTOS-----------------------------

	CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5`();

	CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1`(); --Distribucion_ProyComercial

	------------------------------------------------------------

	------------------------------------------------------------





	------------------------------------------------------------

	--------------------------ASA-------------------------------

	CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA`();

	------------------------------------------------------------

	------------------------------------------------------------





	IF VerResultSet = 2 THEN

			select	count(idFactura) from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 

			select	count(idFactura) from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
  END IF;
		IF VerResultSet = 1 THEN

			select	fechaFactura,		

					consecutivo,	idfacturaAlfanumerico,	idFactura,	csc,	claestatus,	valorEstatus,	rfcEmisor,	rfcCliente,	uuid,

					claformaPago,	NombreFormaPago,	DiasPlazoNormal,	fechavenceNormal,	diasPlazoConf,	FechaVenceConf,	kilosSurtidos,	impFactura,	ClaMoneda, 

					claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, fechaPedidoCliente, fechaBaseFabricacion,

					FechaPedidoCliente, FechaNecesitaCliente

			 from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 

			 ORDER BY idFactura



			 SELECT ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,

			 idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 

			 idremisionEstimacion, fechaentsal, claproyecto, 

			 claarticulo, nomarticulo, clavearticulo, nomunidad, pesoembarcado, PrecioLista

			 FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
  END IF;
				END



/*

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ALTER COLUMN rfcCliente STRING(40)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ALTER COLUMN rfcEmisor STRING(40)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD fechaPedidoCliente TIMESTAMP 

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD fechaBaseFabricacion TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD ClaPedidoCliente STRING(50)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD KgsPedidosFabricacion FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD KgsSurtidosFabricacion FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD FechaNecesitaCliente TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD claConsignado INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  NomConsignado STRING(250)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  FechaPromesaOriginal TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  FechaPromesaActual TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  ClaUbicacion INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  NombreUbicacion STRING(250)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  FechaPod TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  idViaje INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  EsRetieneIVA INT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  Tipo STRING(50)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD ImporteFlete FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD MonedaFlete INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD TipoCambioFlete FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD ClaUbicacionOrigen INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ALTER COLUMN NombreUbicacionOrigen STRING(100)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD CantidadSurtida FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD CantidadSurtidaServicios FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD KilosSurtidosServicios FLOAT64







ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD idFabricacion INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD ClaPedidoCliente STRING(50)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD KgsPedidosFabricacion FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD KgsSurtidosFabricacion FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD csc INT64 

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD claestatus INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD valorEstatus STRING(200)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD rfcEmisor STRING(140)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD rfcCliente STRING(140)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD uuid STRING(500)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD claConsignado INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  NomConsignado STRING(250)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPromesaOriginal TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPromesaActual TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  ClaUbicacion INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  NombreUbicacion STRING(250)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPod TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  ClaMoneda INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  fechabaseFabricacion TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  fechaNecesita TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  ImporteCalculado FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  EsRetieneIVA INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  NomProyecto STRING(200)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  CantSurtida FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  KgsSurtidos FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPedidoCliente TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaFactura TIMESTAMP





ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD ClaPedidoCliente STRING(50)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD KgsPedidosFabricacion FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD KgsSurtidosFabricacion FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD FechaNecesitaCliente TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD claConsignado INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  NomConsignado STRING(250)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  FechaPromesaOriginal TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  FechaPromesaActual TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  ClaUbicacion INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  NombreUbicacion STRING(250)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  FechaPod TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD idViaje INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD EsRetieneIVA INT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  Tipo STRING(50)

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  PrecioExporta FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  PrecioVentaBase FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  PrecioExportaDlls FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  PrecioConfidencial FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD  PrecioUnitarioFactura FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD claUbicacion INT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD NomUbicacion STRING(150)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD ClaUbicacionOrigen INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ALTER COLUMN NombreUbicacionOrigen STRING(100)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD CantidadSurtidaServicios FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD KilosSurtidosServicios FLOAT64



ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD ImporteFlete FLOAT64 

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD MonedaFlete INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD TipoCambioFlete FLOAT64



Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD  PrecioUnitario FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD  PrecioConfidencial FLOAT64

Alter TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD  ClaFamilia FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD claMarca INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD claEstatusFabricacionEnc INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NomEstatusFabricacionEnc STRING(50)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsPesoNorma INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsAceptaFabAntes INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsAceptaParcialidad INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD DiasPlazoConfidencial INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD FechaUltimaMod TIMESTAMP

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaMedioEmbarque INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD TipoPuntoFinEmb INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD PorcentajeIva INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsRetieneIva INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaCiudad INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaAgente INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsSurtirSinExcederse INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD nombrerazonsocial STRING(200)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaFormaPago INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NombreFormaPago STRING(100)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NomProyecto  STRING(200)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NombreUbicacion  STRING(200)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD nombreconsignado  STRING(200)

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD obsVentas  STRING(500)



ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD claEmpresa INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD claEmpresa INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD claEmpresa INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD claEmpresa INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD cantSurtidaServicios FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD KgsSurtidosServicios FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD PrecioEntrega FLOAT64



ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD ImporteFlete FLOAT64 

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD MonedaFlete INT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD TipoCambioFlete FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD cantSurtida FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD cantSurtidaServicios FLOAT64

ALTER TABLE deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD KgsSurtidosServicios FLOAT64



SELECt top 1000 * FROM deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 

where importeFlete is null and idfacturaAlfanumerico not like 'QH%' and claubicacion = (325)

order by fechaFactura desc



select * from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl where claubicacion in (323,324) order by fechaFActura



EXEC sp_rename 'NombreTabla.NombreColumnaActual', 'NuevoNombreColumna', 'COLUMN';



*/



/*







--select count(idfactura) from deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl --49937

--DROP TABLE dbo.deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl

CREATE TABLE dbo.deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl(

	fechaFactura TIMESTAMP NULL,

	consecutivo INT64 NOT NULL,

	idfacturaAlfanumerico STRING(20) NULL,

	idFactura INT64 NULL,

	csc INT64 NULL,

	claestatus INT64 NULL,

	valorEstatus STRING(20) NULL,

	rfcEmisor STRING(40) NULL,

	rfcCliente STRING(40) NULL,

	uuid STRING(50) NULL,

	claformaPago INT64 NULL,

	NombreFormaPago STRING(4000) NULL,

	DiasPlazoNormal INT64 NULL,

	fechavenceNormal TIMESTAMP NULL,

	diasPlazoConf INT64 NULL,

	FechaVenceConf TIMESTAMP NULL,

--	kilosSurtidos FLOAT64 NULL,

	impFactura FLOAT64 NULL,

	ClaMoneda INT64 NULL,

	claClienteUnico INT64 NULL,

	nombreRazonSocial STRING(4000) NULL,

	claclienteCuenta INT64 NULL,

	nomclienteCuenta STRING(4000) NULL,

	ClaProyecto INT64 NULL,

	NomProyecto STRING(4000) NULL,

	fechaPedidoCliente TIMESTAMP NULL,

	fechaBaseFabricacion TIMESTAMP NULL,

	idFabricacion	INT64 NULL,

	NumRenglonFabricacion INT64 NULL,

	ClaArticulo		INT64	NULL,

	CantPedida		NUMERIC(18,4) NULL,

	CantSurtida		NUMERIC(18,4) NULL,

	KilosPedidos	NUMERIC(18,4) NULL,

	KilosSurtidos	NUMERIC(18,4) NULL,

	ClaveArticulo	STRING(50) NULL,

	NomArticulo		STRING(100) NULL,

	PesoTeorico		INT64,

	Multiplo		INT64,

	claPais INT64,

		ImpSubTotal	FLOAT64,

		ImpDescto	FLOAT64,

		ImpCargoFlete	FLOAT64,

		ImpCargoFinanciero	FLOAT64,

		ImpDppp	FLOAT64,

		ImpSubTotal2	FLOAT64,

		ImpIva	FLOAT64,

		--ImpFactura	FLOAT64,

		ImpTotalMn	FLOAT64,

		ImpTotalDlls	FLOAT64,

		TipoCambio	FLOAT64, 

		TipoCambioConvenido	FLOAT64,

		PctIva	FLOAT64,

		InteresMoratorio	FLOAT64,

		DescontarDppp	FLOAT64,

		ImpBaseComision	FLOAT64,

		ImpSugeComision	FLOAT64,

		ImpDesctoConf	FLOAT64,

		PctDesctoPpp FLOAT64, 

		ImpDescuentoEspecial FLOAT64

) 
*/
END;
