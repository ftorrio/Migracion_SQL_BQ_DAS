-- Schema: Carsch
-- Procedure: CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel
-- Created: 2025-03-20 10:14:09.600000
-- Modified: 2025-06-23 13:50:49.313000
-- Original Database: Ingetek_Das

--'CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel '
--EXEC CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel 
CREATE PROC CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel
      @pnClaClienteUnico		INT = NULL, -- al menos uno es requerido (@pnClaClienteUnico o @pnClaCliente)
      @pnClaClienteCuenta		INT = NULL,
	  @pnClaMarca				INT	= 52,
      @psClaveCargoCodificado	VARCHAR(50) = NULL,
      @psIdioma					VARCHAR(20) = 'Spanish',
	  @pnEsValidacion			TINYINT		= 0,
	  @pnExisteFA				TINYINT		= 0 OUTPUT	/*GAA::20181217*/


AS
 BEGIN
	 SET	NOCOUNT ON

		TRUNCATE TABLE Ingetek_SimuladorFechasPago_Anticipo_tbl
	
		/*Tablas temporales */
		CREATE TABLE #tmp (idFactura INT, Factura VARCHAR(20), claClienteUnico INT, NombreRazonSocial VARCHAR(500),
							claClienteCuenta INT, NomClienteCuenta VARCHAR(250), ClaProyecto INT, NomProyecto VARCHAR(200),
							Descripcion VARCHAR(100), FechaCredito DATETIME, FechaContable DATETIME,
						   Moneda VARCHAR(30), impCreditoMonCargo NUMERIC(22,2), ImpCreditoMN NUMERIC(22,2), ImpCargoMonCargo NUMERIC(22,2),  
						   ImpCargoMN NUMERIC(22,2),  ClaMonedaCargo INT, RelProyectoCuenta_Concat VARCHAR(1), claMarca int) 

		CREATE TABLE #tmpCliente(ClaClienteUnico INT, NombreRazonSocial VARCHAR(500), ClaClienteCuenta INT, NomClienteCuenta VARCHAR(500), claMarca int)

		create table #tmpFactsAntCU (idCargo int, claMovCargo int, ImpDisponibleMonCargo numeric(19,2) )
	
		IF @pnClaClienteCuenta <= 0		SET @pnClaClienteCuenta		= NULL
		IF @pnClaClienteUnico <= 0		SET @pnClaClienteUnico		= NULL
		IF @psClaveCargoCodificado = ''	SET @psClaveCargoCodificado	= NULL

		/*Obtener la Factura alfanumerica */
		if isnumeric(@psClaveCargoCodificado) = 1 
		begin 
			select	@psClaveCargoCodificado = ClaveCargoCodificado 
			from	carhiscargo with(nolock)
			where	idCargo = convert(int, @psClaveCargoCodificado)
		end

		/*Obtener clientes y cuentas */
		INSERT INTO #tmpCliente
		SELECT	b.ClaClienteUnico, b.NombreRazonSocial, a.ClaClienteCuenta, a.NomClienteCuenta, a.ClaMarca
		FROM	VtaSch.VtaCatClienteCuentaVw a
		LEFT JOIN dbo.VtaCatClienteUnicoCuVw b
		on b.ClaClienteUnico = a.ClaClienteUnico
		WHERE	(a.ClaClienteCuenta	= @pnClaClienteCuenta	OR @pnClaClienteCuenta IS NULL)
			AND (a.ClaClienteUnico	= @pnClaClienteUnico	OR @pnClaClienteUnico IS NULL)
		AND a.ClaMarca in (52,59) --= @pnClaMarca
		GROUP BY b.ClaClienteUnico, b.NombreRazonSocial, a.ClaClienteCuenta, a.NomClienteCuenta, a.ClaMarca

		/*Facturas validas después de 01/09/2018*/
		insert into #tmpFactsAntCU
		 exec Carsch.CarObtenFactAnticipadas NULL, @psClaveCargoCodificado, @pnClaClienteUnico, @pnClaClienteCuenta, NULL, NULL

