-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Created: 2025-01-15 17:27:02.857000
-- Modified: 2025-10-22 10:19:28.307000
-- Original Database: Ingetek_Das

--EXEC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1 @claempresa = NULL, @Cuc = NULL, @ClaCuenta = NULL, @claProyecto = NULL, @fechaIni = '20210101', @fechaFin = '20260101', @VerResultSet = 0
--'Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1'
--select count(1) from Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl
CREATE PROC [dbo].[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1]
	@claempresa		INT = NULL,
	@Cuc			INT = NULL,
	@ClaCuenta		INT = NULL,
	@claProyecto	INT = NULL,
	@fechaIni		DATETIME = NULL,
	@fechaFin		DATETIME = NULL,
	@VerResultSet	INT = 0
AS
BEGIN	

		SET NOCOUNT ON

		DELETE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl
		DELETE Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl
		DELETE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		DELETE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl
		DELETE Ingetek_SimuladorFechasPago_Fabricaciones_tbl
		
		--le pongo de vuelta sus "kilogramos a las claves que comercial les esconde el dato"
		update a
		set a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
		from VtaSch.vtaTraFacturaDetVw a
		inner join dbo.artCatARticulovW b
		on b.claTipoInventario = 1 and b.claArticulo = a.claArticulo
		where isnull(kilosSurtidos,0) = 0
		and CantidadSurtida > 0

		update a
		set a.KilosSurtidos = a.cantidadSurtida * b.PesoTeoricoKgs
		from VtaSch.VtaTraProformaDet a
		inner join dbo.artCatARticulovW b
		on b.claTipoInventario = 1 and b.claArticulo = a.claArticulo
		where isnull(kilosSurtidos,0) = 0
		and CantidadSurtida > 0

		IF @fechaIni IS NULL SELECT @fechaIni = '19000101'
		IF @fechaFin IS NULL SELECT @fechaFin = '20260101'--GETDATE()

		SELECT @fechaFin = DATEADD(DAY,1,@fechaFin) 

IF @VerResultSet = 2 SELECT 100, GETDATE()

		--drop table #ITK001Remision
		CREATE TABLE #ITK001Remision
		(consecutivo int identity(1,1), 
		idfacturaAlfanumerico varchar(200), idFactura int, csc int, claestatus int, 
		valorEstatus varchar(200), rfcEmisor varchar(140), rfcCliente varchar(140), uuid varchar(500), 
		fechaPedidoCliente DATETIME, fechaBaseFabricacion DATETIME, claProyecto INT,
		claPedidoCliente VARCHAR(50), KgsPedidosFabricacion float, KgsSurtidosFabricacion float, FechaNecesitaCliente datetime, idfabricacion int, claconsignado int, 
		FechaPromesaOriginal datetime, FechaPromesaActual datetime, idViaje int)

		--drop table #ITK002FabricacionDet
		CREATE TABLE #ITK002FabricacionDet
				(idFabricacion int, claCliente int, ClaProyecto int, claubicacion int, 
				CantidadPedida float, KgsPedidosFabricacion float, CantidadSurtida float, KgsSurtidosFabricacion float, 
				 FechaCaptura datetime, fechaBaseFabricacion datetime, FechaPromesaOriginal datetime, FechaPromesaActual datetime, FechaNecesitaCliente datetime,
				 ClaPedidoCliente varchar(50), FechaPedidoCliente datetime,
				 ClaArticulo int, NumeroRenglon int, PrecioLista Float, claConsignado int, 
				 claListaPrecio int, PrecioEntrega Float, claEstatusFabricacion int, NomEstatusFabricacion VARCHAR(50), claveArticulo VARCHAR(150), nomArticulo VARCHAr(250),
				 PrecioUnitario Float ,PrecioConfidencial Float, claEstatusFabricacionEnc int, NomEstatusFabricacionEnc VARCHAR(50),
				EsPesoNorma INT, EsAceptaFabAntes INT, EsAceptaParcialidad INT, DiasPlazoConfidencial INT, FechaUltimaMod DATETIME, ClaMedioEmbarque INT, TipoPuntoFinEmb INT, 
				PorcentajeIva INT, EsRetieneIva INT, ClaCiudad INT, ClaAgente INT, obsVentas varchar(500))

		--drop table #ITK002FabricacionEnc
		CREATE TABLE #ITK002FabricacionEnc
				(idFabricacion int, claCliente int, ClaProyecto int, claUbicacion int, 
				 KgsPedidosFabricacion float, KgsSurtidosFabricacion float, 
				 FechaCaptura datetime, fechaBaseFabricacion datetime, FechaPromesaOriginal datetime, FechaPromesaActual datetime, FechaNecesitaCliente datetime,
				 ClaPedidoCliente varchar(50), FechaPedidoCliente datetime, claConsignado int, obsVentas varchar(500) )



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
			FROM vtasch.vtaTraFabricacion a WITH(NOLOCK) 
			INNER JOIN vtasch.vtaTraFabricacionDet b WITH(NOLOCK)
			ON b.idFabricacion = a.idFabricacion
			INNER JOIN dbo.TiCatUbicacion c WITH(NOLOCK)
			ON c.claUbicacion = a.claUbicacion
			AND c.claEmpresa IN (52,59) --= ISNULL(@claempresa, c.claEmpresa)
			INNER JOIN dbo.ArtCatArticuloVw d WITH(NOLOCK)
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

