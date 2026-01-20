-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA
-- Created: 2025-07-21 12:27:35.723000
-- Modified: 2025-08-25 14:09:50.750000
-- Original Database: Ingetek_Das

CREATE PROC Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA
AS
BEGIN

	DELETE dbo.Ingetek_SimuladorFechasPago_ASA_tbl
	DELETE dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl
	DELETE Ingetek_SimuladorFechasPago_Rel_ASA_OPE_tbl
	DELETE Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl

--------------------------------PRODUCCION ASA-----------------------------------------
---------------------------------------------------------------------------------------
	INSERT INTO dbo.Ingetek_SimuladorFechasPago_ASA_tbl
	select	JobKey, JobId,JobName, OrderId, LoadId, ShipID, CtrlCode,
			FabbedWeight=sum(ISNULL(FabbedWeight,BndlWeight)),
			PendingWeight=sum(PendingWeight),
			LoadedWeight=SUM(CASE WHEN LOWER(LastScannedMachDescr) like '%cargador%' THEN ISNULL(TheorWgt,BndlWeight) ELSE 0 END),
			TheorWeight=sum(TheorWgt) , 
			FabbedPct=sum(FabbedWeight)/sum(TheorWgt),
			CargadoPct=SUM(CASE WHEN LOWER(LastScannedOpClass) = 'load' THEN TheorWgt ELSE 0 END)/sum(TheorWgt),
			LastModified=MAX(LastModified),
			LastScannedDate=MAX(LastScannedDate)
	from OpeSch.OpeASAProcessingTag a with(nolock) 
	group by JobKey,JobId,JobName, OrderId, LoadId, ShipID, CtrlCode

	--DROP TABLE dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl
	--select * from dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl where jobid = '24338'
	INSERT INTO dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl
	select	JobKey, JobId,JobName, OrderId, LoadId, ShipID, CtrlCode, ProductID, BarDiam, GradeId, 
			FabbedWeight=sum(ISNULL(FabbedWeight,BndlWeight)),
			PendingWeight=sum(PendingWeight),
			LoadedWeight=SUM(CASE WHEN LOWER(LastScannedMachDescr) like '%cargador%' THEN ISNULL(TheorWgt,BndlWeight) ELSE 0 END),
			TheorWeight=sum(TheorWgt) , 
			FabbedPct=sum(FabbedWeight)/sum(TheorWgt),
			CargadoPct=SUM(CASE WHEN LOWER(LastScannedOpClass) = 'load' THEN TheorWgt ELSE 0 END)/sum(TheorWgt),
			LastModified=MAX(LastModified),
			LastScannedDate=MAX(LastScannedDate)
	from OpeSch.OpeASAProcessingTag a with(nolock) 
	group by JobKey,JobId,JobName, OrderId, LoadId, ShipID, CtrlCode, ProductID, BarDiam, GradeId