--if host_name()='641-LPERAZA'	select '#tmpFactsAntCU' ,* from #tmpFactsAntCU
--if host_name()='641-LPERAZA'	select '#tmpCliente' ,* from #tmpCliente

		INSERT INTO #tmp 
			SELECT
				c.idCargo,
				Factura				= C.ClaveCargoCodificado
				,cc.claClienteUnico
				,cc.NombreRazonSocial
				,CC.ClaClienteCuenta
				,cc.NomClienteCuenta
				,pf.claProyecto
				,proy.NomProyecto
				--,NULL idCredito
				,Descripcion =	 CONVERT(VARCHAR,MO.ClaMovCartera) + ' - ' +
									CASE @psIdioma
										WHEN 'us_english' THEN MO.DescripcionIngles
										ELSE MO.Descripcion
									END
				,FechaCargo
				,FechaContable
				,Moneda		= CONVERT(VARCHAR, C.ClaMonedaCargo) + '-' + mon.NombreMoneda
				,ImpDisponibleMonCargo impCreditoMonCargo
				,ImpDisponibleMonCargo * (ImpCargoMN / ImpCargoMonCargo) ImpCreditoMN
				,c.ImpCargoMonCargo
				,c.ImpCargoMN
				,C.ClaMonedaCargo
				,NULL
				,cc.claMarca
			from		#tmpCliente			cc
				INNER JOIN	carsch.carhiscargo			c	with (nolock)
					ON cc.ClaClienteCuenta	= c.ClaCliente
				INNER JOIN	#tmpFactsAntCU		t
					on c.idCargo = t.idCargo and c.claMovCargo = t.claMovCargo 
				INNER JOIN	carsch.carcatmovcartera			mo with (nolock)
					on	mo.claMovCartera	= c.claMovCargo-- (CASE t.claMovCargo WHEN 7 THEN 107 ELSE 151 END)
				INNER JOIN	dbo.TesCatMoneda	mon with (nolock)
					on c.ClaMonedaCargo		= mon.ClaMoneda
				LEFT JOIN vtasch.VtaTraProforma pf with(nolock)
				on pf.IdFacturaNueva = c.IdCargo
				left join vtasch.vtaCatProyectoVw proy with(nolock)
				on proy.ClaProyecto = pf.ClaProyecto
			where	c.claMovCargo IN (7,10)										/*GAA::201825*/ --FIN
	

		SET @pnExisteFA = 0														/*GAA::20181217*/ --INI	
		IF EXISTS(SELECT TOP 1 *FROM #tmp) AND ISNULL(@pnEsValidacion,0) = 1
		  BEGIN
			SET @pnExisteFA = 1		
														/*GAA::20181217*/ --FIN
			GOTO FinFASP
		  END
		ELSE IF NOT EXISTS(SELECT TOP 1 *FROM #tmp) AND ISNULL(@pnEsValidacion,0) = 1
			GOTO FinFASP


		INSERT INTO Ingetek_SimuladorFechasPago_Anticipo_tbl
		SELECT * FROM #tmp

		--Esta tabla incluye columnas con importe devuelto al cliente
		INSERT INTO Ingetek_SimuladorFechasPago_FADet_tbl
		(
			IdCargo,		ClaMovCargo,	FA,			ClaMonedaCargo,	ImpCargoMonCargo,	ImpCargoMN,		ImpNotaCreditoMonFA,	ImpNotaCreditoMNFA,	ValorNetoPagoFA,	NDeposito,
			FechaDeposito,	ClaMonedaCreditoCargo,	ImpCreditoMonCargo,	ImpCreditoMN,	PorcentajePagoFA,	IdFichaDeposito,	IdAnticipo,	IdCargoFA,		claProyecto,	
			ClaMovCredito,	Observaciones,	nomproyecto,	claClienteCuenta,	nomClienteCuenta,	claClienteUnico,	NombreRazonSocial,	FechaFacturaFA,
			SaldoDisponibleMonCargo, SaldoDisponibleMN, ClaMovCargoFA, claMarca)
		SELECT
			NULL,			NULL,			a.Factura,	a.ClaMonedaCargo,a.ImpCargoMonCargo, a.ImpCargoMN,	NULL,					NULL,				a.ImpCargoMonCargo, NULL,
			NULL,			NULL,					NULL,				NULL,			NULL,				NULL,				NULL,		a.idFactura,	a.ClaProyecto, 
			NULL,			NULL,			a.NomProyecto,	 a.claClienteCuenta, a.NomClienteCuenta,a.claClienteUnico, a.NombreRazonSocial, a.FechaCredito,
			a.impCreditoMonCargo, a.ImpCreditoMN, a.Descripcion, a.claMarca

			--a.FechaContable
		FROM Ingetek_SimuladorFechasPago_Anticipo_tbl a
		LEFT JOIN Ingetek_SimuladorFechasPago_FADet_tbl b
		on b.IdCargoFA = a.idFactura
		WHERE b.idCargoFA is null

		UPDATE b
		SET b.SaldoDisponibleMN			= a.ImpCreditoMN,
			b.SaldoDisponibleMonCargo	= a.impCreditoMonCargo,
			b.ValorNetoPagoFA			= b.ImpCargoMN - b.ImpNotaCreditoMNFA,
			b.claMovCargoFA				= a.Descripcion
		--select b.*
		FROM Ingetek_SimuladorFechasPago_FADet_tbl b
		INNER JOIN Ingetek_SimuladorFechasPago_Anticipo_tbl a
		on b.IdCargoFA = a.idFactura
		WHERE b.SaldoDisponibleMN is null

		UPDATE b
		SET b.FechaDeposito = a.FechaCredito
		--select b.*
		FROM Ingetek_SimuladorFechasPago_FADet_tbl b
		INNER JOIN Ingetek_SimuladorFechasPago_Anticipo_tbl a
		on b.IdCargoFA = a.idFactura
		WHERE b.FechaDeposito is null

		SELECT DISTINCT a.facturaAnticipo, '['+STUFF((
			SELECT DISTINCT '[' + CONVERT(varchar,t1.claProyecto)+'°',t1.nomProyecto+'],[' + CONVERT(varchar,t1.claclienteCuenta)+'°',t1.nomClienteCuenta+'] | '
			FROM Ingetek_SimuladorFechasPago_PagoDet_tbl t1
			WHERE t1.facturaAnticipo = a.FacturaAnticipo
			AND t1.ClaProyecto IS NOT NULL
			FOR XML PATH(''), TYPE
		).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS NombresConcatenados
		INTO #RelAnticipoProyectos
		FROM Ingetek_SimuladorFechasPago_PagoDet_tbl a
		WHERE a.facturaAnticipo IS NOT NULL and a.ClaProyecto IS NOT NULL

		UPDATE a
		SET a.RelProyectoCuenta_Concat = b.NombresConcatenados
		FROM Ingetek_SimuladorFechasPago_FADet_tbl a
		INNER JOIN #RelAnticipoProyectos b
		on b.FacturaAnticipo = a.FA
		WHERE a.claProyecto IS NULL

		UPDATE a
		SET a.RelProyectoCuenta_Concat = b.NombresConcatenados
		FROM Ingetek_SimuladorFechasPago_Anticipo_tbl a
		INNER JOIN #RelAnticipoProyectos b
		on b.FacturaAnticipo = a.Factura
		WHERE a.ClaProyecto IS NULL

	FinFASP:
		/*Quitar tablas temporales */
		DROP TABLE #tmp
		DROP TABLE #tmpCliente
		DROP TABLE #tmpFactsAntCU

	SET NOCOUNT OFF
END