IF @VerResultSet = 2 SELECT 200, GETDATE()

		insert into #ITK001Remision (idfactura, idfacturaAlfanumerico, csc, fechaPedidoCliente, fechaBaseFabricacion, claProyecto, claPedidoCliente,
					KgsPedidosFabricacion, KgsSurtidosFabricacion, FechaNecesitaCliente, FechaPromesaOriginal, FechaPromesaActual)
		--SELECT distinct idfactura, idfacturaalfanumerico from #Origen
		SELECT distinct idfactura, idfacturaalfanumerico, b.cscCfdi, c.fechaPedidoCliente, c.fechaBaseFabricacion, c.claProyecto, c.ClaPedidoCliente,
					c.KgsPedidosFabricacion, c.KgsSurtidosFabricacion, c.FechaNecesitaCliente, c.FechaPromesaOriginal, c.FechaPromesaActual
		from vtasch.VtaCatClienteCuentaVw a
		inner join vtasch.vtaTraFacturaVw b on b.claCliente = a.claClienteCuenta
		inner join #ITK002FabricacionEnc c on c.idfabricacion = b.idFabricacion 
		inner join dbo.tiCatUbicacion d on d.claubicacion = c.claUbicacion
		where 
			d.claEmpresa IN (52,59) AND --= ISNULL(@claempresa, d.claEmpresa) AND
			ISNULL(@Cuc,-1) IN (-1,a.claClienteUnico) 
		and ISNULL(@ClaCuenta,-1) IN (-1,a.claClienteCuenta)
		and ISNULL(@claProyecto,-1) IN (-1,c.claProyecto)
		AND b.fechafactura >= @fechaIni AND b.fechaFactura < @fechaFin 
		--AND b.KilosSurtidos > 0 --Para que considere las facturas realizados por importe y no por toneladas

IF @VerResultSet = 2 SELECT 300, GETDATE()

		IF @VerResultSet = 2
			select count(1) from #ITK001Remision
		-------------------------------------------------------------------------------------------------------------
		----Carga de Estatus Factura----

		UPDATE	T0
		SET		T0.valorEstatus	= (	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	),
				T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL THEN	SFC.ioestatus ELSE SF.ioestatus  END	),
				T0.rfcEmisor = RTRIM(LTRIM(SF.rfcEmisor)), T0.rfcCliente = RTRIM(LTRIM(SF.rfcCliente)), T0.UUID = SF.UUID
		FROM	#ITK001Remision T0
		LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) ON T0.idfacturaAlfanumerico = SF.FolioErp
		LEFT JOIN	fesch.conn_cancelados SFC WITH(NOLOCK) ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 

IF @VerResultSet = 2 SELECT 400, GETDATE()

		-------------------facturacion
		INSERT INTO Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl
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
		inner join vtasch.vtaTraFacturaVw b on b.idFactura = a.idfactura
		left join dbo.VtaCatFormaPagoVw c on c.claFormaPago = b.claFormaPago 
		left join vtasch.VtaCatClienteCuentaVw aa on aa.claClienteCuenta = b.claCliente
		left join dbo.VtaCatClienteUnicoCuVw e on e.claclienteUnico = aa.claClienteUnico
		--left join VtaSch.VtaRelFabricacionProyectoVw f on f.IdFabricacion = b.idfabricacion
		left join vtasch.vtaCatProyectoVw g on g.claproyecto = a.ClaProyecto
		--left join vtasch.vtaTraFabricacionDet h on h.IdFabricacion = b.IdFabricacion
		--left join dbo.ArtCatArticuloVw i on i.clatipoInventario = 1 and i.ClaArticulo = h.claArticulo
		left join dbo.tiCatUbicacion j on j.claubicacion = b.ClaUbicacion
		left join dbo.VtaCatConsignadoVw k on k.claconsignado = b.ClaConsignado
		


