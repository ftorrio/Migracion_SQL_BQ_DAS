-- Schema: Carsch
-- Procedure: CarObtenFactAnticipadas
-- Created: 2025-03-20 09:27:01.963000
-- Modified: 2025-03-20 10:15:58.320000
-- Original Database: Ingetek_Das

--EXEC Carsch.CarObtenFactAnticipadas NULL, NULL, 62531, NULL, NULL, NULL
CREATE proc Carsch.CarObtenFactAnticipadas
    @pnClaEmpresa				INT  = NULL,
	@psClaFactura				VARCHAR(20)  = NULL, 
    @pnClaClienteUnico			INT  = NULL,
    @pnClaClienteCuenta			INT  = NULL, 
	@pnClaOrganizacionFiltro	INT  = NULL, 
    @pnClaNivelFiltro			INT  = NULL, 	
	@PtFechaIniFA				datetime  = null, 
	@PtFechaFinFA				datetime  = null
 AS 
   BEGIN

   --*- BACK: Carsch.CarObtenFactAnticipadas_BACK20181121 
   --*- BACK: Carsch.CarObtenFactAnticipadas_BACK20190717
   --*- /*GAA::20201102*/ En base al ticket #48591 INCLUIR EN LA EXCLUSIÓN DEL SALDO PEND. AMORTIZAR MOV. 111 Y 105 BACK: Carsch.CarObtenFactAnticipadas_BCKP20201102
   --*- /*GAA:20220224*/ --*- Id #13381 -	REGISTRO Y ADMON EN CARTERA DE FACTURA CON AMORTIZACIÓN INCLUIDA. BCKP:   Carsch.CarObtenFactAnticipadas_BCKP20220224 
	SET NOCOUNT ON
		CREATE TABLE #tmpFactAnt (
			IdCargo					INT, 
			ClaMovCargo				INT, 
			ClaFA				VARCHAR(20),
			ImpCargoMonCargo	NUMERIC(19,2),
			SaldoMonCargo		NUMERIC(19,2),
			FechaContable		DATETIME)

		CREATE TABLE #tmpCredsAplicados (
			IdCargoFA			VARCHAR(20),
			ImpCreditoMonCargo	NUMERIC(19,2))

		CREATE TABLE #tmpDsctosAplicados(
			IdCargoFA			VARCHAR(20),
			ImpDesctoMonCargo	NUMERIC(19,2))

		DECLARE @tblCreditoSaldoDisp TABLE (ClaMovCartera	INT)

		DECLARE @nClafactura	INT,
				@tFechaContable DATETIME

		INSERT INTO @tblCreditoSaldoDisp (ClaMovCartera)
		SELECT 116 UNION ALL --Depuración de saldos automática
		SELECT 111 UNION ALL	/*GAA::20201102*/ -- Mat c/problemas Calidad  
		SELECT 105				/*GAA::20201102*/ -- Depuración  

		INSERT INTO @tblCreditoSaldoDisp (ClaMovCartera)
		  SELECT ClaMovCartera
		    FROM CarSch.CarCatEnfoqueMovVw e (NOLOCK)  --sp_tables '%CarCatEnfoqueMov%'
		   WHERE ClaEnfoque= 11 --11 - MOVTOS. CONFIDENCIALES Y DE AJUSTES

		IF (ISNULL(@pnClaEmpresa,0) = 0)		SELECT @pnClaEmpresa = NULL
		IF (ISNULL(@pnClaClienteUnico,0) = 0)	SELECT @pnClaClienteUnico = NULL
		IF (ISNULL(@pnClaClienteCuenta,0) = 0)	SELECT @pnClaClienteCuenta = NULL
		
		IF (ISNULL(@psClaFactura, '') = '')		
			SELECT @nClafactura = NULL
		ELSE	
		 BEGIN	
			SELECT @psClaFactura = replace(@psClaFactura, '-', '')

			IF ISNUMERIC(@psclaFactura) = 1
				SELECT @nClafactura = CAST(@psclaFactura AS INT)
			ELSE
				SELECT @nClafactura = carsch.CarConvetirANUMERICoRemisionFn (@psclaFactura)
		 END		