----------------------------RELACION ASA-OPE-------------------------------------------
---------------------------------------------------------------------------------------

	--DROP TABLE Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl
	INSERT INTO Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl
			(claUbicacion,	idviaje,	idPlanCarga,	idfabricacion,	idRemision,	
			idRemisionAlfanumerico,	IdFactura,	IdFacturaAlfanumerico,	ClaArticulo,	JobId,	JobName,	ShipId,	OrderId,	ControlCode,	Product,	
			productDescription,	Diameter,	Grade,	CantidadEmbarcada,	PesoEmbarcado,	BentKgs,	StraightKgs,	TotalKgs,	WeightKgs,	DocumentedWeightKgs)
	select	t1.claUbicacion, t1.idviaje, t1.idPlanCarga, a.idfabricacion, idRemision = c.IdFactura, idRemisionAlfanumerico = c.IdFacturaAlfanumerico, c.IdFactura, c.IdFacturaAlfanumerico, a.ClaArticulo, 
			a.JobId, a.JobName, t1.ShipId, a.OrderId, a.ControlCode, a.[Product], a.productDescription, a.Diameter, a.Grade,
			a.CantidadEmbarcada, a.PesoEmbarcado, a.BentKgs, a.StraightKgs, a.TotalKgs, WeightKgs=SUM(a.WeightKgs), DocumentedWeightKgs=SUM(a.DocumentedWeightKgs)
	from OpeSch.OpeRelPlanCargaShipID t1 with(nolock)
	left join OpeSch.OpeRelPlanCargaShipIDDet a with(nolock) on a.claubicacion = t1.claubicacion and a.idplanCarga = t1.idplancarga and a.shipid = t1.shipid COLLATE Modern_Spanish_CI_AS
	left join opesch.opeTraViaje b with(nolock) on b.claubicacion = t1.claUbicacion and b.idPlanCarga = t1.idPlanCarga
	left join opesch.opeTraMovEntsal c with(nolock) on c.claubicacion = b.claUbicacion and c.idviaje = b.idviaje and c.IdFabricacion = a.IdFabricacion and c.ClaMotivoEntrada = 1
	
	group by t1.claUbicacion, t1.idviaje, t1.idPlanCarga, a.idfabricacion, c.IdFactura, c.IdFacturaAlfanumerico, a.ClaArticulo, 
			a.JobId, a.JobName, t1.ShipId, a.OrderId, a.ControlCode, a.[Product], a.productDescription, a.Diameter, a.Grade,
			a.CantidadEmbarcada, a.PesoEmbarcado, a.BentKgs, a.StraightKgs, a.TotalKgs
	ORDER BY t1.claUbicacion, t1.idviaje, t1.idPlanCarga, a.idfabricacion, a.ClaArticulo

	--DROP TABLE Ingetek_SimuladorFechasPago_Rel_ASA_OPE_tbl
	INSERT INTO Ingetek_SimuladorFechasPago_Rel_ASA_OPE_tbl
	SELECT DISTINCT a.claubicacion, a.idviaje, a.IdPlanCarga, a.idremision, a.idRemisionAlfanumerico, a.idfactura, a.idfacturaAlfanumerico, a.shipId
	FROM Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl a with(nolock)

	--------------------CASO 2
	--delete dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl where tipoProceso in (2,3)
	INSERT INTO dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl
		(claUbicacion, Jobid, JobName, ShipId, OrderId, ControlCode, Product, Diameter, Grade, WeightKgs, DocumentedWeightKgs,
		FabbedWeight, PendingWeight, LoadedWeight, TheorWeight, FabbedPct, CargadoPct, LastScannedDate, TipoProceso )
	select 
		-1, a.jobid, a.JobName, a.shipid, a.orderid, a.ctrlCode, a.ProductID, a.BarDiam, a.GradeId, WeightKgs=a.LoadedWeight, DocumentedWeightKgs=a.TheorWeight,
		a.FabbedWeight, a.PendingWeight, a.LoadedWeight, a.TheorWeight, a.FabbedPct, a.CargadoPct, a.LastScannedDate, 2 
	from dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl a
	left join dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl b
	on b.JobId = a.JobId COLLATE  Modern_Spanish_CI_AS 
	and b.ControlCode = a.CtrlCode COLLATE  Modern_Spanish_CI_AS 
	where
	b.ControlCode is null
	and a.JobId is not null


	UPDATE a
	SET a.claUbicacion = b.claUbicacion,
	a.idPlanCarga = b.idPlanCarga,
	a.idviaje = b.idViaje,
	a.TipoProceso = 3
	FROM dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl a
	INNER JOIN dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl b
	ON b.shipId = a.ShipId
	WHERE a.claubicacion = -1 AND a.tipoProceso = 2 AND b.claUbicacion != -1

	UPDATE a
	SET a. JobKey = b.jobKey
	FROM dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl a
	INNER JOIN OpeSch.OpeAsaJob b
	ON b.jobId = a.JobId COLLATE Modern_Spanish_CI_AS

	UPDATE a
	SET a.FabbedWeight = b.FabbedWeight, 
		a.PendingWeight = b.PendingWeight,	
		a.LoadedWeight = b.LoadedWeight,	
		a.TheorWeight = b.TheorWeight,	
		a.FabbedPct = b.FabbedPct,	
		a.CargadoPct = b.CargadoPct,	
		a.LastScannedDate = b.LastScannedDate,
		a.TipoProceso = 4
	FROM dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl a
	INNER JOIN dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl b
	ON b.shipId = a.ShipId COLLATE Modern_Spanish_CI_AS
	AND b.CtrlCode = a.ControlCode COLLATE Modern_Spanish_CI_AS
	AND b.ProductID = a.Product COLLATE Modern_Spanish_CI_AS
	WHERE a.FabbedWeight IS NULL

