-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_RMA_SP_Paso4
-- Created: 2025-03-10 17:30:39.847000
-- Modified: 2025-04-29 17:18:32.370000
-- Original Database: Ingetek_Das

CREATE PROC dbo.Ingetek_SimuladorFechasPago_RMA_SP_Paso4
AS
BEGIN

	--DROP TABLE Ingetek_SimuladorFechasPago_RMA_tbl
	DELETE Ingetek_SimuladorFechasPago_RMA_tbl

	-- Cantidad RECLAMACIONES TOTAL
	--and r.ClaSituacion not in (7) --Informativos --1-Devolucion, 5-Faltante, 6-Reclamo de Material
	INSERT INTO Ingetek_SimuladorFechasPago_RMA_tbl
    SELECT	proy.claProyecto, rma.idfactura, T4.IdFacturaAlfanumerico, 
			CASE	WHEN r.claSituacion = 1 THEN '1 - Devolución'
					WHEN r.claSituacion = 5 THEN '5 - Faltante'
					WHEN r.claSituacion = 6 THEN '6 - Reclamo de Material'
					WHEN r.claSituacion = 7 THEN '7 - Informativos'
					ELSE CONVERT(VARCHAR,r.claSituacion) END ClaSituacion, 
			REPLACE(r.claReclamacion,'0-','') FolioReclamacion, 
			rma.IdReclamacion, rma.claArticulo, art.ClaveArticulo, art.NomArticulo, rma.cantidad, rma.cantidadKg, rma.Importe, 
			rma.ImporteExcluir, rma.idCredito, R.ClaEstatus, r.DescFinanzas,r.DescProblema,r.Verifico,r.ClaMoneda, 
			r.claUbicacion, Ubi.NombreUbicacion, r.FechaCaptura, r.FechaContable, 1 as Tipo,
			null,null,null,null,null
    FROM       VtaSch.VtaCatProyectoVw		PROY with(NOLOCK)
    INNER JOIN VtaSch.VtaTraFabricacion	FABe With(NoLock) ON PROY.ClaProyecto = FABe.ClaProyecto
    INNER JOIN VtaSch.VtaTraFabricacionDet FABd With(NoLock) ON FABd.IdFabricacion = FABe.IdFabricacion 
    INNER JOIN RMASch.RmaTraReclamacionDet RMA	 with(NOLOCK) ON FABe.IdFabricacion = RMA.ClaFabricacion AND RMA.ClaArticulo = FABd.ClaArticulo
    INNER JOIN RMASch.RmaTraReclamacion	R	 with(NOLOCK) ON R.IdReclamacion = RMA.IdReclamacion AND R.ClaEstatus IN (9,11) and rma.idCredito IS NOT NULL
	INNER JOIN dbo.ArtCatArticuloVw			art	 with(nolock) ON art.ClaTipoInventario = 1 and art.ClaArticulo = rma.claArticulo
	INNER JOIN VtaSch.VtaTraFacturaVw		T4	 with(NOLOCK) ON T4.IdFactura = RMA.idfactura
	INNER JOIN dbo.TiCatUbicacion			Ubi WITH(NOLOCK) ON Ubi.claubicacion = T4.claUbicacion

	UNION

    SELECT	proy.claProyecto, rma.idfactura, T4.IdFacturaAlfanumerico, 
			CASE	WHEN r.claSituacion = 1 THEN '1 - Devolución'
					WHEN r.claSituacion = 5 THEN '5 - Faltante'
					WHEN r.claSituacion = 6 THEN '6 - Reclamo de Material'
					WHEN r.claSituacion = 7 THEN '7 - Informativos'
					ELSE CONVERT(VARCHAR,r.claSituacion) END ClaSituacion, 
			REPLACE(r.claReclamacion,'0-','') FolioReclamacion, 
			rma.IdReclamacion, rma.claArticulo, art.ClaveArticulo, art.NomArticulo, rma.cantidad, rma.cantidadKg, rma.Importe, 
			rma.ImporteExcluir, rma.idCredito, R.ClaEstatus, r.DescFinanzas,r.DescProblema,r.Verifico,r.ClaMoneda, 
			r.claUbicacion, Ubi.NombreUbicacion, r.FechaCaptura, r.FechaContable, 2 as Tipo,
			null,null,null,null,null
    FROM       VtaSch.VtaCatProyectoVw		PROY with(NOLOCK)
	INNER JOIN VTASch.VtaTraProforma		T2 with(NOLOCK) ON T2.claProyecto = PROY.claProyecto				
	INNER JOIN VTASch.VtaTraProformaDet		T1 with(NOLOCK) ON	T1.IdGrupoProforma	= T2.IdGrupoProforma AND T1.IdProforma = T2.IdProforma
	INNER JOIN VTASch.VtaTraGrupoProforma	T3 with(NOLOCK) ON T1.IdGrupoProforma = T3.IdGrupoProforma AND T3.ClaTipoGrupoProforma = 1  
	INNER JOIN VtaSch.VtaTraFacturaVw		T4 with(NOLOCK) ON T2.IdFacturaNueva	= T4.IdFactura
	INNER JOIN RMASch.RmaTraReclamacionDet RMA with(NOLOCK) ON  RMA.idFactura = T2.IdFacturaNueva AND RMA.ClaArticulo = T1.ClaArticulo
    INNER JOIN RMASch.RmaTraReclamacion		R with(NOLOCK) ON R.IdReclamacion = RMA.IdReclamacion AND R.ClaEstatus IN (9,11) and rma.idCredito IS NOT NULL
	INNER JOIN dbo.ArtCatArticuloVw			art with(nolock) ON art.ClaTipoInventario = 1 and art.ClaArticulo = rma.claArticulo
	INNER JOIN dbo.TiCatUbicacion			Ubi WITH(NOLOCK) ON Ubi.claubicacion = T4.claUbicacion
	ORDER BY FechaCaptura
				
	UPDATE a
	set a.nomproyecto = proy.NomProyecto,
		a.claClienteCuenta = d.claclienteCuenta,
		a.nomClienteCuenta = d.NomClienteCuenta,
		a.claClienteUnico = cuc.ClaClienteUnico,
		a.NombreRazonSocial = cuc.NombreRazonSocial
	FROM Ingetek_SimuladorFechasPago_RMA_tbl a
	left join vtasch.vtaTraFacturaVw b
	on b.idFactura = a.idfactura
	left join vtasch.VtaCatClienteCuentaVw d
	on d.ClaClienteCuenta = b.ClaCliente
	left join vtasch.vtaCatProyectoVw proy with(nolock)
	on proy.ClaProyecto = a.ClaProyecto
	left join dbo.VtaCatClienteUnicoCuVw Cuc with(nolock)
	on cuc.ClaClienteUnico = d.ClaClienteUnico

END