------------------ES INEFICIENTE PERO REPITO EL CALCULO AHORA A NIVEL DETALLE, LO DEJO ASI TEMPORALMENTE PARA PODER COMPRAR CONTRA EL CALCULO INICIAL
		--delete Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl
		INSERT INTO Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl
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
		inner join vtasch.vtaTraFacturaVw b on b.idFactura = a.idfactura
		INNer join vtasch.vtaTraFacturaDetVw bb on bb.idFactura = b.idFactura
		left join dbo.VtaCatFormaPagoVw c on c.claFormaPago = b.claFormaPago 
		left join vtasch.VtaCatClienteCuentaVw aa on aa.claClienteCuenta = b.claCliente
		left join dbo.VtaCatClienteUnicoCuVw e on e.claclienteUnico = aa.claClienteUnico
		--left join VtaSch.VtaRelFabricacionProyectoVw f on f.IdFabricacion = b.idfabricacion
		left join vtasch.vtaCatProyectoVw g on g.claproyecto = a.ClaProyecto
		left join vtasch.vtaTraFabricacionDet h on h.IdFabricacion = b.IdFabricacion and h.NumeroRenglon = bb.NumRenglonFab
		left join dbo.ArtCatArticuloVw i on i.clatipoInventario = 1 and i.ClaArticulo = h.claArticulo
		left join dbo.tiCatUbicacion j on j.claubicacion = b.ClaUbicacion


		UPDATE a
		SET a.KilosSurtidos				= b.KilosSurtidos,
			a.CantidadSurtida			= b.CantSurtida,
			a.CantidadSurtidaServicios	= b.CantidadSurtidaServicios, 
			a.KilosSurtidosServicios	= b.KilosSurtidosServicios
		FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
		INNER JOIN (SELECT idFactura, KilosSurtidos=SUM(KilosSurtidos), CantSurtida=SUM(CantSurtida), CantidadSurtidaServicios= SUM(CantidadSurtidaServicios), KilosSurtidosServicios=SUM(KilosSurtidosServicios) 				
					FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl b GROUP BY idfactura) b
		on b.idFactura = a.idfactura

		------------------------------------------------------------
		-----------------------TABULAR PAGO------------------------------
		EXEC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago
		------------------------------------------------------------
		------------------------------------------------------------

		------------------------------------------------------------
		-----------------------TABULAR ARTICULO------------------------------
		EXEC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo
		------------------------------------------------------------
		------------------------------------------------------------

		IF 1=1
		BEGIN
			UPDATE a
			Set FechaPod = b.FechaInsert
			from Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
			inner join OpeSch.opetramoventsal a1 on a1.IdFactura = a.idFactura and a1.ClaMotivoEntrada = 1
			inner join VtaSch.VtaTraPodArchivo b on b.ClaUbicacion = a.ClaUbicacion and b.clave = a.idFactura

			UPDATE a
			Set claestatus = 1, valorEstatus = 'Timbrada'
			from Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
			WHERE ClaEmpresa = 59 -- INGETEK USA	

			UPDATE a
			SET a.ImporteFlete = b.importePagarFinal,
				a.MonedaFlete = b.ClaMoneda,
				a.tipoCambioFlete = b.tipoCambio
			FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
			INNER JOIN Ingetek_SimuladorFechasPago_TabularPago b on b.claTipoTabular = 1 /*viaje*/ and b.claubicacion = a.claubicacion and b.idviaje = a.idViaje

			UPDATE a
			Set FechaPod = b.FechaInsert
			from Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
			inner join OpeSch.opetramoventsal a1 on a1.IdFactura = a.idFactura and a1.ClaMotivoEntrada = 1
			inner join VtaSch.VtaTraPodArchivo b on b.ClaUbicacion = a.ClaUbicacion and b.clave = a.idFactura

			UPDATE a
			Set claestatus = 1, valorEstatus = 'Timbrada'
			from Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
			WHERE ClaEmpresa = 59 -- INGETEK USA	

			UPDATE a
			SET a.claubicacionOrigen = b.ClaUbicacionOrigen, a.NombreUbicacionOrigen = c.NombreUbicacion
			FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
			INNER JOIN  (SELECT DISTINCT a.ClaUbicacion, b.idViaje, a.ClaUbicacionOrigen, a.IdViajeOrigen
						FROM Opesch.OpeRelPlanCargaViajeVirtual a WITH(NOLOCK)
						INNER JOIN Opesch.OpeTraViaje b WITH(NOLOCK) ON b.claubicacion = a.ClaUbicacion AND b.IdPlanCarga = a.IdPlanCarga) b
			ON b.claubicacion = a.claUbicacion AND b.idViaje = a.idViaje
			INNER JOIN dbo.ticatUbicacion c WITH(NOLOCK) ON c.ClaUbicacion = b.claubicacionOrigen

			UPDATE a
			SET a.claubicacionOrigen = b.ClaUbicacionOrigen, a.NombreUbicacionOrigen = c.NombreUbicacion
			FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
			INNER JOIN  (SELECT DISTINCT a.ClaUbicacion, b.idViaje, a.ClaUbicacionOrigen, a.IdViajeOrigen
						FROM Opesch.OpeRelPlanCargaViajeVirtual a WITH(NOLOCK)
						INNER JOIN Opesch.OpeTraViaje b WITH(NOLOCK) ON b.claubicacion = a.ClaUbicacion AND b.IdPlanCarga = a.IdPlanCarga) b
			ON b.claubicacion = a.claUbicacion AND b.idViaje = a.idViaje
			INNER JOIN dbo.ticatUbicacion c WITH(NOLOCK) ON c.ClaUbicacion = b.claubicacionOrigen

			UPDATE a
			SET ImporteFlete = b.importepagarFinal,
				MonedaFlete = b.claMoneda,
				TipoCambioFlete = b.TipoCambio
			FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
			inner join dbo.Ingetek_SimuladorFechasPago_TabularArticulo b
			on b.claUbicacion = a.ClaUbicacion
			and b.idViaje = a.idViaje
			and b.ClaArticulo = a.ClaArticulo

		END

