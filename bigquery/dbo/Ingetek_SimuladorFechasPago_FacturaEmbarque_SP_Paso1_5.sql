-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5
-- Created: 2025-05-16 12:33:59.463000
-- Modified: 2025-06-19 17:44:50.627000
-- Original Database: Ingetek_Das

CREATE PROCEDURE Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5
AS
BEGIN

	--drop table #tempTiTraUSuario
	SELECT idusuario,email,nombreUsuario=nombreusuario+' '+apellidoPaterno
	into #tempTiTraUSuario
	from dbo.tiTrausuario
		
	--DROP TABLE #TitularCuentaMailAgente
	SELECT claProyecto,age.claAgente,idUsuario=MAX(USR.idUsuario), Email=MAX(USR.Email), nombreusuarioAgente = MAX(age.nomagente+' '+age.apellidopaterno)
	INTO #TitularCuentaMailAgente
	FROM		VTASch.VtaTraControlProyecto	CP	with(NOLOCK)	
	LEFT JOIN	VTASch.VtaCatClienteCuentaVw	CTE	with(NOLOCK) ON CTE.ClaClienteCuenta  = CP.ClaClienteCuenta
	LEFT JOIN	VTASch.VtaCatAgenteWt			AGE	with(NOLOCK) ON AGE.ClaAgente = CTE.ClaAgente
	LEFT JOIN	dbo.TiTraUsuario				USR with(NOLOCK) ON USR.Email = AGE.Email AND USR.BajaLogica = 0
	where claMarca IN (52,59)
	GROUP BY claProyecto,age.claAgente
		

	TRUNCATE TABLE dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_tbl
	--drop table #ProyectoComercial
