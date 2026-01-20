-- Schema: dbo
-- Procedure: IngetekInforme_SimuladorFechasPago_SP
-- Created: 2025-01-15 17:27:03.240000
-- Modified: 2025-06-25 07:02:15.603000
-- Original Database: Ingetek_Das


CREATE PROC [dbo].[IngetekInforme_SimuladorFechasPago_SP]
AS
BEGIN

		--DEAITKNET04

		--drop table #ITK001Remision
		CREATE TABLE #ITK001Remision
		(consecutivo int identity(1,1), 
		idfacturaAlfanumerico varchar(20), idFactura int, csc int, claestatus int, 
		valorEstatus varchar(20), rfcEmisor varchar(14), rfcCliente varchar(14), uuid varchar(50))

		--select * From #ITK001Remision where idfacturaalfanumerico = 'QN12780'

		select	b.idFactura, b.IdFacturaAlfanumerico, b.claUbicacion, b.idViaje, b.idFabricacion, b.FechaFactura,
			a.claClientecuenta, a.nomClienteCuenta, b.claConsignado, d.NombreConsignado,
			KilosSurtidos, ImpFactura, ImpTotalMn, ImpTotalDlls, TipoCambio, pctIva, InteresMoratorio, DescontarDPPP, ImpDesctoConf, b.claZona, b.ClaFormaPago, 
			DiasPlazoNormal, DiasPlazoConf--, e.claClienteUnico, e.NombreRazonSocial
		Into #Origen
		from vtasch.VtaCatClienteCuentaVw a
		inner join vtasch.vtaTraFacturaVw b
		on b.claCliente = a.claClienteCuenta
		inner join dbo.tiCatUbicacion c
		on c.claubicacion = b.claUbicacion
		left join dbo.VtaCatConsignadoVw d
		on d.claConsignado = b.claConsignado
		where a.claClienteUnico = 35149
		and c.claEmpresa = 52



		insert into #ITK001Remision (idfactura, idfacturaAlfanumerico)
		SELECT distinct idfactura, idfacturaalfanumerico from #Origen

		--select * from #ITK001Remision
		update a set a.csc = b.cscCfdi
		--select *
		from #ITK001Remision a
		inner join vtasch.vtaTraFacturaVw b WITH(NOLOCK) 
		on b.idfactura = a.idfactura


		-------------------------------------------------------------------------------------------------------------

		--SRVFACELE11
		--sp_tables '%cancela%'
		--SRVFACELE11
		--USE FacturaCFDI
		----Inicio: Carga de Estatus Factura desde DEAOFINET05 a tabla fisica Cargos----

			select * into #Facturacion
			from #ITK001Remision

			UPDATE	T0
			SET		T0.valorEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL	THEN	'Cancelada'
												 WHEN	SF.ioestatus IN (1)			THEN	'Timbrada'
												 ELSE										'No Timbrada'  END	),
					T0.ClaEstatus	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL	THEN	SFC.ioestatus
												 ELSE										SF.ioestatus  END	),
					T0.rfcEmisor = SF.rfcEmisor, T0.rfcCliente = SF.rfcCliente, T0.UUID = SF.UUID
		--	SELECT *
			FROM	#Facturacion T0
			LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK)
			ON	T0.Csc = SF.csc 
			AND	T0.IdFacturaAlfanumerico  COLLATE SQL_Latin1_General_CP1_CI_AS	= SF.folioerp  COLLATE SQL_Latin1_General_CP1_CI_AS
			LEFT JOIN	Carsch.CarTraCancelacionCFDI SFC WITH(NOLOCK)   ---FESCH.conn_cancelados_VWRemote SFC WITH(NOLOCK)
			ON	T0.IdFacturaAlfanumerico  COLLATE SQL_Latin1_General_CP1_CI_AS = SFC.folioerp  COLLATE SQL_Latin1_General_CP1_CI_AS
			AND SFC.ioestatus = 3	
			AND sf.folioErp  COLLATE SQL_Latin1_General_CP1_CI_AS =sfc.folioErp	 COLLATE SQL_Latin1_General_CP1_CI_AS

			UPDATE a SET 
						a.claestatus = b.claestatus, valorEstatus = b.valorEstatus,	rfcEmisor = b.rfcEmisor,	rfcCliente =b. rfcCliente, 	uuid = b.uuid
			FROM #ITK001Remision a
			inner join #Facturacion b
			on b.idfactura = a.idfactura



			---------------------------------------------------------------------------------------------------------------------------


			--DEAOFINET04
		--BEGIN TRAN
			SELECT * into #Facturacion2 FROM #ITK001Remision WITH(NOLOCK)
			--drop table #Facturacion2
			--drop table #FactEmbCanceladas, #RefacturasEmbarquePaso, #RefacturasEmbarqueFinal
	
			--Facturas de Embarque Canceladas (GENERACION TABLA PIVOTE)
			--drop table #FactEmbCanceladas
			SELECT	DISTINCT --tOP 100 
					idfactura				= T0.idfactura,
					idfacturaAlfanumerico	= T0.idfacturaAlfanumerico,
					ValorEstatus			= T0.ValorEstatus
			INTO	#FactEmbCanceladas
			FROM	#Facturacion2 T0 WITH(NOLOCK)
			WHERE	T0.ValorEstatus IN ('Cancelada', 'No Timbrada')
			and idfactura is not null


			--Proceso de Carga de Refacturas de Facturas de Embarque
			DECLARE
			@nConsecutivo			INT,
			@nConsecutivoAnterior	INT,
			@nConsecutivoMaximo		INT

			CREATE TABLE 	#RefacturasEmbarquePaso
							( 
								--Información Factura Original
								IdCargoFE				INT, 
								ClaveCargoFE			VARCHAR(40), 
								EstatusFactura			VARCHAR(40),
								--Información Refactura
								NOrden					INT, 
								GrupoProforma			INT, 
								IdProforma				INT, 
								IdentificadorRefactura	INT,
								Refactura				VARCHAR(40),
								--Información Refactura Sustituye
								IdReferencia			INT,
								TipoRefactura			VARCHAR(40)
							)

			CREATE TABLE 	#RefacturasEmbarqueFinal
							( 
								--Información Factura Original
								IdCargoFE				INT, 
								ClaveCargoFE			VARCHAR(40), 
								EstatusFacturaOrigen	VARCHAR(40),
								--Información Refactura
								NOrden					INT, 
								GrupoProforma			INT, 
								IdProforma				INT, 
								IdentificadorRefactura	INT,
								Refactura				VARCHAR(40),
								--Información Refactura Sustituye
								IdReferencia			INT,
								EstatusFactura			VARCHAR(40),
								TipoRefactura			VARCHAR(40)
							)
	
			--Se inicializa siempre a 1 indicando la Primer Carga de Refacturas
			SELECT	@nConsecutivo	= 1
	
			WHILE	ISNULL(@nConsecutivo, 0) != 0
			BEGIN
		
				--Carga Inicial (@nConsecutivo = 1)
				IF	(ISNULL(@nConsecutivo, 0) = 1)
				BEGIN
					INSERT	INTO #RefacturasEmbarquePaso (IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, IdentificadorRefactura, Refactura, IdReferencia, TipoRefactura)
					SELECT	DISTINCT
							IdCargoFE				= T0.idfactura, 
							ClaveCargoFE			= T0.idfacturaAlfanumerico, 
							EstatusFactura			= T0.ValorEstatus,
							NOrden					= @nConsecutivo, 
							GrupoProforma			= T3.IdGrupoProforma,
							IdProforma				= T2.IdProforma,
							IdentificadorRefactura	= T4.IdFactura,
							Refactura				= T4.IdFacturaAlfanumerico,
							IdReferencia			= T1.IdReferencia,
							TipoRefactura			= 'Factura Ligada'
					--select *
					FROM	#FactEmbCanceladas T0
					INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK)
						ON	T0.idfactura	= T1.IdReferencia
					INNER JOIN	VTASch.VtaTraProforma T2 (NOLOCK)
						ON	T1.IdGrupoProforma	= T2.IdGrupoProforma
						AND	T1.IdProforma		= T2.IdProforma
					INNER JOIN	VTASch.VtaTraGrupoProforma T3 (NOLOCK)
						ON	T1.IdGrupoProforma	= T3.IdGrupoProforma
						AND	T3.ClaTipoGrupoProforma = 1  
					INNER JOIN	VtaSch.VtaTraFacturaVw T4 (NOLOCK)
						ON	T2.IdFacturaNueva	= T4.IdFactura


					INSERT	INTO #RefacturasEmbarquePaso (IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, IdentificadorRefactura, Refactura, IdReferencia, TipoRefactura)
					SELECT	DISTINCT
							IdCargoFE				= T0.idfactura, 
							ClaveCargoFE			= T0.idfacturaAlfanumerico, 					
							EstatusFactura			= T0.ValorEstatus,
							NOrden					= @nConsecutivo, 
							GrupoProforma			= T2.IdGrupoProforma,
							IdProforma				= T3.IdProforma,
							IdentificadorRefactura	= T5.IdFactura,
							Refactura				= T5.IdFacturaAlfanumerico,
							IdReferencia			= T1.IdReferencia,
							TipoRefactura			= 'Factura Sin Ligar'
					--select *
					FROM	#FactEmbCanceladas T0
					INNER JOIN	VTASch.VtaTraGrupoProformaDet T1 (NOLOCK)
						ON	T0.idfactura	= T1.IdReferencia
					INNER JOIN	VTASch.VtaTraGrupoProforma T2 (NOLOCK)
						ON	T1.IdGrupoProforma	= T2.IdGrupoProforma
						AND	T2.ClaTipoGrupoProforma = 1  
					LEFT JOIN	VTASch.VtaTraProforma T3 (NOLOCK)
						ON	T2.IdGrupoProforma	= T3.IdGrupoProforma
					LEFT JOIN	VTASch.VtaTraProformaDet T4 (NOLOCK)
						ON	T2.IdGrupoProforma	= T4.IdGrupoProforma
						AND	T3.IdProforma		= T4.IdProforma
						AND	T4.IdReferencia		= T0.idfactura
					INNER JOIN	VtaSch.VtaTraFacturaVw T5 (NOLOCK)
						ON	T3.IdFacturaNueva	= T5.IdFactura
					WHERE	T4.IdReferencia IS NULL	
					AND		T0.idfactura NOT IN (	SELECT	DISTINCT
																		IdReferencia
																FROM	#RefacturasEmbarquePaso RE
																WHERE	NOrden = @nConsecutivo
															)

					--SELECT	'#RefacturasEmbarquePaso', @nConsecutivo nConsecutivo, * FROM #RefacturasEmbarquePaso

					INSERT	INTO #RefacturasEmbarqueFinal (IdCargoFE, ClaveCargoFE, EstatusFacturaOrigen, NOrden, GrupoProforma, IdProforma, IdentificadorRefactura, Refactura, IdReferencia, TipoRefactura)
					SELECT	DISTINCT
							T0.IdCargoFE,
							T0.ClaveCargoFE,
							T0.EstatusFactura,
							T0.NOrden,
							T0.GrupoProforma,
							T0.IdProforma,
							T0.IdentificadorRefactura,
							T0.Refactura,
							T0.IdReferencia,
							T0.TipoRefactura
					FROM	#RefacturasEmbarquePaso	T0

					--SELECT	'#RefacturasEmbarqueFinal', @nConsecutivo nConsecutivo, * FROM #RefacturasEmbarqueFinal
				END

				--Carga Posterior (@nConsecutivo = n)
				IF	(ISNULL(@nConsecutivo, 0) >= 2)
				BEGIN
					INSERT	INTO #RefacturasEmbarquePaso (IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, IdentificadorRefactura, Refactura, IdReferencia, TipoRefactura)
					SELECT	DISTINCT
							IdCargoFE				= T0.IdCargoFE, 
							ClaveCargoFE			= T0.ClaveCargoFE, 
							EstatusFactura			= T0.EstatusFacturaOrigen,
							NOrden					= @nConsecutivo, 
							GrupoProforma			= T3.IdGrupoProforma,
							IdProforma				= T2.IdProforma,
							IdentificadorRefactura	= T4.IdFactura,
							Refactura				= T4.IdFacturaAlfanumerico,
							IdReferencia			= T1.IdReferencia,
							TipoRefactura			= 'Factura Ligada'
					FROM	#RefacturasEmbarqueFinal T0
					INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK)
						ON	T0.IdentificadorRefactura	= T1.IdReferencia
					INNER JOIN	VTASch.VtaTraProforma T2 (NOLOCK)
						ON	T1.IdGrupoProforma	= T2.IdGrupoProforma
						AND	T1.IdProforma		= T2.IdProforma
					INNER JOIN	VTASch.VtaTraGrupoProforma T3 (NOLOCK)
						ON	T1.IdGrupoProforma	= T3.IdGrupoProforma
						AND	T3.ClaTipoGrupoProforma = 1  
					INNER JOIN	VtaSch.VtaTraFacturaVw T4 (NOLOCK)
						ON	T2.IdFacturaNueva	= T4.IdFactura
					WHERE	T0.NOrden = @nConsecutivoAnterior

					INSERT	INTO #RefacturasEmbarquePaso (IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, IdentificadorRefactura, Refactura, IdReferencia, TipoRefactura)
					SELECT	DISTINCT
							IdCargoFE				= T0.IdCargoFE, 
							ClaveCargoFE			= T0.ClaveCargoFE, 
							EstatusFactura			= T0.EstatusFacturaOrigen,
							NOrden					= @nConsecutivo, 
							GrupoProforma			= T2.IdGrupoProforma,
							IdProforma				= T3.IdProforma,
							IdentificadorRefactura	= T5.IdFactura,
							Refactura				= T5.IdFacturaAlfanumerico,
							IdReferencia			= T1.IdReferencia,
							TipoRefactura			= 'Factura Sin Ligar'
					FROM	#RefacturasEmbarqueFinal T0
					INNER JOIN	VTASch.VtaTraGrupoProformaDet T1 (NOLOCK)
						ON	T0.IdentificadorRefactura	= T1.IdReferencia
					INNER JOIN	VTASch.VtaTraGrupoProforma T2 (NOLOCK)
						ON	T1.IdGrupoProforma	= T2.IdGrupoProforma
						AND	T2.ClaTipoGrupoProforma = 1  
					LEFT JOIN	VTASch.VtaTraProforma T3 (NOLOCK)
						ON	T2.IdGrupoProforma	= T3.IdGrupoProforma
					LEFT JOIN	VTASch.VtaTraProformaDet T4 (NOLOCK)
						ON	T2.IdGrupoProforma	= T4.IdGrupoProforma
						AND	T3.IdProforma		= T4.IdProforma
						AND	T4.IdReferencia		= T0.IdentificadorRefactura
					INNER JOIN	VtaSch.VtaTraFacturaVw T5 (NOLOCK)
						ON	T3.IdFacturaNueva	= T5.IdFactura
					WHERE	T0.NOrden = @nConsecutivoAnterior
					AND		T4.IdReferencia IS NULL	
					AND		T0.IdentificadorRefactura NOT IN (	SELECT	DISTINCT
																		IdReferencia
																FROM	#RefacturasEmbarquePaso RE
																WHERE	NOrden = @nConsecutivo
															 )

					--SELECT	'#RefacturasEmbarquePaso', @nConsecutivo nConsecutivo, * FROM #RefacturasEmbarquePaso

					INSERT	INTO #RefacturasEmbarqueFinal (IdCargoFE, ClaveCargoFE, EstatusFacturaOrigen, NOrden, GrupoProforma, IdProforma, IdentificadorRefactura, Refactura, IdReferencia, TipoRefactura)
					SELECT	DISTINCT
							T0.IdCargoFE,
							T0.ClaveCargoFE,
							T0.EstatusFactura,
							T0.NOrden,
							T0.GrupoProforma,
							T0.IdProforma,
							T0.IdentificadorRefactura,
							T0.Refactura,
							T0.IdReferencia,
							T0.TipoRefactura
					FROM	#RefacturasEmbarquePaso	T0

					--SELECT	'#RefacturasEmbarqueFinal', @nConsecutivo nConsecutivo, * FROM #RefacturasEmbarqueFinal
				END

				--Validación de siguiente Carga (@nConsecutivo = @nConsecutivo + 1)
				IF	EXISTS(	SELECT	1
							FROM	#RefacturasEmbarquePaso
							WHERE	NOrden = @nConsecutivo)
				BEGIN
					SELECT	@nConsecutivoAnterior	= @nConsecutivo
					SELECT	@nConsecutivo			= @nConsecutivo + 1

					DELETE
					FROM	#RefacturasEmbarquePaso
				END

				ELSE
				BEGIN
					SELECT	@nConsecutivoMaximo		= @nConsecutivoAnterior
					SELECT	@nConsecutivo			= NULL

					DELETE
					FROM	#RefacturasEmbarquePaso
				END
			END --while


			--insert into deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas
			SELECT	*	FROM	#RefacturasEmbarqueFinal
			--qp1270

		------------------------------------------------------------------------------------------------------------

		----Inicio: Carga de Estatus Factura desde SRVFACELE11 a tabla fisica Cargos----
		--USE FACTURACFDI
		--GO

			--drop table #EstatusFacturas
			--select * from #EstatusFacturas
			select Refactura,EstatusFactura into #EstatusFacturas
			from #RefacturasEmbarqueFinal --DEAITKNET04.Operacion.dbo.ITKReporteRefacturacionVentas

			UPDATE	T0
			SET		T0.EstatusFactura	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL	THEN	'Cancelada'
												 WHEN	SF.ioestatus IN (1)			THEN	'Timbrada'
												 ELSE										'No Timbrada'  END	)
			FROM	#EstatusFacturas T0
			LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) on T0.Refactura COLLATE SQL_Latin1_General_CP1_CI_AS	= SF.folioerp COLLATE SQL_Latin1_General_CP1_CI_AS
			left JOIN	Carsch.CarTraCancelacionCFDI SFC WITH(NOLOCK) ON	T0.Refactura COLLATE SQL_Latin1_General_CP1_CI_AS= SFC.folioerp COLLATE SQL_Latin1_General_CP1_CI_AS AND SFC.ioestatus = 3	

			--SELECT	* 	FROM	#EstatusFacturas

			UPDATE a SET 
			EstatusFactura = b.EstatusFactura
			FROM #RefacturasEmbarqueFinal a --DEAITKNET04.Operacion.dbo.ITKReporteRefacturacionVentas a
			inner join #EstatusFacturas b 	on b.Refactura = a.Refactura

	
			---------------------------------------------------------------------------------------------------------------------------
			------------------------------------------------------------------------------------------------------------------------------

			--DEAOFINET04
		--BEGIN TRAN

			--DROP TABLE #EstudioRefacturasDirectas, #EstudioRefacturasDirectasDetalle, #VtaTraProforma, #VtaTraProformaDet, #VtaRelFacturaProformaDet

			--select * from #EstudioRefacturasDirectas
			--Carga de Refacturas Ligadas de Forma Directa a Factura
			--drop table #EstudioRefacturasDirectas
			SELECT
					--Información Factura Original
					IdCargoFE				=	T0.IdCargoFE, 
					ClaveCargoFE			=	T0.ClaveCargoFE, 
					EstatusFacturaOrigen	=	T0.EstatusFacturaOrigen,
					--Información Refactura
					NOrden					=	T0.NOrden, 
					GrupoProforma			=	T0.GrupoProforma, 
					IdProforma				=	T0.IdProforma, 
					IdentificadorRefactura	=	T0.IdentificadorRefactura,
					Refactura				=	T0.Refactura,
					--Información Refactura Sustituye
					IdReferencia			=	T0.IdReferencia,
					EstatusFactura			=	T0.EstatusFactura,
					TipoRefactura			=	T0.TipoRefactura
			INTO	#EstudioRefacturasDirectas
			FROM	#RefacturasEmbarqueFinal T0 --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas T0 WITH(NOLOCK)
			WHERE	T0.TipoRefactura = 'Factura Ligada'
			--and idCargoFe = 1036000001
			ORDER BY
					T0.NOrden DESC, T0.IdentificadorRefactura DESC

			
				--select * from #VtaTraProforma
				--drop table #VtaTraProforma
				SELECT distinct T7.* INTO #VtaTraProforma
				FROM #EstudioRefacturasDirectas T0
				INNER JOIN	VtaSch.VtaTraProforma T7 WITH(NOLOCK) 
					ON	T0.GrupoProforma	= T7.IdGrupoProforma
					AND	T0.IdProforma		= T7.IdProforma

				--select * from #VtaTraProformaDet
				--drop table #VtaTraProformaDet
				SELECT distinct T8.* INTO #VtaTraProformaDet
				FROM #EstudioRefacturasDirectas T0
				INNER JOIN	VtaSch.VtaTraProformaDet T8 WITH(NOLOCK)
					ON	T0.GrupoProforma	= T8.IdGrupoProforma
					AND	T0.IdProforma		= T8.IdProforma

				--drop table #VtaRelFacturaProformaDet
				SELECT distinct T9.* INTO #VtaRelFacturaProformaDet
				FROM #EstudioRefacturasDirectas T0
				INNER JOIN	VtaSch.VtaRelFacturaProformaDet T9 WITH(NOLOCK)
					ON	T0.IdProforma		= T9.IdProforma



			--SELECT	* FROM	#EstudioRefacturasDirectas

			---INICIA PROCESO CALCULO DETALLE DE REFACTURACIONES

			--select * from #EstudioRefacturasDirectasDetalle where ClaveCargoFe = 'QP1'
			--drop table #EstudioRefacturasDirectasDetalle
			CREATE TABLE #EstudioRefacturasDirectasDetalle
				(
					--Información Factura Original
					IdCargoFE					INT, 
					ClaveCargoFE				VARCHAR(40), 
					ClaArticuloFE				INT, 
					KilosSurtidosFE				NUMERIC(22,6),
					--Información Refactura
					NOrden						INT, 
					IdentificadorRefactura		INT,
					Refactura					VARCHAR(40),
					KilosSurtidosRF				NUMERIC(22,6),
					--Información Proforma
					GrupoProforma				INT, 
					IdProforma					INT, 
					NoRenglonRefOrigen			INT,			
					NoRenglonRefDestino			INT,
					KilosSurtidosPF				NUMERIC(22,6),
					--Información Refactura Sustituye
					IdReferencia				INT,
					KilosSurtidosRef			NUMERIC(22,6),
					--Equivalencia de Porcentaje de Presencia de Factura de Embarque en Refactura
					PorcentajeSurtidoPFvsRF		NUMERIC(22,6),
					PorcentajeSurtidoRefAnt		NUMERIC(22,6),
					PorcentajeSurtidoPresencia	NUMERIC(22,6),
					--Equivalencia de Porcentaje de Particion de Factura de Embarque en Refactura
					PorcentajeSurtidoPartPF		NUMERIC(22,6),
					PorcentajeSurtidoPartFE		NUMERIC(22,6)
				)

				--DECLARE
				--@nConsecutivo			INT,
				--@nConsecutivoMaximo		INT

			--Proceso de Llenado de Tabla Detalle: Se inicializa siempre a 1 indicando la Primer Carga de Registros de Detalle de Refacturas
			SELECT	@nConsecutivo	= 1, @nConsecutivoMaximo = 1

			SELECT	@nConsecutivoMaximo	= MAX(T0.NOrden)
			FROM	#EstudioRefacturasDirectas T0


			WHILE	ISNULL(@nConsecutivo, (ISNULL(@nConsecutivoMaximo, 1) + 1)) <= ISNULL(@nConsecutivoMaximo, 1)
			BEGIN	
				--Carga Inicial (@nConsecutivo = 1)
				IF	(ISNULL(@nConsecutivo, 0) = 1)
				BEGIN
					--Carga de Primer Nivel de Refacturas (Seperación debido al nivel de relacion que se requiere y aplica solo al primer nivel buscando no generar producto cartesiano)
					INSERT	INTO #EstudioRefacturasDirectasDetalle 
					SELECT	distinct--Información Factura Original
							IdCargoFE					= T0.IdCargoFE, 
							ClaveCargoFE				= T0.ClaveCargoFE, 
							ClaArticuloFE				= T2.ClaArticulo, 
							KilosSurtidosFE				= T2.KilosSurtidos,
							--Información Refactura
							NOrden						= T0.NOrden, 
							IdentificadorRefactura		= T0.IdentificadorRefactura,
							Refactura					= T0.Refactura,
							KilosSurtidosRF				= T4.KilosSurtidos,
							--Proforma
							GrupoProforma				= T0.GrupoProforma, 
							IdProforma					= T0.IdProforma,  
							NoRenglonRefOrigen			= T8.IdRenglonRef,			
							NoRenglonRefDestino			= T9.IdRenglonFactura,	
							KilosSurtidosPF				= T8.KilosSurtidos,
							--Información Refactura Sustituye
							IdReferencia				= T0.IdReferencia,
							KilosSurtidosRef			= T6.KilosSurtidos,
							--Equivalencia de Porcentaje de Presencia de Factura de Embarque en Refactura
							PorcentajeSurtidoPFvsRF		= (	CASE
																WHEN	ISNULL(T4.KilosSurtidos, 0.00) > 0
																THEN	ISNULL(T8.KilosSurtidos, 0.00) / ISNULL(T4.KilosSurtidos, 0.00)
																WHEN	ISNULL(T10.PesoTeoricoKgs, 0.00) > 0 AND ISNULL(T4.CantidadSurtida, 0.00) > 0
																THEN	ISNULL(T8.KilosSurtidos, 0.00) / ISNULL((T4.CantidadSurtida * T10.PesoTeoricoKgs), 0.00)
																ELSE	0 
															END	),
							PorcentajeSurtidoRefAnt		= 1,
							PorcentajeSurtidoPresencia	= NULL,
							--Equivalencia de Porcentaje de Particion de Factura de Embarque en Refactura
							PorcentajeSurtidoPartPF		= NULL,
							PorcentajeSurtidoPartFE		= (	CASE
																WHEN	ISNULL(T2.KilosSurtidos, 0.00) > 0
																THEN	ISNULL(T8.KilosSurtidos, 0.00) / ISNULL(T2.KilosSurtidos, 0.00)
																WHEN	ISNULL(T10.PesoTeoricoKgs, 0.00) > 0 AND ISNULL(T2.CantidadSurtida, 0.00) > 0
																THEN	ISNULL(T8.KilosSurtidos, 0.00) / ISNULL((T2.CantidadSurtida * T10.PesoTeoricoKgs), 0.00)
																ELSE	0 
															END	)
					--select *
					FROM	#EstudioRefacturasDirectas T0  -- select * from #EstudioRefacturasDirectas
					INNER JOIN	VtaSch.vtaTraFacturaVw T1 WITH(NOLOCK)
						ON	T0.IdCargoFE	= T1.IdFactura
					INNER JOIN	VtaSch.VtaTraFacturaDetVw T2 WITH(NOLOCK)
						ON	T0.IdCargoFE	= T2.IdFactura
					INNER JOIN	VtaSch.vtaTraFacturaVw T3 WITH(NOLOCK)
						ON	T0.IdentificadorRefactura	= T3.IdFactura
					INNER JOIN	VtaSch.VtaTraFacturaDetVw T4 WITH(NOLOCK)
						ON	T0.IdentificadorRefactura	= T4.IdFactura
						AND	T2.ClaArticulo				= T4.ClaArticulo
					INNER JOIN	VtaSch.vtaTraFacturaVw T5 WITH(NOLOCK)
						ON	T0.IdReferencia	= T5.IdFactura
					INNER JOIN	VtaSch.VtaTraFacturaDetVw T6 WITH(NOLOCK)
						ON	T0.IdReferencia	= T6.IdFactura
						AND	T2.ClaArticulo	= T6.ClaArticulo
					INNER JOIN	#VtaTraProforma T7 WITH(NOLOCK) --select * from #VtaTraProforma where idGrupoProforma = 498219 and idGrupoProforma = 498219
						ON	T0.GrupoProforma	= T7.IdGrupoProforma
						AND	T0.IdProforma		= T7.IdProforma
					INNER JOIN	#VtaTraProformaDet T8 WITH(NOLOCK)
						ON	T0.GrupoProforma	= T8.IdGrupoProforma
						AND	T0.IdProforma		= T8.IdProforma
						AND	T0.IdReferencia		= T8.IdReferencia
						AND	T2.ClaArticulo		= T8.ClaArticulo
						AND	T6.NumRenglon		= T8.IdRenglonRef
						AND	T2.NumRenglon		= T8.IdRenglonRef
					INNER JOIN	#VtaRelFacturaProformaDet T9 WITH(NOLOCK)
						ON	T8.IdProforma		= T9.IdProforma
						AND	T8.IdRenglon		= T9.IdRenglon
						AND	T4.IdFactura		= T9.IdFactura
						AND	T4.NumRenglon		= T9.IdRenglonFactura
					LEFT JOIN	dbo.ArtCatArticuloVw T10
						ON	T10.ClaTipoInventario	= 1
						AND	T2.ClaArticulo			= T10.ClaArticulo
					WHERE	T0.NOrden				= @nConsecutivo
				END

				--Carga Posterior (@nConsecutivo = n)
				IF	(ISNULL(@nConsecutivo, 0) >= 2)
				BEGIN
					--Carga de N Nivel de Refacturas (Seperación debido al nivel de relacion que se requiere y aplica solo al primer nivel buscando no generar producto cartesiano)
					INSERT	INTO #EstudioRefacturasDirectasDetalle 
					SELECT	--Información Factura Original
							IdCargoFE					= T0.IdCargoFE, 
							ClaveCargoFE				= T0.ClaveCargoFE, 
							ClaArticuloFE				= T2.ClaArticulo, 
							KilosSurtidosFE				= T2.KilosSurtidos,
							--Información Refactura
							NOrden						= T0.NOrden, 
							IdentificadorRefactura		= T0.IdentificadorRefactura,
							Refactura					= T0.Refactura,
							KilosSurtidosRF				= T4.KilosSurtidos,
							--Proforma
							GrupoProforma				= T0.GrupoProforma, 
							IdProforma					= T0.IdProforma,  
							NoRenglonRefOrigen			= T8.IdRenglonRef,			
							NoRenglonRefDestino			= T9.IdRenglonFactura,	
							KilosSurtidosPF				= T8.KilosSurtidos,
							--Información Refactura Sustituye
							IdReferencia				= T0.IdReferencia,
							KilosSurtidosRef			= T6.KilosSurtidos,
							--Equivalencia de Porcentaje de Presencia de Factura de Embarque en Refactura
							PorcentajeSurtidoPFvsRF		= (	CASE
																WHEN	ISNULL(T4.KilosSurtidos, 0.00) > 0
																THEN	ISNULL(T8.KilosSurtidos, 0.00) / ISNULL(T4.KilosSurtidos, 0.00)
																WHEN	ISNULL(T11.PesoTeoricoKgs, 0.00) > 0 AND ISNULL(T4.CantidadSurtida, 0.00) > 0
																THEN	ISNULL(T8.KilosSurtidos, 0.00) / ISNULL((T4.CantidadSurtida * T11.PesoTeoricoKgs), 0.00)
																ELSE	0 
															END	),
							PorcentajeSurtidoRefAnt		= NULL,
							PorcentajeSurtidoPresencia	= NULL,
							--Equivalencia de Porcentaje de Particion de Factura de Embarque en Refactura
							PorcentajeSurtidoPartPF		= NULL,
							PorcentajeSurtidoPartFE		= NULL
					FROM	#EstudioRefacturasDirectas T0
					INNER JOIN	VtaSch.vtaTraFacturaVw T1 WITH(NOLOCK)
						ON	T0.IdCargoFE	= T1.IdFactura
					INNER JOIN	VtaSch.VtaTraFacturaDetVw T2 WITH(NOLOCK)
						ON	T0.IdCargoFE	= T2.IdFactura
					INNER JOIN	VtaSch.vtaTraFacturaVw T3 WITH(NOLOCK)
						ON	T0.IdentificadorRefactura	= T3.IdFactura
					INNER JOIN	VtaSch.VtaTraFacturaDetVw T4 WITH(NOLOCK)
						ON	T0.IdentificadorRefactura	= T4.IdFactura
						AND	T2.ClaArticulo				= T4.ClaArticulo
					INNER JOIN	VtaSch.vtaTraFacturaVw T5 WITH(NOLOCK)
						ON	T0.IdReferencia	= T5.IdFactura
					INNER JOIN	VtaSch.VtaTraFacturaDetVw T6 WITH(NOLOCK)
						ON	T0.IdReferencia	= T6.IdFactura
						AND	T2.ClaArticulo	= T6.ClaArticulo
					INNER JOIN	#VtaTraProforma T7 WITH(NOLOCK)
						ON	T0.GrupoProforma	= T7.IdGrupoProforma
						AND	T0.IdProforma		= T7.IdProforma
					INNER JOIN	#VtaTraProformaDet T8 WITH(NOLOCK)
						ON	T0.GrupoProforma	= T8.IdGrupoProforma
						AND	T0.IdProforma		= T8.IdProforma
						AND	T6.IdFactura		= T8.IdReferencia
						AND	T6.ClaArticulo		= T8.ClaArticulo
						AND	T6.NumRenglon		= T8.IdRenglonRef
					INNER JOIN	#VtaRelFacturaProformaDet T9 WITH(NOLOCK)
						ON	T8.IdProforma		= T9.IdProforma
						AND	T8.IdRenglon		= T9.IdRenglon
						AND	T4.IdFactura		= T9.IdFactura
						AND	T4.NumRenglon		= T9.IdRenglonFactura
					INNER JOIN	#EstudioRefacturasDirectasDetalle T10
						ON	T0.IdCargoFE		= T10.IdCargoFE
						AND	T0.IdReferencia		= T10.IdentificadorRefactura
						AND	T2.ClaArticulo		= T10.ClaArticuloFE
						AND	T8.IdRenglonRef		= T10.NoRenglonRefDestino
					LEFT JOIN	dbo.ArtCatArticuloVw T11
						ON	T11.ClaTipoInventario	= 1
						AND	T2.ClaArticulo			= T11.ClaArticulo
					WHERE	T0.NOrden				= @nConsecutivo
				END

				SELECT	@nConsecutivo	= @nConsecutivo + 1
			END
			--Proceso de Llenado de Tabla Detalle: Se inicializa siempre a 1 indicando la Primer Carga de Registros de Detalle de Refacturas

			--SELECT	*	FROM	#EstudioRefacturasDirectasDetalle	ORDER BY	IdCargoFE DESC, NOrden DESC, IdentificadorRefactura DESC, ClaArticuloFE DESC

			--DECLARE
			--@nConsecutivo			INT,
			--@nConsecutivoMaximo		INT

			SELECT	@nConsecutivo 		= NULL,
					@nConsecutivoMaximo	= NULL

			--Proceso de Prorrateo de Tabla Detalle: Se inicializa siempre a 1 indicando la Primer Carga de Prorrateo de Detalle de Refacturas
			SELECT	@nConsecutivo	= 1

			SELECT	@nConsecutivoMaximo	= MAX(T0.NOrden)
			FROM	#EstudioRefacturasDirectas T0

			WHILE	ISNULL(@nConsecutivo, (ISNULL(@nConsecutivoMaximo, 1) + 1)) <= ISNULL(@nConsecutivoMaximo, 1)
			BEGIN		
				--Carga Inicial (@nConsecutivo = 1)
				IF	(ISNULL(@nConsecutivo, 0) = 1)
				BEGIN
					--Actualización de Porcentajes de Equivalencia de Presencia de Factura de Embarque en Refactura
					UPDATE	T0
					SET		T0.PorcentajeSurtidoPresencia	= (T0.PorcentajeSurtidoPFvsRF * T0.PorcentajeSurtidoRefAnt)
					FROM	#EstudioRefacturasDirectasDetalle T0
					WHERE	T0.NOrden = @nConsecutivo

					UPDATE	T0
					SET		T0.PorcentajeSurtidoRefAnt	= T1.PorcentajeSurtidoPresencia
					FROM	#EstudioRefacturasDirectasDetalle T0
					INNER JOIN	#EstudioRefacturasDirectasDetalle T1
						ON	T0.IdCargoFE		= T1.IdCargoFE
						AND	T0.ClaArticuloFE	= T1.ClaArticuloFE
						AND	T0.IdReferencia		= T1.IdentificadorRefactura
					WHERE	T0.NOrden = @nConsecutivo + 1
					AND		T1.NOrden = @nConsecutivo

					--SELECT	*
					--FROM	#EstudioRefacturasDirectasDetalle
					--ORDER BY
					--		IdCargoFE DESC, NOrden DESC, IdentificadorRefactura DESC, ClaArticuloFE DESC
				END

				--Carga Posterior (@nConsecutivo = n)
				IF	(ISNULL(@nConsecutivo, 0) >= 2)
				BEGIN
					--Actualización de Porcentajes de Equivalencia de Presencia de Factura de Embarque en Refactura
					UPDATE	T0
					SET		T0.PorcentajeSurtidoPresencia	= (T0.PorcentajeSurtidoPFvsRF * T0.PorcentajeSurtidoRefAnt)
					FROM	#EstudioRefacturasDirectasDetalle T0
					WHERE	T0.NOrden = @nConsecutivo

					UPDATE	T0
					SET		T0.PorcentajeSurtidoRefAnt	= T1.PorcentajeSurtidoPresencia
					FROM	#EstudioRefacturasDirectasDetalle T0
					INNER JOIN	#EstudioRefacturasDirectasDetalle T1
						ON	T0.IdCargoFE		= T1.IdCargoFE
						AND	T0.ClaArticuloFE	= T1.ClaArticuloFE
						AND	T0.IdReferencia		= T1.IdentificadorRefactura
					WHERE	T0.NOrden = @nConsecutivo + 1
					AND		T1.NOrden = @nConsecutivo

					--Actualización de Porcentajes de Equivalencia de Presencia de Factura de Embarque en Refactura
					UPDATE	T0
					SET		T0.PorcentajeSurtidoPartPF	= (	CASE
																WHEN	ISNULL(T0.KilosSurtidosRef, 0.00) > 0
																THEN	ISNULL(T0.KilosSurtidosPF, 0.00) / ISNULL(T0.KilosSurtidosRef, 0.00)
																ELSE	0 
															END	)
					FROM	#EstudioRefacturasDirectasDetalle T0
					WHERE	T0.NOrden = @nConsecutivo

					UPDATE	T0
					SET		T0.PorcentajeSurtidoPartFE	= (T0.PorcentajeSurtidoPartPF * T1.PorcentajeSurtidoPartFE)
					FROM	#EstudioRefacturasDirectasDetalle T0
					INNER JOIN	#EstudioRefacturasDirectasDetalle T1
						ON	T0.IdCargoFE		= T1.IdCargoFE
						AND	T0.ClaArticuloFE	= T1.ClaArticuloFE
						AND	T0.IdReferencia		= T1.IdentificadorRefactura
					WHERE	T0.NOrden = @nConsecutivo 
					AND		T1.NOrden = @nConsecutivo - 1

					--SELECT	*
					--FROM	#EstudioRefacturasDirectasDetalle
					--ORDER BY
					--		IdentificadorRefactura DESC, NOrden DESC, ClaArticuloFE DESC, IdCargoFE DESC
				END

				SELECT	@nConsecutivo	= @nConsecutivo + 1
			END	
			--Proceso de Prorrateo de Tabla Detalle: Se inicializa siempre a 1 indicando la Primer Carga de Prorrateo de Detalle de Refacturas


			--SELECT	* 
			DELETE	T0
			FROM	#RefacturasEmbarqueFinal T0 --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas T0 WITH(NOLOCK)
			LEFT JOIN	(	SELECT	Det.IdCargoFE,
									Det.IdProforma,
									Det.IdentificadorRefactura,
									Det.IdReferencia
							FROM	#EstudioRefacturasDirectasDetalle Det WITH(NOLOCK)) T1 
				ON	T0.IdCargoFE				= T1.IdCargoFE
				AND	T0.IdProforma				= T1.IdProforma
				AND	T0.IdentificadorRefactura	= T1.IdentificadorRefactura
				AND	T0.IdReferencia				= T1.IdReferencia
			WHERE	T1.IdCargoFE IS NULL
			AND		T0.IdCargoFE NOT IN (	SELECT	DISTINCT
													IdCargoFE
											FROM	#RefacturasEmbarqueFinal --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas
											WHERE	TipoRefactura = 'Factura Sin Ligar'	)



 							
			SELECT  b.IdCargoFE,		b.ClaveCargoFE,	a.EstatusFacturaOrigen, b.ClaArticuloFE,		b.KilosSurtidosFE,	b.NOrden,			
					b.IdentificadorRefactura,	b.Refactura, a.EstatusFactura,	b.KilosSurtidosRF,	
					b.GrupoProforma,	b.IdProforma,		b.NoRenglonRefOrigen,	b.NoRenglonRefDestino,b.KilosSurtidosPF,	b.IdReferencia,	b.KilosSurtidosRef,	
					b.PorcentajeSurtidoPFvsRF,	b.PorcentajeSurtidoRefAnt,	b.PorcentajeSurtidoPresencia,	b.PorcentajeSurtidoPartPF,	b.PorcentajeSurtidoPartFE
			into #Refacturaciones
		 FROM #RefacturasEmbarqueFinal a --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas a
			inner join #EstudioRefacturasDirectasDetalle b
			ON b.idCargoFe = a.IdCargoFe
			AND b.claveCargoFe = a.claveCargoFe
			AND b.identificadorRefactura = a.identificadorRefactura
			AND b.refactura = a.refactura
			and b.grupoProforma = a.grupoProforma
			and b.idProforma = a.idProforma
			and b.idReferencia = a.idReferencia

			--insert into deaitknet04.operacion.dbo.Auditoria_Refacturaciones_ITK
			SELECT * FROM #Refacturaciones
			--tempdb.dbo.sp_help #Refacturaciones

			-----------------------------------------------------------------------------------------------------------------
			-----------------------------------------------------------------------------------------------------------------
			-----------------------------------------------------------------------------------------------------------------


			--PaSO EN DEAINDNET02 (tiene visibilidad con cartera)
		--USE Servicios
		--GO

		--drop table #Auditoria_Itk_lperaza
		CREATE TABLE  #Auditoria_Itk_lperaza
		(idFactura int, Estatus VARCHAR(20) )

		--drop table #Auditoria_Itk_lperaza
		INSERT INTO  #Auditoria_Itk_lperaza
		select distinct idCargoFE 'idFactura', EstatusFacturaOrigen 'Estatus' 
		FROM #RefacturasEmbarqueFinal --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas 
		union
		select distinct identificadorRefactura, EstatusFactura 
		FROM #RefacturasEmbarqueFinal --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas
		union
		select distinct idfactura, valorEstatus
		FROM #ITK001Remision
		where ValorEstatus IN ('Timbrada')


		--drop table #Auditoria_Itk_lperaza, #ITK001Remision, #Origen, #Facturacion, #Facturacion2, #FactEmbCanceladas, #RefacturasEmbarquePaso
		--drop table #RefacturasEmbarqueFinal, #EstatusFacturas, #EstudioRefacturasDirectas, #VtaTraProforma, #VtaTraProformaDet, #VtaRelFacturaProformaDet
		--drop table #EstudioRefacturasDirectasDetalle, #Refacturaciones



		---------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


		--BEGIN TRAN
			SET NOCOUNT ON

			DECLARE	 
				@pnEsEjecucionRemota	TINYINT = 0	
	
			--Facturas de Embarque
			CREATE TABLE	#tmpCargosArch 
							( 
								Cargo INT, EstatusFactura varchar(20)
						
							)	

			CREATE TABLE 	#tmpFactEmb 
							(	
								AnioMes INT, 
								ClaMarca INT, 
								IdCargo INT, 
								ClaMovCargo INT, 
								Factura VARCHAR(20), 
								ClaMonedaCargo INT, 
								ImpCargoMonCargo NUMERIC(22,6), 
								ImpCargoMonCargoSIVA NUMERIC(22,6), 
								ImpCargoMN NUMERIC(22,6), 
								ImpCargoMNSIVA NUMERIC(22,6),
								EstatusFactura VARCHAR(40) 
							)	

			CREATE TABLE 	#tmpFactEmbCtrl
							(	
								IdCargo INT, 
								ClaMovCargo INT
							)	

			--Facturas de Anticipo
			CREATE TABLE 	#tmpFA 
							( 
								IdCargo INT, 
								ClaMovCargo INT, 
								FA VARCHAR(20), 
								IdCargoFA INT, 
								ClaMovCargoFA INT,
								CargaInicial INT
							)

			CREATE TABLE 	#tmpFADetalle
							( 
								IdCargo INT, 
								ClaMovCargo INT, 
								FA VARCHAR(20),
								ClaMonedaCargo INT,
								ImpCargoMonCargo NUMERIC(22,6), 
								ImpCargoMN NUMERIC(22,6), 
								ImpNotaCreditoMonFA NUMERIC(22,6), 
								ImpNotaCreditoMNFA NUMERIC(22,6), 
								ValorNetoPagoFA NUMERIC(22,6), 
								NDeposito INT, 
								FechaDeposito DATETIME, 
								ClaMonedaCreditoCargo INT, 
								ImpCreditoMonCargo NUMERIC(22,6), 
								ImpCreditoMN NUMERIC(22,6), 
								PorcentajePagoFA NUMERIC(22,6),							
								IdFichaDeposito INT,
								IdAnticipo INT, 
								IdCargoFA INT
							)

			--Pagos de Cargo
			CREATE TABLE 	#tmpPagos 
							( 
								IdCargo INT, 
								ClaMovCargo INT, 
								ClaMonedaCargo INT,
								ImpCargoMonCargo NUMERIC(22,6), 
								ImpCargoMN NUMERIC(22,6), 
								IdCredito INT,
								ClaMovCredito INT,
								ImpNotaCreditoMonFE NUMERIC(22,6), 
								ImpNotaCreditoMNFE NUMERIC(22,6), 
								ValorNetoPagoCargo NUMERIC(22,6), 
								NPago INT, 
								FA VARCHAR(20), 
								FechaDeposito DATETIME, 
								ClaMonedaCreditoCargo INT, 
								ImpCreditoMonCargo NUMERIC(22,6), 
								ImpCreditoMN NUMERIC(22,6), 
								PorcentajePagoFE NUMERIC(22,6),						
								IdFichaDeposito INT,
								IdAnticipo INT,
								FAReal VARCHAR(20)
							)

			CREATE TABLE 	#tmpPagosTot 
							(	
								IdCargo INT, 
								ClaMovCargo INT, 
								ClaMonedaPago INT, 
								PagoTotal NUMERIC(22,6),
								PagoNota NUMERIC(22,6), 
								NoFA INT, 
								FARef VARCHAR(500)
							) 

			--Notas de Credito
			CREATE TABLE 	#tmpNotasFactEmb 
							(	
								IdCargo INT, 
								ClaMovCargo INT, 
								ImpNotaCreditoMonFE NUMERIC(22,6), 
								ImpNotaCreditoMNFE NUMERIC(22,6)
							)

			CREATE TABLE 	#tmpNotasFA
							(	
								IdCargo INT, 
								ClaMovCargo INT, 
								FA VARCHAR(20),
								ImpNotaCreditoMonFA NUMERIC(22,6), 
								ImpNotaCreditoMNFA NUMERIC(22,6)
							)

			--Resumen de Depositos
			CREATE TABLE 	#tmpDepositosFactEmb 
							( 
								IdCargoFE INT, 
								ClaMovCargo INT, 
								NDeposito INT, 
								NOrden INT, 
								FAReal VARCHAR(20),
								FA VARCHAR(20),
								--Pagos
								IdCredito INT,
								ClaMovCredito INT,
								MonedaCargoFE INT,
								ImpCargoMonFE NUMERIC(22,6), 
								ImpCargoMNFE NUMERIC(22,6), 
								ImpNotaCreditoMonFE NUMERIC(22,6), 
								ImpNotaCreditoMNFE NUMERIC(22,6), 
								ValorNetoPagoCargo NUMERIC(22,6), 
								MonedaCreditoPago INT,
								ImpCreditoMonPago NUMERIC(22,6), 
								ImpCreditoMNPago NUMERIC(22,6), 
								PorcentajePagoFE NUMERIC(22,6), 
								--Deposito
								MonedaCargoFA INT,
								ImpCargoMonFA NUMERIC(22,6), 
								ImpCargoMNFA NUMERIC(22,6), 
								ImpNotaCreditoMonFA NUMERIC(22,6), 
								ImpNotaCreditoMNFA NUMERIC(22,6), 
								ValorNetoPagoFA NUMERIC(22,6), 
								MonedaCreditoDeposito INT,
								ImpCreditoMonDeposito NUMERIC(22,6), 
								ImpCreditoMNDeposito NUMERIC(22,6), 
								PorcentajePagoFA NUMERIC(22,6), 
								--Ajuste
								FechaPago DATETIME, 
								IndicePorcentaje NUMERIC(22,6), 
								ImportePagoAjuste NUMERIC(22,6), 
								PorcentajePagoAjuste NUMERIC(22,6)
							)

			--Proceso de Carga de Catalogo de Facturas de Cargo a Evaluar segun tipo de Ejecución
			/*******************AGREGAR AQUI*******************/
			/*******************AGREGAR AQUI*******************/
			/*******************AGREGAR AQUI*******************/
			INSERT	INTO #tmpCargosArch( Cargo, EstatusFactura ) 

			--sp_linkedservers
			--SELECT 1028004583, 'Timbrada' UNION
			--SELECT 1028005671, 'Timbrada' UNION
			--SELECT 1028007859, 'Timbrada' UNION
			--SELECT 1028007860, 'Timbrada' 
			select  * from #Auditoria_Itk_lperaza --DEAINDNET02.Operacion.dbo.Auditoria_Itk_lperaza --where idFActura = 1034012780
			--sp_linkedservers
			/*******************AGREGAR AQUI*******************/
			/*******************AGREGAR AQUI*******************/
			/*******************AGREGAR AQUI*******************/

			--Eliminación de Registros Nulos
			--DELETE FROM #tmpCargosArch WHERE Cargo IN (1023000318) OR Cargo IS NULL

		--SELECT 100, GETDATE()

			--Validación de Tipos de Movimientos de Listado de Cargos
			IF	EXISTS(	SELECT DISTINCT 1	
						FROM #tmpCargosArch 
						INNER JOIN Carsch.CarHiscargo ca (NOLOCK) 
							ON 	Cargo = IdCargo 
							AND ClaMovCargo NOT IN (1,2,3)		--(1,2,3,6,7,10,21)  MFS 20220224 agregue mas tipos de mov
							AND ca.FechaContable >= '2005-01-01'
			) 
			BEGIN
				--RAISERROR('Edb387.1.MovCargo',16,1)  
				--GOTO FinSP

				SELECT	*	
				FROM #tmpCargosArch 
				INNER JOIN Carsch.CarHiscargo ca (NOLOCK) 
					ON 	Cargo = IdCargo 
					AND ClaMovCargo NOT IN (1,2,3)		--(1,2,3,6,7,10,21)  MFS 20220224 agregue mas tipos de mov
					AND ca.FechaContable >= '2005-01-01'
			END	

		--SELECT 200, GETDATE()

			--Datos Generales de las Facturas de Embarque
			INSERT 	INTO #tmpFactEmb (AnioMes, ClaMarca, IdCargo, ClaMovCargo, Factura, ClaMonedaCargo, ImpCargoMonCargo, ImpCargoMonCargoSIVA, ImpCargoMN, ImpCargoMNSIVA, EstatusFactura)
			SELECT	CAST(CONVERT(VARCHAR(6),FechaContable, 112) AS INT) AnioMes,
					ClaMarca,
					IdCargo, 
					ClaMovCargo,
					ClaveCargoCodificado Factura,
					ClaMonedaCargo, 
					ImpCargoMonCargo,  
					ImpCargoMonCargoSIVA,
					ImpCargoMN, 
					ImpCargoMNSIVA,
					EstatusFactura
			FROM	#tmpCargosArch 
			INNER JOIN	CarSch.CarHisCargoIVAVw (NOLOCK) 
				ON	Cargo = IdCargo 


			--Carga de Facturas de Anticipo y Amortización relacionadas al listado de Facturas de Embarque
			INSERT 	INTO #tmpFA (IdCargo, ClaMovCargo, FA, IdCargoFA, ClaMovCargoFA, CargaInicial)
			SELECT	DISTINCT 
					f.IdCargo, 
					f.ClaMovCargo, 
					cfa.ClaveCargoCodificado FA,
					cfa.IdCargo,
					cfa.ClaMovCargo,
					CASE WHEN cfa.IdTramiteContable IS NULL THEN 1 ELSE 0 END
			--select *
			FROM	#tmpFactEmb  f 
			INNER JOIN 	carsch.CarHiscredito cre (NOLOCK) 
				ON	f.IdCargo		= cre.IdCargo	
				AND f.ClaMovCargo	= cre.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo cfa (NOLOCK) 
				ON	cfa.ClaMovCargo IN (7,10)								
				AND RTRIM(LTRIM(ISNULL(cre.Ref1,''))) = cfa.ClaveCargoCodificado
			WHERE	cre.FechaContable >= '20191201'	
			AND   	NOT EXISTS ( 	SELECT	1
									FROM 	carsch.CarHisCredito cr WITH(NOLOCK)
									WHERE	cr.IdCargo = cre.IdCargo
									AND		cr.ClaMovCargo = cre.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -cre.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cre.IdCredito AS VARCHAR)) 
									OR
										(LTRIM(RTRIM(cr.ref4)) = CAST(cre.IdCredito AS VARCHAR))
									OR
										(LTRIM(RTRIM(cr.ref1)) = CAST(cre.ref1 AS VARCHAR))) 
									)  


			--Se eliminan las Facturas de Embarque que no tengan relacionada una Factura por Anticipo o Amortización
			DELETE	f 
			FROM	#tmpFactEmb f 
			INNER JOIN 	#tmpFA fa  
				ON 	f.IdCargo		= fa.IdCargo	
				AND f.ClaMovCargo	= fa.ClaMovCargo
			WHERE	fa.IdCargo IS NULL


			--Carga de Notas de Credito Relacionadas a Factura de Embarque
			INSERT 	INTO #tmpNotasFactEmb (IdCargo, ClaMovCargo, ImpNotaCreditoMonFE, ImpNotaCreditoMNFE)
			SELECT 	f.IdCargo,
					f.ClaMovCargo,
					SUM(cre.ImpCreditoMonCargo) ImpNotaCreditoMonFE,
					SUM(cre.ImpCreditoMN) ImpNotaCreditoMNFE
			FROM	#tmpFactEmb f 
			INNER JOIN	carsch.CarHiscredito cre (NOLOCK) 
				ON  f.IdCargo		= cre.IdCargo	
				AND f.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) 
				ON  ClaEnfoque		IN (8,12,55)	
			AND cre.ClaMovCredito	= e.claMovCartera
			INNER JOIN 	carsch.CarCatMovCartera m (NOLOCK) 
				ON  cre.ClaMovCredito   = m.ClaMovCartera	
				AND m.GenNotaFiscalSN	= 1
			WHERE	e.ClaMovCartera IS NULL
			GROUP BY 
					f.IdCargo,	
					f.ClaMovCargo

			--Carga de Pagos con Flujo y Sin Flujo, Amortizaciones
			INSERT 	INTO #tmpPagos (IdCargo, ClaMovCargo, ClaMonedaCargo, ImpCargoMonCargo, ImpCargoMN, IdCredito, ClaMovCredito, ImpNotaCreditoMonFE, ImpNotaCreditoMNFE, 
						ValorNetoPagoCargo, NPago, FA, FAReal, FechaDeposito, ClaMonedaCreditoCargo, ImpCreditoMonCargo, ImpCreditoMN, PorcentajePagoFE, IdFichaDeposito, IdAnticipo)
			SELECT	f.IdCargo IdCargoFE, 
					f.ClaMovCargo,
					f.ClaMonedaCargo,
					f.ImpCargoMonCargo,
					f.ImpCargoMN,
					cre.IdCredito,
					cre.ClaMovCredito,
					ISNULL(nfe.ImpNotaCreditoMonFE, 0) ImpNotaCreditoMonFE,
					ISNULL(nfe.ImpNotaCreditoMNFE, 0) ImpNotaCreditoMNFE,
					f.ImpCargoMonCargo - ISNULL(nfe.ImpNotaCreditoMonFE, 0) ValorNetoPagoCargo,	
					ROW_NUMBER() OVER(PARTITION BY f.IdCargo ORDER BY f.IdCargo, cre.FechaCredito) NPago, 
					cre.Ref1 FA, 
					cre.Ref1 FAReal,
					cre.FechaCredito,
					cre.ClaMonedaCargo ClaMonedaCreditoCargo,
					cre.ImpCreditoMonCargo, 
					cre.ImpCreditoMN,
					(cre.ImpCreditoMonCargo/NULLIF((f.ImpCargoMonCargo - ISNULL(nfe.ImpNotaCreditoMonFE, 0)),0))*100 AS PorcentajePagoFE, 
					ISNULL(IdFichaDeposito, IdFichaDepositoOrigen) IdFichaDepositoPago,
					IdAnticipo
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	carsch.CarHiscredito cre (NOLOCK) 
				ON 	f.IdCargo		= cre.IdCargo	
				AND f.ClaMovCargo	= cre.ClaMovCargo
			INNER JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) 
				ON 	ClaEnfoque			IN (8,12,55)	
				AND cre.ClaMovCredito	= e.claMovCartera  
			LEFT JOIN	#tmpNotasFactEmb nfe
				ON 	f.IdCargo		= nfe.IdCargo	
				AND f.ClaMovCargo	= nfe.ClaMovCargo
			WHERE	NOT EXISTS	( 	SELECT 	1
									FROM 	carsch.CarHisCredito cr WITH( NOLOCK)
									WHERE	cr.IdCargo = cre.IdCargo
									AND		cr.ClaMovCargo = cre.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -cre.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cre.IdCredito AS VARCHAR)) 
										OR
											(LTRIM(RTRIM(cr.ref4)) = CAST(cre.IdCredito AS VARCHAR))
										OR
											(LTRIM(RTRIM(cr.ref1)) = CAST(cre.ref1 AS VARCHAR))) 
							)  		  
			AND		cre.ImpCreditoMN > 0

		--SELECT 600, GETDATE()

			--Carga de Notas de Credito Reelacionadas a Factura de Anticipo
			INSERT 	INTO #tmpNotasFA (IdCargo, ClaMovCargo, FA, ImpNotaCreditoMonFA, ImpNotaCreditoMNFA)
			SELECT 	f.IdCargo,
					f.ClaMovCargo,
					car.ClaveCargoCodificado FA,
					SUM(cre.ImpCreditoMonCargo) ImpNotaCreditoMonFA,
					SUM(cre.ImpCreditoMN) ImpNotaCreditoMNFA                         
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	carsch.CarHisCredito p (NOLOCK) 
				ON 	f.IdCargo		= p.IdCargo	
				AND f.ClaMovCargo	= p.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo car (NOLOCK) 
				ON 	car.ClaMovCargo IN (7,10)		
				AND p.Ref1			= car.ClaveCargoCodificado
			INNER JOIN 	carsch.CarHisCredito cre (NOLOCK) 
				ON 	car.IdCargo		= cre.IdCargo	
				AND car.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) 
				ON  ClaEnfoque		IN (8,12,55)	
			AND cre.ClaMovCredito	= e.claMovCartera
			INNER JOIN 	Carsch.CarCatMovCartera m (NOLOCK) 
				ON  cre.ClaMovCredito   = m.ClaMovCartera	
				AND m.GenNotaFiscalSN	= 1
			WHERE	e.ClaMovCartera IS NULL
			AND		NOT EXISTS	( 	SELECT 	1
									FROM 	carsch.CarHisCredito cr WITH( NOLOCK)
									WHERE	cr.IdCargo = p.IdCargo
									AND		cr.ClaMovCargo = p.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -p.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(p.IdCredito AS VARCHAR)) 
										OR
											(LTRIM(RTRIM(cr.ref4)) = CAST(p.IdCredito AS VARCHAR))
										OR
											(LTRIM(RTRIM(cr.ref1)) = CAST(p.ref1 AS VARCHAR))) 
							)  
			GROUP BY 
					f.IdCargo,	
					f.ClaMovCargo,
					car.ClaveCargoCodificado	

		--SELECT 700, GETDATE()

			--Carga de Depositos con Flujo y Sin Flujo, Amortizaciones a Facturas de Anticipo
			INSERT 	INTO #tmpFADetalle (IdCargo, ClaMovCargo, FA, ClaMonedaCargo, ImpCargoMonCargo, ImpCargoMN, ImpNotaCreditoMonFA, ImpNotaCreditoMNFA, 
						ValorNetoPagoFA, NDeposito, FechaDeposito, ClaMonedaCreditoCargo, ImpCreditoMonCargo, ImpCreditoMN, PorcentajePagoFA, IdFichaDeposito, 
						IdAnticipo, IdCargoFA)
			SELECT	DISTINCT
					f.IdCargo IdCargoFE, 
					f.ClaMovCargo,
					car.ClaveCargoCodificado FA, 
					car.ClaMonedaCargo,
					car.ImpCargoMonCargo,
					car.ImpCargoMN,
					ISNULL(nfa.ImpNotaCreditoMonFA, 0) ImpNotaCreditoMonFA,
					ISNULL(nfa.ImpNotaCreditoMNFA, 0) ImpNotaCreditoMNFA,
					car.ImpCargoMonCargo - ISNULL(nfa.ImpNotaCreditoMonFA, 0) ValorNetoPagoFA,	
					DENSE_RANK() OVER(PARTITION BY f.IdCargo, car.ClaveCargoCodificado ORDER BY f.IdCargo, cre.FechaCredito) NDeposito, 
					cre.FechaCredito,
					cre.ClaMonedaCargo ClaMonedaCreditoCargo,	
					cre.ImpCreditoMonCargo, 				
					cre.ImpCreditoMN, 
					(cre.ImpCreditoMonCargo/NULLIF((car.ImpCargoMonCargo - ISNULL(nfa.ImpNotaCreditoMonFA, 0)),0))*100 AS PorcentajePagoFA, 
					ISNULL(cre.IdFichaDeposito, cre.IdFichaDepositoOrigen) IdFichaDepositoFA,
					cre.IdAnticipo,
					car.IdCargo IdCargoFA
			--select top 1 *
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	carsch.CarHisCredito p (NOLOCK) 
				ON 	f.IdCargo		= p.IdCargo	
				AND f.ClaMovCargo	= p.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo car (NOLOCK) 
				ON 	car.ClaMovCargo IN (7,10)		
				AND p.Ref1			= car.ClaveCargoCodificado
			INNER JOIN 	carsch.CarHisCredito cre (NOLOCK) 
				ON 	car.IdCargo		= cre.IdCargo	
				AND car.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN CarSch.CarCatEnfoqueMovVw e (NOLOCK) 
				ON  ClaEnfoque			IN (8,12,55)	
				AND cre.ClaMovCredito	= e.claMovCartera
			LEFT JOIN	#tmpNotasFA nfa
				ON	f.IdCargo					= nfa.IdCargo
				AND	car.ClaveCargoCodificado	= nfa.FA collate SQL_Latin1_General_CP1_CI_AS
			WHERE	e.ClaMovCartera IS NOT NULL
			AND		NOT EXISTS	( 	SELECT 	1
								FROM 	carsch.CarHisCredito cr WITH( NOLOCK)
								WHERE	cr.IdCargo = p.IdCargo
								AND		cr.ClaMovCargo = p.ClaMovCargo 
								AND 	cr.ImpCreditoMonCargo = -P.ImpCreditoMonCargo
								AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(p.IdCredito AS VARCHAR)) 
									OR
										(LTRIM(RTRIM(cr.ref4)) = CAST(p.IdCredito AS VARCHAR))
									OR
										(LTRIM(RTRIM(cr.ref1)) = CAST(p.ref1 AS VARCHAR))) 
						)  
			AND		NOT EXISTS	( 	SELECT 	1
									FROM 	carsch.CarHisCredito cr WITH(NOLOCK)
									WHERE	cr.IdCargo = cre.IdCargo
									AND		cr.ClaMovCargo = cre.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -cre.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cre.IdCredito AS VARCHAR)) 
									OR
										(LTRIM(RTRIM(cr.ref4)) = CAST(cre.IdCredito AS VARCHAR))
									OR
										(LTRIM(RTRIM(cr.ref1)) = CAST(cre.ref1 AS VARCHAR))) 
							)  		  
			AND		cre.ImpCreditoMN > 0


			--Actualiza de Forma Parcial y por Primera Ocasión los Folios de Factura Anticipada de la Temporal de Pagos en base a la Temporal de FA si el Folio de FA en Pagos esta Nulo
			UPDATE	p 
			SET		p.FA = f.fa 
			FROM	#tmpPagos p 
			INNER JOIN	(SELECT IdCargo, ClaMovCargo, MAX(FA) FA FROM #tmpFA GROUP BY IdCargo, ClaMovCargo ) f 
				ON 	p.IdCargo		= f.IdCargo	
				AND p.ClaMovCargo	= f.ClaMovCargo			
			WHERE	p.FA IS NULL 


			--Revisión para Obtener Ficha de Deposito de Casos de Pagos que se hayan realizado con Anticipos por medio de FA (calculo anterior) o de Algun Anticipo
			UPDATE	p 
			SET	    p.IdFichaDeposito = (   SELECT  DISTINCT 
													MIN(ISNULL(IdFichaDeposito, IdFichaAntOrig)) 
											FROM    CarSch.CarRastrearAnticipoFichaFn (p.IdAnticipo)
											)
			FROM	#tmpPagos p
			WHERE   p.IdAnticipo IS NOT NULL

			UPDATE	p 
			SET	    p.IdFichaDeposito = (   SELECT  DISTINCT 
													MIN(ISNULL(IdFichaDeposito, IdFichaAntOrig)) 
											FROM    CarSch.CarRastrearAnticipoFichaFn (p.IdAnticipo)
											)
			FROM	#tmpFADetalle p
			WHERE   p.IdAnticipo IS NOT NULL

		--SELECT 1100, GETDATE()

			--Revisión de las Facturas de Anticipo que tienen una Ficha de Deposito porque Nacieron en el Nuevo Formato
			UPDATE	p
			SET	    p.IdFichaDeposito =	ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen)  
			FROM	#tmpPagos p 
			INNER JOIN #tmpFA c (NOLOCK) 
				ON  p.FA = c.FA 
			INNER JOIN carsch.CarHisCredito cr (NOLOCK) 
				ON  c.IdCargoFA		= cr.IdCargo	
				AND c.ClaMovCargoFA = cr.ClaMovCargo
			WHERE	p.IdFichaDeposito IS NULL 
			AND	    ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen ) IS NOT NULL

		--SELECT 1200, GETDATE()

			UPDATE	p
			SET	    p.IdFichaDeposito =	ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen)  
			FROM	#tmpFADetalle p 
			INNER JOIN #tmpFA c (NOLOCK) 
				ON  p.FA = c.FA 
			INNER JOIN carsch.CarHisCredito cr (NOLOCK) 
				ON  c.IdCargoFA		= cr.IdCargo	
				AND c.ClaMovCargoFA = cr.ClaMovCargo
			WHERE	p.IdFichaDeposito IS NULL 
			AND	    ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen ) IS NOT NULL
 
		--SELECT 1300, GETDATE()

			--Revisión de las Facturas de Antició que obtienen la Ficha de Deposito en base al Calculo Anterior
			/*FA que son de cálculo anterior*/
			UPDATE	pg
			SET	    pg.IdFichaDeposito = ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen )  
			FROM    #tmpPagos pg 
			INNER JOIN (    SELECT	p.IdCargo,
									p.ClaMovCargo,
									p.FA,   
									MIN(cr.IdAnticipo) IdAnticipo 
							FROM	#tmpPagos p 
							INNER JOIN #tmpFA c (NOLOCK) 
								ON  p.FA = c.FA 
							INNER JOIN carsch.CarHisCredito cr (NOLOCK) 
								ON  c.IdCargoFA		= cr.IdCargo	
								AND c.ClaMovCargoFA = cr.ClaMovCargo
							WHERE	p.IdFichaDeposito IS NULL 
							GROUP BY 	
								p.IdCargo,
								p.ClaMovCargo,
								p.FA) t 
				ON  pg.IdCargo     = t.IdCargo			
				AND pg.ClaMovCargo = t.ClaMovCargo	
				AND pg.FA		   = t.FA
			INNER JOIN carsch.CarHisAnticipo a 
				ON  t.IdAnticipo = a.IdAnticipo
				AND ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen ) IS NOT NULL

		--SELECT 1400, GETDATE()

			UPDATE	pg
			SET	    pg.IdFichaDeposito = ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen )  
			FROM    #tmpFADetalle pg 
			INNER JOIN (    SELECT	p.IdCargo,
									p.ClaMovCargo,
									p.FA,   
									MIN(cr.IdAnticipo) IdAnticipo 
							FROM	#tmpFADetalle p 
							INNER JOIN #tmpFA c (NOLOCK) 
								ON  p.FA = c.FA 
							INNER JOIN carsch.CarHisCredito cr (NOLOCK) 
								ON  c.IdCargoFA		= cr.IdCargo	
								AND c.ClaMovCargoFA = cr.ClaMovCargo
							WHERE	p.IdFichaDeposito IS NULL 
							GROUP BY 	
								p.IdCargo,
								p.ClaMovCargo,
								p.FA) t 
				ON  pg.IdCargo     = t.IdCargo			
				AND pg.ClaMovCargo = t.ClaMovCargo	
				AND pg.FA		   = t.FA
			INNER JOIN carsch.CarHisAnticipo a 
				ON  t.IdAnticipo = a.IdAnticipo
				AND ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen ) IS NOT NULL

		--SELECT 1500, GETDATE()

			--Actualización de Feccha Deposito segun el tipo de Ejecución				
			IF @pnEsEjecucionRemota = 0
			BEGIN
				UPDATE  p
				SET	    p.FechaDeposito = fd.FechaDeposito	
				FROM	#tmpPagos p 
				INNER JOIN  CarSch.CarTraFichaDeposito fd (NOLOCK) 
					ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END
			ELSE
			BEGIN --Es Ejecucion Remota
				UPDATE	p
				SET	    p.FechaDeposito = fd.FechaCheque	
				FROM	#tmpPagos p 
				INNER JOIN CarSch.CarTraFichaCheque fd (NOLOCK) 
					ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END

		--SELECT 1600, GETDATE()

			IF @pnEsEjecucionRemota = 0
			BEGIN
				UPDATE  p
				SET	    p.FechaDeposito = fd.FechaDeposito	
				FROM	#tmpFADetalle p 
				INNER JOIN  CarSch.CarTraFichaDeposito fd (NOLOCK) 
					ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END
			ELSE
			BEGIN --Es Ejecucion Remota
				UPDATE	p
				SET	    p.FechaDeposito = fd.FechaCheque	
				FROM	#tmpFADetalle p 
				INNER JOIN CarSch.CarTraFichaCheque fd (NOLOCK) 
					ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END

		--SELECT 1700, GETDATE()

			--Carga del Calculo de Totales de Pagos
			INSERT  INTO #tmpPagosTot ( IdCargo, ClaMovCargo, ClaMonedaPago, PagoNota, PagoTotal )
			SELECT	IdCargo, 
					ClaMovCargo, 
					ClaMonedaCreditoCargo,		
					ImpNotaCreditoMonFE,	
					SUM(ImpCreditoMonCargo)
			FROM	#tmpPagos
			GROUP BY 
					IdCargo,
					ClaMovCargo,
					ClaMonedaCreditoCargo,
					ImpNotaCreditoMonFE

		--SELECT 1800, GETDATE()
	
			--Se Actualiza el Número de Facturas Anticipadas y la Cadena de cuales se consideraron
			UPDATE  p	
			SET     FARef = ISNULL((STUFF(( SELECT  ', '  + FA 
											FROM    #tmpFA fa  
											WHERE   fa.IdCargo = p.IdCargo 
											AND     fa.ClaMovCargo = p.ClaMovCargo 
											ORDER BY 
													FA FOR XML PATH('')), 1, 1, '')),''),
					NoFA = (    SELECT  COUNT(FA) 
								FROM    #tmpFA fac  
								WHERE   fac.IdCargo = p.IdCargo 
								AND     fac.ClaMovCargo	= p.ClaMovCargo)
			FROM #tmpPagosTot p	 

		--SELECT 1900, GETDATE()

			--Actualiza de Forma Total y por Segunda Ocasión los Folios de Factura Anticipada de la Temporal de Pagos en base a la Temporal de FA
			UPDATE	p 
			SET	    p.FA = f.fa 
			FROM	#tmpPagos p 
			INNER JOIN  (SELECT IdCargo, ClaMovCargo, MAX(FA) FA FROM #tmpFA GROUP BY IdCargo, ClaMovCargo ) f 
				ON  p.IdCargo		= f.IdCargo	
				AND p.ClaMovCargo	= f.ClaMovCargo		
	
			--Carga de Control de Facturas de Embarque con Pagos y/o Notas de Credito
			INSERT 	INTO #tmpFactEmbCtrl (IdCargo, ClaMovCargo)
			SELECT	DISTINCT
					IdCargo, 
					ClaMovCargo
			FROM	#tmpNotasFactEmb
			UNION
			SELECT	DISTINCT
					IdCargo, 
					ClaMovCargo
			FROM	#tmpPagos 
	
			--Carga de Relación Pagos y Factura de Anticipo
			INSERT 	INTO #tmpDepositosFactEmb (IdCargoFE, ClaMovCargo, NDeposito, NOrden, FA, FAReal, IdCredito, ClaMovCredito, MonedaCargoFE, ImpCargoMonFE, 
						ImpCargoMNFE, ImpNotaCreditoMonFE, ImpNotaCreditoMNFE, ValorNetoPagoCargo, MonedaCreditoPago, ImpCreditoMonPago, ImpCreditoMNPago, 
						PorcentajePagoFE, MonedaCargoFA, ImpCargoMonFA, ImpCargoMNFA, ImpNotaCreditoMonFA, ImpNotaCreditoMNFA, ValorNetoPagoFA, MonedaCreditoDeposito, 
						ImpCreditoMonDeposito, ImpCreditoMNDeposito, PorcentajePagoFA, FechaPago, IndicePorcentaje, ImportePagoAjuste, PorcentajePagoAjuste)
			SELECT	pag.IdCargo,
					pag.ClaMovCargo,
					pag.NPago,
					ROW_NUMBER() OVER(PARTITION BY pag.IdCargo ORDER BY pag.IdCargo, ISNULL(dep.FechaDeposito, pag.FechaDeposito)) NOrden,
					pag.FA,
					pag.FAReal,
					--Pagos
					pag.IdCredito,
					pag.ClaMovCredito,
					f.ClaMonedaCargo MonedaCargoFE,
					f.ImpCargoMonCargo ImpCargoMonFE,
					f.ImpCargoMN ImpCargoMNFE,
					pag.ImpNotaCreditoMonFE,
					pag.ImpNotaCreditoMNFE,
					pag.ValorNetoPagoCargo,
					pag.ClaMonedaCreditoCargo MonedaCreditoPago,
					pag.ImpCreditoMonCargo ImpCreditoMonPago,
					pag.ImpCreditoMN ImpCreditoMNPago,	
					pag.PorcentajePagoFE,
					--Deposito
					dep.ClaMonedaCargo MonedaCargoFA,
					dep.ImpCargoMonCargo ImpCargoMonFA,
					dep.ImpCargoMN ImpCargoMNFA,
					dep.ImpNotaCreditoMonFA,
					dep.ImpNotaCreditoMNFA,
					dep.ValorNetoPagoFA,
					dep.ClaMonedaCreditoCargo MonedaCreditoDeposito,
					dep.ImpCreditoMonCargo ImpCreditoMonDeposito,
					dep.ImpCreditoMN ImpCreditoMNDeposito,
					dep.PorcentajePagoFA,
					--Ajuste
					ISNULL(dep.FechaDeposito, pag.FechaDeposito) FechaPago,
					((pag.PorcentajePagoFE/100) * (ISNULL(dep.PorcentajePagoFA, 100)/100)) IndicePorcentaje,
					pag.ValorNetoPagoCargo * ((pag.PorcentajePagoFE/100) * (ISNULL(dep.PorcentajePagoFA, 100)/100)) ImportePagoAjuste,
					((pag.PorcentajePagoFE/100) * (ISNULL(dep.PorcentajePagoFA, 100)/100)) * 100 PorcentajePagoAjuste
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN	#tmpPagos pag
				ON 	f.IdCargo		= pag.IdCargo	
				AND f.ClaMovCargo	= pag.ClaMovCargo
			LEFT JOIN	#tmpFADetalle dep
				ON	pag.IdCargo		= dep.IdCargo
				AND	pag.FAReal		= dep.FA

			--Debug de Tabla de Facturas de Embarques, Pagos y Pagos Totales
			IF HOST_NAME()='DSKPCMASTERRACE' OR HOST_NAME()='100JOSMOR' 
			BEGIN
				SELECT '##tmpFactEmb 3333', * FROM #tmpFactEmb ORDER BY IdCargo
				SELECT '##tmpFactEmbCtrl 1111', * FROM #tmpFactEmbCtrl ORDER BY IdCargo
				SELECT '##tmpFA 2222', * FROM #tmpFA ORDER BY IdCargo
				SELECT '##tmpNotasFA 1111', * FROM #tmpNotasFA ORDER BY IdCargo
				SELECT '##tmpFADetalle 1111', * FROM #tmpFADetalle ORDER BY IdCargo
				SELECT '#tmpNotasFactEmb 1111', * FROM  #tmpNotasFactEmb ORDER BY IdCargo
				SELECT '#tmpPagos 1111', * FROM  #tmpPagos ORDER BY IdCargo
				SELECT '#tmpPagosTot 1111',* FROM #tmpPagosTot ORDER BY IdCargo
				SELECT '#tmpDepositosFactEmb 1111',* FROM #tmpDepositosFactEmb ORDER BY IdCargoFE
			END

			--Se Realiza un Proceso de Acomodo de Columnas en base al Número de Pagos para Obtener el como se Desplegara la Información
			DECLARE 
				@sCols		NVARCHAR(MAX),  
				@sColsG		NVARCHAR(MAX), 		
				@sColsP		NVARCHAR(MAX), 	
				@sColsPorc	NVARCHAR(MAX), 
				@query		NVARCHAR(MAX)
	
	
			DECLARE 
				@nNPago     INT

			SELECT	@nNPago		= 1, 
					@sCols		= '', 
					@sColsG		= '', 
					@sColsP		= '', 
					@sColsPorc	= ''

			WHILE @nNPago IS NOT NULL
			BEGIN 	 
				SELECT  @sCols	    = @sCols  + ',['+CAST(@nNPago AS VARCHAR)+']'  
				SELECT  @sColsG	    = @sColsG + ',[General1'+CAST(@nNPago AS VARCHAR)+'] AS [General2'+CAST(@nNPago AS VARCHAR)+'H]'
				SELECT  @sColsP	    = @sColsP + ',SUM(['+CAST(@nNPago AS VARCHAR)+']) AS [Pago'+CAST(@nNPago AS VARCHAR)+']'
				SELECT  @sColsPorc  = @sColsPorc + ',(p.[Pago'+CAST(@nNPago AS VARCHAR)+']/NULLIF(PagoTot,0))*100 AS [PorcPago'+CAST(@nNPago AS VARCHAR)+';c=% Pago '+CAST(@nNPago AS VARCHAR)+'; w=2;a=right;t=decimal;d=2]' 

				SELECT  @nNPago = MIN(NOrden)
				FROM    #tmpDepositosFactEmb
				WHERE   NOrden > @nNPago
			END 

			SELECT @sCols		= SUBSTRING(@sCols,2,LEN(@sCols))
			SELECT @sColsG		= SUBSTRING(@sColsG,2,LEN(@sColsG))
			SELECT @sColsP		= SUBSTRING(@sColsP,2,LEN(@sColsP))
			SELECT @sColsPorc	= SUBSTRING(@sColsPorc,2,LEN(@sColsPorc))  


			--Construcción de Query y Ejecución segun sea Remota o No
			--Ejecución Con Adecuacion
			--SELECT  'Ejecución Con Adecuacion' TipoEjecucion

			--IF OBJECT_ID('#SoporteNotasCreditoFactEmb', 'U') IS NOT NULL
			--BEGIN
			--	DROP TABLE #SoporteNotasCreditoFactEmb
			--END

			SELECT 	IdentificadorFactura	= f.IdCargo,
					Factura					= f.Factura,
					MovimientoCargo			= CONVERT(VARCHAR(10), f.ClaMovCargo) + ' ' + m.Descripcion,
					IdentificadorCredito	= cre.IdCredito,
					MovimientoCredito		= CONVERT(VARCHAR(10), cre.ClaMovCredito) + ' ' + mc.Descripcion,
					ImporteCargoMon			= f.ImpCargoMonCargo,
					ImporteCargoMN			= f.ImpCargoMN,
					ImporteNotaCreditoMon	= cre.ImpCreditoMonCargo,
					ImporteNotaCreditoMN	= cre.ImpCreditoMN,
					FechaCredito			= cre.FechaCredito
			INTO	#SoporteNotasCreditoFactEmb
			FROM	#tmpFactEmb f 
			INNER JOIN	carsch.CarHisCredito cre (NOLOCK) 
				ON  f.IdCargo		= cre.IdCargo	
				AND f.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) 
				ON  e.ClaEnfoque		IN (8,12,55)	
				AND cre.ClaMovCredito	= e.claMovCartera
			LEFT JOIN 	CarSch.CarCatMovCartera m (NOLOCK) 
				ON  cre.ClaMovCargo		= m.ClaMovCartera	
			LEFT JOIN 	CarSch.CarCatMovCartera mc (NOLOCK) 
				ON  cre.ClaMovCredito   = mc.ClaMovCartera	
				AND mc.GenNotaFiscalSN	= 1
			WHERE	e.ClaMovCartera IS NULL

		--SELECT 2000, GETDATE()

		--	SELECT	* FROM	#SoporteNotasCreditoFactEmb
	
			--IF OBJECT_ID('#SoporteNotasCreditoFactAnt', 'U') IS NOT NULL
			--BEGIN
			--	DROP TABLE #SoporteNotasCreditoFactAnt
			--END

			SELECT 	IdentificadorFactura	= f.IdCargo,
					Factura					= f.Factura,
					MovimientoCargo			= CONVERT(VARCHAR(10), f.ClaMovCargo) + ' ' + m.Descripcion,
					IdentificadorFA			= car.IdCargo,
					FA						= car.ClaveCargoCodificado,
					MovimientoFA			= CONVERT(VARCHAR(10), car.ClaMovCargo) + ' ' + mfa.Descripcion,
					IdentificadorCredito	= cre.IdCredito,
					MovimientoCredito		= CONVERT(VARCHAR(10), cre.ClaMovCredito) + ' ' + mc.Descripcion,
					ImporteCargoMon			= f.ImpCargoMonCargo,
					ImporteCargoMN			= f.ImpCargoMN,
					ImporteFactAntMon		= car.ImpCargoMonCargo,
					ImporteFactAntMN		= car.ImpCargoMN,
					ImporteNotaCreditoMon	= cre.ImpCreditoMonCargo,
					ImporteNotaCreditoMN	= cre.ImpCreditoMN,
					FechaCredito			= cre.FechaCredito
			INTO	#SoporteNotasCreditoFactAnt
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	carsch.CarHisCredito p (NOLOCK) 
				ON 	f.IdCargo		= p.IdCargo	
				AND f.ClaMovCargo	= p.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo car (NOLOCK) 
				ON 	car.ClaMovCargo IN (7,10)		
				AND p.Ref1			= car.ClaveCargoCodificado
			INNER JOIN 	carsch.CarHisCredito cre (NOLOCK) 
				ON 	car.IdCargo		= cre.IdCargo	
				AND car.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) 
				ON  ClaEnfoque		IN (8,12,55)	
			AND cre.ClaMovCredito	= e.claMovCartera
			LEFT JOIN 	Carsch.CarCatMovCartera m (NOLOCK) 
				ON  p.ClaMovCargo   = m.ClaMovCartera	
			LEFT JOIN 	Carsch.CarCatMovCartera mfa (NOLOCK) 
				ON  cre.ClaMovCargo   = mfa.ClaMovCartera	
			LEFT JOIN 	Carsch.CarCatMovCartera mc (NOLOCK) 
				ON  cre.ClaMovCredito   = mc.ClaMovCartera	
				AND mc.GenNotaFiscalSN	= 1
			WHERE	e.ClaMovCartera IS NULL
			AND		NOT EXISTS	( 	SELECT 	1
									FROM 	carsch.CarHisCredito cr WITH(NOLOCK)
									WHERE	cr.IdCargo = p.IdCargo
									AND		cr.ClaMovCargo = p.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -p.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(p.IdCredito AS VARCHAR)) 
										OR
											(LTRIM(RTRIM(cr.ref4)) = CAST(p.IdCredito AS VARCHAR))
										OR
											(LTRIM(RTRIM(cr.ref1)) = CAST(p.ref1 AS VARCHAR))) 
							)  	


			SELECT	IdentificadorFactura	= T0.IdCargo,
					Factura					= T0.Factura,
					MovimientoCargo			= CONVERT(VARCHAR(10), T0.ClaMovCargo) + ' ' + T2.Descripcion,
					ImporteCargoMonFE		= T1.ImpCargoMonFE,
					ImporteCargoMNFE		= T1.ImpCargoMNFE,
					ImporteNotaCreditoMonFE	= T1.ImpNotaCreditoMonFE,
					ImporteNotaCreditoMNFE	= T1.ImpNotaCreditoMNFE,
					ValorNetoMonFactEmb		= T1.ImpCargoMonFE - T1.ImpNotaCreditoMonFE,
					ValorNetoMNFactEmb		= T1.ImpCargoMNFE - T1.ImpNotaCreditoMNFE,
					IdentificadorCredito	= T1.IdCredito,
					MovimientoCredito		= CONVERT(VARCHAR(10), T1.ClaMovCredito) + ' ' + T3.Descripcion,
					NoPago					= T1.NOrden,
					ImporteCreditoMonPago	= T1.ImpCreditoMonPago,
					ImporteCreditoMNPago	= T1.ImpCreditoMNPago,
					PorcentajePagoFE		= T1.PorcentajePagoFE,
					FacturaAnticipo			= T1.FAReal,
					ImporteCargoMonFA		= T1.ImpCargoMonFA,
					ImporteCargoMNFA		= T1.ImpCargoMNFA,
					ImporteCreditoMonDep	= T1.ImpCreditoMonDeposito,
					ImporteCreditoMNDep		= T1.ImpCreditoMNDeposito,
					PorcentajePagoFA		= T1.PorcentajePagoFA,
					FechaPago				= T1.FechaPago,
					MonedaPago				= T4.NombreMoneda,
					ImportePagoAjustado		= T1.ImportePagoAjuste,
					PorcentajePagoAjustado	= T1.PorcentajePagoAjuste
			INTO	#SoporteDetalleDepositos
			FROM	#tmpFactEmb T0
			INNER JOIN	#tmpDepositosFactEmb T1
				ON	T0.IdCargo			= T1.IdCargoFE
			LEFT JOIN 	Carsch.CarCatMovCartera T2 WITH(NOLOCK) 
				ON  T0.ClaMovCargo		= T2.ClaMovCartera	
			LEFT JOIN 	Carsch.CarCatMovCartera T3 WITH(NOLOCK) 
				ON  T1.ClaMovCredito	= T3.ClaMovCartera	
			LEFT JOIN  dbo.TesCatMoneda T4 WITH(NOLOCK)     
				ON  T1.MonedaCreditoPago = T4.ClaMoneda    
			ORDER BY
					IdCargoFE, NOrden


			SELECT sCols = @sCols		
			SELECT sColsG = @sColsG	
			SELECT sColsP = @sColsP		
			SELECT sColsPorc = @sColsPorc

			SET @query = 
			'SELECT AnioMes,' + 
					'm.NomMarca MarcaEmp,' + 
					'e.IdCargo,' + 
					'e.Factura,' +    
					'e.ClaMovCargo,' +
					'e.ImpCargoMonCargo,' +
					'e.ImpCargoMonCargoSIVA,' +
					'e.ImpCargoMN,' +
					'ISNULL(pt.NoFA,0) NoFA,' +
					'pt.FARef,' + 
					'ISNULL(nfe.SumImpNotaCreditoMonFE,0) PagoNota,' + 
					'(e.ImpCargoMonCargo - ISNULL(pt.PagoNota,0)) ValorNetoPagar,' +
					'ISNULL(pt.PagoTotal,0) PagoTotal,'+
					'mo.NombreMoneda MonFac,' +
					'mp.NombreMoneda MonPag,' +
					REPLACE(REPLACE(@sColsG,'General1','FechaPago'),'General2','PAYDATE') + ',' +
					REPLACE(REPLACE(@sColsG,'General1','Pago'),'General2','PayAm') + ',' +
					REPLACE(REPLACE(@sColsG,'General1','PorcPago'),'General2','PAYAMT') + ',' +
					'ISNULL(p.PorcentajePagoTotal,0) PorcentajePagoTotal,' + 
					'ISNULL(((nfe.SumImpNotaCreditoMonFE/NULLIF(e.ImpCargoMonCargo,0))*100),0) PorcentajeNCImporte,' + 
					'ISNULL(((pt.PagoTotal/NULLIF(e.ImpCargoMonCargo,0))*100),0) PorcentajePagoImporte,' +
					'e.EstatusFactura' + ' ' +
			'INTO	#Pagos' + ' ' +
			'FROM	#tmpFactEmb	e' + ' ' +
			'INNER JOIN	#tmpFactEmbCtrl ctr
				ON  e.IdCargo  = ctr.IdCargo            
				AND e.ClaMovCargo = ctr.ClaMovCargo 
			LEFT JOIN (    SELECT	IdCargo,                              
									ClaMovCargo,   
									SUM(ImpNotaCreditoMonFE) SumImpNotaCreditoMonFE,
									SUM(ImpNotaCreditoMNFE) SumImpNotaCreditoMNFE
							FROM    #tmpNotasFactEmb               
							GROUP BY                               
									IdCargo,                              
									ClaMovCargo) nfe           
				ON  e.IdCargo  = nfe.IdCargo            
				AND e.ClaMovCargo = nfe.ClaMovCargo 
			LEFT JOIN 	( 	SELECT	IdCargoFE,
									ClaMovCargo,
									SUM(PorcentajePagoAjuste) PorcentajePagoTotal,' +
									@sColsP + ' ' +
							'FROM	#tmpDepositosFactEmb PIVOT (SUM(ImportePagoAjuste) FOR NOrden IN (' + @sCols + ')) AS PVTable 
							GROUP BY 
									IdCargoFE,
									ClaMovCargo) p 
				ON  e.IdCargo		= p.IdCargoFE		
				AND e.ClaMovCargo	= p.ClaMovCargo	      
			LEFT JOIN 	(   SELECT	IdCargoFE,
									ClaMovCargo,' + 
									REPLACE(REPLACE(@sColsP, 'Pago', 'FechaPago'),'SUM','MAX') + ' ' +
							'FROM	#tmpDepositosFactEmb PIVOT ( MAX(FechaPago) FOR NOrden IN (' + @sCols + ')) AS PVTable 
							GROUP BY 
									IdCargoFE,
									ClaMovCargo) f 
				ON  p.IdCargoFE		= f.IdCargoFE		
				AND p.ClaMovCargo	= f.ClaMovCargo
			LEFT JOIN 	(   SELECT	IdCargoFE,
									ClaMovCargo,' + 
									REPLACE(REPLACE(@sColsP, 'Pago', 'PorcPago'),'SUM','SUM') + ' ' +
							'FROM	#tmpDepositosFactEmb PIVOT ( SUM(PorcentajePagoAjuste) FOR NOrden IN (' + @sCols + ')) AS PVTable 
							GROUP BY 
									IdCargoFE,
									ClaMovCargo) a 
				ON  p.IdCargoFE		= a.IdCargoFE		
				AND p.ClaMovCargo	= a.ClaMovCargo
			LEFT JOIN  #tmpPagosTot pt           
				ON  p.IdCargoFE  = pt.IdCargo            
				AND p.ClaMovCargo = pt.ClaMovCargo       
			INNER JOIN CarSch.CarVtaCatMarcaVW m           
				ON  e.ClaMarca = m.ClaMarca      
			INNER JOIN dbo.TesCatMoneda mo           
				ON  e.ClaMonedaCargo = mo.ClaMoneda      
			LEFT JOIN  dbo.TesCatMoneda mp          
				ON  pt.ClaMonedaPago = mp.ClaMoneda      
			ORDER BY               
					1, 3; delete ItkPago; insert into ItkPago select * from #pagos'

			 --Print @query 
			SELECT @query
			EXEC  sp_executesql @query 	
	
			--drop table #Pagos

			SELECT	* FROM	ItkPago	
	
			FinSP: /*
				DROP TABLE #tmpCargosArch
				DROP TABLE #tmpFactEmb 
				DROP TABLE #tmpFactEmbCtrl
				DROP TABLE #tmpFA
				DROP TABLE #tmpFADetalle 
				DROP TABLE #tmpPagos  
				DROP TABLE #tmpPagosTot  
				DROP TABLE #tmpNotasFactEmb 
				DROP TABLE #tmpNotasFA 
				DROP TABLE #tmpDepositosFactEmb  

				DROP TABLE #SoporteNotasCreditoFactEmb,#SoporteNotasCreditoFactAnt,#SoporteDetalleDepositos--,#Pagos
				*/
			SET NOCOUNT OFF
		--ROLLBACK TRAN



		-------------------------------------------------------------------------------------------
				--select * from deaofinet05.ventas.vtasch.vtaTraFacturaVw where idFactura = 'QH12825'
				--SELECT * FROM #tmpCargosArch where cargo = 1034002608
				--SELECT * FROM #tmpFactEmb where idCargo = 1034002608
				--SELECT * FROM #tmpFactEmbCtrl where idCargo = 1034002608
				--SELECT * FROM #tmpFA where idCargo = 1034002608
				--SELECT * FROM #tmpFADetalle  where idCargo = 1034002608

				--SELECT * FROM #tmpNotasFactEmb  where idCargo = 1034002608
				--SELECT * FROM #tmpNotasFA  where idCargo = 1034002608
				--SELECT * FROM #tmpDepositosFactEmb   where idCargoFe = 1034002608
				--SELECT * FROM #tmpPagos  where idCargo = 1034002608
				--SELECT * FROM #tmpPagosTot where idCargo = 1034002608  

				--SELECT * FROM #SoporteNotasCreditoFactEmb
				--SELECT * FROM #SoporteNotasCreditoFactAnt
				--SELECT * FROM #SoporteDetalleDepositos
				------SELECT * FROM #Pagos







		-------------------facturacion
		--drop table #temp0

		select	b.fechaFactura,  a.*,
				b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, 
				/*DATE*/(b.fechavenceNormal) AS fechavenceNormal, 
				b.diasPlazoConf, 
				/*DATE*/(b.FechaVenceConf), 
				b.kilosSurtidos, b.impFactura, b.ClaMoneda
		
				,e.claClienteUnico, e.nombreRazonSocial,
				aa.claclienteCuenta, aa.nomclienteCuenta, g.ClaProyecto, g.NomProyecto
		into #temp0
		from #ITK001Remision a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.idfactura
		left join dbo.VtaCatFormaPagoVw c
		on c.claFormaPago = b.claFormaPago
		left join vtasch.VtaCatClienteCuentaVw aa
		on aa.claClienteCuenta = b.claCliente
		left join dbo.VtaCatClienteUnicoCuVw e
		on e.claclienteUnico = aa.claClienteUnico
		left join VtaSch.VtaRelFabricacionProyectoVw f
		on f.IdFabricacion = b.idfabricacion
		left join vtasch.vtaCatProyectoVw g
		on g.claproyecto = f.ClaProyecto


		--sp_tables '%unico%'

		select	fechaFactura,		
				consecutivo,	idfacturaAlfanumerico,	idFactura,	csc,	claestatus,	valorEstatus,	rfcEmisor,	rfcCliente,	uuid,
				claformaPago,	NombreFormaPago,	DiasPlazoNormal,	fechavenceNormal,	diasPlazoConf,	FechaVenceConf,	kilosSurtidos,	impFactura,	ClaMoneda, 
				claClienteUnico, NombreRazonSocial, claclienteCuenta, nomclienteCuenta, ClaProyecto, NomProyecto

		 from #temp0 

		--select * from dbo.ITK001Remision where idfacturaAlfanumerico = 'QH4419'
		-- select * from deaofinet05.ventas.vtasch.vtaTraFacturaVw where idfacturaAlfanumerico in ('QN10924','QH13098')

		-------------------refacturacion

		select	a.IdCargoFE,	a.ClaveCargoFE,	a.EstatusFacturaOrigen,	'' AS ClaArticuloFE,	 SUM(a.KilosSurtidosFE) AS KilosSurtidosFE, 	a.NOrden,	a.IdentificadorRefactura,	
				a.Refactura,	a.EstatusFactura,	 SUM(a.KilosSurtidosRF) AS KilosSurtidosRF, 	a.GrupoProforma,	a.IdProforma,	MAX(a.NoRenglonRefOrigen) AS NoRenglonRefOrigen,	
				MAX(a.NoRenglonRefDestino) AS NoRenglonRefDestino,	 
				SUM(a.KilosSurtidosPF) AS KilosSurtidosPF, 	a.IdReferencia,	 SUM(a.KilosSurtidosRef) AS KilosSurtidosRef, 	
				a.PorcentajeSurtidoPFvsRF,	a.PorcentajeSurtidoRefAnt,	a.PorcentajeSurtidoPresencia,	a.PorcentajeSurtidoPartPF,	a.PorcentajeSurtidoPartFE

				,b.fechaFactura AS fechaRefactura,b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, b.kilosSurtidos, b.impFactura, ClaMoneda
		into #temp01
		from #Refacturaciones a -- dbo.Auditoria_Refacturaciones_ITK a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.IdentificadorRefactura
		left join dbo.VtaCatFormaPagoVw c
		on c.claFormaPago = b.claFormaPago
		GROUP BY a.IdCargoFE,	a.ClaveCargoFE,	a.EstatusFacturaOrigen,	/*ClaArticuloFE, KilosSurtidosFE,*/ 	a.NOrden,	a.IdentificadorRefactura,	a.Refactura,	a.EstatusFactura,	 
				/*KilosSurtidosRF,*/ 	a.GrupoProforma,	a.IdProforma,	/*NoRenglonRefOrigen,	NoRenglonRefDestino,	 KilosSurtidosPF,*/ 	a.IdReferencia,	 /*KilosSurtidosRef,*/ 	
				a.PorcentajeSurtidoPFvsRF,	a.PorcentajeSurtidoRefAnt,	a.PorcentajeSurtidoPresencia,	a.PorcentajeSurtidoPartPF,	a.PorcentajeSurtidoPartFE
				,b.fechaFactura,b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, b.kilosSurtidos, b.impFactura, ClaMoneda



		-------------------Pago
		--drop table #temp
		select b.fechaFactura, a.* 
		into #temp
		from ItkPago a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.idCargo


		select * from #ITK001Remision
		select * from #Refacturaciones
		select * from #temp

		drop table #Auditoria_Itk_lperaza, #ITK001Remision, #Origen, #Facturacion, #Facturacion2, #FactEmbCanceladas, #RefacturasEmbarquePaso
		drop table #RefacturasEmbarqueFinal, #EstatusFacturas, #EstudioRefacturasDirectas, #VtaTraProforma, #VtaTraProformaDet, #VtaRelFacturaProformaDet
		drop table #EstudioRefacturasDirectasDetalle, #Refacturaciones
		DROP TABLE #tmpCargosArch
		DROP TABLE #tmpFactEmb 
		DROP TABLE #tmpFactEmbCtrl
		DROP TABLE #tmpFA
		DROP TABLE #tmpFADetalle 
		DROP TABLE #tmpPagos  
		DROP TABLE #tmpPagosTot  
		DROP TABLE #tmpNotasFactEmb 
		DROP TABLE #tmpNotasFA 
		DROP TABLE #tmpDepositosFactEmb  

		DROP TABLE #SoporteNotasCreditoFactEmb,#SoporteNotasCreditoFactAnt,#SoporteDetalleDepositos--,#Pagos

		--select * from dbo.auditoriaSedena_ITKPagos_lperaza
END