IF @VerResultSet = 2 SELECT 500, GETDATE()


		-----------------Estimacion
		--drop table Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		--select * from Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		--DELETE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		Insert into Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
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
		FROM  OpeSch.OpeTraPlanCargaRemisionEstimacion est WITH(NOLOCK)
		LEFT JOIN OpeSch.opetramoventsal mov WITH(NOLOCK) on est.claubicacionventa = mov.claubicacion and est.idviajeventa = mov.idviaje and clamotivoEntrada = 1
		LEFT JOIN OpeSch.opetramoventsaldet movdet WITH(NOLOCK) on mov.idmoventsal = movdet.idmoventsal and mov.claubicacion = movdet.claubicacion
		LEFT JOIN OpeSch.OpeTraRelFacturaRemisionEstimacionDet det WITH(NOLOCK) on det.remisionalfanumerico = mov.idfacturaalfanumerico COLLATE SQL_Latin1_General_CP1_CI_AS and det.ClaArticulo = movdet.ClaArticulo --AND det.cantSurtida > 0
		LEFT JOIN vtasch.vtatraproforma pro WITH(NOLOCK) on det.folioproforma = pro.idproforma
		LEFT JOIN vtasch.vtatrafacturaVw fact WITH(NOLOCK) on pro.idfacturanueva = fact.idfactura
		LEFT JOIN vtasch.vtatrafacturaDetVw factDet WITH(NOLOCK) on factDet.idfactura = fact.idfactura and factDet.ClaArticulo = det.ClaArticulo
		LEFT JOIN #ITK002FabricacionDet fabDet WITH(NOLOCK) on fabDet.IdFabricacion = movdet.IdFabricacion and fabdet.NumeroRenglon = movdet.IdFabricacionDet
		LEFT JOIN dbo.artcatarticuloVw art WITH(NOLOCK) on movdet.claarticulo = art.claarticulo and art.clatipoinventario = 1
		LEFT JOIN dbo.artcatunidadVw uni WITH(NOLOCK) on art.claunidadbase = uni.claunidad and uni.clatipoinventario = art.claTipoInventario
		LEFT JOIN  VtaSch.VtaCatClienteCuentaVw cta WITH(NOLOCK) ON cta.claClientecuenta = fabDet.claCliente
		LEFT JOIN dbo.VtaCatClienteUnicoCuVw cte WITH(NOLOCK) ON cte.claClienteUnico = cta.claClienteUnico
		LEFT JOIN dbo.VtaCatConsignadoVw cons WITH(NOLOCK) ON cons.claconsignado = fabdet.claConsignado 
		LEFT JOIN dbo.tiCatUbicacion ubiEst WITH(NOLOCK) ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion

		Insert into Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl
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
		FROM  OpeSch.OpeTraPlanCargaRemisionEstimacion est WITH(NOLOCK)
		LEFT JOIN OpeSch.opetramoventsal mov WITH(NOLOCK) on est.claubicacionventa = mov.claubicacion and est.idviajeventa = mov.idviaje and clamotivoEntrada = 1
		LEFT JOIN OpeSch.opetramoventsaldet movdet WITH(NOLOCK) on mov.idmoventsal = movdet.idmoventsal and mov.claubicacion = movdet.claubicacion
		LEFT JOIN OpeSch.OpeTraRelFacturaRemisionEstimacionDet det WITH(NOLOCK) on det.remisionalfanumerico = mov.idfacturaalfanumerico COLLATE SQL_Latin1_General_CP1_CI_AS and det.ClaArticulo = movdet.ClaArticulo --AND det.cantSurtida > 0
		LEFT JOIN vtasch.vtatraproforma pro WITH(NOLOCK) on det.folioproforma = pro.idproforma
		LEFT JOIN vtasch.vtatrafacturaVw fact WITH(NOLOCK) on pro.idfacturanueva = fact.idfactura
		LEFT JOIN vtasch.vtatrafacturaDetVw factDet WITH(NOLOCK) on factDet.idfactura = fact.idfactura and factDet.ClaArticulo = det.ClaArticulo
		LEFT JOIN #ITK002FabricacionDet fabDet WITH(NOLOCK) on fabDet.IdFabricacion = movdet.IdFabricacion and fabdet.NumeroRenglon = movdet.IdFabricacionDet
		LEFT JOIN dbo.artcatarticuloVw art WITH(NOLOCK) on movdet.claarticulo = art.claarticulo and art.clatipoinventario = 1
		LEFT JOIN dbo.artcatunidadVw uni WITH(NOLOCK) on art.claunidadbase = uni.claunidad and uni.clatipoinventario = art.claTipoInventario
		LEFT JOIN  VtaSch.VtaCatClienteCuentaVw cta WITH(NOLOCK) ON cta.claClientecuenta = fabDet.claCliente
		LEFT JOIN dbo.VtaCatClienteUnicoCuVw cte WITH(NOLOCK) ON cte.claClienteUnico = cta.claClienteUnico
		LEFT JOIN dbo.VtaCatConsignadoVw cons WITH(NOLOCK) ON cons.claconsignado = fabdet.claConsignado 
		LEFT JOIN dbo.tiCatUbicacion ubiEst WITH(NOLOCK) ON ubiEst.claUbicacion = est.ClaUbicacionEstimacion
		GROUP BY 
				cte.ClaClienteUnico, cte.NombreRazonSocial, cta.ClaClienteCuenta, cta.NomClienteCuenta,
				fact.idfactura, fact.idfacturaalfanumerico, fact.impfactura, fact.kilossurtidos, 
				mov.idfacturaalfanumerico,
				mov.idfactura, mov.fechaentsal, fabDet.claproyecto,
				fabdet.idFabricacion, fabdet.ClaPedidoCliente, 
				est.idviajeVenta, est.IdViajeEstimacion, fabDet.ClaConsignado, cons.nombreconsignado, ubiEst.ClaUbicacion, ubiest.NombreUbicacion, fact.ClaMoneda, fact.EsRetieneIva, 
				fabdet.FechaPedidoCliente, fact.FechaFactura

		IF 1=1 ---UPDATES DE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		BEGIN
			UPDATE a SET a.fechaPod = b.fecharecibido 
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl a
			inner join opesch.OpeTraInfoViajeEstimacion b on b.Remision = remisionEstimacionAlfanumerico
			WHERE isnull(b.esRecibido,0) = 1 

			UPDATE a
			SET	FechaPromesaOriginal = c.FechaPromesaOriginal, FechaPromesaActual = c.FechaPromesaActual, fechabaseFabricacion = c.fechabaseFabricacion, 
				fechaNecesita = c.FechaNecesitaCliente, ImporteCalculado = a.pesoembarcado * d.PrecioEntrega
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl a 
			INNER JOIN OpeSch.opeTraMovEntsal b WITH(NOLOCK) on b.idfactura = a.idremisionEstimacion 
			INNER JOIN Vtasch.VtaTraFabricacion c WITH(NOLOCK) ON c.IdFabricacion = b.IdFabricacion
			INNER JOIN vtasch.VtaTraFabricacionDet d WITH(NOLOCK) ON d.IdFabricacion = b.idFabricacion AND d.ClaArticulo = a.claarticulo

			UPDATE a SET Tipo = '2-Factura Estimación'
			FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl a
			inner join Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl b on b.idfactura = a.idFactura

			UPDATE a SET Tipo = '2-Factura Estimación'
			FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl a
			inner join Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl b on b.idfactura = a.idFactura

			UPDATE	T0
			SET		T0.valorEstatus	= (	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	),
					T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL THEN	SFC.ioestatus ELSE SF.ioestatus  END	),
					T0.rfcEmisor = RTRIM(LTRIM(SF.rfcEmisor)), T0.rfcCliente = RTRIM(LTRIM(SF.rfcCliente)), T0.UUID = SF.UUID, T0.csc = SF.csc
			FROM	Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl T0
			LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) ON T0.idfacturaAlfanumerico collate SQL_Latin1_General_CP1_CI_AS = SF.FolioErp
			LEFT JOIN	fesch.conn_cancelados SFC WITH(NOLOCK) ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 
			where t0.idfactura is not null

			UPDATE A SET a.NomProyecto = b.NomProyecto
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl a
			INNER JOIN vtasch.vtaCatProyectoVw b ON b.claProyecto = a.claProyecto

		END

		IF 1=1 ---UPDATES DE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl
		BEGIN
			UPDATE a SET a.fechaPod = b.fecharecibido 
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a
			inner join opesch.OpeTraInfoViajeEstimacion b on b.Remision = remisionEstimacionAlfanumerico
			WHERE isnull(b.esRecibido,0) = 1 

			UPDATE a
			SET	FechaPromesaOriginal = c.FechaPromesaOriginal, FechaPromesaActual = c.FechaPromesaActual, fechabaseFabricacion = c.fechabaseFabricacion, fechaNecesita = c.FechaNecesitaCliente--, ImporteCalculado = a.kilossurtidos * d.PrecioEntrega
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a 
			INNER JOIN OpeSch.opeTraMovEntsal b WITH(NOLOCK) on b.idfactura = a.idremisionEstimacion 
			INNER JOIN Vtasch.VtaTraFabricacion c WITH(NOLOCK) ON c.IdFabricacion = b.IdFabricacion

			UPDATE	T0
			SET		T0.valorEstatus	= (	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	),
					T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL THEN	SFC.ioestatus ELSE SF.ioestatus  END	),
					T0.rfcEmisor = RTRIM(LTRIM(SF.rfcEmisor)), T0.rfcCliente = RTRIM(LTRIM(SF.rfcCliente)), T0.UUID = SF.UUID, T0.csc = SF.csc
			FROM	Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl T0
			LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) ON T0.idfacturaAlfanumerico collate SQL_Latin1_General_CP1_CI_AS = SF.FolioErp
			LEFT JOIN	fesch.conn_cancelados SFC WITH(NOLOCK) ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 
			where t0.idfactura is not null

			UPDATE A SET a.NomProyecto = b.NomProyecto
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a
			INNER JOIN vtasch.vtaCatProyectoVw b ON b.claProyecto = a.claProyecto

			UPDATE a
			SET a.ImporteFlete = b.importePagarFinal,
				a.MonedaFlete = b.clamoneda,
				a.TipoCambioFlete = b.tipoCambio
			FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl a
			INNER JOIN Ingetek_SimuladorFechasPago_TabularPago b
			on b.claTipoTabular = 1 --viaje
			and b.claubicacion = a.claubicacion
			and b.idviaje = a.idViaje

		END


		INSERT INTO Ingetek_SimuladorFechasPago_Fabricaciones_tbl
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
		left join vtasch.VtaCatClienteCuentaVw b on b.claClienteCuenta = a.claCliente
		left join dbo.ArtCatArticuloVw c on c.ClaTipoInventario = 1 and c.ClaArticulo = a.ClaArticulo
		left join dbo.VtaCatFormaPagoVw d on d.claFormaPago = b.claFormaPago 
		left join dbo.VtaCatClienteUnicoCuVw e on e.claclienteUnico = b.claClienteUnico
		left join vtasch.vtaCatProyectoVw g on g.claproyecto = a.ClaProyecto
		left join dbo.tiCatUbicacion j on j.claubicacion = a.ClaUbicacion
		left join dbo.VtaCatConsignadoVw k on k.claconsignado = a.ClaConsignado