END


/*
ALTER TABLE dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl ADD JobKey INT
ALTER TABLE dbo.Ingetek_SimuladorFechasPago_ASA_tbl ADD ClaProyecto INT
ALTER TABLE dbo.Ingetek_SimuladorFechasPago_ASA_tbl DROP COLUMN ClaProyecto
sp_tables '%proyecto%'
select * from OpeSch.OpeRelProyectoVtaProyectoASA

select * from dbo.Ingetek_SimuladorFechasPago_ASA_tbl where jobId = '24338'
select Jobid,[Order],[Status],ControlCode,Product, ProductDescr, TotalKgs,BentKgs, StraightKgs, LastModified
--select *
from opesch.OPEASAControlCodeSummary
where controlCode = '4F8M'
order by LastModified desc

--drop table dbo.Ingetek_SimuladorFechasPago_ASA_tbl
--drop table #temp
select	JobKey, JobId,JobName, JobStatusDescr, OrderId, OrderStatus, LoadId, LoadStatusDescr, ShipID, ShipStatusDescr, CtrlCode, ProductId, ProductDescr = CAST(NULL AS VARCHAR(200)),
		FabbedWeight=sum(FabbedWeight),
		PendingWeight=sum(PendingWeight),
		LoadedWeight=SUM(CASE WHEN LastScannedMachDescr like '%Cargador%' THEN TheorWgt ELSE 0 END),
		TheorWeight=sum(TheorWgt) , 
		FabbedPct=sum(FabbedWeight/TheorWgt),
		CargadoPct=SUM((CASE WHEN LastScannedOpClass = 'Load' THEN TheorWgt ELSE 0 END)/TheorWgt),

		StraightFabbedWeight=sum(CASE WHEN BendMachId IS NULL THEN FabbedWeight ELSE 0 END),
		StraightPendingWeight=sum(CASE WHEN BendMachId IS NULL THEN PendingWeight ELSE 0 END),
		StraightLoadedWeight=SUM(CASE WHEN BendMachId IS NULL THEN (CASE WHEN LastScannedMachDescr like '%Cargador%' THEN TheorWgt ELSE 0 END) ELSE 0 END),
		StraightTheorWeight=sum(CASE WHEN BendMachId IS NULL THEN TheorWgt ELSE 0 END) , 
		StraightFabbedPct=sum(CASE WHEN BendMachId IS NULL THEN FabbedWeight/TheorWgt ELSE 0 END),
		StraightCargadoPct=SUM(CASE WHEN BendMachId IS NULL THEN ((CASE WHEN LastScannedOpClass = 'Load' THEN TheorWgt ELSE 0 END)/TheorWgt) ELSE 0 END),

		BentFabbedWeight=sum(CASE WHEN BendMachId IS NOT NULL THEN FabbedWeight ELSE 0 END),
		BentPendingWeight=sum(CASE WHEN BendMachId IS NOT NULL THEN PendingWeight ELSE 0 END),
		BentLoadedWeight=SUM(CASE WHEN BendMachId IS NOT NULL THEN (CASE WHEN LastScannedMachDescr like '%Cargador%' THEN TheorWgt ELSE 0 END) ELSE 0 END),
		BentTheorWeight=sum(CASE WHEN BendMachId IS NOT NULL THEN TheorWgt ELSE 0 END) , 
		BentFabbedPct=sum(CASE WHEN BendMachId IS NOT NULL THEN FabbedWeight/TheorWgt ELSE 0 END),
		BentCargadoPct=SUM(CASE WHEN BendMachId IS NOT NULL THEN ((CASE WHEN LastScannedOpClass = 'Load' THEN TheorWgt ELSE 0 END)/TheorWgt) ELSE 0 END),

		LastModified=MAX(LastModified),
		LastScannedDate=MAX(LastScannedDate),
		ProjShipDate= MAX(ProjShipDate),
		idViaje = CAST(NULL AS INT)
--INTO dbo.Ingetek_SimuladorFechasPago_ASA_tbl
INTO	#temp
--select *
from OpeSch.OpeASAProcessingTag a with(nolock)
--WHERE LoadId = 'MTY25-2298'
group by JobKey, JobId,JobName, JobStatusDescr, OrderId, OrderStatus, LoadId, LoadStatusDescr, ShipID, ShipStatusDescr, CtrlCode, ProductId

UPDATE a
SET idViaje = b.idviaje
FROM #temp a
INNER JOIN (SELECT distinct a.claUbicacion, a.idPlanCarga, a.ShipId, b.idviaje 
			FROM OpeSch.OpeRelPlanCargaShipIDDet a with(nolock)
			INNER JOIN OPeSch.opeTraViaje b with(nolock)
			ON b.claUbicacion = a.claUbicacion
			AND b.IdPlanCarga = a.idPlanCarga) b
ON b.ShipId = a.ShipID

select * from #temp

REM7001

select claUbicacion, idPlanCarga, idfabricacion,OrderId, ShipId, ControlCode, [Product], productDescription, 
		PesoEmbarcado, BentKgs, StraightKgs, TotalKgs, WeightKgs=SUM(WeightKgs), DocumentedWeightKgs=SUM(DocumentedWeightKgs)
--select *
from OpeSch.OpeRelPlanCargaShipIDDet where claubicacion = 325 and idPlanCarga = 16163
group by claUbicacion, idPlanCarga, idfabricacion,OrderId, ShipId, ControlCode, [Product], productDescription, PesoEmbarcado, BentKgs, StraightKgs, TotalKgs



select * from opesch.OpeASAScheduling WITH(NOLOCK) where LoadID = 'MTY25-2298'
select * from opesch.OpeASAProcessingTag WITH(NOLOCK) where LoadID = 'MTY25-2298' order by projShipDate
select * from opesch.OpeASAProcessingTag WITH(NOLOCK) where ShipId = 'REM7001' order by projShipDate
select * from opesch.OpeASAProcessingTag WITH(NOLOCK) where CtrlCode = '4F8M' order by projShipDate


/*
select claProyectoASA, count(claProyectoVta) 
from OpeSch.OpeRelProyectoVtaProyectoASA
group by claProyectoASA
order by claProyectoASA

select * from OpeSch.OpeRelProyectoVtaProyectoASA where claProyectoASA = 1563

select * from OpeSch.OpeASAProcessingTag  where ctrlCode = '4F3Z'

select top 1000 * from dorder by LastModified desc

select * from OpeSch.OpeRelPlanCargaShipID where claubicacion = 325 and idPlanCarga = 16163

select distinct claUbicacion, idPlanCarga, idfabricacion,ControlCode, productDescription  
from OpeSch.OpeRelPlanCargaShipIDDet where claubicacion = 325 and idPlanCarga = 16163

opesch.opeTraViaje


*/

*/