-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2
-- Created: 2025-01-15 17:27:03.100000
-- Modified: 2025-10-17 16:34:35.840000
-- Original Database: Ingetek_Das

--EXEC Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2
--'Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2'
CREATE PROC Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2
	@VerResultSet	INT = 0
AS
BEGIN

		SET NOCOUNT ON
		---------------------------------------------------------------------------------------------------------------------------
		TRUNCATE TABLE Ingetek_SimuladorFechasPago_Refacturacion_tbl
		TRUNCATE TABLE Ingetek_SimuladorFechasPago_infoParaPagos_tbl
		TRUNCATE TABLE Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl --where claProyecto = 24549

		CREATE TABLE #FactEmbCanceladas
		(idFactura int, idfacturaAlfanumerico varchar(200), valorEstatus varchar(200), claEmpresa int)

		CREATE TABLE #Refacturaciones
		(IdCargoFE	int, ClaveCargoFE	varchar(40), EstatusFacturaOrigen	varchar(40), ClaArticuloFE	int, KilosSurtidosFE	numeric(22,6), CantidadSurtidaFE	numeric(22,6),
		 NOrden	int, IdentificadorRefactura	int, Refactura	varchar(40), EstatusFactura	varchar(40), KilosSurtidosRF	numeric(22,6), GrupoProforma	int, IdProforma	int,
		 NoRenglonRefOrigen	int, NoRenglonRefDestino	int, KilosSurtidosPF	numeric(22,6), IdReferencia	int, KilosSurtidosRef	numeric(22,6), PorcentajeSurtidoPFvsRF	numeric(22,6),
		 PorcentajeSurtidoRefAnt	numeric(22,6), PorcentajeSurtidoPresencia	numeric(22,6), PorcentajeSurtidoPartPF	numeric(22,6), PorcentajeSurtidoPartFE	numeric(22,6),
		 claArticuloRF	int, Motivo	varchar(100), claEmpresa	int, Importe	float )


		--LIMPIO LA DATA DE INGETEK USA PARA TENER ESTATUS CORRECTO DE FACTURAS DE EMBARQUE
		UPDATE t0
		set t0.ValorEstatus = 'Cancelada',
			t0.claestatus = 3
		--SELECT count(1)
		FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl t0
		INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK) ON	T0.idfactura = T1.IdReferencia
		INNER JOIN VTASch.VtaTraGrupoProforma T2 WITH(NOLOCK) ON T2.IdGrupoProforma = T1.IdGrupoProforma AND T2.ClaEstatusEvento = 5 -- Autorizada
		WHERE	T0.claEmpresa = 59 AND T0.valorEstatus = 'Timbrada' --INGETEK USA

		--facturas en proforma No referenciadas a nivel producto
		UPDATE t0
		set t0.ValorEstatus = 'Cancelada',
			t0.claestatus = 3
		--select t0.*
		FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl t0
		INNER JOIN	VTASch.VtaTraGrupoProformaDet T1 (NOLOCK) ON	T0.idfactura = T1.IdReferencia AND T1.clatiporeferencia = 1
		INNER JOIN VTASch.VtaTraGrupoProforma T2 WITH(NOLOCK) ON T2.IdGrupoProforma = T1.IdGrupoProforma AND T2.ClaEstatusEvento = 5 -- Autorizada
		WHERE	T0.claEmpresa = 59 AND T0.valorEstatus = 'Timbrada' --INGETEK USA

		--LIMPIO LA DATA DE INGETEK USA POR ARTICULO PARA TENER ESTATUS CORRECTO DE FACTURAS DE EMBARQUE
		UPDATE t0
		set t0.ValorEstatus = 'Cancelada',
			t0.claestatus = 3
		--SELECT *
		FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl t0
		INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK) ON	T0.idfactura = T1.IdReferencia
		INNER JOIN VTASCh.VtaTraGrupoProforma T2 (NOLOCK) ON T2.IdGrupoProforma = T1.IdGrupoProforma AND T2.ClaEstatusEvento = 5
		WHERE	T0.claEmpresa = 59 AND T0.valorEstatus = 'Timbrada' --INGETEK USA

		--facturas en proforma No referenciadas a nivel producto
		UPDATE t0
		set t0.ValorEstatus = 'Cancelada',
			t0.claestatus = 3
		--select t0.*
		FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl t0
		INNER JOIN	VTASch.VtaTraGrupoProformaDet T1 (NOLOCK) ON	T0.idfactura = T1.IdReferencia AND T1.clatiporeferencia = 1
		INNER JOIN VTASch.VtaTraGrupoProforma T2 WITH(NOLOCK) ON T2.IdGrupoProforma = T1.IdGrupoProforma AND T2.ClaEstatusEvento = 5 -- Autorizada
		WHERE	T0.claEmpresa = 59 AND T0.valorEstatus = 'Timbrada' --INGETEK USA

		--Facturas de Embarque Canceladas (GENERACION TABLA PIVOTE)
		INSERT INTO #FactEmbCanceladas (IdFactura, idfacturaAlfanumerico, valorEstatus, claEmpresa)
		SELECT	DISTINCT  
				idfactura				= T0.idfactura,
				idfacturaAlfanumerico	= T0.idfacturaAlfanumerico,
				ValorEstatus			= T0.ValorEstatus,
				T0.claEmpresa
		FROM	Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl T0 WITH(NOLOCK)
		WHERE	T0.ValorEstatus IN ('Cancelada', 'No Timbrada')
		and idfactura is not null
		--AND  t0.claProyecto = 24549
		
		INSERT INTO #FactEmbCanceladas (IdFactura, idfacturaAlfanumerico, valorEstatus, claEmpresa)
		SELECT	DISTINCT  
				idfactura				= T0.idfactura,
				idfacturaAlfanumerico	= T0.idfacturaAlfanumerico,
				ValorEstatus			= T0.ValorEstatus,
				52 --por el momento solo estimamos en mexico
		FROM	Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl T0 WITH(NOLOCK)
		WHERE	T0.ValorEstatus IN ('Cancelada', 'No Timbrada')
		and T0.idfactura is not null
		--AND  t0.claProyecto = 24549


		----INGETEK USA LO PASO COMPLETO
		--INSERT INTO #FactEmbCanceladas (IdFactura, idfacturaAlfanumerico, valorEstatus)
		--SELECT	DISTINCT  
		--		idfactura				= T0.idfactura,
		--		idfacturaAlfanumerico	= T0.idfacturaAlfanumerico,
		--		ValorEstatus			= T0.ValorEstatus
		--FROM	Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl T0 WITH(NOLOCK)
		--WHERE	T0.claEmpresa = 59 --INGETEK USA
		--and T0.idfactura is not null


		CREATE TABLE 	#RefacturasEmbarquePaso
						( 	IdCargoFE INT,	ClaveCargoFE VARCHAR(40), EstatusFactura VARCHAR(40), --Información Factura Original
							NOrden INT, GrupoProforma INT, IdProforma INT, IdentificadorRefactura INT, Refactura VARCHAR(40), --Información Refactura
							IdReferencia INT, TipoRefactura VARCHAR(40), CsCRefactura bigint, --Información Refactura Sustituye
							claproyecto INT, claEmpresa INT
						)

		CREATE TABLE 	#RefacturasEmbarqueFinal
						( 	IdCargoFE INT, ClaveCargoFE VARCHAR(40), EstatusFacturaOrigen VARCHAR(40), --Información Factura Original
							NOrden INT, GrupoProforma INT, IdProforma INT, IdentificadorRefactura INT, Refactura VARCHAR(40), --Información Refactura
							IdReferencia INT, EstatusFactura VARCHAR(40), TipoRefactura VARCHAR(40), CsCRefactura bigint, --Información Refactura Sustituye
							claproyecto INT, claEmpresa INT
						)

		--Proceso de Carga de Refacturas de Facturas de Embarque
		DECLARE
		@nConsecutivo			INT,
		@nConsecutivoAnterior	INT,
		@nConsecutivoMaximo		INT
	
		--Se inicializa siempre a 1 indicando la Primer Carga de Refacturas
		SELECT	@nConsecutivo	= 1
	
		WHILE	ISNULL(@nConsecutivo, 0) != 0
		BEGIN
		
			--Carga Inicial (@nConsecutivo = 1)
			IF	(ISNULL(@nConsecutivo, 0) = 1)
			BEGIN
				INSERT	INTO #RefacturasEmbarquePaso 
					(IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, 
					IdentificadorRefactura, Refactura, CsCRefactura, IdReferencia, TipoRefactura, claProyecto, claEmpresa)
				SELECT	DISTINCT
					T0.idfactura, T0.idfacturaAlfanumerico, T0.ValorEstatus, @nConsecutivo, T3.IdGrupoProforma, T2.IdProforma, 
					T4.IdFactura, T4.IdFacturaAlfanumerico, t4.CscCFDI, T1.IdReferencia, 'Factura Ligada', T2.claProyecto, T0.claEmpresa
				FROM	#FactEmbCanceladas T0
				INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK) ON	T0.idfactura = T1.IdReferencia
				INNER JOIN	VTASch.VtaTraProforma T2 (NOLOCK) ON T1.IdGrupoProforma	= T2.IdGrupoProforma AND T1.IdProforma = T2.IdProforma
				INNER JOIN	VTASch.VtaTraGrupoProforma T3 (NOLOCK) ON T1.IdGrupoProforma = T3.IdGrupoProforma AND T3.ClaTipoGrupoProforma = 1  AND T3.ClaEstatusEvento = 5
				INNER JOIN	VtaSch.VtaTraFacturaVw T4 (NOLOCK) ON T2.IdFacturaNueva	= T4.IdFactura


				INSERT	INTO #RefacturasEmbarquePaso 
					(IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, 
					IdentificadorRefactura, Refactura, CsCRefactura, IdReferencia, TipoRefactura, claproyecto, claEmpresa)
				SELECT	DISTINCT
					T0.idfactura, T0.idfacturaAlfanumerico, T0.ValorEstatus, @nConsecutivo, T2.IdGrupoProforma, T3.IdProforma,
					T5.IdFactura, T5.IdFacturaAlfanumerico, t5.cscCFDI, T1.IdReferencia, 'Factura Sin Ligar', T3.claProyecto, T0.claEmpresa
				FROM	#FactEmbCanceladas T0
				INNER JOIN	VTASch.VtaTraGrupoProformaDet T1 (NOLOCK) ON T0.idfactura = T1.IdReferencia  AND T1.clatiporeferencia = 1
				INNER JOIN	VTASch.VtaTraGrupoProforma T2 (NOLOCK) ON T1.IdGrupoProforma = T2.IdGrupoProforma AND T2.ClaTipoGrupoProforma = 1 AND T2.ClaEstatusEvento = 5 
				LEFT JOIN	VTASch.VtaTraProforma T3 (NOLOCK) ON T2.IdGrupoProforma = T3.IdGrupoProforma
				LEFT JOIN	VTASch.VtaTraProformaDet T4 (NOLOCK) ON	T2.IdGrupoProforma = T4.IdGrupoProforma AND T3.IdProforma = T4.IdProforma AND T4.IdReferencia = T0.idfactura
				INNER JOIN	VtaSch.VtaTraFacturaVw T5 (NOLOCK) ON T3.IdFacturaNueva	= T5.IdFactura
				WHERE	T4.IdReferencia IS NULL	
				AND		T0.idfactura NOT IN (	SELECT	DISTINCT IdReferencia
												FROM #RefacturasEmbarquePaso RE
													WHERE	NOrden = @nConsecutivo )

				INSERT	INTO #RefacturasEmbarqueFinal 
					(IdCargoFE, ClaveCargoFE, EstatusFacturaOrigen, NOrden, GrupoProforma, IdProforma, 
					IdentificadorRefactura, Refactura, CsCRefactura, IdReferencia, TipoRefactura, claProyecto, claEmpresa, EstatusFactura)
				SELECT	DISTINCT
						T0.IdCargoFE, T0.ClaveCargoFE, T0.EstatusFactura, T0.NOrden, T0.GrupoProforma, T0.IdProforma,
						T0.IdentificadorRefactura, T0.Refactura, t0.cscRefactura, T0.IdReferencia, T0.TipoRefactura, ClaProyecto, T0.claEmpresa, 'Timbrada'
				FROM	#RefacturasEmbarquePaso	T0

			END

			--Carga Posterior (@nConsecutivo = n)
			IF	(ISNULL(@nConsecutivo, 0) >= 2)
			BEGIN
				INSERT	INTO #RefacturasEmbarquePaso 
					(IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, 
					IdentificadorRefactura, Refactura, CsCRefactura, IdReferencia, TipoRefactura, claProyecto, claEmpresa)
				SELECT	DISTINCT
						T0.IdCargoFE, T0.ClaveCargoFE, T0.EstatusFacturaOrigen, @nConsecutivo, T3.IdGrupoProforma, T2.IdProforma,
						T4.IdFactura, T4.IdFacturaAlfanumerico, t4.CscCFDI, T1.IdReferencia, 'Factura Ligada', T2.ClaProyecto, T0.claEmpresa
				FROM	#RefacturasEmbarqueFinal T0
				INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK) ON	T0.IdentificadorRefactura	= T1.IdReferencia
				INNER JOIN	VTASch.VtaTraProforma T2 (NOLOCK) ON T1.IdGrupoProforma	= T2.IdGrupoProforma AND T1.IdProforma = T2.IdProforma
				INNER JOIN	VTASch.VtaTraGrupoProforma T3 (NOLOCK) ON T1.IdGrupoProforma = T3.IdGrupoProforma AND T3.ClaTipoGrupoProforma = 1 AND T3.ClaEstatusEvento = 5
				INNER JOIN	VtaSch.VtaTraFacturaVw T4 (NOLOCK) ON T2.IdFacturaNueva	= T4.IdFactura
				WHERE	T0.NOrden = @nConsecutivoAnterior

				INSERT	INTO #RefacturasEmbarquePaso 
					(IdCargoFE, ClaveCargoFE, EstatusFactura, NOrden, GrupoProforma, IdProforma, 
					IdentificadorRefactura, Refactura, CsCRefactura, IdReferencia, TipoRefactura, claProyecto, claEmpresa)
				SELECT	DISTINCT
						T0.IdCargoFE, T0.ClaveCargoFE, T0.EstatusFacturaOrigen, @nConsecutivo, T2.IdGrupoProforma, T3.IdProforma,
						T5.IdFactura, T5.IdFacturaAlfanumerico, t5.CscCFDI, T1.IdReferencia, 'Factura Sin Ligar', T3.ClaProyecto, T0.claEmpresa
				FROM	#RefacturasEmbarqueFinal T0
				INNER JOIN	VTASch.VtaTraGrupoProformaDet T1 (NOLOCK) ON T0.IdentificadorRefactura = T1.IdReferencia  AND T1.clatiporeferencia = 1
				INNER JOIN	VTASch.VtaTraGrupoProforma T2 (NOLOCK) ON T1.IdGrupoProforma = T2.IdGrupoProforma AND T2.ClaTipoGrupoProforma = 1 AND T2.ClaEstatusEvento = 5
				LEFT JOIN	VTASch.VtaTraProforma T3 (NOLOCK) ON T2.IdGrupoProforma = T3.IdGrupoProforma
				LEFT JOIN	VTASch.VtaTraProformaDet T4 (NOLOCK) ON	T2.IdGrupoProforma = T4.IdGrupoProforma AND	T3.IdProforma = T4.IdProforma AND T4.IdReferencia = T0.IdentificadorRefactura
				INNER JOIN	VtaSch.VtaTraFacturaVw T5 (NOLOCK) ON T3.IdFacturaNueva = T5.IdFactura
				WHERE	T0.NOrden = @nConsecutivoAnterior
				AND		T4.IdReferencia IS NULL	
				AND		T0.IdentificadorRefactura NOT IN (	SELECT	DISTINCT IdReferencia
															FROM	#RefacturasEmbarquePaso RE
															WHERE	NOrden = @nConsecutivo )


				INSERT	INTO #RefacturasEmbarqueFinal 
					(IdCargoFE, ClaveCargoFE, EstatusFacturaOrigen, NOrden, GrupoProforma, IdProforma, 
					IdentificadorRefactura, Refactura, CsCRefactura, IdReferencia, TipoRefactura, ClaProyecto, claEmpresa, EstatusFactura)
				SELECT	DISTINCT
						T0.IdCargoFE, T0.ClaveCargoFE, T0.EstatusFactura, T0.NOrden, T0.GrupoProforma, T0.IdProforma,
						T0.IdentificadorRefactura, T0.Refactura, T0.CsCRefactura, T0.IdReferencia, T0.TipoRefactura, T0.ClaProyecto, T0.claEmpresa, 'Timbrada'
				FROM	#RefacturasEmbarquePaso	T0

			END

			--Validación de siguiente Carga (@nConsecutivo = @nConsecutivo + 1)
			IF	EXISTS(	SELECT	1
						FROM	#RefacturasEmbarquePaso
						WHERE	NOrden = @nConsecutivo)
			BEGIN
				SELECT	@nConsecutivoAnterior	= @nConsecutivo
				SELECT	@nConsecutivo			= @nConsecutivo + 1
			END

			ELSE
			BEGIN
				SELECT	@nConsecutivoMaximo		= @nConsecutivoAnterior
				SELECT	@nConsecutivo			= NULL
			END

			DELETE FROM	#RefacturasEmbarquePaso

		END --while

