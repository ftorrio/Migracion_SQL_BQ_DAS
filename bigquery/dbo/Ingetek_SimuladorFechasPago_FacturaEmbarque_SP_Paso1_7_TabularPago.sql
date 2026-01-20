-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago
-- Created: 2025-06-02 09:14:24.420000
-- Modified: 2025-07-29 17:12:23.100000
-- Original Database: Ingetek_Das

CREATE PROC [dbo].[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago]
AS
BEGIN

	TRUNCATE TABLE Ingetek_SimuladorFechasPago_TabularPago

--DROP TABLE #TabularPago
--drop table Ingetek_SimuladorFechasPago_Tabular
	INSERT INTO Ingetek_SimuladorFechasPago_TabularPago
    SELECT  idTabular			= tab.idTabular,
			ClatipoTabular		= tab.ClatipoTabular,
			claUbicacion		= tab.claUbicacion,
			claEmpresa			= ubi.claEmpresa,
			idViaje				= CASE WHEN claTipoTabular = 1 then tab.Referencia1 ELSE NULL END,
			idBoleta			= CASE WHEN claTipoTabular = 2 then tab.Referencia1 ELSE NULL END,
			NumGuia				= ftg.NumGuia,  
			ClaTransportista	= tab.ClaTransportista,
			NumTransportista	= CONVERT(INT,NULL),--fct.NumTransportista, 
			NomTransportista	= CONVERT(VARCHAR(200),''),--fct.NomTransportista,  
			NomEstatusGuia		= CONVERT(VARCHAR(50),''),--est.NomEstatusGuia,
			IdConcentrado		= ftg.IdConcentrado,
			FechaCaptura		= ftg.FechaCaptura,
			FechaEstimadaPago	= ftg.FechaEstimadaPago,
			FechaPagoReal		= pol.FechaPagoReal,
			ImporteGuiaSinIVA	= ftg.ImporteGuiaSinIVA,
			ImporteGuiaConIVA	= ftg.ImporteGuiaConIVA,
			PorcRetencion		= tab.PorcRetencion,
			NomMoneda			= mon.NombreCortoMoneda,
			SerieFolio			= LTRIM(RTRIM(ISNULL(ftg.Serie,''))) + ' ' + LTRIM(RTRIM(ISNULL(ftg.Folio,''))),
			IdFolio				= con.IdFolio,
			FechaEstimadaRealPago = CASE WHEN pol.FechaPagoReal IS NULL  THEN ftg.FechaEstimadaPago ELSE pol.FechaPagoReal END,
			ImportePagarFinal	= tab.ImportePagarFinal,
			ImporteRetencion	= Tab.ImporteRetencion,
			ImporteMonitoreo	= tab.ImporteMonitoreo,
			ImporteEquipo		= tab.ImporteEquipo,
			TramiteContable		= pol.IdTramiteConta,     
			TipoCambio			= par.ParidadMonedaPeso,
			ClaMoneda			= tab.claMoneda,
			FechaTabular		= tab.fechatabular,
			PorcIVA				= tab.PorcIVA,
			ImporteIVA			= tab.ImporteIVA,
			tab.ImporteTotalAgregadosAfectaFlete,
			ImporteConvenio		= tab.ImporteConvenio,
			tab.KmsReal,tab.MontoKm,tab.KmsPagar,tab.EficienciaCarga,tab.EficienciaViaje,
			tab.ClaCiudadOrigen,
			NomCiudadOrigen = NULL,
			tab.ClaCiudadDestino,
			NomCiudadDestino = NULL,
			tab.claTransporte,
			NomTransporte = NULL

    FROM     FleSch.FleTraTabular tab WITH (NOLOCK) 
	LEFT	JOIN FleSch.FleTraGuia ftg (NOLOCK) ON  
					tab.claUbicacion = ftg.ClaUbicacion AND
					tab.NumGuia = ftg.NumGuia AND
					tab.ClaTransportista = ftg.ClaTransportista
 --   LEFT    JOIN FleSch.FleCatTransportistaVw fct WITH (NOLOCK) ON --sp_tables '%transportista%' 
 --                   ftg.ClaTransportista    = fct.ClaTransportista AND
 --                   ftg.ClaUbicacion        = fct.ClaUbicacion
    LEFT    JOIN FleSch.FleTraConcentrado con WITH (NOLOCK) ON
                    ftg.ClaUbicacion    = con.ClaUbicacion AND
                    ftg.IdConcentrado   = con.IdConcentrado
    LEFT    JOIN FleSch.FleCxpTraTabular pol WITH (NOLOCK) ON
                    tab.ClaUbicacion    = pol.ClaUbicacion AND
                    tab.IdTabular        = pol.IdTabular
    LEFT JOIN dbo.TesCatMoneda mon WITH (NOLOCK) 
	ON mon.ClaMoneda = Tab.ClaMoneda
	LEFT JOIN dbo.ConCatParidad Par WITH(NOLOCK) 
	ON par.ClaMoneda = tab.ClaMoneda and par.FechaParidad = CONVERT(DATE,tab.FechaTabular)
 --   LEFT    JOIN FleSch.FleCatEstatusGuiaVw est WITH (NOLOCK) ON 
 --                   est.ClaEstatusGuia                = ftg.ClaEstatusGuia
	LEFT JOIN dbo.tiCatUbicacion Ubi
	on Ubi.ClaUbicacion = Tab.ClaUbicacion
    WHERE    tab.ClaUbicacion in (select claubicacion from dbo.tiCatubicacion where claEmpresa IN (52,59))
	ORDER    BY tab.FechaTabular

	UPDATE a
	SET nomCiudadOrigen = b.nomCiudad
	FROM Ingetek_SimuladorFechasPago_TabularPago a WITH(NOLOCK)
	INNER JOIN vtasch.VtaCatCiudad b WITH(NOLOCK)
	ON b.claciudadLegacy = a.claciudadOrigen

	UPDATE a
	SET nomCiudadDestino = b.nomCiudad
	FROM Ingetek_SimuladorFechasPago_TabularPago a WITH(NOLOCK)
	INNER JOIN vtasch.VtaCatCiudad b WITH(NOLOCK)
	ON b.claciudadLegacy = a.claciudadDestino

	UPDATE a
	SET NumTransportista = b.NumTransportistaCen,
		nomTransportista = b.NomTransportistaCen
	FROM Ingetek_SimuladorFechasPago_TabularPago a WITH(NOLOCK)
	INNER JOIN FleSch.FLECatTransportistaCen b WITH(NOLOCK)
	ON b.claTransportistaCen = a.ClaTransportista	

	UPDATE a
	SET nomTransporte = b.nomTransporte
	FROM Ingetek_SimuladorFechasPago_TabularPago a WITH(NOLOCK)
	INNER JOIN FleSch.FLECatTransporteCen b WITH(NOLOCK)
	ON b.claTransporte = a.claTransporte

	/*
	select * into FleSch.FLECatTransporteCen 
	from deaitknet04.itk.dbo.temp

	select * from Ingetek_SimuladorFechasPago_TabularPago
	sp_tables '%transporte%'
		SELECT  idTabular			= tab.idTabular,
				ClatipoTabular		= tab.ClatipoTabular,
				claUbicacion		= tab.claUbicacion,
				claEmpresa			= ubi.claEmpresa,
				idViaje				= CASE WHEN claTipoTabular = 1 then tab.Referencia1 ELSE NULL END,
				idBoleta			= CASE WHEN claTipoTabular = 2 then tab.Referencia1 ELSE NULL END,
				NumGuia				= CONVERT(VARCHAR(30),''),--ftg.NumGuia,  
				ClaTransportista	= CONVERT(INT,NULL),--fct.ClaTransportista,
				NumTransportista	= CONVERT(INT,NULL),--fct.NumTransportista, 
				NomTransportista	= CONVERT(VARCHAR(200),''),--fct.NomTransportista,  
				NomEstatusGuia		= CONVERT(VARCHAR(50),''),--est.NomEstatusGuia,
				IdConcentrado		= CONVERT(INT,NULL),--ftg.IdConcentrado,
				FechaCaptura		= CONVERT(DATETIME,NULL),--ftg.FechaCaptura,
				FechaEstimadaPago	= CONVERT(DATETIME,NULL),--ftg.FechaEstimadaPago,
				FechaPagoReal		= CONVERT(DATETIME,NULL),--pol.FechaPagoReal,
				ImporteGuiaSinIVA	= CONVERT(FLOAT,NULL),--ftg.ImporteGuiaSinIVA,
				ImporteGuiaConIVA	= CONVERT(FLOAT,NULL),--ftg.ImporteGuiaConIVA,
				PorcRetencion		= CONVERT(FLOAT,NULL),--fct.PorcRetencion,
				NomMoneda			= CONVERT(VARCHAR(50),''),--mon.NomMoneda,
				SerieFolio			= CONVERT(VARCHAR(50),''),--LTRIM(RTRIM(ISNULL(ftg.Serie,''))) + ' ' + LTRIM(RTRIM(ISNULL(ftg.Folio,''))),
				IdFolio				= CONVERT(INT,NULL),--con.IdFolio,
				FechaEstimadaRealPago = CONVERT(DATETIME,NULL),--CASE WHEN pol.FechaPagoReal IS NULL  THEN ftg.FechaEstimadaPago ELSE pol.FechaPagoReal END,
				ImportePagarFinal	= tab.ImporteConIVA - tab.ImporteRetencion,
				ImporteRetencion	= Tab.ImporteRetencion,
				ImporteMonitoreo	= tab.ImporteMonitoreo,
				ImporteEquipo		= tab.ImporteEquipo,
				TramiteContable		= CONVERT(INT,NULL)--pol.IdTramiteConta                     
		Into Ingetek_SimuladorFechasPago_TabularPago
		FROM     FleSch.FleTraTabular tab WITH (NOLOCK) 
		--LEFT	JOIN FleSch.FleTraGuia ftg (NOLOCK) ON  --sp_tables '%guia%'
		--				tab.claUbicacion = ftg.ClaUbicacion AND
		--				tab.NumGuia = ftg.NumGuia AND
		--				tab.ClaTransportista = ftg.ClaTransportista
	 --   LEFT    JOIN FleSch.FleCatTransportistaVw fct WITH (NOLOCK) ON
	 --                   ftg.ClaTransportista    = fct.ClaTransportista AND
	 --                   ftg.ClaUbicacion        = fct.ClaUbicacion
	 --   LEFT    JOIN FleSch.FleTraConcentrado con WITH (NOLOCK) ON
	 --                   ftg.ClaUbicacion    = con.ClaUbicacion AND
	 --                   ftg.IdConcentrado   = con.IdConcentrado
	 --   LEFT    JOIN FleSch.FleCxpTraTabular pol WITH (NOLOCK) ON
	 --                   tab.ClaUbicacion    = pol.ClaUbicacion AND
	 --                   tab.IdTabular        = pol.IdTabular
	 --   LEFT    JOIN FleSch.FleTesCatMonedaVw mon WITH (NOLOCK) ON
	 --                   mon.ClaMoneda = ftg.ClaMoneda
	 --   LEFT    JOIN FleSch.FleCatEstatusGuiaVw est WITH (NOLOCK) ON 
	 --                   est.ClaEstatusGuia                = ftg.ClaEstatusGuia
		LEFT JOIN dbo.tiCatUbicacion Ubi
		on Ubi.ClaUbicacion = Tab.ClaUbicacion
		WHERE    tab.ClaUbicacion in (select claubicacion from dbo.tiCatubicacion where claEmpresa IN (52,59))
		ORDER    BY tab.FechaTabular
	
	
	
	*/