IF @VerResultSet = 2 SELECT 600, GETDATE()

	------------------------------------------------------------
	----------------------------RMA-----------------------------
	EXEC dbo.Ingetek_SimuladorFechasPago_RMA_SP_Paso4
	------------------------------------------------------------
	------------------------------------------------------------

	------------------------------------------------------------
	----------------------PROYECTOS-----------------------------
	EXEC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5
	EXEC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1 --Distribucion_ProyComercial
	------------------------------------------------------------
	------------------------------------------------------------


	------------------------------------------------------------
	--------------------------ASA-------------------------------
	EXEC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA
	------------------------------------------------------------
	------------------------------------------------------------


	IF @VerResultSet = 2
		BEGIN
			select	count(idFactura) from Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 
			select	count(idFactura) from Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		END

		IF @VerResultSet = 1
		BEGIN
			select	fechaFactura,		
					consecutivo,	idfacturaAlfanumerico,	idFactura,	csc,	claestatus,	valorEstatus,	rfcEmisor,	rfcCliente,	uuid,
					claformaPago,	NombreFormaPago,	DiasPlazoNormal,	fechavenceNormal,	diasPlazoConf,	FechaVenceConf,	kilosSurtidos,	impFactura,	ClaMoneda, 
					claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto, fechaPedidoCliente, fechaBaseFabricacion,
					FechaPedidoCliente, FechaNecesitaCliente
			 from Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 
			 ORDER BY idFactura

			 SELECT ClaClienteUnico, NombreRazonSocial, ClaClienteCuenta, NomClienteCuenta,
			 idfactura, idfacturaalfanumerico, impfactura, kilossurtidos, remisionEstimacionalfanumerico, 
			 idremisionEstimacion, fechaentsal, claproyecto, 
			 claarticulo, nomarticulo, clavearticulo, nomunidad, pesoembarcado, PrecioLista
			 FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl
		END

		DROP TABLE #ITK001Remision

		SET NOCOUNT OFF