--SELECT '#RefacturasEmbarqueFinal'
--SELECT	*	FROM	#RefacturasEmbarqueFinal
 
	------------------------------------------------------------------------------------------------------------
	----Inicio: Carga de Estatus de ReFacturas----
		UPDATE	T0
		SET		T0.EstatusFactura	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL	THEN	'Cancelada'
												WHEN	SF.ioestatus IN (1)		THEN	'Timbrada'
												ELSE									'No Timbrada'  END	)
		FROM	#RefacturasEmbarqueFinal T0
		LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) on T0.Refactura = SF.folioerp --SF.csc = t0.CsCRefactura 
		left JOIN	fesch.conn_cancelados SFC WITH(NOLOCK) ON SFC.ioestatus = 3 AND SFC.csc = SF.csc		--T0.Refactura = SFC.folioerp
		WHERE T0.claEmpresa = 52

		--SI EXISTE EN PROFORMA COMO REFERENCIA ENTONCES ESTA CANCELADA
		UPDATE t0 set t0.EstatusFactura = 'Cancelada' --CASE WHEN T3.IdGrupoProforma IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END
		FROM #RefacturasEmbarqueFinal t0 
		INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK) ON	T0.IdentificadorRefactura = T1.IdReferencia
		INNER JOIN	VTASch.VtaTraProforma T2 (NOLOCK) ON T2.IdGrupoProforma = T1.IdGrupoProforma AND T2.IdProforma = T1.IdProforma 
		INNER JOIN VTASCh.VtaTraGrupoProforma T3 (NOLOCK) ON T3.IdGrupoProforma = T2.IdGrupoProforma AND T3.ClaEstatusEvento = 5
		WHERE t0.claEmpresa = 59 


		---------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------------
		--drop table #EstudioRefacturasDirectas
		CREATE TABLE #EstudioRefacturasDirectas
		(IdCargoFE INT, ClaveCargoFE VARCHAR(40), EstatusFacturaOrigen VARCHAR(40), NOrden INT, GrupoProforma INT, IdProforma INT, 
		IdentificadorRefactura INT, Refactura VARCHAR(40), IdReferencia INT, EstatusFactura VARCHAR(40), TipoRefactura VARCHAR(40), claEmpresa INT)

		CREATE NONCLUSTERED INDEX [EstudioRefacturasDirectas_idx1]
		ON [dbo].[#EstudioRefacturasDirectas] ([NOrden])
		INCLUDE ([IdCargoFE],[ClaveCargoFE],[GrupoProforma],[IdProforma],[IdentificadorRefactura],[Refactura],[IdReferencia],[TipoRefactura],[claEmpresa])
		CREATE NONCLUSTERED INDEX [EstudioRefacturasDirectas_idx2]
		ON [dbo].[#EstudioRefacturasDirectas] ([IdCargoFE],[NOrden],[IdReferencia])

		--Carga de Refacturas Ligadas de Forma Directa a Factura
		INSERT INTO	#EstudioRefacturasDirectas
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
				TipoRefactura			=	T0.TipoRefactura,
				T0.claEmpresa
		FROM	#RefacturasEmbarqueFinal T0 --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas T0 WITH(NOLOCK)
		--WHERE	T0.TipoRefactura = 'Factura Ligada'
		--ORDER BY
		--		T0.NOrden DESC, T0.IdentificadorRefactura DESC



		CREATE TABLE #VtaTraGrupoProforma (IdGrupoProforma INT, ClaTipoGrupoProforma INT)
		INSERT INTO #VtaTraGrupoProforma
		SELECT distinct T9.IdGrupoProforma, T9.ClaTipoGrupoProforma 
		FROM #EstudioRefacturasDirectas T0
		INNER JOIN	VtaSch.VtaTraGrupoProforma T9 WITH(NOLOCK) ON	T9.IdGrupoProforma	= T0.GrupoProforma AND T9.ClaEstatusEvento = 5

		--DROP TABLE #VtaTraProforma
		CREATE TABLE #VtaTraProforma (IdGrupoProforma INT, IdProforma INT)
		CREATE NONCLUSTERED INDEX [VtaTraProforma_idx1] ON [dbo].[#VtaTraProforma] ([IdGrupoProforma],[IdProforma])
		INSERT INTO #VtaTraProforma
		SELECT distinct T7.IdGrupoProforma, T7.IdProforma 
		FROM #EstudioRefacturasDirectas T0
		INNER JOIN	VtaSch.VtaTraProforma T7 WITH(NOLOCK) ON T0.GrupoProforma = T7.IdGrupoProforma AND T0.IdProforma = T7.IdProforma
		INNER JOIN #VtaTraGrupoProforma T10 WITH(NOLOCK) ON T10.IdGrupoProforma = T7.IdGrupoProforma

		--DROP TABLE #VtaTraProformaDet 
		CREATE TABLE #VtaTraProformaDet (IdGrupoProforma INT, IdProforma INT, IdRenglon INT, IdReferencia INT, ClaArticulo INT, IdRenglonRef INT, KilosSurtidos FLOAT)
		CREATE NONCLUSTERED INDEX [VtaTraProformaDet_idx1] ON [dbo].[#VtaTraProformaDet] ([IdGrupoProforma],[IdProforma],[IdReferencia])
		INSERT INTO #VtaTraProformaDet
		SELECT distinct T8.IdGrupoProforma, T8.IdProforma, T8.IdRenglon, T8.IdReferencia, T8.ClaArticulo, T8.IdRenglonRef, T8.KilosSurtidos 
		FROM #EstudioRefacturasDirectas T0
		INNER JOIN VtaSch.VtaTraProformaDet T8 WITH(NOLOCK) ON	T0.GrupoProforma = T8.IdGrupoProforma AND T0.IdProforma = T8.IdProforma
		INNER JOIN #VtaTraGrupoProforma T10 WITH(NOLOCK) ON T10.IdGrupoProforma = T8.IdGrupoProforma

		--drop table #VtaRelFacturaProformaDet
		CREATE TABLE #VtaRelFacturaProformaDet (IdProforma INT, IdRenglon INT, IdFactura INT, IdRenglonFactura INT)
		CREATE NONCLUSTERED INDEX [#VtaRelFacturaProformaDet_idx1] ON [dbo].[#VtaRelFacturaProformaDet] ([IdProforma],[IdRenglon],[IdFactura]) INCLUDE ([IdRenglonFactura])
		INSERT INTO #VtaRelFacturaProformaDet
		SELECT distinct T9.IdProforma, T9.IdRenglon, T9.IdFactura, T9.IdRenglonFactura 
		FROM #EstudioRefacturasDirectas T0
		INNER JOIN	VtaSch.VtaRelFacturaProformaDet T9 WITH(NOLOCK) ON	T0.IdProforma		= T9.IdProforma
		INNER JOIN #VtaTraProforma T11 ON T11.IdProforma = T9.IdProforma

		--DROP TABLE #VtaTraGrupoProformaDet
		CREATE TABLE #VtaTraGrupoProformaDet (IdGrupoProforma INT, IdReferencia INT)
		INSERT INTO #VtaTraGrupoProformaDet
		SELECT distinct T9.IdGrupoProforma, T9.IdReferencia 
		FROM #EstudioRefacturasDirectas T0
		INNER JOIN	VtaSch.VtaTraGrupoProformaDet T9 WITH(NOLOCK) ON	T9.IdGrupoProforma = T0.GrupoProforma  AND T9.clatiporeferencia = 1
		INNER JOIN #VtaTraGrupoProforma T10 WITH(NOLOCK) ON T10.IdGrupoProforma = T9.IdGrupoProforma

		---INICIA PROCESO CALCULO DETALLE DE REFACTURACIONES

--------------------------------------------------------------------------------------------------------------------------------
-----------------------------INICIA PROCESO CALCULO DETALLE DE REFACTURACIONES-------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------
		--drop table #EstudioRefacturasDirectasDetalle
		CREATE TABLE #EstudioRefacturasDirectasDetalle
			(
				IdCargoFE INT, ClaveCargoFE VARCHAR(40), ClaArticuloFE INT, KilosSurtidosFE NUMERIC(22,6), CantidadSurtidaFE NUMERIC(22,6), --Información Factura Original
				NOrden INT, IdentificadorRefactura INT, Refactura VARCHAR(40), KilosSurtidosRF NUMERIC(22,6), --Información Refactura
				GrupoProforma INT, IdProforma INT, NoRenglonRefOrigen INT, NoRenglonRefDestino INT, KilosSurtidosPF NUMERIC(22,6), --Información Proforma
				IdReferencia INT, KilosSurtidosRef NUMERIC(22,6), --Información Refactura Sustituye
				PorcentajeSurtidoPFvsRF NUMERIC(22,6), PorcentajeSurtidoRefAnt NUMERIC(22,6), PorcentajeSurtidoPresencia NUMERIC(22,6), --Equivalencia de Porcentaje de Presencia de Factura de Embarque en Refactura
				PorcentajeSurtidoPartPF NUMERIC(22,6),PorcentajeSurtidoPartFE NUMERIC(22,6) --Equivalencia de Porcentaje de Particion de Factura de Embarque en Refactura
				,claArticuloRF INT, Motivo VARCHAR(100), claEmpresa INT
			)


		--Proceso de Llenado de Tabla Detalle: Se inicializa siempre a 1 indicando la Primer Carga de Registros de Detalle de Refacturas
		--DECLARE @nConsecutivo INT, @nConsecutivoMaximo INT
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
						CantidadSurtidaFE			= T2.CantidadSurtida,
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
														END	),
						claArticuloRF = T4.ClaArticulo,
						Motivo = t0.TipoRefactura,
						T0.claEmpresa
				--select *
				FROM	#EstudioRefacturasDirectas T0  -- select * from #EstudioRefacturasDirectas
				INNER JOIN	VtaSch.vtaTraFacturaVw T1 WITH(NOLOCK) ON T0.IdCargoFE = T1.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T2 WITH(NOLOCK) ON T0.IdCargoFE = T2.IdFactura
				INNER JOIN	VtaSch.vtaTraFacturaVw T3 WITH(NOLOCK) ON T0.IdentificadorRefactura = T3.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T4 WITH(NOLOCK) ON T0.IdentificadorRefactura = T4.IdFactura AND T2.ClaArticulo = T4.ClaArticulo
				INNER JOIN	VtaSch.vtaTraFacturaVw T5 WITH(NOLOCK) ON T0.IdReferencia = T5.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T6 WITH(NOLOCK) ON T0.IdReferencia = T6.IdFactura AND T2.ClaArticulo = T6.ClaArticulo
				INNER JOIN	#VtaTraProforma T7 WITH(NOLOCK) ON T0.GrupoProforma = T7.IdGrupoProforma AND T0.IdProforma = T7.IdProforma
				INNER JOIN	#VtaTraProformaDet T8 WITH(NOLOCK) ON T0.GrupoProforma = T8.IdGrupoProforma AND T0.IdProforma = T8.IdProforma AND T0.IdReferencia = T8.IdReferencia AND T2.ClaArticulo  = T8.ClaArticulo AND T6.NumRenglon  = T8.IdRenglonRef AND T2.NumRenglon 
 = T8.IdRenglonRef
				INNER JOIN	#VtaRelFacturaProformaDet T9 WITH(NOLOCK) ON T8.IdProforma = T9.IdProforma AND T8.IdRenglon = T9.IdRenglon AND T4.IdFactura = T9.IdFactura AND T4.NumRenglon  = T9.IdRenglonFactura
				LEFT JOIN	dbo.ArtCatArticuloVw T10 ON T10.ClaTipoInventario = 1 AND T2.ClaArticulo = T10.ClaArticulo
				WHERE T0.NOrden = @nConsecutivo

				INSERT	INTO #EstudioRefacturasDirectasDetalle 
				SELECT	distinct--Información Factura Original
						IdCargoFE					= T0.IdCargoFE, 
						ClaveCargoFE				= T0.ClaveCargoFE, 
						ClaArticuloFE				= T2.ClaArticulo, 
						KilosSurtidosFE				= T2.KilosSurtidos,
						CantidadSurtidaFE			= T2.CantidadSurtida,

						--Información Refactura
						NOrden						= T0.NOrden, 
						IdentificadorRefactura		= T0.IdentificadorRefactura,
						Refactura					= T0.Refactura,
						KilosSurtidosRF				= T4.KilosSurtidos,
						--Proforma
						GrupoProforma				= T0.GrupoProforma, 
						IdProforma					= T0.IdProforma,  
						NoRenglonRefOrigen			= NULL, --T8.IdRenglonRef,			
						NoRenglonRefDestino			= NULL, --T9.IdRenglonFactura,	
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
														END	),
						claArticuloRF = T4.ClaArticulo,
						Motivo = t0.TipoRefactura,
						T0.claEmpresa
				--select *
				FROM	#EstudioRefacturasDirectas T0  -- select * from #EstudioRefacturasDirectas
				INNER JOIN	VtaSch.vtaTraFacturaVw T1 WITH(NOLOCK) ON T0.IdCargoFE = T1.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T2 WITH(NOLOCK) ON T0.IdCargoFE = T2.IdFactura
				INNER JOIN	VtaSch.vtaTraFacturaVw T3 WITH(NOLOCK) ON T0.IdentificadorRefactura = T3.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T4 WITH(NOLOCK) ON T0.IdentificadorRefactura = T4.IdFactura AND T2.ClaArticulo = T4.ClaArticulo
				INNER JOIN	VtaSch.vtaTraFacturaVw T5 WITH(NOLOCK) ON T0.IdReferencia = T5.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T6 WITH(NOLOCK) ON T0.IdReferencia = T6.IdFactura AND T2.ClaArticulo = T6.ClaArticulo
				INNER JOIN #VtaTraGrupoProformaDet GPD WITH(NOLOCK) ON GPD.IdReferencia = t0.IdCargoFE
				INNER JOIN	VTASch.VtaTraGrupoProforma GP (NOLOCK) ON GP.IdGrupoProforma = GPD.IdGrupoProforma AND GP.ClaTipoGrupoProforma = 1  

				INNER JOIN	#VtaTraProforma T7 WITH(NOLOCK) ON T0.GrupoProforma = T7.IdGrupoProforma AND T0.IdProforma = T7.IdProforma
				LEFT JOIN	#VtaTraProformaDet T8 WITH(NOLOCK) ON T0.GrupoProforma = T8.IdGrupoProforma AND T0.IdProforma = T8.IdProforma AND T0.IdReferencia = T8.IdReferencia AND T2.ClaArticulo  = T8.ClaArticulo AND T6.NumRenglon  = T8.IdRenglonRef AND T2.NumRenglon  
= T8.IdRenglonRef

				LEFT JOIN	#VtaRelFacturaProformaDet T9 WITH(NOLOCK) ON T8.IdProforma = T9.IdProforma AND T8.IdRenglon = T9.IdRenglon AND T4.IdFactura = T9.IdFactura AND T4.NumRenglon  = T9.IdRenglonFactura
				LEFT JOIN	dbo.ArtCatArticuloVw T10 ON T10.ClaTipoInventario = 1 AND T2.ClaArticulo = T10.ClaArticulo
				WHERE T0.NOrden = @nConsecutivo
				AND t8.IdReferencia IS NULL

			END

			--Carga Posterior (@nConsecutivo = n)
			IF	(ISNULL(@nConsecutivo, 0) >= 2)
			BEGIN

			print @nConsecutivo

				--Carga de N Nivel de Refacturas (Seperación debido al nivel de relacion que se requiere y aplica solo al primer nivel buscando no generar producto cartesiano)
				INSERT	INTO #EstudioRefacturasDirectasDetalle 
				SELECT	--Información Factura Original
						IdCargoFE					= T0.IdCargoFE, 
						ClaveCargoFE				= T0.ClaveCargoFE, 
						ClaArticuloFE				= T2.ClaArticulo, 
						KilosSurtidosFE				= T2.KilosSurtidos,
						CantidadSurtidaFE			= T2.CantidadSurtida,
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
						PorcentajeSurtidoPartFE		= NULL,
						ClaArticuloRF = T4.ClaArticulo,
						Motivo = T0.TipoRefactura,
						T0.claEmpresa
				FROM	#EstudioRefacturasDirectas T0
				INNER JOIN	VtaSch.vtaTraFacturaVw T1 WITH(NOLOCK) ON T0.IdCargoFE = T1.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T2 WITH(NOLOCK) ON T0.IdCargoFE = T2.IdFactura
				INNER JOIN	VtaSch.vtaTraFacturaVw T3 WITH(NOLOCK) ON T0.IdentificadorRefactura	= T3.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T4 WITH(NOLOCK) ON T0.IdentificadorRefactura = T4.IdFactura AND T2.ClaArticulo = T4.ClaArticulo
				INNER JOIN	VtaSch.vtaTraFacturaVw T5 WITH(NOLOCK) ON T0.IdReferencia = T5.IdFactura
				INNER JOIN	VtaSch.VtaTraFacturaDetVw T6 WITH(NOLOCK) ON T0.IdReferencia = T6.IdFactura AND	T2.ClaArticulo	= T6.ClaArticulo
				INNER JOIN	#VtaTraProforma T7 WITH(NOLOCK) ON T0.GrupoProforma	= T7.IdGrupoProforma AND T0.IdProforma = T7.IdProforma
				INNER JOIN	#VtaTraProformaDet T8 WITH(NOLOCK) ON T0.GrupoProforma	= T8.IdGrupoProforma AND T0.IdProforma = T8.IdProforma AND	T6.IdFactura = T8.IdReferencia AND	T6.ClaArticulo		= T8.ClaArticulo AND	T6.NumRenglon		= T8.IdRenglonRef
				INNER JOIN	#VtaRelFacturaProformaDet T9 WITH(NOLOCK) ON T8.IdProforma = T9.IdProforma AND	T8.IdRenglon = T9.IdRenglon AND	T4.IdFactura = T9.IdFactura AND	T4.NumRenglon		= T9.IdRenglonFactura
				INNER JOIN	#EstudioRefacturasDirectasDetalle T10 ON T0.IdCargoFE = T10.IdCargoFE AND	T0.IdReferencia = T10.IdentificadorRefactura AND T2.ClaArticulo = T10.ClaArticuloFE AND	T8.IdRenglonRef		= T10.NoRenglonRefDestino
				LEFT JOIN	dbo.ArtCatArticuloVw T11 ON	T11.ClaTipoInventario = 1 AND T2.ClaArticulo = T11.ClaArticulo
				WHERE T0.NOrden = @nConsecutivo

				--INSERT	INTO #EstudioRefacturasDirectasDetalle 
				--SELECT	--Información Factura Original
				--		IdCargoFE					= T0.IdCargoFE, 
				--		ClaveCargoFE				= T0.ClaveCargoFE, 
				--		ClaArticuloFE				= T2.ClaArticulo, 
				--		KilosSurtidosFE				= T2.KilosSurtidos,
				--		CantidadSurtidaFE			= T2.CantidadSurtida,
				--		--Información Refactura
				--		NOrden						= T0.NOrden, 
				--		IdentificadorRefactura		= T0.IdentificadorRefactura,
				--		Refactura					= T0.Refactura,
				--		KilosSurtidosRF				= T4.KilosSurtidos,
				--		--Proforma
				--		GrupoProforma				= T0.GrupoProforma, 
				--		IdProforma					= T0.IdProforma,  
				--		NoRenglonRefOrigen			= T8.IdRenglonRef,			
				--		NoRenglonRefDestino			= T9.IdRenglonFactura,	
				--		KilosSurtidosPF				= T8.KilosSurtidos,
				--		--Información Refactura Sustituye
				--		IdReferencia				= NULL,--T0.IdReferencia,
				--		KilosSurtidosRef			= NULL,--T4.KilosSurtidos, --T6.KilosSurtidos,
				--		--Equivalencia de Porcentaje de Presencia de Factura de Embarque en Refactura
				--		PorcentajeSurtidoPFvsRF		= NULL,
				--		PorcentajeSurtidoRefAnt		= NULL,
				--		PorcentajeSurtidoPresencia	= NULL,
				--		--Equivalencia de Porcentaje de Particion de Factura de Embarque en Refactura
				--		PorcentajeSurtidoPartPF		= NULL,
				--		PorcentajeSurtidoPartFE		= NULL,
				--		ClaArticuloRF = T4.ClaArticulo,
				--		Motivo = CASE WHEN t0.TipoRefactura = 'Factura Ligada' THEN 'Producto Nuevo' ELSE t0.TipoRefactura END,
				--		T0.claEmpresa
				----select t3.IdFacturaAlfanumerico, t4.ClaArticulo, t4.NomProductoFac
				--FROM	#EstudioRefacturasDirectas T0
				--INNER JOIN	VtaSch.vtaTraFacturaVw T3 WITH(NOLOCK) ON T0.IdentificadorRefactura	= T3.IdFactura
				--INNER JOIN	VtaSch.VtaTraFacturaDetVw T4 WITH(NOLOCK) ON T0.IdentificadorRefactura = T4.IdFactura --AND T2.ClaArticulo = T4.ClaArticulo

				--LEFT JOIN #EstudioRefacturasDirectasDetalle b
				--ON b.NOrden = T0.NOrden and	b.GrupoProforma = T0.GrupoProforma and b.IdProforma = T0.IdProforma and b.IdentificadorRefactura = T0.IdentificadorRefactura AND b.ClaArticuloFE = T4.claArticulo

				--INNER JOIN	VtaSch.vtaTraFacturaVw T1 WITH(NOLOCK) ON T0.IdCargoFE = T1.IdFactura
				--INNER JOIN	VtaSch.VtaTraFacturaDetVw T2 WITH(NOLOCK) ON T0.IdCargoFE = T2.IdFactura
				--INNER JOIN	VtaSch.vtaTraFacturaVw T5 WITH(NOLOCK) ON T0.IdReferencia = T5.IdFactura
				--INNER JOIN	VtaSch.VtaTraFacturaDetVw T6 WITH(NOLOCK) ON T0.IdReferencia = T6.IdFactura AND	T2.ClaArticulo	= T6.ClaArticulo

				--INNER JOIN	#VtaTraProforma T7 WITH(NOLOCK) ON T0.GrupoProforma	= T7.IdGrupoProforma AND T0.IdProforma = T7.IdProforma
				--INNER JOIN	#VtaTraProformaDet T8 WITH(NOLOCK) ON T0.GrupoProforma	= T8.IdGrupoProforma AND T0.IdProforma = T8.IdProforma 
				----AND	T6.IdFactura = T8.IdReferencia 
				--AND	T4.ClaArticulo		= T8.ClaArticulo --AND	T6.ClaArticulo		= T8.ClaArticulo 
				----AND	T6.NumRenglon		= T8.IdRenglonRef

				--INNER JOIN	#VtaRelFacturaProformaDet T9 WITH(NOLOCK) 
				--ON T8.IdProforma = T9.IdProforma 
				--AND	T8.IdRenglon = T9.IdRenglon 
				--AND	T4.IdFactura = T9.IdFactura 
				--AND	T4.NumRenglon= T9.IdRenglonFactura
				--INNER JOIN	#EstudioRefacturasDirectasDetalle T10 
				--ON T0.IdCargoFE = T10.IdCargoFE 
				----AND	T0.IdReferencia = T10.IdentificadorRefactura 
				--AND T2.ClaArticulo	= T10.ClaArticuloFE 
				----AND	T8.IdRenglonRef	= T10.NoRenglonRefDestino
				--INNER JOIN	dbo.ArtCatArticuloVw T11 ON	T11.ClaTipoInventario = 1 AND T4.ClaArticulo = T11.ClaArticulo
				--WHERE T0.NOrden = @nConsecutivo
				--AND b.ClaArticuloFE IS NULL
				--GROUP BY 
				--		T0.IdCargoFE, T0.ClaveCargoFE, T2.ClaArticulo, T2.KilosSurtidos, T2.CantidadSurtida, T0.NOrden,  T0.IdentificadorRefactura, T0.Refactura, T4.KilosSurtidos,
				--		T0.GrupoProforma,  T0.IdProforma,   T8.IdRenglonRef, T9.IdRenglonFactura, T8.KilosSurtidos, T4.ClaArticulo, t0.TipoRefactura, T0.claEmpresa
			END

			SELECT	@nConsecutivo	= @nConsecutivo + 1
		END
		--Proceso de Llenado de Tabla Detalle: Se inicializa siempre a 1 indicando la Primer Carga de Registros de Detalle de Refacturas
		--DECLARE @nConsecutivo INT, @nConsecutivoMaximo INT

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


	 INSERT INTO #Refacturaciones
		SELECT  b.IdCargoFE,		b.ClaveCargoFE,	a.EstatusFacturaOrigen, b.ClaArticuloFE,		b.KilosSurtidosFE, b.CantidadSurtidaFE,	b.NOrden,			
				b.IdentificadorRefactura,	b.Refactura, a.EstatusFactura,	b.KilosSurtidosRF,	
				b.GrupoProforma,	b.IdProforma,		b.NoRenglonRefOrigen,	b.NoRenglonRefDestino,b.KilosSurtidosPF,	b.IdReferencia,	b.KilosSurtidosRef,	
				b.PorcentajeSurtidoPFvsRF,	b.PorcentajeSurtidoRefAnt,	b.PorcentajeSurtidoPresencia,	b.PorcentajeSurtidoPartPF,	
				b.PorcentajeSurtidoPartFE, b.claArticuloRF, b.Motivo, a.claEmpresa, Importe = CAST(NULL AS FLOAT)
		--into #Refacturaciones
		FROM #RefacturasEmbarqueFinal a --deaitknet04.operacion.dbo.ITKReporteRefacturacionVentas a
		inner join #EstudioRefacturasDirectasDetalle b
		ON b.idCargoFe = a.IdCargoFe
		AND b.claveCargoFe = a.claveCargoFe
		AND b.identificadorRefactura = a.identificadorRefactura
		AND b.refactura = a.refactura
		and b.grupoProforma = a.grupoProforma
		and b.idProforma = a.idProforma
		and b.idReferencia = a.idReferencia

		--Para productos o facturas completas no relacionadas al embarque original
		INSERT INTO #Refacturaciones
		SELECT  b.IdCargoFE,		b.ClaveCargoFE,	a.EstatusFacturaOrigen, b.ClaArticuloFE,		b.KilosSurtidosFE, b.CantidadSurtidaFE,	b.NOrden,			
				b.IdentificadorRefactura,	b.Refactura, a.EstatusFactura,	b.KilosSurtidosRF,	
				b.GrupoProforma,	b.IdProforma,		b.NoRenglonRefOrigen,	b.NoRenglonRefDestino,b.KilosSurtidosPF,	b.IdReferencia,	b.KilosSurtidosRef,	
				b.PorcentajeSurtidoPFvsRF,	b.PorcentajeSurtidoRefAnt,	b.PorcentajeSurtidoPresencia,	b.PorcentajeSurtidoPartPF,	
				b.PorcentajeSurtidoPartFE, b.claArticuloRF, b.Motivo, b.claEmpresa, Importe = CAST(NULL AS FLOAT)
		FROM #EstudioRefacturasDirectasDetalle b
		left join #RefacturasEmbarqueFinal a 
		ON b.idCargoFe = a.IdCargoFe
		AND b.claveCargoFe = a.claveCargoFe
		AND b.identificadorRefactura = a.identificadorRefactura
		AND b.refactura = a.refactura
		and b.grupoProforma = a.grupoProforma
		and b.idProforma = a.idProforma
		and b.idReferencia = a.idReferencia
		where a.IdCargoFE is null

	------------------------------------------------------------------------------------------------------------
	----Inicio: Carga de Estatus de ReFacturas----
		UPDATE	T0
		SET		T0.EstatusFactura	= (	CASE WHEN	SFC.SatEstatus IS NOT NULL	THEN	'Cancelada'
												WHEN	SF.ioestatus IN (1)		THEN	'Timbrada'
												ELSE									'No Timbrada'  END	)
		FROM	#Refacturaciones T0
		LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) on T0.Refactura = SF.folioerp --SF.csc = t0.CsCRefactura 
		left JOIN	fesch.conn_cancelados SFC WITH(NOLOCK) ON SFC.ioestatus = 3 AND SFC.csc = SF.csc		--T0.Refactura = SFC.folioerp
		WHERE T0.EstatusFactura IS NULL AND T0.claEmpresa = 52

		--SI EXISTE EN PROFORMA COMO REFERENCIA ENTONCES ESTA CANCELADA
		UPDATE t0 set t0.EstatusFactura =  'Cancelada' --CASE WHEN T3.IdGrupoProforma IS NOT NULL THEN 'Cancelada' ELSE 'Timbrada' END
		FROM #Refacturaciones t0 
		INNER JOIN	VTASch.VtaTraProformaDet T1 (NOLOCK) ON	T0.IdentificadorRefactura = T1.IdReferencia
		INNER JOIN	VTASch.VtaTraProforma T2 (NOLOCK) ON T2.IdGrupoProforma = T1.IdGrupoProforma AND T2.IdProforma = T1.IdProforma 
		INNER JOIN VTASCh.VtaTraGrupoProforma T3 (NOLOCK) ON T3.IdGrupoProforma = T2.IdGrupoProforma AND T3.ClaEstatusEvento = 5
		WHERE t0.claEmpresa = 59 


		---------------------------------------------------------------------------------------------------------------------------
		------------------------------------------------------------------------------------------------------------------------------


--select '#Refacturaciones'
--SELECT * FROM #Refacturaciones
--select * from #RefacturasEmbarqueFinal where claEmpresa = 59 and EstatusFactura is null where refactura = 'VP1317'
--select * from Ingetek_SimuladorFechasPago_infoParaPagos_tbl where idfactura = 1087001317

		-----------------------------------------------------------------------------------------------------------------
		-----------------------------------------------------------------------------------------------------------------
		-----------------------------------------------------------------------------------------------------------------
		--GENERACION DE TABLA PIVOTE PARA EL SIGUIENTE PROCESO DE PAGO Y FECHA DE PAGO
		INSERT INTO  Ingetek_SimuladorFechasPago_infoParaPagos_tbl
		select distinct identificadorRefactura, EstatusFactura, claProyecto,  'RF-idRF'
		FROM #RefacturasEmbarqueFinal
		
		INSERT INTO  Ingetek_SimuladorFechasPago_infoParaPagos_tbl
		select distinct idfactura, valorEstatus, claProyecto, 'idEmbFac'
		FROM Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl 
		where --ValorEstatus IN ('Timbrada') and 
		idfactura not in (select idfactura from Ingetek_SimuladorFechasPago_infoParaPagos_tbl)

		INSERT INTO  Ingetek_SimuladorFechasPago_infoParaPagos_tbl
		select distinct idfactura, valorEstatus, claProyecto, 'idEstFac'
		FROM Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl 
		where --ValorEstatus IN ('Timbrada') and
		idfactura not in (select idfactura from Ingetek_SimuladorFechasPago_infoParaPagos_tbl)

		INSERT INTO  Ingetek_SimuladorFechasPago_infoParaPagos_tbl
		select distinct idCargoFE, EstatusFacturaOrigen, claProyecto, 'RF-idEmbFac'
		FROM #RefacturasEmbarqueFinal
		WHERE idCargoFE not in (select idfactura from Ingetek_SimuladorFechasPago_infoParaPagos_tbl)
		

		INSERT INTO  Ingetek_SimuladorFechasPago_infoParaPagos_tbl
		SELECT 
		T0.idfactura,
		(	CASE WHEN SFC.SatEstatus IS NOT NULL THEN 'Cancelada' WHEN SF.ioestatus IN (1) THEN	'Timbrada' ELSE 'No Timbrada'  END	), 
		NULL AS ClaProyecto, 'idFacIntMoratorio'
		FROM	vtasch.VtaTraFacturaVw T0 WITH(NOLOCK)
		LEFT JOIN Ingetek_SimuladorFechasPago_infoParaPagos_tbl T1 WITH(NOLOCK)
		ON T1.idfactura = T0.idFactura
		LEFT JOIN	FESCH.conn_encabezado SF WITH(NOLOCK) ON T0.idfacturaAlfanumerico collate SQL_Latin1_General_CP1_CI_AS = SF.FolioErp
		LEFT JOIN	fesch.conn_cancelados SFC WITH(NOLOCK) ON SF.Csc = SFC.csc AND SFC.ioestatus = 3 
		where T0.FechaFactura >= '20220101' --and T0.claUbicacion in (select claubicacion from dbo.ticatUbicacion where claEmpresa = 52 )
		AND T1.idfactura IS NULL
		AND SF.ioestatus = 1 and SFC.CSC is null
		and claMovCargo = 4 --FACTURAS X INT.MORATORIOS
		order by claMovCargo
		--------------------------------------------------------------------------------------------------------------------------------


		---REFACTURACION AGRUPADO (SIN DESGLOCE DE PRODUCTO)
		INSERT INTO Ingetek_SimuladorFechasPago_Refacturacion_tbl
		select	a.IdCargoFE,	a.ClaveCargoFE,	a.EstatusFacturaOrigen,	'' AS ClaArticuloFE,	 SUM(a.KilosSurtidosFE) AS KilosSurtidosFE,	a.NOrden,	a.IdentificadorRefactura,	
				a.Refactura,	a.EstatusFactura,	 SUM(a.KilosSurtidosRF) AS KilosSurtidosRF, 	a.GrupoProforma,	a.IdProforma,	MAX(a.NoRenglonRefOrigen) AS NoRenglonRefOrigen,	
				MAX(a.NoRenglonRefDestino) AS NoRenglonRefDestino,	 
				SUM(a.KilosSurtidosPF) AS KilosSurtidosPF, 	a.IdReferencia,	 SUM(a.KilosSurtidosRef) AS KilosSurtidosRef, 	
				AVG(a.PorcentajeSurtidoPFvsRF),	AVG(a.PorcentajeSurtidoRefAnt),	AVG(a.PorcentajeSurtidoPresencia),	AVG(a.PorcentajeSurtidoPartPF),	AVG(a.PorcentajeSurtidoPartFE)

				,b.fechaFactura AS fechaRefactura,b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, b.kilosSurtidos, 
				b.impFactura, b.ClaMoneda, b.ClaCliente, d.NomClienteCuenta, isnull(fab.ClaProyecto,fab1.claProyecto), isnull(proy.NomProyecto, proy1.NomProyecto), b.EsRetieneIva,
				 b.ImpSubTotal, b.ImpDescto, b.ImpSubTotal2, b.ImpIva ,  a.motivo, cuc.ClaClienteUnico, cuc.NombreRazonSocial, ubi.ClaEmpresa
		from #Refacturaciones a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.IdentificadorRefactura
		left join dbo.VtaCatFormaPagoVw c
		on c.claFormaPago = b.claFormaPago
		left join vtasch.VtaCatClienteCuentaVw d
		on d.ClaClienteCuenta = b.ClaCliente
		left join vtasch.VtaTraFabricacion fab with(nolock)
		on fab.IdFabricacion = b.IdFabricacion
		left join vtasch.vtaCatProyectoVw proy with(nolock)
		on proy.ClaProyecto = fab.ClaProyecto
		left join vtasch.VtaTraProforma fab1 with(nolock)
		on fab1.IdFacturaNueva = b.IdFactura
		left join vtasch.vtaCatProyectoVw proy1 with(nolock)
		on proy1.ClaProyecto = fab1.ClaProyecto
		left join dbo.VtaCatClienteUnicoCuVw Cuc with(nolock)
		on cuc.ClaClienteUnico = d.ClaClienteUnico
		left join dbo.ticatUbicacion Ubi with(NOLOCK)
		on ubi.ClaUbicacion = b.ClaUbicacion

		GROUP BY a.IdCargoFE,	a.ClaveCargoFE,	a.EstatusFacturaOrigen,	/*ClaArticuloFE, KilosSurtidosFE,*/ 	a.NOrden,	a.IdentificadorRefactura,	a.Refactura,	a.EstatusFactura,	 
				/*KilosSurtidosRF,*/ 	a.GrupoProforma,	a.IdProforma,	/*NoRenglonRefOrigen,	NoRenglonRefDestino,	 KilosSurtidosPF,*/ 	a.IdReferencia,	 /*KilosSurtidosRef,*/ 	
				--a.PorcentajeSurtidoPFvsRF,	a.PorcentajeSurtidoRefAnt,	a.PorcentajeSurtidoPresencia,	a.PorcentajeSurtidoPartPF,	a.PorcentajeSurtidoPartFE,
				b.fechaFactura,b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, b.kilosSurtidos, 
				b.impFactura, b.ClaMoneda, b.ClaCliente, d.NomClienteCuenta, isnull(fab.ClaProyecto,fab1.claProyecto), isnull(proy.NomProyecto, proy1.NomProyecto), 
				b.EsRetieneIva,	b.ImpSubTotal, b.ImpDescto, b.ImpSubTotal2, b.ImpIva , a.Motivo, cuc.ClaClienteUnico, cuc.NombreRazonSocial, ubi.ClaEmpresa

		---REFACTURACION DETALLE ARTICULO
		INSERT INTO Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl
		select	a.IdCargoFE,	a.ClaveCargoFE,	a.EstatusFacturaOrigen,	ClaArticuloFE,	 a.KilosSurtidosFE, 	a.NOrden,	a.IdentificadorRefactura,	
				a.Refactura,	a.EstatusFactura,	 a.KilosSurtidosRF, 	a.GrupoProforma,	a.IdProforma,	a.NoRenglonRefOrigen,	
				a.NoRenglonRefDestino,	 
				a.KilosSurtidosPF, 	a.IdReferencia,	 a.KilosSurtidosRef, 	
				a.PorcentajeSurtidoPFvsRF,	a.PorcentajeSurtidoRefAnt,	a.PorcentajeSurtidoPresencia,	a.PorcentajeSurtidoPartPF,	a.PorcentajeSurtidoPartFE
				,b.fechaFactura AS fechaRefactura,b.claformaPago, c.NombreFormaPago, b.DiasPlazoNormal, b.fechavenceNormal, b.diasPlazoConf, b.FechaVenceConf, 
				b.kilosSurtidos, b.impFactura, b.ClaMoneda, b.ClaCliente, d.NomClienteCuenta, isnull(fab.ClaProyecto,fab1.claProyecto), isnull(proy.NomProyecto, proy1.NomProyecto),
				b.EsRetieneIva,	b.ImpSubTotal, b.ImpDescto, b.ImpSubTotal2, b.ImpIva , a.Motivo, a.claArticuloRF, cuc.ClaClienteUnico, cuc.NombreRazonSocial, ubi.ClaEmpresa,
				null,null,null,null,null,null,null,null,null,null,null,null, a.CantidadSurtidaFE, null, null, null, null, null, null, null, null
		from #Refacturaciones a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.IdentificadorRefactura
		left join dbo.VtaCatFormaPagoVw c
		on c.claFormaPago = b.claFormaPago
		left join vtasch.VtaCatClienteCuentaVw d
		on d.ClaClienteCuenta = b.ClaCliente
		left join vtasch.VtaTraFabricacion fab with(nolock)
		on fab.IdFabricacion = b.IdFabricacion
		left join vtasch.vtaCatProyectoVw proy with(nolock)
		on proy.ClaProyecto = fab.ClaProyecto
		left join vtasch.VtaTraProforma fab1 with(nolock)
		on fab1.IdFacturaNueva = b.IdFactura
		left join vtasch.vtaCatProyectoVw proy1 with(nolock)
		on proy1.ClaProyecto = fab1.ClaProyecto
		left join dbo.VtaCatClienteUnicoCuVw Cuc with(nolock)
		on cuc.ClaClienteUnico = d.ClaClienteUnico
		left join dbo.ticatUbicacion Ubi with(NOLOCK)
		on ubi.ClaUbicacion = b.ClaUbicacion

		UPDATE a
		set ClaveArticuloFE = b.ClaveArticulo,
			NomArticuloFE = b.NomArticulo
		FROM Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl a with(nolock)
		INNER JOIN dbo.artCatARticuloVw b with(nolock) on b.clatipoInventario = 1  and b.claArticulo = a.ClaArticuloFE

		UPDATE a
		set ClaveArticuloRF = b.ClaveArticulo,
			NomArticuloRF = b.NomArticulo,
			ClaFamilia = b.claFamilia
		FROM Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl a with(nolock)
		INNER JOIN dbo.artCatARticuloVw b with(nolock) on b.clatipoInventario = 1  and b.claArticulo = a.ClaArticuloRF
		
		UPDATE a
		SET CantidadSurtidaRF = b.CantidadSurtida,
			ImpBaseRF = b.ImpBase,
			impVentaNetoRF = b.impVentaNeto,
			importeFacturaRF = b.importeFactura,
			ImpExportaDllsRF = ImpExportaDlls,
			precioExportaRF = b.precioExporta,
			PrecioVentaBaseRF = b.PrecioVentaBase,
			PrecioUnitarioFacturaRF = b.PrecioUnitarioFactura
		FROM Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl a
		INNER JOIN (SELECT idFactura, ClaArticulo, 
						CantidadSurtida=SUM(CantidadSurtida), KilosSurtidos=SUM(KilosSurtidos), 
						ImpBase=SUM(ImpBase), impVentaNeto=SUM(impVentaNeto), importeFactura=SUM(importeFactura), ImpExportaDlls=SUM(ImpExportaDlls),
						precioExporta=AVG(precioExporta), PrecioVentaBase=AVG(PrecioVentaBase), PrecioUnitarioFactura=AVG(PrecioUnitarioFactura)
						--select *
					FROM VtaSch.VtaTraFacturaDetVw
					--WHERE  idfactura = 1028011387
					GROUP BY idFactura, ClaArticulo) b
		ON b.idfactura = a.identificadorRefactura
		AND b.claArticulo = a.ClaArticuloRF

		UPDATE a
		SET CantidadSurtidaFE = b.CantidadSurtida,
			ImpBaseFe = b.ImpBase,
			impVentaNetoFE = b.impVentaNeto,
			importeFacturaFE = b.importeFactura,
			ImpExportaDllsFE = ImpExportaDlls,
			precioExportaFE = b.precioExporta,
			PrecioVentaBaseFE = b.PrecioVentaBase,
			PrecioUnitarioFacturaFE = b.PrecioUnitarioFactura
		FROM Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl a
		INNER JOIN (SELECT idFactura, ClaArticulo, 
						CantidadSurtida=SUM(CantidadSurtida), KilosSurtidos=SUM(KilosSurtidos), 
						ImpBase=SUM(ImpBase), impVentaNeto=SUM(impVentaNeto), importeFactura=SUM(importeFactura), ImpExportaDlls=SUM(ImpExportaDlls),
						precioExporta=AVG(precioExporta), PrecioVentaBase=AVG(PrecioVentaBase), PrecioUnitarioFactura=AVG(PrecioUnitarioFactura)
						--select *
					FROM VtaSch.VtaTraFacturaDetVw
					--WHERE  idfactura = 1028011387
					GROUP BY idFactura, ClaArticulo) b
		ON b.idfactura = a.IdCargoFE
		AND b.claArticulo = a.ClaArticuloRF

		drop table #FactEmbCanceladas, #RefacturasEmbarquePaso
		drop table #RefacturasEmbarqueFinal, #EstudioRefacturasDirectas, #VtaTraProforma, #VtaTraProformaDet, #VtaRelFacturaProformaDet
		drop table #EstudioRefacturasDirectasDetalle, #Refacturaciones
		drop table #VtaTraGrupoProformaDet, #VtaTraGrupoProforma
		

		--Drop a la tabla del paso3 para evitar conflicto por ,cambio en columnas dinamicas
		IF OBJECT_ID('Ingetek_SimuladorFechasPago_Pagos_tbl') IS NOT NULL
			drop table Ingetek_SimuladorFechasPago_Pagos_tbl

		IF OBJECT_ID('ItkPago') IS NOT NULL
			drop table ItkPago
			
		

		SET NOCOUNT OFF
END
