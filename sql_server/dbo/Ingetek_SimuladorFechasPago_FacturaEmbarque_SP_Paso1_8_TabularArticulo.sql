-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo
-- Created: 2025-06-27 15:18:01.967000
-- Modified: 2025-07-16 14:59:11.887000
-- Original Database: Ingetek_Das

CREATE PROC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo
AS
BEGIN
		TRUNCATE TABLE dbo.Ingetek_SimuladorFechasPago_TabularArticulo

		--drop table dbo.Ingetek_SimuladorFechasPago_TabularArticulo
		INSERT INTO dbo.Ingetek_SimuladorFechasPago_TabularArticulo
		SELECT  claUbicacion		= tab.claUbicacion,
				idTabular			= tab.idTabular,
				ClatipoTabular		= tab.ClatipoTabular,
				FechaTabular		= tab.fechatabular,
				claEmpresa			= ubi.claEmpresa,
				ClaTransportista	= tab.ClaTransportista,
				idViaje				= CASE WHEN claTipoTabular = 1 then tab.Referencia1 ELSE NULL END,
				idBoleta			= CASE WHEN claTipoTabular = 2 then tab.Referencia1 ELSE NULL END,
				ClaMoneda			= tab.claMoneda,
				NomMoneda			= mon.NombreCortoMoneda,
				TipoCambio			= par.ParidadMonedaPeso,
				ClaArticulo			= tabdet.claArticulo,
				clavearticulo		= art.claveArticulo,
				nomarticulo			= art.nomArticulo,
				ImporteConvenio		= tabdet.ImporteConvenio,
				ImporteSinIVA		= tabdet.ImporteSinIVA,
				ImporteAgregados	= isnull(tabdet.ImporteSinIVA,0) - isnull(tabdet.ImporteConvenio,0),
				PorcIVA				= tab.PorcIVA,
				PorcRetencion		= tab.PorcRetencion,
				ImportePagarFinal	= NULL,
				NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
		--INTO Ingetek_SimuladorFechasPago_TabularArticulo
		FROM FleSch.FleTraTabular			tab with(nolock)
		INNER JOIN FleSch.FleTraTabularDet	tabDet with(nolock) on tabdet.claubicacion = tab.claubicacion and tabdet.IdTabular = tab.idtabular
		INNER JOIN dbo.tiCatUbicacion Ubi on Ubi.ClaUbicacion = Tab.ClaUbicacion and Ubi.claEmpresa in (52,59)
		LEFT JOIN dbo.ConCatParidad Par WITH(NOLOCK) ON par.ClaMoneda = tab.ClaMoneda and par.FechaParidad = CONVERT(DATE,tab.FechaTabular)
		LEFT JOIN dbo.TesCatMoneda mon WITH (NOLOCK) ON mon.ClaMoneda = Tab.ClaMoneda
		LEFT JOIN dbo.ArtCatArticuloVw art on art.clatipoInventario = 1 and art.ClaArticulo = tabdet.ClaArticulo

		update dbo.Ingetek_SimuladorFechasPago_TabularArticulo
			set ImportePagarFinal = (ImporteConvenio + isnull(ImporteAgregados,0)) +	
									((ImporteConvenio + isnull(ImporteAgregados,0))*(PorcIVA/100)) -
									((ImporteConvenio + isnull(ImporteAgregados,0))*(PorcRetencion/100))
	

		UPDATE a
		set KmsReal				= b.KmsReal,
			MontoKm				= b.MontoKm,
			KmsPagar			= b.KmsPagar,
			EficienciaCarga		= b.EficienciaCarga,
			EficienciaViaje		= b.EficienciaViaje,
			ClaCiudadOrigen		= b.ClaCiudadOrigen,
			NomCiudadOrigen		= b.NomCiudadOrigen,
			ClaCiudadDestino	= b.ClaCiudadDestino,
			NomCiudadDestino	= b.NomCiudadDestino,
			claTransporte		= b.claTransporte,
			NomTransporte		= b.NomTransporte,
			Nomtransportista	= b.Nomtransportista,
			Numtransportista	= b.Numtransportista	
		from dbo.Ingetek_SimuladorFechasPago_TabularArticulo a
		inner join dbo.Ingetek_SimuladorFechasPago_TabularPago b
		on b.claubicacion = a.claUbicacion
		and b.idTabular = a.idTabular

END