END

/*
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ALTER COLUMN rfcCliente VARCHAR(40)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ALTER COLUMN rfcEmisor VARCHAR(40)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD fechaPedidoCliente DATETIME 
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD fechaBaseFabricacion DATETIME
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD ClaPedidoCliente VARCHAR(50)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD KgsPedidosFabricacion Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD KgsSurtidosFabricacion Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD FechaNecesitaCliente datetime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD claConsignado int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  NomConsignado varchar(250)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  FechaPromesaOriginal datetime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  FechaPromesaActual datetime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  ClaUbicacion int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  NombreUbicacion varchar(250)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  FechaPod DateTime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  idViaje int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  EsRetieneIVA int
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD  Tipo VARCHAR(50)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD ImporteFlete Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD MonedaFlete int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD TipoCambioFlete Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD ClaUbicacionOrigen Int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ALTER COLUMN NombreUbicacionOrigen VARCHAR(100)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD CantidadSurtida Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD CantidadSurtidaServicios Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD KilosSurtidosServicios Float



ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD idFabricacion INT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD ClaPedidoCliente VARCHAR(50)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD KgsPedidosFabricacion Float
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD KgsSurtidosFabricacion Float
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD csc int 
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD claestatus int
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD valorEstatus varchar(200)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD rfcEmisor varchar(140)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD rfcCliente varchar(140)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD uuid varchar(500)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD claConsignado int
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  NomConsignado varchar(250)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPromesaOriginal datetime
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPromesaActual datetime
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  ClaUbicacion int
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  NombreUbicacion varchar(250)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPod DateTime
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  ClaMoneda Int
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  fechabaseFabricacion DateTime
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  fechaNecesita DateTime
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  ImporteCalculado Float
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  EsRetieneIVA Int
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  NomProyecto VARCHAR(200)
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  CantSurtida Float
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  KgsSurtidos Float
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaPedidoCliente Datetime
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD  FechaFactura Datetime


ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD ClaPedidoCliente VARCHAR(50)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD KgsPedidosFabricacion Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD KgsSurtidosFabricacion Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD FechaNecesitaCliente datetime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD claConsignado int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  NomConsignado varchar(250)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  FechaPromesaOriginal datetime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  FechaPromesaActual datetime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  ClaUbicacion int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  NombreUbicacion varchar(250)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  FechaPod DateTime
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD idViaje int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD EsRetieneIVA int
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  Tipo VARCHAR(50)
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  PrecioExporta Float
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  PrecioVentaBase Float
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  PrecioExportaDlls Float
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  PrecioConfidencial Float
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD  PrecioUnitarioFactura Float
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD claUbicacion INT
Alter TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD NomUbicacion VARCHAR(150)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD ClaUbicacionOrigen Int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ALTER COLUMN NombreUbicacionOrigen VARCHAR(100)
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD CantidadSurtidaServicios Float
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD KilosSurtidosServicios Float

ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD ImporteFlete Float 
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD MonedaFlete int
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl ADD TipoCambioFlete Float

Alter TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD  PrecioUnitario Float
Alter TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD  PrecioConfidencial Float
Alter TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD  ClaFamilia Float
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD claMarca INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD claEstatusFabricacionEnc INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NomEstatusFabricacionEnc VARCHAR(50)
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsPesoNorma INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsAceptaFabAntes INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsAceptaParcialidad INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD DiasPlazoConfidencial INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD FechaUltimaMod DATETIME
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaMedioEmbarque INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD TipoPuntoFinEmb INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD PorcentajeIva INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsRetieneIva INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaCiudad INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaAgente INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD EsSurtirSinExcederse INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD nombrerazonsocial VARCHAR(200)
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD ClaFormaPago INT
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NombreFormaPago VARCHAR(100)
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NomProyecto  VARCHAR(200)
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD NombreUbicacion  VARCHAR(200)
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD nombreconsignado  VARCHAR(200)
ALTER TABLE Ingetek_SimuladorFechasPago_Fabricaciones_tbl ADD obsVentas  VARCHAR(500)

ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl ADD claEmpresa INT
ALTER TABLE Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl ADD claEmpresa INT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD claEmpresa INT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD claEmpresa INT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD cantSurtidaServicios FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD KgsSurtidosServicios FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl ADD PrecioEntrega FLOAT

ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD ImporteFlete Float 
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD MonedaFlete int
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD TipoCambioFlete Float
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD cantSurtida FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD cantSurtidaServicios FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl ADD KgsSurtidosServicios FLOAT

SELECt top 1000 * FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 
where importeFlete is null and idfacturaAlfanumerico not like 'QH%' and claubicacion = (325)
order by fechaFactura desc

select * from Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl where claubicacion in (323,324) order by fechaFActura

EXEC sp_rename 'NombreTabla.NombreColumnaActual', 'NuevoNombreColumna', 'COLUMN';

*/