END
/*
select top 1000 * from Ingetek_SimuladorFechasPago_TabularPago where claEmpresa = 52 order by fechaTabular desc
select top 1000 numguia,referencia1,claubicacion,* from FleSch.FleTraTabular order by fechaTabular desc
'FleSch.FleTraTabular'
select * from FleSch.FleTraGuia where claubicacion = 438 and numguia = 505
select * from FleSch.FleTraConcentrado where claubicacion = 438 and idconcentrado = 523
select * from FleSch.FleTraGuia where claubicacion = 438 and numguia = 505
FleSch.FleTraConcentrado
FleSch.FleCxpTraTabular
sp_help 'FleSch.FleTraTabularDet'
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD TipoCambio FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD ClaMoneda	INT 
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD Fechatabular	DATETIME
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD PorcIVA FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD ImporteIva FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD ImporteTotalAgregadosAfectaFlete FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD ImporteConvenio FLOAT

ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD KmsReal FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD MontoKm FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD KmsPagar FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD EficienciaCarga FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD EficienciaViaje FLOAT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD ClaCiudadOrigen INT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD NomCiudadOrigen	VARCHAR(100)
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD ClaCiudadDestino INT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD NomCiudadDestino VARCHAR(100)
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD Clatransportista INT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD Nomtransportista VARCHAR(100)
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD claTransporte INT
ALTER TABLE Ingetek_SimuladorFechasPago_TabularPago ADD NomTransporte VARCHAR(100)


				

*/