--if host_name()='mfs-wv'	select '#tmpCredsAplicados', * from #tmpCredsAplicados
		
		-- barriENDo primero los clientes/Marca
		IF (( ISNULL(@pnClaEmpresa, 0) !=0 OR ISNULL(@pnClaClienteUnico, 0) !=0 OR ISNULL(@pnClaClienteCuenta, 0) != 0 OR ISNULL(@pnClaOrganizacionFiltro, 0) != 0 ) AND ISNULL(@nClafactura, 0) = 0 )
		 BEGIN
			PRINT 'barriENDo primero los clientes/Marca'
			----------------------------
			-- CLIENTES -------
			-----------------------------------
			--if host_name()='mfs-wv'	select '#tmpClientesFA'

			CREATE TABLE #tmpClientesFA(ClaCliente INT NULL, CUC VARCHAR(150) NULL, Cuenta VARCHAR(150) NULL, ClaTipoPersona INT NULL) 

			INSERT  INTO #tmpClientesFA
				SELECT  cc.ClaClienteCuenta, 
						'ClaCUC' = CONVERT(VARCHAR, cuc.ClaClienteUnico) + '-' + ISNULL(cuc.NombreRazonSocial, '') + ' ' + ISNULL(cuc.ApellidoPaterno, '') + ' ' + ISNULL(cuc.ApellidoMaterno, ''), 
						'ClaCuenta' = CONVERT(VARCHAR, cc.ClaClienteCuenta) + '-' + ISNULL(cc.NomClienteCuenta, ''), 
						cuc.ClaTipoPersona 
				FROM    vtasch.VtaCatClienteCuentaVw cc WITH(NOLOCK)             
						INNER JOIN  dbo.VtaCatClienteUnicoCuVw cuc WITH(NOLOCK) ON --sp_tables '%clienteunico%'
							cc.ClaClienteUnico = cuc.ClaClienteUnico                                    
				--		INNER JOIN CarSch.CarVtaCatOrganizacionWtVw org WITH(NOLOCK) ON --sp_tables '%catorganizacion%'
				--			cc.ClaZona = org.ClaZona
				--WHERE	(	(	ISNULL(@pnClaNivelFiltro,0) = 0	) 
				--			OR (ISNULL(@pnClaNivelFiltro,0) = 10 AND org.ClaGrupo			= ISNULL(@pnClaOrganizacionFiltro,0))
				--			OR (ISNULL(@pnClaNivelFiltro,0) = 20 AND org.ClaDireccion		= ISNULL(@pnClaOrganizacionFiltro,0))
				--			OR (ISNULL(@pnClaNivelFiltro,0) = 30 AND org.ClaSubDireccion	= ISNULL(@pnClaOrganizacionFiltro,0))
				--			OR (ISNULL(@pnClaNivelFiltro,0) = 40 AND org.ClaGerencia		= ISNULL(@pnClaOrganizacionFiltro,0))
				--			OR (ISNULL(@pnClaNivelFiltro,0) = 50 AND org.ClaZona			= ISNULL(@pnClaOrganizacionFiltro,0))
				--		)
				WHERE
				--AND		
						(	ISNULL(@pnClaClienteCuenta,0) = 0	OR cc.ClaClienteCuenta		= ISNULL(@pnClaClienteCuenta,0)) 
				AND		(	ISNULL(@pnClaClienteUnico,0) = 0	OR cuc.ClaClienteUnico		= ISNULL(@pnClaClienteUnico,0))
				AND     (	ISNULL(@pnClaEmpresa,0) = 0			OR cc.ClaMarca				= ISNULL(@pnClaEmpresa,0))

				--if host_name()='641-LPERAZA'	select '#tmpClientesFA' ,* from #tmpClientesFA

			INSERT INTO #tmpFactAnt (IdCargo, ClaMovCargo, ClaFA, ImpCargoMonCargo,SaldoMonCargo, FechaContable)
				SELECT  IdCargo, 
						ClaMovCargo,
						ClaveCargoCodificado ClaFA,
						ImpCargoMonCargo, 
						SaldoMonCargo,
						FechaContable
				  FROM	CarHisCargo c (NOLOCK) 
				  INNER JOIN #tmpClientesFA cte ON c.ClaCliente = cte.ClaCliente
				 WHERE	FechaContable >= '20180901'
				    and		(	@PtFechaIniFA is null or ( @PtFechaIniFA is not null and FechaContable >= @PtFechaIniFA))
				    and		(	@PtFechaFinFA is null or ( @PtFechaFinFA is not null and FechaContable <  @PtFechaFinFA))

				   AND 	ClaMovCargo IN (7,10) 
				   AND  SaldoMonCargo = 0
				   AND	NOT EXISTS (SELECT TOP 1 1 
									 FROM  CARSch.CarCatEnfoqueMovVw e 
									  INNER JOIN dbo.CarHisCredito cre WITH(NOLOCK) ON  
										e.ClaEnfoque = 1 AND e.ClaMovCartera = cre.ClaMovCredito --*- 1	MOVTOS. DE CORR. DE CARGOS (FACTURAS) 96,97,98,99
										 WHERE c.IdCargo = cre.IdCargo AND c.ClaMovCargo = cre.ClaMovCargo  )	
	
			--if host_name()='641-LPERAZA'	select '#tmpFactAnt' ,* from #tmpFactAnt

			SELECT	@tFechaContable = CONVERT(VARCHAR(8),MIN(FechaContable),112) 
			  FROM  #tmpFactAnt

			INSERT INTO #tmpCredsAplicados
			  SELECT IdCargo, SUM(ImpCreditoMonCargo)
			  	FROM  (SELECT	fa.IdCargo,
								SUM(ImpCreditoMonCargo) ImpCreditoMonCargo
						  FROM  #tmpFactAnt fa INNER JOIN CarHisCredito c (NOLOCK) ON 
									fa.IdCargo = c.IdCargo
								INNER JOIN @tblCreditoSaldoDisp m ON 
									ClaMovCartera = ClaMovCredito
						 WHERE  c.FechaContable >= @tFechaContable 
						 GROUP  BY fa.IdCargo
				         UNION  ALL    
						SELECT	CARSch.CarConvetirANUMERICoRemisionFn(Ref1) IdCargoFA,
								SUM(ImpCreditoMonCargo) ImpCreditoMonCargo
						  FROM  CarHisCredito cc (NOLOCK) 
						 WHERE  FechaContable >= @tFechaContable 
						   AND  ClaMovCredito IN (107,151)
						   AND  LTRIM(RTRIM(Ref1)) IN (SELECT DISTINCT ClaFA FROM #tmpFactAnt)
						   AND  NOT EXISTS (SELECT 	1
											  FROM	CARHISCREDITO cr WITH(NOLOCK)
											 WHERE	cr.idCargo				= cc.idCargo
											   AND	cr.claMovCargo			= cc.claMovCargo 
											   AND 	cr.impCreditoMonCargo	= -cc.impCreditoMonCargo
											   AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cc.idCredito AS VARCHAR))  OR														
													 (LTRIM(RTRIM(cr.ref4)) = CAST(cc.idCredito AS VARCHAR))))
						 GROUP  BY Ref1) cre
			  GROUP	BY IdCargo
			  
			  --if host_name()='641-LPERAZA'	select '#tmpCredsAplicados' ,* from #tmpCredsAplicados

		   -- INSERT INTO #tmpDsctosAplicados										/*GAA::20220224*/
			  --SELECT	c.IdCargo, SUM(ImporteDescuentoMO)
			  --  FROM	#tmpFactAnt c LEFT JOIN CarSch.CarTraCargoFADescuento cd ON
			  -- 				c.IdCargo = IdCargoFA
			  -- GROUP	BY c.IdCargo

			SELECT  c.IdCargo, 
					c.ClaMovCargo, 
					ImpCargoMonCargo - (ISNULL(ImpCreditoMonCargo,0)  + ISNULL(ImpDesctoMonCargo,0)) ImpDisponibleMonCargo 
			 FROM #tmpFactAnt c LEFT JOIN #tmpCredsAplicados cr ON
						c.IdCargo = IdCargoFA 
					LEFT JOIN #tmpDsctosAplicados cd ON 
						c.IdCargo = cd.IdCargoFA

			
			DROP TABLE #tmpClientesFA
		 END
		ELSE
		 BEGIN
		
		--if host_name()='mfs-wv'	select 'Entro #tmpFactAnt'

			INSERT INTO #tmpFactAnt (IdCargo, ClaMovCargo, ClaFA, ImpCargoMonCargo,SaldoMonCargo, FechaContable)
				SELECT  IdCargo, 
						ClaMovCargo,
						ClaveCargoCodificado ClaFA,
						ImpCargoMonCargo, 
						SaldoMonCargo, 
						FechaContable
				FROM	CarHisCargo c (NOLOCK) --INNER JOIN #tmpClientes cte ON c.ClaCliente = cte.ClaCliente
				WHERE	FechaContable >= '20180901'
			    and		(	@PtFechaIniFA is null or ( @PtFechaIniFA is not null and FechaContable >= @PtFechaIniFA))
			    and		(	@PtFechaFinFA is null or ( @PtFechaFinFA is not null and FechaContable <  @PtFechaFinFA))

				AND		ClaMovCargo IN (7,10)
				AND		c.idCargo  =  COALESCE(@nClafactura, c.idCargo)
				AND		SaldoMonCargo = 0
				AND		NOT EXISTS (SELECT TOP 1 1 FROM  CARSch.CarCatEnfoqueMovVw e INNER JOIN dbo.CarHisCredito cre WITH(NOLOCK) ON  
														e.ClaEnfoque = 1 AND e.ClaMovCartera = cre.ClaMovCredito --*- 1	MOVTOS. DE CORR. DE CARGOS (FACTURAS) 96,97,98,99
									WHERE c.IdCargo = cre.IdCargo AND c.ClaMovCargo = cre.ClaMovCargo  )	
			
			SELECT	@tFechaContable = CONVERT(VARCHAR(8),MIN(FechaContable),112) 
			  FROM  #tmpFactAnt

