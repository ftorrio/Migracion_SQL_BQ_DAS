-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1
-- Created: 2025-09-19 15:43:05.887000
-- Modified: 2025-09-19 15:43:05.887000
-- Original Database: Ingetek_Das

--select * from dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_Distribucion_tbl where ClaProyecto = 22809 order by AnioMes, ValorLlaveCriterio
--drop proc dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1 
CREATE PROCEDURE dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1 --_Distribucion_ProyComercial
AS
BEGIN
	SET NOCOUNT ON

	SET LANGUAGE Spanish

	DELETE dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_Distribucion_tbl

     -- TABLA TEMPORAL PARA ALMACENAR LOS MESES Y AÑOS
	 --DROP TABLE #ProyectoAnioMes
    CREATE TABLE #ProyectoAnioMes ( ClaProyecto INT, AnioMes INT, ClaTipoCriterio INT, ClaCriterio INT, ValorLlaveCriterio INT, CantidadFacturada	NUMERIC(22,4) );

	WITH Proy AS
	(
		SELECT DISTINCT
			p.ClaProyecto,
			q.ClaTipoCriterio,
			q.ClaCriterio,
			q.ValorLlaveCriterio,
			FechaInicio = DATEFROMPARTS(YEAR(p.FechaInicioSum), MONTH(p.FechaInicioSum), 1),
			FechaFin   = DATEFROMPARTS(YEAR(COALESCE(p.FechaFinSum, GETDATE())),
									   MONTH(COALESCE(p.FechaFinSum, GETDATE())), 1)
		FROM VtaSch.VtaTraControlProyecto p WITH (NOLOCK)   -- quítale NOLOCK si no lo quieres
		INNER JOIN VtaSch.VtaTraControlProyectoDet q WITH(NOLOCK)
		ON q.ClaProyecto = p.ClaProyecto
	),
	Tally AS
	(
		-- Genera una secuencia amplia de 0..N (ajusta TOP si algún proyecto dura > 600 meses)
		SELECT TOP (600) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
		FROM sys.all_objects a CROSS JOIN sys.all_objects b
	)
	INSERT INTO #ProyectoAnioMes (ClaProyecto, ClaTipoCriterio, ClaCriterio, ValorLlaveCriterio, AnioMes)
	SELECT
		pr.ClaProyecto, pr.ClaTipoCriterio, pr.ClaCriterio, ValorLlaveCriterio, YEAR(DATEADD(MONTH, t.n, pr.FechaInicio)) * 100 + MONTH(DATEADD(MONTH, t.n, pr.FechaInicio))        AS AnioMes
	FROM Proy pr
	JOIN Tally t ON t.n <= DATEDIFF(MONTH, pr.FechaInicio, pr.FechaFin);



	 -- CALCULAR CANTIDAD FACTURADA PARA CADA MES GPO. EST Y ARTICULO
	
	--APLICA PARA EL GRUPO ESTADISITICO 1
	--INSERT INTO #Facturacion (AnioMes, CantidadFacturada)
	UPDATE T1
	SET CantidadFacturada = CantidadSurtida
	FROM #ProyectoAnioMes T1
	INNER JOIN (SELECT AM.ClaProyecto, AM.ValorLlaveCriterio, AM.AnioMes, CantidadSurtida=ISNULL(SUM(ISNULL(FACd.CantidadSurtida, 0)), 0)
				FROM #ProyectoAnioMes AM
				INNER JOIN VtaSch.VtaTraFabricacion FABe WITH (NOLOCK) ON FABe.ClaProyecto = AM.ClaProyecto
				INNER JOIN VtaSch.vtaTraFacturaVw FACe WITH (NOLOCK) ON FACe.IdFabricacion = FABe.IdFabricacion AND YEAR(FACe.FechaFactura) * 100 + MONTH(FACe.FechaFactura) = AM.AnioMes 
					--AND NOT EXISTS (
					--	SELECT 1 
					--	FROM VtaSch.CarHisCreditoVw CR WITH (NOLOCK)
					--	WHERE CR.IdCargo = FACe.IdFactura AND CR.ClaMovCargo = FACe.ClaMovCargo
					--	AND (CR.ClaMovCredito IN (96, 97, 99) -- Cancelación
					--		 OR CR.ClaMovCredito IN (81, 106, 111, 117, 120, 122, 123, 124, 125, 126, 127, 129, 130))
					--)
				INNER JOIN VtaSch.VtaTraFacturaDetVw FACd WITH (NOLOCK) ON FACd.IdFactura = FACe.IdFactura
				INNER JOIN dbo.ArtCatArticuloVw ART WITH (NOLOCK) ON ART.ClaArticulo = FACd.ClaArticulo
				INNER JOIN dbo.VtaCatGrupoEstadistico GPO WITH (NOLOCK) ON GPO.NivelActual = 4 AND GPO.ClaGrupoEstadistico = ART.ClaGpoEstadistico AND GPO.Nivel01 = AM.ValorLlaveCriterio
				WHERE AM.AnioMes IS NOT NULL AND AM.ClaCriterio = 1
				GROUP BY AM.ClaProyecto, AM.ValorLlaveCriterio, AM.AnioMes) T2
	ON T2.ClaProyecto= T1.ClaProyecto AND T2.ValorLlaveCriterio=T1.ValorLlaveCriterio AND T2.AnioMes = T1.AnioMes

	UPDATE T1
	SET CantidadFacturada = CantidadSurtida
	FROM #ProyectoAnioMes T1
	INNER JOIN (SELECT AM.ClaProyecto, AM.ValorLlaveCriterio, AM.AnioMes, CantidadSurtida=ISNULL(SUM(ISNULL(FACd.CantidadSurtida, 0)), 0)
				FROM #ProyectoAnioMes AM
				INNER JOIN VtaSch.VtaTraFabricacion FABe WITH (NOLOCK) ON FABe.ClaProyecto = AM.ClaProyecto
				INNER JOIN VtaSch.vtaTraFacturaVw FACe WITH (NOLOCK) ON FACe.IdFabricacion = FABe.IdFabricacion  AND YEAR(FACe.FechaFactura) * 100 + MONTH(FACe.FechaFactura) = AM.AnioMes
					--AND NOT EXISTS (
					--	SELECT 1 
					--	FROM VtaSch.CarHisCreditoVw CR WITH (NOLOCK)
					--	WHERE CR.IdCargo = FACe.IdFactura AND CR.ClaMovCargo = FACe.ClaMovCargo
					--	AND (CR.ClaMovCredito IN (96, 97, 99) -- Cancelación
					--		 OR CR.ClaMovCredito IN (81, 106, 111, 117, 120, 122, 123, 124, 125, 126, 127, 129, 130))
					--)
				INNER JOIN VtaSch.VtaTraFacturaDetVw FACd WITH (NOLOCK) ON FACd.IdFactura = FACe.IdFactura AND FACd.ClaArticulo = AM.ValorLlaveCriterio
				WHERE AM.AnioMes IS NOT NULL AND AM.ClaCriterio = 2
				--AND AM.ClaProyecto = 22809
				GROUP BY AM.ClaProyecto, AM.ValorLlaveCriterio, AM.AnioMes) T2
	ON T2.ClaProyecto= T1.ClaProyecto AND T2.ValorLlaveCriterio=T1.ValorLlaveCriterio AND T2.AnioMes = T1.AnioMes


    -- OBTENER INFORMACIÓN DETALLADA DEL GRID
		INSERT INTO dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_Distribucion_tbl
		SELECT 
			AM.ClaProyecto,
			CPD.ClaCriterio,
			CRI.NomCriterio, 
			CPD.ValorLlaveCriterio,
			VAL.ClaveStr,
			VAL.Nombre,
			AM.AnioMes,
			CONVERT(VARCHAR, AM.AnioMes / 100) + ' ' + DATENAME(MONTH, CONVERT(DATETIME, CONVERT(VARCHAR, AM.AnioMes * 100 + 1))) AS NomAnioMes,
			CPD.CantidadEstimada,
			ISNULL(AM.CantidadFacturada, 0) AS CantidadFacturada,
			ISNULL(CPD.CantidadEstimada, 0) - ISNULL(AM.CantidadFacturada, 0) AS Diferencia,
			NombreUnidadVenta =		CASE WHEN CPD.ClaCriterio = 1 THEN 'Kg' WHEN CPD.ClaCriterio = 4 THEN UVC.NomUnidad ELSE UNI.NomUnidad	END
		FROM #ProyectoAnioMes AM
		LEFT JOIN VtaSch.VtaTraControlProyectoDet CPD (NOLOCK) ON CPD.ClaProyecto = AM.ClaProyecto AND CPD.ClaTipoCriterio = AM.ClaTipoCriterio AND CPD.ClaCriterio = AM.ClaCriterio AND CPD.ValorLlaveCriterio = AM.ValorLlaveCriterio AND CPD.AnioMes = AM.AnioMes
		LEFT JOIN	VTASch.VtaCatCriterio				CRI WITH(NOLOCK) ON CRI.ClaTipoCriterio = CPD.ClaTipoCriterio AND CRI.ClaCriterio = CPD.ClaCriterio
		LEFT  JOIN	VTASch.VtaCatValorCriterio12Vw		VAL WITH(NOLOCK) ON VAL.ClaCriterio = CPD.ClaCriterio AND VAL.Clave = CPD.ValorLlaveCriterio
		LEFT  JOIN	dbo.ArtCatArticuloVw				ART WITH(NOLOCK) ON ART.ClatipoInventario = 1 AND ART.ClaArticulo = CPD.ValorLlaveCriterio AND CPD.ClaCriterio = 2	-->- 20230508
		LEFT  JOIN	dbo.ArtCatUnidadVw					UNI WITH(NOLOCK) ON UNI.claTipoInventario = 1 AND UNI.ClaUnidad = ART.ClaUnidadBase
		LEFT  JOIN	VTASch.VtaCfgClaveProyectoEspecial	CFG WITH(NOLOCK) ON CPD.ClaCriterio = 4 AND CFG.ClaGpoEstN4 = CPD.ValorLlaveCriterio
		LEFT  JOIN  dbo.ArtCatUnidadVw					UVC WITH(NOLOCK) ON UVC.claTipoInventario = 1 AND UVC.ClaUnidad = CFG.ClaUnidadVenta
		--WHERE AM.ClaProyecto = 22809
		ORDER BY AM.AnioMes

    -- LIMPIAR TABLAS TEMPORALES
    DROP TABLE #ProyectoAnioMes
    
	SET NOCOUNT OFF
END