--	INSERT INTO dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_tbl
	SELECT DISTINCT
			--ENCABEZADO
			 d.claClienteUnico,CCU.NombreRazonSocial,a.ClaClienteCuenta,d.nomClienteCuenta,b.nomConstructora,a.ClaProyecto,a.NomProyecto,CEP.NomEstatusProyecto
			,SEC.ClaSectorProyecto,SEC.NomSectorProyecto,CCP.ClaClasifProyecto,CCP.NomClasifProyecto,CVM.ClaVerticalMarket,CVM.NomVerticalMarket,CFP.ClaFormaPago
			,CFP.NombreFormaPago,MON.NombreMoneda,b.fechaCaptura,b.fechainicioSum,b.fechaFinSum,b.CandadoCantidadMensual,b.DeshabilitarCandadoCantidadMensual
			,b.FechaRevision,b.PctAnticipo,b.PctAmortizacionLineal,PctAmortizacionFinal
			,b.ClaUsuarioCap,		nombreusuarioCap=CONVERT(VARCHAR(150),'') --u1.nombreusuario
			,b.ClaUsuarioAut,		nombreusuarioAut=CONVERT(VARCHAR(150),'') --u2.nombreusuario
			,b.ClaUsuarioAutRgo,	nombreusuarioAutRgo=CONVERT(VARCHAR(150),'') --u3.nombreusuario
			,b.ClaUsuarioMod,		nombreusuarioMod=CONVERT(VARCHAR(150),'') --u4.nombreusuario
			,b.clausuarioVob,		nombreusuarioVob=CONVERT(VARCHAR(150),'') --u5.nombreusuario
			
			,d.ClaAgente,		NombreTitular= CONVERT(VARCHAR(150),'')
			,b.ClaTipoProyecto,	NombreTipoProyecto	= TP.NomTipoProyecto
			,b.ClaTipoZona,		NombreTipoZona		= TZ.Descripcion
			,b.claDestino,		NombreDestino		= EDO.NomEstado 
			,esPesoNorma=0, d.ClaMarca
			----DETALLE
			,cpd.claTipoCriterio
			,CPD.ClaCriterio
			,CRI.NomCriterio
			,CPD.ValorLlaveCriterio
			,ClaveStr=CONVERT(VARCHAR(150),'')--,VAL.ClaveStr
			,Nombre=CONVERT(VARCHAR(150),'')--,VAL.Nombre
			,NombreUnidadVenta = CONVERT(VARCHAR(50),'') --CASE WHEN CPD.ClaCriterio = 1 THEN 'Kg' WHEN CPD.ClaCriterio = 4 THEN UVC.NomUnidad ELSE UNI.NomUnidad	END --CONVERT(VARCHAR(50),'')		--
			,CPD.Precio,CPD.Cantidad
			,Kgs = CONVERT(FLOAT,'') -- CASE WHEN CPD.ClaCriterio = 2 THEN CPD.Cantidad*ART.PesoTeoricoKgs ELSE CPD.Cantidad END  --CONVERT(FLOAT,'')--						
			,CPD.PrecioMP,CPD.AplicaAnticipo
			,ART.ClaUnidadBase,CFG.ClaUnidadVenta
			,b.FechaVoBo,b.FechaFinPro,b.FechaAutoriza,b.FechaInicioPro,b.FechaUltimaMod,b.FechaAutorizaRgo,b.FechaVenceCotizacion,b.FechaIniciaCotizacion,b.FechaVenceFaltaAdendum
			,b.FechaVenceVerificacion,b.FechaIniciaVerificacion, Art.PesoTeoricoKgs, NomUnidad_UVC = UVC.NomUnidad,  NomUnidad_UNI = UNI.NomUnidad, ClaFamilia = ART.ClaFamilia, ART.ClaGpoEstadistico
	INTO #ProyectoComercial
	--INTO dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_tbl
	--select a.claProyecto--*
	FROM		VtaSch.VtaCatProyectoVw				a WITH(NOLOCK) 
	LEFT JOIN VtaSch.VtaTraControlProyecto			b WITH(NOLOCK)	 ON b.claproyecto = a.claProyecto
	LEFT JOIN	VtaSch.VtaCatClasifProyecto			CLA WITH(NOLOCK) ON CLA.ClaClasifProyecto	= b.ClaClasifProyecto
	LEFT JOIN	VtaSch.VtaCatSectorProyecto			SEC	WITH(NOLOCK) ON SEC.ClaSectorProyecto	= CLA.ClaSectorProyecto
	LEFT JOIN VtaSch.VtaCatEstatusProyecto			CEP WITH(NOLOCK) ON CEP.claEstatusProyecto = b.claEstatus
	LEFT JOIN VtaSch.VtaCatClasifProyecto			CCP WITH(NOLOCK) ON CCP.claSectorProyecto = SEC.claSectorProyecto AND CCP.ClaClasifProyecto = CLA.ClaClasifProyecto
	LEFT JOIN VtaSch.VtaCatVerticalMarket			CVM WITH(NOLOCK) ON CVM.claVerticalMarket = b.ClaVerticalMarket
	LEFT JOIN dbo.VtaCatFormaPagoVw					CFP WITH(NOLOCK) ON CFP.ClaFormaPago = b.claFormaPago
	LEFT JOIN	VtaSch.VtaTraControlProyectoDet		CPD WITH(NOLOCK) ON cpd.claProyecto = a.claProyecto
	LEFT JOIN	VTASch.VtaCatCriterio				CRI WITH(NOLOCK) ON CRI.ClaTipoCriterio = CPD.ClaTipoCriterio AND CRI.ClaCriterio = CPD.ClaCriterio
	LEFT  JOIN	dbo.ArtCatArticuloVw				ART WITH(NOLOCK) ON ART.ClatipoInventario = 1 AND ART.ClaArticulo = CPD.ValorLlaveCriterio AND CPD.ClaCriterio = 2	-->- 20230508
	LEFT  JOIN	dbo.ArtCatUnidadVw					UNI WITH(NOLOCK) ON UNI.claTipoInventario = 1 AND UNI.ClaUnidad = ART.ClaUnidadBase
	LEFT  JOIN	VTASch.VtaCfgClaveProyectoEspecial	CFG WITH(NOLOCK) ON CPD.ClaCriterio = 4 AND CFG.ClaGpoEstN4 = CPD.ValorLlaveCriterio
	LEFT  JOIN  dbo.ArtCatUnidadVw					UVC WITH(NOLOCK) ON UVC.claTipoInventario = 1 AND UVC.ClaUnidad = CFG.ClaUnidadVenta
	LEFT JOIN vtasch.vtaCatClienteCuentaVw			d WITH(NOLOCK)   ON d.claclienteCuenta = a.ClaClienteCuenta
	LEFT JOIN dbo.VtaCatClienteUnicoCuVw			CCU WITH(NOLOCK) ON CCU.claClienteUnico = d.claClienteUnico
	LEFT JOIN dbo.TesCatMoneda						MON WITH(NOLOCK) ON d.ClaMoneda	= MON.ClaMoneda
	LEFT JOIN VtaSch.VtaCatTipoProyecto				TP WITH(NOLOCK) ON TP.clatipoProyecto = b.ClaTipoProyecto
	LEFT JOIN VtaSch.VtaCatTipoZona					TZ WITH(NOLOCK) ON TZ.claTipoZona = b.ClaTipoZona
	LEFT JOIN	VTASch.VtaCatEstadoWtVw				EDO WITH(NOLOCK)ON EDO.ClaEstadoUnico = b.ClaDestino