--if host_name()='mfs-wv'	select '#tmpCredsAplicados', * from #tmpCredsAplicados
--if host_name()='mfs-wv'	select '##tmpFactAnt', * from #tmpFactAnt
--sp_tables '%prefijo%'

			INSERT INTO #tmpCredsAplicados
			  SELECT IdCargo, SUM(ImpCreditoMonCargo)
			  	FROM  (SELECT	fa.IdCargo,
								SUM(ImpCreditoMonCargo) ImpCreditoMonCargo
						  FROM  #tmpFactAnt fa INNER JOIN CarHisCredito c (NOLOCK) ON 
									fa.IdCargo = c.IdCargo
								INNER JOIN @tblCreditoSaldoDisp m ON 
									ClaMovCartera = ClaMovCredito
						 WHERE  c.FechaContable >= @tFechaContable 
						 GROUP  BY fa.IdCargo
				         UNION  ALL    
						SELECT	CARSch.CarConvetirANUMERICoRemisionFn(Ref1) IdCargoFA,
								SUM(ImpCreditoMonCargo) ImpCreditoMonCargo
						  FROM  CarHisCredito cc (NOLOCK) 
						 WHERE  FechaContable >= @tFechaContable 
						   AND  ClaMovCredito IN (107,151)
						   AND  LTRIM(RTRIM(Ref1)) IN (SELECT DISTINCT ClaFA FROM #tmpFactAnt)
						   AND  NOT EXISTS (SELECT 	1
											  FROM	CARHISCREDITO cr WITH(NOLOCK)
											 WHERE	cr.idCargo				= cc.idCargo
											 AND	cr.claMovCargo			= cc.claMovCargo 
											   AND 	cr.impCreditoMonCargo	= -cc.impCreditoMonCargo
											   AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cc.idCredito AS VARCHAR))  OR														
													 (LTRIM(RTRIM(cr.ref4)) = CAST(cc.idCredito AS VARCHAR))))
						 GROUP  BY Ref1) cre
			  GROUP	BY IdCargo

			--INSERT INTO #tmpDsctosAplicados									/*GAA::20220224*/
			--  SELECT	c.IdCargo, SUM(ImporteDescuentoMO)
			--    FROM	#tmpFactAnt c LEFT JOIN CarSch.CarTraCargoFADescuento cd ON
			--   				c.IdCargo = IdCargoFA
			--   GROUP	BY c.IdCargo


			SELECT  c.IdCargo, 
					c.ClaMovCargo, 
					ImpCargoMonCargo - (ISNULL(ImpCreditoMonCargo,0) + ISNULL(ImpDesctoMonCargo,0)) ImpDisponibleMonCargo 
			 FROM   #tmpFactAnt c LEFT JOIN #tmpCredsAplicados cr ON
						c.IdCargo = cr.IdCargoFA
					LEFT JOIN #tmpDsctosAplicados cd ON 
						c.IdCargo = cd.IdCargoFA
		END

	DROP TABLE #tmpFactAnt
	DROP TABLE #tmpCredsAplicados
	DROP TABLE #tmpDsctosAplicados
 
	SET NOCOUNT OFF
  END 