/*



--select count(idfactura) from Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl --49937
--DROP TABLE dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl
CREATE TABLE dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl(
	fechaFactura datetime NULL,
	consecutivo int NOT NULL,
	idfacturaAlfanumerico varchar(20) NULL,
	idFactura int NULL,
	csc int NULL,
	claestatus int NULL,
	valorEstatus varchar(20) NULL,
	rfcEmisor varchar(40) NULL,
	rfcCliente varchar(40) NULL,
	uuid varchar(50) NULL,
	claformaPago bigint NULL,
	NombreFormaPago nvarchar(4000) NULL,
	DiasPlazoNormal bigint NULL,
	fechavenceNormal datetime NULL,
	diasPlazoConf bigint NULL,
	FechaVenceConf datetime NULL,
--	kilosSurtidos float NULL,
	impFactura float NULL,
	ClaMoneda bigint NULL,
	claClienteUnico bigint NULL,
	nombreRazonSocial nvarchar(4000) NULL,
	claclienteCuenta bigint NULL,
	nomclienteCuenta nvarchar(4000) NULL,
	ClaProyecto bigint NULL,
	NomProyecto nvarchar(4000) NULL,
	fechaPedidoCliente datetime NULL,
	fechaBaseFabricacion datetime NULL,
	idFabricacion	INT NULL,
	NumRenglonFabricacion INT NULL,
	ClaArticulo		INT	NULL,
	CantPedida		NUMERIC(18,4) NULL,
	CantSurtida		NUMERIC(18,4) NULL,
	KilosPedidos	NUMERIC(18,4) NULL,
	KilosSurtidos	NUMERIC(18,4) NULL,
	ClaveArticulo	VARCHAR(50) NULL,
	NomArticulo		VARCHAR(100) NULL,
	PesoTeorico		INT,
	Multiplo		INT,
	claPais int,
		ImpSubTotal	float,
		ImpDescto	float,
		ImpCargoFlete	float,
		ImpCargoFinanciero	float,
		ImpDppp	float,
		ImpSubTotal2	float,
		ImpIva	float,
		--ImpFactura	float,
		ImpTotalMn	float,
		ImpTotalDlls	float,
		TipoCambio	float, 
		TipoCambioConvenido	float,
		PctIva	float,
		InteresMoratorio	float,
		DescontarDppp	float,
		ImpBaseComision	float,
		ImpSugeComision	float,
		ImpDesctoConf	float,
		PctDesctoPpp float, 
		ImpDescuentoEspecial float
) 
GO




*/