--	where a.ClaProyecto	= 22911 --22715 --24499-- 24320
	where d.ClaMarca in (52,59)
	--ORDER BY 1,2,4
	


	UPDATE b
	SET		nombreusuarioCap	=u1.nombreusuario,
			nombreusuarioAut	=u2.nombreusuario,
			nombreusuarioAutRgo	=u3.nombreusuario,
			nombreusuarioMod	=u4.nombreusuario,
			nombreusuarioVob	=u5.nombreusuario,
			NombreTitular		=US_AGE.nombreusuarioAgente,
			ClaveStr			=VAL.ClaveStr,
			Nombre				=VAL.Nombre
	FROM #ProyectoComercial b
	LEFT JOIN #tempTiTraUSuario						U1 WITH(NOLOCK) ON U1.idusuario = b.ClaUsuarioCap
	LEFT JOIN #tempTiTraUSuario						U2 WITH(NOLOCK) ON U2.idusuario = b.ClaUsuarioAut
	LEFT JOIN #tempTiTraUSuario						U3 WITH(NOLOCK) ON U3.idusuario = b.ClaUsuarioAutRgo
	LEFT JOIN #tempTiTraUSuario						U4 WITH(NOLOCK) ON U4.idusuario = b.ClaUsuarioMod
	LEFT JOIN #tempTiTraUSuario						U5 WITH(NOLOCK) ON U5.idusuario = b.ClaUsuarioVob
	LEFT JOIN #TitularCuentaMailAgente				US_AGE			ON US_AGE.claProyecto = b.claProyecto AND US_AGE.claAgente = b.claAgente
	LEFT  JOIN	VTASch.VtaCatValorCriterio12Vw		VAL WITH(NOLOCK) ON VAL.ClaCriterio = b.ClaCriterio AND VAL.Clave = b.ValorLlaveCriterio

	UPDATE b
	SET		ClaveStr			=VAL.ClaveStr,
			Nombre				=VAL.Nombre
	FROM #ProyectoComercial b
	LEFT  JOIN	VTASch.VtaCatValorCriterio12Vw		VAL WITH(NOLOCK) ON VAL.ClaCriterio = b.ClaCriterio AND VAL.Clave = b.ValorLlaveCriterio

	----select * from #ProyectoComercial where claProyecto = 22911
	UPDATE b
	SET		NombreUnidadVenta = CASE WHEN ClaCriterio = 1 THEN 'Kg' WHEN ClaCriterio = 4 THEN NomUnidad_UVC ELSE NomUnidad_UNI	END,
			Kgs = CASE WHEN ClaCriterio = 2 THEN (CASE WHEN claFamilia = 518 OR ClaGpoEstadistico = 2550 THEN 0 ELSE Cantidad*PesoTeoricoKgs END)
					ELSE Cantidad END
	FROM #ProyectoComercial b
	--LEFT JOIN	VtaSch.VtaTraControlProyectoDet		CPD WITH(NOLOCK) ON cpd.claProyecto = b.claProyecto
	--LEFT JOIN	VTASch.VtaCatCriterio				CRI WITH(NOLOCK) ON CRI.ClaTipoCriterio = CPD.ClaTipoCriterio AND CRI.ClaCriterio = CPD.ClaCriterio
	--LEFT  JOIN	dbo.ArtCatArticuloVw				ART WITH(NOLOCK) ON ART.ClatipoInventario = 1 AND ART.ClaArticulo = CPD.ValorLlaveCriterio AND CPD.ClaCriterio = 2	-->- 20230508
	--LEFT  JOIN	dbo.ArtCatUnidadVw					UNI WITH(NOLOCK) ON UNI.claTipoInventario = 1 AND UNI.ClaUnidad = ART.ClaUnidadBase
	--LEFT  JOIN	VTASch.VtaCfgClaveProyectoEspecial	CFG WITH(NOLOCK) ON CPD.ClaCriterio = 4 AND CFG.ClaGpoEstN4 = CPD.ValorLlaveCriterio
	--LEFT  JOIN  dbo.ArtCatUnidadVw					UVC WITH(NOLOCK) ON UVC.claTipoInventario = 1 AND UVC.ClaUnidad = CFG.ClaUnidadVenta
	--where b.claProyecto = 22911

	INSERT INTO dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_tbl
	SELECT
		claClienteUnico,NombreRazonSocial, ClaClienteCuenta,nomClienteCuenta,nomConstructora,ClaProyecto,NomProyecto,NomEstatusProyecto,ClaSectorProyecto,NomSectorProyecto,
		ClaClasifProyecto,NomClasifProyecto,ClaVerticalMarket,NomVerticalMarket,ClaFormaPago,NombreFormaPago,NombreMoneda,fechaCaptura,fechainicioSum,fechaFinSum,CandadoCantidadMensual,
		DeshabilitarCandadoCantidadMensual,FechaRevision,PctAnticipo,PctAmortizacionLineal,PctAmortizacionFinal,nombreusuarioCap,nombreusuarioAut,nombreusuarioAutRgo,nombreusuarioMod,
		nombreusuarioVob,ClaAgente,NombreTitular,ClaTipoProyecto,NombreTipoProyecto,ClaTipoZona,NombreTipoZona,claDestino,NombreDestino,esPesoNorma,ClaMarca,claTipoCriterio,ClaCriterio,
		NomCriterio,ValorLlaveCriterio,ClaveStr,Nombre,NombreUnidadVenta,Precio,Cantidad,Kgs,PrecioMP,AplicaAnticipo,
		FechaVoBo,FechaFinPro,FechaAutoriza,FechaInicioPro,FechaUltimaMod,FechaAutorizaRgo,FechaVenceCotizacion,FechaIniciaCotizacion,FechaVenceFaltaAdendum
		,FechaVenceVerificacion,FechaIniciaVerificacion, PesoTeoricoKgs
	FROM #ProyectoComercial

END
