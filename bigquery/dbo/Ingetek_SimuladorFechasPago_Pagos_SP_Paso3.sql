-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_Pagos_SP_Paso3
-- Created: 2025-01-15 17:27:02.983000
-- Modified: 2025-06-23 15:01:00.780000
-- Original Database: Ingetek_Das

--EXEC Ingetek_SimuladorFechasPago_Pagos_SP_Paso3
--'Ingetek_SimuladorFechasPago_Pagos_SP_Paso3'
CREATE PROC Ingetek_SimuladorFechasPago_Pagos_SP_Paso3
	@VerResultSet INT = 0
AS
BEGIN	
			SET NOCOUNT ON

			--DROP TABLE Ingetek_SimuladorFechasPago_Pagos_tbl
			--DROP TABLE ITKPago
			TRUNCATE TABLE Ingetek_SimuladorFechasPago_NC_FactEmb_tbl
			TRUNCATE TABLE Ingetek_SimuladorFechasPago_NC_FactAnt_tbl
			TRUNCATE TABLE Ingetek_SimuladorFechasPago_PagoDet_tbl
			TRUNCATE TABLE Ingetek_SimuladorFechasPago_FADet_tbl

			DECLARE	 
				@pnEsEjecucionRemota	TINYINT = 0	
	
			--Facturas de Embarque
			CREATE TABLE	#tmpCargosArch 
							( Cargo INT, EstatusFactura varchar(20), claProyecto INT, tipo varchar(20) )	

			CREATE TABLE 	#tmpFactEmb 
							(	AnioMes INT, ClaMarca INT, IdCargo INT, ClaMovCargo INT, Factura VARCHAR(20), ClaMonedaCargo INT, ImpCargoMonCargo NUMERIC(22,6), 
								ImpCargoMonCargoSIVA NUMERIC(22,6), ImpCargoMN NUMERIC(22,6), ImpCargoMNSIVA NUMERIC(22,6),	EstatusFactura VARCHAR(40),	claProyecto INT					)	

			CREATE TABLE 	#tmpFactEmbCtrl
							(	IdCargo INT, ClaMovCargo INT )	

			--Facturas de Anticipo
			CREATE TABLE 	#tmpFA 
							( IdCargo INT, ClaMovCargo INT, FA VARCHAR(20), IdCargoFA INT, ClaMovCargoFA INT, CargaInicial INT, ClaProyecto INT )

			CREATE TABLE 	#tmpFADetalle
							( 	IdCargo INT, ClaMovCargo INT, FA VARCHAR(20), ClaMonedaCargo INT, ImpCargoMonCargo NUMERIC(22,6),  ImpCargoMN NUMERIC(22,6),  ImpNotaCreditoMonFA NUMERIC(22,6), 
								ImpNotaCreditoMNFA NUMERIC(22,6),  ValorNetoPagoFA NUMERIC(22,6),  NDeposito INT,  FechaDeposito DATETIME,  ClaMonedaCreditoCargo INT,  ImpCreditoMonCargo NUMERIC(22,6), 
								ImpCreditoMN NUMERIC(22,6),  PorcentajePagoFA NUMERIC(22,6), IdFichaDeposito INT, IdAnticipo INT,  IdCargoFA INT, claProyecto INT, ClaMovCredito VARCHAR(100), Observaciones VARCHAR(500), 
								nomproyecto VARCHAR(200), claClienteCuenta INT, nomClienteCuenta VARCHAR(200), claClienteUnico INT,	NombreRazonSocial VARCHAR(200), FechaFacturaFA DATETIME
								)

			--Pagos de Cargo
			CREATE TABLE 	#tmpPagos 
							(  IdCargo INT,  ClaMovCargo INT,  ClaMonedaCargo INT, ImpCargoMonCargo NUMERIC(22,6),  ImpCargoMN NUMERIC(22,6),  IdCredito INT, ClaMovCredito INT, ImpNotaCreditoMonFE NUMERIC(22,6), 
								ImpNotaCreditoMNFE NUMERIC(22,6),  ValorNetoPagoCargo NUMERIC(22,6),  NPago INT,  FA VARCHAR(20),  FechaDeposito DATETIME,  ClaMonedaCreditoCargo INT,  ImpCreditoMonCargo NUMERIC(22,6), 
								ImpCreditoMN NUMERIC(22,6),  PorcentajePagoFE NUMERIC(22,6), IdFichaDeposito INT, IdAnticipo INT, FAReal VARCHAR(20), claProyecto INT )

			CREATE TABLE 	#tmpPagosTot 
							(	IdCargo INT,  ClaMovCargo INT,  ClaMonedaPago INT,  PagoTotal NUMERIC(22,6), PagoNota NUMERIC(22,6),  NoFA INT,  FARef VARCHAR(500) ) 

			--Notas de Credito
			CREATE TABLE 	#tmpNotasFactEmb 
							(	 IdCargo INT,  ClaMovCargo INT,  ImpNotaCreditoMonFE NUMERIC(22,6),  ImpNotaCreditoMNFE NUMERIC(22,6), claProyecto INT
								/*DescripcionCartera	VARCHAR(100), LetreroRef1 VARCHAR(100), LetreroRef2			VARCHAR(100), ClaMovCartera		INT,
								Ref1				NVARCHAR(100), Ref2				NVARCHAR(100), idCredito			INT, Observaciones		VARCHAR(200)*/   )

			CREATE TABLE 	#tmpNotasFA
							(	IdCargo INT, ClaMovCargo INT, FA VARCHAR(20),ImpNotaCreditoMonFA NUMERIC(22,6), ImpNotaCreditoMNFA NUMERIC(22,6),claProyecto INT )

			--Resumen de Depositos
			CREATE TABLE 	#tmpDepositosFactEmb 
							( IdCargoFE INT, ClaMovCargo INT, NDeposito INT, NOrden INT, FAReal VARCHAR(20),FA VARCHAR(20),
								--Pagos
								IdCredito INT, ClaMovCredito INT, MonedaCargoFE INT, ImpCargoMonFE NUMERIC(22,6),  ImpCargoMNFE NUMERIC(22,6),  ImpNotaCreditoMonFE NUMERIC(22,6),  ImpNotaCreditoMNFE NUMERIC(22,6),  
								ValorNetoPagoCargo NUMERIC(22,6),  MonedaCreditoPago INT, ImpCreditoMonPago NUMERIC(22,6),  ImpCreditoMNPago NUMERIC(22,6), 
								PorcentajePagoFE NUMERIC(22,6), 
								--Deposito
								MonedaCargoFA INT, ImpCargoMonFA NUMERIC(22,6),  ImpCargoMNFA NUMERIC(22,6),  ImpNotaCreditoMonFA NUMERIC(22,6),  ImpNotaCreditoMNFA NUMERIC(22,6),  ValorNetoPagoFA NUMERIC(22,6), 
								MonedaCreditoDeposito INT, ImpCreditoMonDeposito NUMERIC(22,6),  ImpCreditoMNDeposito NUMERIC(22,6),  PorcentajePagoFA NUMERIC(22,6), 
								--Ajuste
								FechaPago DATETIME,  IndicePorcentaje NUMERIC(22,6),  ImportePagoAjuste NUMERIC(22,6),  PorcentajePagoAjuste NUMERIC(22,6), claProyecto INT )

			--Proceso de Carga de Catalogo de Facturas de Cargo a Evaluar segun tipo de Ejecución
			/*******************AGREGAR AQUI*******************/
			INSERT	INTO #tmpCargosArch( Cargo, EstatusFactura, claProyecto, tipo ) 
			--SELECT 1028004583, 'Timbrada' UNION
			--SELECT 1028007860, 'Timbrada' 
			select  * from Ingetek_SimuladorFechasPago_infoParaPagos_tbl
			--sp_linkedservers
			/*******************AGREGAR AQUI*******************/

			--Eliminación de Registros Nulos
			--DELETE FROM #tmpCargosArch WHERE Cargo IN (1023000318) OR Cargo IS NULL

			--Validación de Tipos de Movimientos de Listado de Cargos
			IF	EXISTS(	SELECT 1	
						FROM #tmpCargosArch 
						INNER JOIN Carsch.CarHiscargo ca (NOLOCK) 
							ON 	Cargo = IdCargo 
							AND ClaMovCargo NOT IN (1,2,3, 4, 21) /*Agrego tambien las facturas por intereses moratorios*/		--(1,2,3,6,7,10,21)  MFS 20220224 agregue mas tipos de mov
			) 
			BEGIN
				RAISERROR('Edb387.1.MovCargo',16,1)  
				GOTO FinSP


			END	

			--Datos Generales de las Facturas de Embarque
			INSERT 	INTO #tmpFactEmb (AnioMes, ClaMarca, IdCargo, ClaMovCargo, Factura, ClaMonedaCargo, ImpCargoMonCargo, ImpCargoMonCargoSIVA, ImpCargoMN, ImpCargoMNSIVA, EstatusFactura, claProyecto)
			SELECT	CAST(CONVERT(VARCHAR(6),FechaContable, 112) AS INT) AnioMes,
					ClaMarca, IdCargo,  ClaMovCargo, ClaveCargoCodificado Factura, ClaMonedaCargo,  ImpCargoMonCargo,   ImpCargoMonCargoSIVA, ImpCargoMN,  ImpCargoMNSIVA, EstatusFactura, claProyecto
			FROM	#tmpCargosArch 
			INNER JOIN	CarSch.CarHisCargoIVAVw (NOLOCK) 
				ON	Cargo = IdCargo 


			--Carga de Facturas de Anticipo y Amortización relacionadas al listado de Facturas de Embarque
			INSERT 	INTO #tmpFA (IdCargo, ClaMovCargo, FA, IdCargoFA, ClaMovCargoFA, CargaInicial, claProyecto)
			SELECT	DISTINCT 
					f.IdCargo, f.ClaMovCargo, cfa.ClaveCargoCodificado FA, cfa.IdCargo, cfa.ClaMovCargo, CASE WHEN cfa.IdTramiteContable IS NULL THEN 1 ELSE 0 END, ClaProyecto
			FROM	#tmpFactEmb  f 
			INNER JOIN 	dbo.CarHiscredito cre (NOLOCK)	ON f.IdCargo = cre.IdCargo	 AND f.ClaMovCargo	= cre.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo cfa (NOLOCK) ON cfa.ClaMovCargo IN (7,10) /*tipos de anticipo*/ AND RTRIM(LTRIM(ISNULL(cre.Ref1,''))) = cfa.ClaveCargoCodificado
			WHERE	cre.FechaContable >= '20191201'	
			AND   	NOT EXISTS ( 	SELECT	1
									FROM 	dbo.CarHiscredito cr WITH(NOLOCK)
									WHERE	cr.IdCargo = cre.IdCargo
									AND		cr.ClaMovCargo = cre.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -cre.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cre.IdCredito AS VARCHAR)) OR
											 (LTRIM(RTRIM(cr.ref4)) = CAST(cre.IdCredito AS VARCHAR)) OR
											 (LTRIM(RTRIM(cr.ref1)) = CAST(cre.ref1 AS VARCHAR))) 
									)  

			--Se eliminan las Facturas de Embarque que no tengan relacionada una Factura por Anticipo o Amortización
			DELETE	f 
			FROM	#tmpFactEmb f 
			INNER JOIN 	#tmpFA fa  ON f.IdCargo = fa.IdCargo AND f.ClaMovCargo = fa.ClaMovCargo
			WHERE	fa.IdCargo IS NULL


			--Carga de Notas de Credito Relacionadas a Factura de Embarque
			INSERT 	INTO #tmpNotasFactEmb (IdCargo, ClaMovCargo, ImpNotaCreditoMonFE, ImpNotaCreditoMNFE, claProyecto /*,DescripcionCartera,LetreroRef1, LetreroRef2, ClaMovCartera, Ref1, Ref2, idCredito, Observaciones*/)
			SELECT 	f.IdCargo, f.ClaMovCargo, SUM(cre.ImpCreditoMonCargo) ImpNotaCreditoMonFE, SUM(cre.ImpCreditoMN) ImpNotaCreditoMNFE, claProyecto /*,Descripcion, LetreroRef1, LetreroRef2, m.ClaMovCartera, Ref1, Ref2, idCredito, Observaciones*/
			FROM	#tmpFactEmb f 
			INNER JOIN	dbo.CarHiscredito cre (NOLOCK) ON f.IdCargo = cre.IdCargo AND f.ClaMovCargo = cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) ON ClaEnfoque IN (8,12,55) AND cre.ClaMovCredito = e.claMovCartera
			INNER JOIN 	carsch.CarCatMovCartera m (NOLOCK) ON cre.ClaMovCredito = m.ClaMovCartera --AND m.GenNotaFiscalSN	= 1
				AND ((cre.ClaMonedaCargo = 1 AND m.GenNotaFiscalSN	= 1) OR (cre.ClaMonedaCargo = 2 AND m.GenNotaFiscalSN	= 0))
			WHERE	e.ClaMovCartera IS NULL
			GROUP BY 
					f.IdCargo, f.ClaMovCargo, claProyecto /*,Descripcion, LetreroRef1, LetreroRef2, m.ClaMovCartera, Ref1, Ref2, idCredito, Observaciones*/

			--Carga de Pagos con Flujo y Sin Flujo, Amortizaciones
			INSERT 	INTO #tmpPagos 
						(IdCargo, ClaMovCargo, ClaMonedaCargo, ImpCargoMonCargo, ImpCargoMN, IdCredito, ClaMovCredito, ImpNotaCreditoMonFE, 
						ImpNotaCreditoMNFE,  
						ValorNetoPagoCargo, 
						NPago, 
						FA, FAReal, FechaDeposito, ClaMonedaCreditoCargo, ImpCreditoMonCargo, ImpCreditoMN, 
						PorcentajePagoFE, 
						IdFichaDeposito, IdAnticipo, claProyecto)
			SELECT	f.IdCargo IdCargoFE, f.ClaMovCargo, f.ClaMonedaCargo, f.ImpCargoMonCargo, f.ImpCargoMN, cre.IdCredito, cre.ClaMovCredito, ISNULL(nfe.ImpNotaCreditoMonFE, 0) 
					ImpNotaCreditoMonFE,  ISNULL(nfe.ImpNotaCreditoMNFE, 0) ImpNotaCreditoMNFE,
					f.ImpCargoMonCargo - ISNULL(nfe.ImpNotaCreditoMonFE, 0) ValorNetoPagoCargo,	 
					ROW_NUMBER() OVER(PARTITION BY f.IdCargo ORDER BY f.IdCargo, cre.FechaCredito) NPago, 
					cre.Ref1 FA,  cre.Ref1 FAReal, cre.FechaCredito, cre.ClaMonedaCargo ClaMonedaCreditoCargo, cre.ImpCreditoMonCargo,  cre.ImpCreditoMN,
					(cre.ImpCreditoMonCargo/NULLIF((f.ImpCargoMonCargo - ISNULL(nfe.ImpNotaCreditoMonFE, 0)),0))*100 AS PorcentajePagoFE, 
					ISNULL(IdFichaDeposito, IdFichaDepositoOrigen) IdFichaDepositoPago, IdAnticipo, f.claProyecto
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	dbo.CarHiscredito cre (NOLOCK) ON f.IdCargo = cre.IdCargo AND f.ClaMovCargo	= cre.ClaMovCargo
			INNER JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) ON ClaEnfoque IN (8,12,55)	AND cre.ClaMovCredito = e.claMovCartera  
			LEFT JOIN	#tmpNotasFactEmb nfe ON f.IdCargo = nfe.IdCargo AND f.ClaMovCargo = nfe.ClaMovCargo
			WHERE	NOT EXISTS	( 	SELECT 	1
									FROM 	dbo.CarHiscredito cr WITH( NOLOCK)
									WHERE	cr.IdCargo = cre.IdCargo
									AND		cr.ClaMovCargo = cre.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -cre.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cre.IdCredito AS VARCHAR)) OR
											 (LTRIM(RTRIM(cr.ref4)) = CAST(cre.IdCredito AS VARCHAR)) OR
											 (LTRIM(RTRIM(cr.ref1)) = CAST(cre.ref1 AS VARCHAR))) 
							)  		  
			AND		cre.ImpCreditoMN > 0

			--Carga de Notas de Credito Reelacionadas a Factura de Anticipo
			INSERT 	INTO #tmpNotasFA (IdCargo, ClaMovCargo, FA, ImpNotaCreditoMonFA, ImpNotaCreditoMNFA, claProyecto)
			SELECT 	f.IdCargo, f.ClaMovCargo, car.ClaveCargoCodificado FA, SUM(cre.ImpCreditoMonCargo) ImpNotaCreditoMonFA, SUM(cre.ImpCreditoMN) ImpNotaCreditoMNFA, f.claProyecto
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	dbo.CarHiscredito p (NOLOCK) ON f.IdCargo = p.IdCargo AND f.ClaMovCargo	= p.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo car (NOLOCK) ON car.ClaMovCargo IN (7,10) AND p.Ref1 = car.ClaveCargoCodificado
			INNER JOIN 	dbo.CarHiscredito cre (NOLOCK) ON car.IdCargo = cre.IdCargo	AND car.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) ON ClaEnfoque IN (8,12,55)	AND cre.ClaMovCredito = e.claMovCartera
			INNER JOIN 	Carsch.CarCatMovCartera m (NOLOCK) ON cre.ClaMovCredito= m.ClaMovCartera --AND m.GenNotaFiscalSN	= 1
				AND ((cre.ClaMonedaCargo = 1 AND m.GenNotaFiscalSN	= 1) OR (cre.ClaMonedaCargo = 2 AND m.GenNotaFiscalSN	= 0))
			WHERE	e.ClaMovCartera IS NULL
			AND		NOT EXISTS	( 	SELECT 	1
									FROM 	dbo.CarHiscredito cr WITH( NOLOCK)
									WHERE	cr.IdCargo = p.IdCargo
									AND		cr.ClaMovCargo = p.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -p.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(p.IdCredito AS VARCHAR)) OR 
											 (LTRIM(RTRIM(cr.ref4)) = CAST(p.IdCredito AS VARCHAR)) OR
											 (LTRIM(RTRIM(cr.ref1)) = CAST(p.ref1 AS VARCHAR))) 
							)  
			GROUP BY 
					f.IdCargo, f.ClaMovCargo, car.ClaveCargoCodificado, f.claProyecto

			--Carga de Depositos con Flujo y Sin Flujo, Amortizaciones a Facturas de Anticipo
			INSERT 	INTO #tmpFADetalle (IdCargo, ClaMovCargo, FA, ClaMonedaCargo, ImpCargoMonCargo, ImpCargoMN, ImpNotaCreditoMonFA, ImpNotaCreditoMNFA, 
						ValorNetoPagoFA, NDeposito, FechaDeposito, ClaMonedaCreditoCargo, ImpCreditoMonCargo, ImpCreditoMN, PorcentajePagoFA, IdFichaDeposito, 
						IdAnticipo, IdCargoFA, claProyecto, ClaMovCredito, Observaciones)
			SELECT	DISTINCT
					--f.IdCargo IdCargoFE, f.ClaMovCargo, 
					NULL,NULL,car.ClaveCargoCodificado FA,  car.ClaMonedaCargo, car.ImpCargoMonCargo, car.ImpCargoMN,
					ISNULL(cre.ImpCreditoMonCargo, 0) ImpNotaCreditoMonFA, 
					ISNULL(cre.ImpCreditoMN, 0) ImpNotaCreditoMNFA,
					car.ImpCargoMonCargo - ISNULL(cre.ImpCreditoMonCargo, 0) ValorNetoPagoFA,	
					DENSE_RANK() OVER(PARTITION BY f.IdCargo, car.ClaveCargoCodificado ORDER BY f.IdCargo, cre.FechaCredito) NDeposito, 
					cre.FechaCredito, cre.ClaMonedaCargo ClaMonedaCreditoCargo,	 cre.ImpCreditoMonCargo, cre.ImpCreditoMN, 
					(cre.ImpCreditoMonCargo/NULLIF((car.ImpCargoMonCargo - ISNULL(cre.ImpCreditoMonCargo, 0)),0))*100 AS PorcentajePagoFA, 
					ISNULL(cre.IdFichaDeposito, cre.IdFichaDepositoOrigen) IdFichaDepositoFA,
					cre.IdAnticipo, car.IdCargo IdCargoFA, f.claProyecto, convert(varchar,m.ClaMovCartera)+' - '+m.Descripcion, cre.Observaciones
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	dbo.CarHiscredito p (NOLOCK) ON f.IdCargo = p.IdCargo AND f.ClaMovCargo	= p.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo car (NOLOCK) ON car.ClaMovCargo IN (7,10) AND p.Ref1 = car.ClaveCargoCodificado
			INNER JOIN 	dbo.CarHiscredito cre (NOLOCK) ON car.IdCargo = cre.IdCargo	AND car.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN CarSch.CarCatEnfoqueMovVw e (NOLOCK) ON ClaEnfoque IN (8,12,55) AND cre.ClaMovCredito	= e.claMovCartera
			INNER JOIN 	Carsch.CarCatMovCartera m (NOLOCK) ON cre.ClaMovCredito= m.ClaMovCartera 
			LEFT JOIN	#tmpNotasFA nfa ON f.IdCargo = nfa.IdCargo AND	car.ClaveCargoCodificado = nfa.FA collate SQL_Latin1_General_CP1_CI_AS
			WHERE	e.ClaMovCartera IS  NULL
			AND		NOT EXISTS	( 	SELECT 	1
								FROM 	dbo.CarHiscredito cr WITH( NOLOCK)
								WHERE	cr.IdCargo = p.IdCargo
								AND		cr.ClaMovCargo = p.ClaMovCargo 
								AND 	cr.ImpCreditoMonCargo = -P.ImpCreditoMonCargo
								AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(p.IdCredito AS VARCHAR)) OR
										 (LTRIM(RTRIM(cr.ref4)) = CAST(p.IdCredito AS VARCHAR)) OR
										 (LTRIM(RTRIM(cr.ref1)) = CAST(p.ref1 AS VARCHAR))) 
						)  
			AND		NOT EXISTS	( 	SELECT 	1
									FROM 	dbo.CarHiscredito cr WITH(NOLOCK)
									WHERE	cr.IdCargo = cre.IdCargo
									AND		cr.ClaMovCargo = cre.ClaMovCargo 
									AND 	cr.ImpCreditoMonCargo = -cre.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(cre.IdCredito AS VARCHAR)) OR
											 (LTRIM(RTRIM(cr.ref4)) = CAST(cre.IdCredito AS VARCHAR)) OR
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
			SET	    p.IdFichaDeposito = (   SELECT  DISTINCT MIN(ISNULL(IdFichaDeposito, IdFichaAntOrig)) 
											FROM    CarSch.CarRastrearAnticipoFichaFn (p.IdAnticipo) )
			FROM	#tmpPagos p
			WHERE   p.IdAnticipo IS NOT NULL


			UPDATE	p 
			SET	    p.IdFichaDeposito = (   SELECT  DISTINCT MIN(ISNULL(IdFichaDeposito, IdFichaAntOrig)) 
											FROM    CarSch.CarRastrearAnticipoFichaFn (p.IdAnticipo) )
			FROM	#tmpFADetalle p
			WHERE   p.IdAnticipo IS NOT NULL

			--Revisión de las Facturas de Anticipo que tienen una Ficha de Deposito porque Nacieron en el Nuevo Formato
			UPDATE	p
			SET	    p.IdFichaDeposito =	ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen)  
			FROM	#tmpPagos p 
			INNER JOIN #tmpFA c (NOLOCK) ON p.FA = c.FA 
			INNER JOIN dbo.CarHiscredito cr (NOLOCK) ON c.IdCargoFA = cr.IdCargo AND c.ClaMovCargoFA = cr.ClaMovCargo
			WHERE	p.IdFichaDeposito IS NULL 
			AND	    ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen ) IS NOT NULL

			UPDATE	p
			SET	    p.IdFichaDeposito =	ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen)  
			FROM	#tmpFADetalle p 
			INNER JOIN #tmpFA c (NOLOCK) 
				ON  p.FA = c.FA 
			INNER JOIN dbo.CarHiscredito cr (NOLOCK) 
				ON  c.IdCargoFA		= cr.IdCargo	
				AND c.ClaMovCargoFA = cr.ClaMovCargo
			WHERE	p.IdFichaDeposito IS NULL 
			AND	    ISNULL(cr.IdFichaDeposito, cr.IdFichaDepositoOrigen ) IS NOT NULL
 
			--Revisión de las Facturas de Antició que obtienen la Ficha de Deposito en base al Calculo Anterior
			/*FA que son de cálculo anterior*/
			UPDATE	pg
			SET	    pg.IdFichaDeposito = ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen )  
			FROM    #tmpPagos pg 
			INNER JOIN (    SELECT	p.IdCargo, p.ClaMovCargo, p.FA, MIN(cr.IdAnticipo) IdAnticipo 
							FROM	#tmpPagos p 
							INNER JOIN #tmpFA c (NOLOCK)  ON  p.FA = c.FA 
							INNER JOIN dbo.CarHiscredito cr (NOLOCK) ON c.IdCargoFA = cr.IdCargo AND c.ClaMovCargoFA = cr.ClaMovCargo
							WHERE	p.IdFichaDeposito IS NULL 
							GROUP BY p.IdCargo, p.ClaMovCargo, p.FA) t 
				ON  pg.IdCargo     = t.IdCargo AND pg.ClaMovCargo = t.ClaMovCargo AND pg.FA = t.FA
			INNER JOIN carsch.CarHisAnticipo a ON t.IdAnticipo = a.IdAnticipo AND ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen ) IS NOT NULL

			UPDATE	pg
			SET	    pg.IdFichaDeposito = ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen )  
			FROM    #tmpFADetalle pg 
			INNER JOIN (    SELECT	p.IdCargo, p.ClaMovCargo, p.FA, MIN(cr.IdAnticipo) IdAnticipo 
							FROM	#tmpFADetalle p 
							INNER JOIN #tmpFA c (NOLOCK) ON p.FA = c.FA 
							INNER JOIN dbo.CarHiscredito cr (NOLOCK) ON c.IdCargoFA = cr.IdCargo AND c.ClaMovCargoFA = cr.ClaMovCargo
							WHERE	p.IdFichaDeposito IS NULL 
							GROUP BY p.IdCargo, p.ClaMovCargo, p.FA) t 
				ON  pg.IdCargo     = t.IdCargo AND pg.ClaMovCargo = t.ClaMovCargo AND pg.FA = t.FA
			INNER JOIN carsch.CarHisAnticipo a ON  t.IdAnticipo = a.IdAnticipo AND ISNULL(a.IdFichaDeposito, a.IdFichaDepositoOrigen ) IS NOT NULL

			--Actualización de Feccha Deposito segun el tipo de Ejecución				
			IF @pnEsEjecucionRemota = 0
			BEGIN
				UPDATE  p
				SET	    p.FechaDeposito = fd.FechaDeposito	
				FROM	#tmpPagos p 
				INNER JOIN  CarSch.CarTraFichaDeposito fd (NOLOCK) ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END
			ELSE
			BEGIN --Es Ejecucion Remota
				UPDATE	p
				SET	    p.FechaDeposito = fd.FechaCheque 
				FROM	#tmpPagos p 
				INNER JOIN CarSch.CarTraFichaCheque fd (NOLOCK) ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END

			IF @pnEsEjecucionRemota = 0
			BEGIN
				UPDATE  p
				SET	    p.FechaDeposito = fd.FechaDeposito	
				FROM	#tmpFADetalle p 
				INNER JOIN  CarSch.CarTraFichaDeposito fd (NOLOCK) ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END
			ELSE
			BEGIN --Es Ejecucion Remota
				UPDATE	p
				SET	    p.FechaDeposito = fd.FechaCheque	
				FROM	#tmpFADetalle p 
				INNER JOIN CarSch.CarTraFichaCheque fd (NOLOCK) ON  p.IdFichaDeposito = fd.IdFichaDeposito
			END

			--Carga del Calculo de Totales de Pagos
			INSERT  INTO #tmpPagosTot ( IdCargo, ClaMovCargo, ClaMonedaPago, PagoNota, PagoTotal )
			SELECT	IdCargo, ClaMovCargo, ClaMonedaCreditoCargo, ImpNotaCreditoMonFE, SUM(ImpCreditoMonCargo)
			FROM	#tmpPagos
			GROUP BY IdCargo, ClaMovCargo, ClaMonedaCreditoCargo, ImpNotaCreditoMonFE
	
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

			--Actualiza de Forma Total y por Segunda Ocasión los Folios de Factura Anticipada de la Temporal de Pagos en base a la Temporal de FA
			UPDATE	p 
			SET	    p.FA = f.fa 
			FROM	#tmpPagos p 
			INNER JOIN  (SELECT IdCargo, ClaMovCargo, MAX(FA) FA FROM #tmpFA GROUP BY IdCargo, ClaMovCargo ) f 
				ON  p.IdCargo		= f.IdCargo	
				AND p.ClaMovCargo	= f.ClaMovCargo		
	
			--Carga de Control de Facturas de Embarque con Pagos y/o Notas de Credito
			INSERT 	INTO #tmpFactEmbCtrl (IdCargo, ClaMovCargo)
			SELECT	DISTINCT IdCargo, ClaMovCargo
			FROM	#tmpNotasFactEmb
			UNION
			SELECT	DISTINCT IdCargo, ClaMovCargo
			FROM	#tmpPagos 
	
			--Carga de Relación Pagos y Factura de Anticipo
			INSERT 	INTO #tmpDepositosFactEmb (IdCargoFE, ClaMovCargo, NDeposito, NOrden, FA, FAReal, IdCredito, ClaMovCredito, MonedaCargoFE, ImpCargoMonFE, 
						ImpCargoMNFE, ImpNotaCreditoMonFE, ImpNotaCreditoMNFE, ValorNetoPagoCargo, MonedaCreditoPago, ImpCreditoMonPago, ImpCreditoMNPago, 
						PorcentajePagoFE, MonedaCargoFA, ImpCargoMonFA, ImpCargoMNFA, ImpNotaCreditoMonFA, ImpNotaCreditoMNFA, ValorNetoPagoFA, MonedaCreditoDeposito, 
						ImpCreditoMonDeposito, ImpCreditoMNDeposito, PorcentajePagoFA, FechaPago, IndicePorcentaje, ImportePagoAjuste, PorcentajePagoAjuste, claProyecto)
			SELECT	pag.IdCargo, pag.ClaMovCargo, pag.NPago,
					ROW_NUMBER() OVER(PARTITION BY pag.IdCargo ORDER BY pag.IdCargo,pag.FechaDeposito /*ISNULL(dep.FechaDeposito, pag.FechaDeposito)*/) NOrden,
					pag.FA, pag.FAReal,
					--Pagos
					pag.IdCredito, pag.ClaMovCredito, f.ClaMonedaCargo MonedaCargoFE, f.ImpCargoMonCargo ImpCargoMonFE, f.ImpCargoMN ImpCargoMNFE, pag.ImpNotaCreditoMonFE,
					pag.ImpNotaCreditoMNFE, pag.ValorNetoPagoCargo, pag.ClaMonedaCreditoCargo MonedaCreditoPago, pag.ImpCreditoMonCargo ImpCreditoMonPago,
					pag.ImpCreditoMN ImpCreditoMNPago,pag.PorcentajePagoFE,
					--Deposito
					NULL/*dep.ClaMonedaCargo*/ MonedaCargoFA,
					NULL/*dep.ImpCargoMonCargo*/ ImpCargoMonFA,
					NULL/*dep.ImpCargoMN*/ ImpCargoMNFA,
					NULL/*dep.ImpNotaCreditoMonFA*/ ImpNotaCreditoMonFA,
					NULL/*dep.ImpNotaCreditoMNFA*/ ImpNotaCreditoMNFA,
					NULL/*dep.ValorNetoPagoFA*/ ValorNetoPagoFA,
					NULL/*dep.ClaMonedaCreditoCargo*/ MonedaCreditoDeposito,
					NULL/*dep.ImpCreditoMonCargo*/ ImpCreditoMonDeposito,
					NULL/*dep.ImpCreditoMN*/ ImpCreditoMNDeposito,
					NULL/*dep.PorcentajePagoFA*/ PorcentajePagoFA,
					--Ajuste
					pag.FechaDeposito/*ISNULL(dep.FechaDeposito, pag.FechaDeposito)*/ FechaPago,
					pag.PorcentajePagoFE/100 /*((pag.PorcentajePagoFE/100) * (ISNULL(dep.PorcentajePagoFA, 100)/100))*/ IndicePorcentaje,
					pag.ValorNetoPagoCargo * ((pag.PorcentajePagoFE/100))/*pag.ValorNetoPagoCargo * ((pag.PorcentajePagoFE/100) * (ISNULL(dep.PorcentajePagoFA, 100)/100))*/ ImportePagoAjuste,
					((pag.PorcentajePagoFE/100)) * 100 /*((pag.PorcentajePagoFE/100) * (ISNULL(dep.PorcentajePagoFA, 100)/100)) * 100*/ PorcentajePagoAjuste, 
					f.claProyecto
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN	#tmpPagos pag
				ON 	f.IdCargo		= pag.IdCargo AND f.ClaMovCargo	= pag.ClaMovCargo
			--LEFT JOIN	#tmpFADetalle dep
			--	ON	pag.IdCargo		= dep.IdCargo
			--	AND	pag.FAReal		= dep.FA


			--Llenado de tabla de Soporte de Notas de Credito de Facturas de Embarque
			SELECT 	IdentificadorFactura	= f.IdCargo,
					Factura					= f.Factura,
					MovimientoCargo			= CONVERT(VARCHAR(10), f.ClaMovCargo) + ' ' + m.Descripcion,
					IdentificadorCredito	= cre.IdCredito,
					MovimientoCredito		= CONVERT(VARCHAR(10), cre.ClaMovCredito) + ' ' + mc.Descripcion,
					ImporteCargoMon			= f.ImpCargoMonCargo,
					ImporteCargoMN			= f.ImpCargoMN,
					ImporteNotaCreditoMon	= cre.ImpCreditoMonCargo,
					ImporteNotaCreditoMN	= cre.ImpCreditoMN,
					FechaCredito			= cre.FechaCredito,
					ClaMonedaCredito		= cre.ClaMonedaCargo,
					NombreMonedaCredito		= T4.NombreMoneda,
					ObservacionesCredito	= ISNULL(cre.Observaciones,'') +' '+ ISNULL((CASE WHEN cre.ref1 like 'RMA%' then cre.ref1 WHEN cre.ref2 like 'RMA%' then cre.ref2 END),''),
					f.claProyecto
			INTO	#SoporteNotasCreditoFactEmb
			FROM	#tmpFactEmb f 
			INNER JOIN	dbo.CarHiscredito cre (NOLOCK) ON f.IdCargo = cre.IdCargo AND f.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) ON e.ClaEnfoque IN (8,12,55) AND cre.ClaMovCredito	= e.claMovCartera
			LEFT JOIN 	CarSch.CarCatMovCartera m (NOLOCK) ON cre.ClaMovCargo = m.ClaMovCartera	
			LEFT JOIN 	CarSch.CarCatMovCartera mc (NOLOCK) ON cre.ClaMovCredito = mc.ClaMovCartera	
				--AND ((cre.ClaMonedaCargo = 1 AND mc.GenNotaFiscalSN	= 1) OR (cre.ClaMonedaCargo = 2 AND mc.GenNotaFiscalSN	= 0))
			LEFT JOIN  dbo.TesCatMoneda T4 WITH(NOLOCK) ON  T4.ClaMoneda  = cre.ClaMonedaCargo
			WHERE	e.ClaMovCartera IS NULL

			--Llenado de tabla de Soporte de Notas de Credito de Facturas de Anticipo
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
					FechaCredito			= cre.FechaCredito,
					f.claProyecto
			INTO	#SoporteNotasCreditoFactAnt
			FROM	#tmpFactEmb f (NOLOCK)
			INNER JOIN 	dbo.CarHiscredito p (NOLOCK) ON f.IdCargo = p.IdCargo AND f.ClaMovCargo	= p.ClaMovCargo
			INNER JOIN 	carsch.CarHisCargo car (NOLOCK) ON car.ClaMovCargo IN (7,10) AND p.Ref1 = car.ClaveCargoCodificado
			INNER JOIN 	dbo.CarHiscredito cre (NOLOCK) ON car.IdCargo = cre.IdCargo AND car.ClaMovCargo	= cre.ClaMovCargo
			LEFT JOIN 	CarSch.CarCatEnfoqueMovVw e (NOLOCK) ON ClaEnfoque IN (8,12,55) AND cre.ClaMovCredito	= e.claMovCartera
			LEFT JOIN 	Carsch.CarCatMovCartera m (NOLOCK) ON  p.ClaMovCargo   = m.ClaMovCartera	
			LEFT JOIN 	Carsch.CarCatMovCartera mfa (NOLOCK) ON  cre.ClaMovCargo   = mfa.ClaMovCartera	
			LEFT JOIN 	Carsch.CarCatMovCartera mc (NOLOCK) ON  cre.ClaMovCredito   = mc.ClaMovCartera --AND mc.GenNotaFiscalSN	= 1
				AND ((cre.ClaMonedaCargo = 1 AND mc.GenNotaFiscalSN	= 1) OR (cre.ClaMonedaCargo = 2 AND mc.GenNotaFiscalSN	= 0))
			WHERE	e.ClaMovCartera IS NULL
			AND		NOT EXISTS	( 	SELECT 	1
									FROM 	dbo.CarHiscredito cr WITH(NOLOCK)
									WHERE	cr.IdCargo = p.IdCargo AND cr.ClaMovCargo = p.ClaMovCargo AND 	cr.ImpCreditoMonCargo = -p.ImpCreditoMonCargo
									AND 	((LTRIM(RTRIM(cr.ref1)) = CAST(p.IdCredito AS VARCHAR)) OR
											(LTRIM(RTRIM(cr.ref4)) = CAST(p.IdCredito AS VARCHAR)) OR
											(LTRIM(RTRIM(cr.ref1)) = CAST(p.ref1 AS VARCHAR))) 
							)  	

			--Llenado de tabla de Soporte de detalle de depositos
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
					PorcentajePagoAjustado	= T1.PorcentajePagoAjuste,
					t0.claProyecto
			INTO	#SoporteDetalleDepositos
			FROM	#tmpFactEmb T0
			INNER JOIN	#tmpDepositosFactEmb T1 ON	T0.IdCargo = T1.IdCargoFE
			LEFT JOIN 	Carsch.CarCatMovCartera T2 WITH(NOLOCK) ON T0.ClaMovCargo = T2.ClaMovCartera	
			LEFT JOIN 	Carsch.CarCatMovCartera T3 WITH(NOLOCK) ON T1.ClaMovCredito	= T3.ClaMovCartera	
			LEFT JOIN  dbo.TesCatMoneda T4 WITH(NOLOCK) ON  T1.MonedaCreditoPago = T4.ClaMoneda    
			ORDER BY IdCargoFE, NOrden



			--Se Realiza un Proceso de Acomodo de Columnas en base al Número de Pagos para Obtener el como se Desplegara la Información
			DECLARE @sCols		NVARCHAR(MAX), @sColsG		NVARCHAR(MAX), 		@sColsP		NVARCHAR(MAX), 	@sColsPorc	NVARCHAR(MAX),  @query		NVARCHAR(MAX)
			DECLARE @nNPago     INT
			SELECT	@nNPago		= 1, @sCols		= '', @sColsG		= '', @sColsP		= '', @sColsPorc	= ''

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


			--Debug de Tabla de Facturas de Embarques, Pagos y Pagos Totales
			--IF HOST_NAME()='641-LPERAZA'  --select HOST_NAME()
			--BEGIN
			--	SELECT '##tmpFactEmb 3333', * FROM #tmpFactEmb where idCargo = 1025005264 ORDER BY IdCargo 
			--	SELECT '##tmpFactEmbCtrl 1111', * FROM #tmpFactEmbCtrl where idCargo = 1025005264 ORDER BY IdCargo
			--	SELECT '##tmpFA 2222', * FROM #tmpFA where idcargo = 1025005264 ORDER BY IdCargo 
			--	SELECT '##tmpNotasFA 1111', * FROM #tmpNotasFA --where idCargo = 1025005264 ORDER BY IdCargo
			--	SELECT '##tmpFADetalle 1111', * FROM #tmpFADetalle where idCargo = 1025005264 ORDER BY IdCargo
			--	SELECT '#tmpNotasFactEmb 1111', * FROM  #tmpNotasFactEmb where idCargo = 1025005264  ORDER BY IdCargo  ---que mas trae?
			--	SELECT '#tmpPagos 1111', * FROM  #tmpPagos where idcargo = 1025005264 ORDER BY IdCargo
			--	SELECT '#tmpPagosTot 1111',* FROM #tmpPagosTot where idcargo = 1025005264 ORDER BY IdCargo
			--	SELECT '#tmpDepositosFactEmb 1111',* FROM #tmpDepositosFactEmb where idcargoFe = 1025005264 ORDER BY IdCargoFE
			--	SELECT '#SoporteNotasCreditoFactEmb',* from #SoporteNotasCreditoFactEmb  where identificadorFactura = 1025005264 ORDER BY identificadorFactura
			--	SELECT '#SoporteNotasCreditoFactAnt',* FROM #SoporteNotasCreditoFactAnt where identificadorFactura = 1025005264 ORDER BY identificadorFactura
			--	SELECT '#SoporteDetalleDepositos',* FROM #SoporteDetalleDepositos  where identificadorFactura = 1025005264 ORDER BY identificadorFactura
			--END

			--SELECT sCols = @sCols		
			--SELECT sColsG = @sColsG	
			--SELECT sColsP = @sColsP		
			--SELECT sColsPorc = @sColsPorc

			--Construcción de Query
			SET @query = 
			'SELECT AnioMes,' + 'm.NomMarca MarcaEmp,' + 'e.IdCargo,' + 'e.Factura,' +  'e.ClaMovCargo,' + 'e.ImpCargoMonCargo,' + 'e.ImpCargoMonCargoSIVA,' + 'e.ImpCargoMN,' +
					'ISNULL(pt.NoFA,0) NoFA,' + 'pt.FARef,' +  'ISNULL(nfe.SumImpNotaCreditoMonFE,0) PagoNota,' +  '(e.ImpCargoMonCargo - ISNULL(pt.PagoNota,0)) ValorNetoPagar,' +
					'ISNULL(pt.PagoTotal,0) PagoTotal,'+ 'mo.NombreMoneda MonFac,' + 'mp.NombreMoneda MonPag,' +
					REPLACE(REPLACE(@sColsG,'General1','FechaPago'),'General2','PAYDATE') + ',' +
					REPLACE(REPLACE(@sColsG,'General1','Pago'),'General2','PayAm') + ',' +
					REPLACE(REPLACE(@sColsG,'General1','PorcPago'),'General2','PAYAMT') + ',' +
					'ISNULL(p.PorcentajePagoTotal,0) PorcentajePagoTotal,' + 
					'ISNULL(((nfe.SumImpNotaCreditoMonFE/NULLIF(e.ImpCargoMonCargo,0))*100),0) PorcentajeNCImporte,' + 
					'ISNULL(((pt.PagoTotal/NULLIF(e.ImpCargoMonCargo,0))*100),0) PorcentajePagoImporte,' +
					'e.EstatusFactura, e.claProyecto' + ' ' + 
			'INTO	#Pagos' + ' ' +
			'FROM	#tmpFactEmb	e' + ' ' +
			'INNER JOIN	#tmpFactEmbCtrl ctr ON  e.IdCargo = ctr.IdCargo AND e.ClaMovCargo = ctr.ClaMovCargo 
			LEFT JOIN (    SELECT	IdCargo, ClaMovCargo, SUM(ImpNotaCreditoMonFE) SumImpNotaCreditoMonFE, SUM(ImpNotaCreditoMNFE) SumImpNotaCreditoMNFE
							FROM    #tmpNotasFactEmb               
							GROUP BY IdCargo, ClaMovCargo) nfe           
			ON  e.IdCargo  = nfe.IdCargo AND e.ClaMovCargo = nfe.ClaMovCargo 
			LEFT JOIN 	( 	SELECT	IdCargoFE, ClaMovCargo, SUM(PorcentajePagoAjuste) PorcentajePagoTotal,' + @sColsP + ' ' +
							'FROM	#tmpDepositosFactEmb PIVOT (SUM(ImportePagoAjuste) FOR NOrden IN (' + @sCols + ')) AS PVTable 
							GROUP BY IdCargoFE, ClaMovCargo) p 
			ON  e.IdCargo		= p.IdCargoFE AND e.ClaMovCargo	= p.ClaMovCargo	      
			LEFT JOIN 	(   SELECT	IdCargoFE, ClaMovCargo,' + REPLACE(REPLACE(@sColsP, 'Pago', 'FechaPago'),'SUM','MAX') + ' ' +
							'FROM	#tmpDepositosFactEmb PIVOT ( MAX(FechaPago) FOR NOrden IN (' + @sCols + ')) AS PVTable 
							GROUP BY IdCargoFE, ClaMovCargo) f 
			ON  p.IdCargoFE		= f.IdCargoFE AND p.ClaMovCargo	= f.ClaMovCargo
			LEFT JOIN 	(   SELECT	IdCargoFE, ClaMovCargo,' +  REPLACE(REPLACE(@sColsP, 'Pago', 'PorcPago'),'SUM','SUM') + ' ' +
							'FROM	#tmpDepositosFactEmb PIVOT ( SUM(PorcentajePagoAjuste) FOR NOrden IN (' + @sCols + ')) AS PVTable 
							GROUP BY IdCargoFE, ClaMovCargo) a 
			ON  p.IdCargoFE		= a.IdCargoFE AND p.ClaMovCargo	= a.ClaMovCargo
			LEFT JOIN  #tmpPagosTot pt ON  p.IdCargoFE  = pt.IdCargo AND p.ClaMovCargo = pt.ClaMovCargo       
			INNER JOIN CarSch.CarVtaCatMarcaVW m ON e.ClaMarca = m.ClaMarca
			INNER JOIN dbo.TesCatMoneda mo ON  e.ClaMonedaCargo = mo.ClaMoneda      
			LEFT JOIN  dbo.TesCatMoneda mp ON  pt.ClaMonedaPago = mp.ClaMoneda      
			ORDER BY 1, 3; select * into ItkPago from #Pagos'

			 --Print @query 
			--SELECT @query
			EXEC  sp_executesql @query 	
			--SELECT 'ItkPago'
			--SELECT	* FROM	ItkPago	

		------------------- TABLAS FINALES DE Pago y SOPORTES
		select b.fechaFactura, a.*,  proy.nomproyecto,d.claClienteCuenta,d.nomClienteCuenta,cuc.claClienteUnico,cuc.NombreRazonSocial, ubi.ClaEmpresa
		INTO Ingetek_SimuladorFechasPago_Pagos_tbl
		from ItkPago a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.idCargo
		left join vtasch.VtaCatClienteCuentaVw d
		on d.ClaClienteCuenta = b.ClaCliente
		left join vtasch.vtaCatProyectoVw proy with(nolock)
		on proy.ClaProyecto = a.ClaProyecto
		left join dbo.VtaCatClienteUnicoCuVw Cuc with(nolock)
		on cuc.ClaClienteUnico = d.ClaClienteUnico
		left join dbo.tiCatUbicacion ubi with(nolock)
		on ubi.ClaUbicacion = b.ClaUbicacion
		

		INSERT INTO Ingetek_SimuladorFechasPago_NC_FactEmb_tbl 
		SELECT *  FROM #SoporteNotasCreditoFactEmb
		
		INSERT INTO Ingetek_SimuladorFechasPago_NC_FactAnt_tbl 
		SELECT * FROM #SoporteNotasCreditoFactAnt

		--select * from Ingetek_SimuladorFechasPago_PagoDet_tbl
		INSERT INTO Ingetek_SimuladorFechasPago_PagoDet_tbl 
		SELECT 
			a.IdentificadorFactura,a.Factura,MovimientoCargo,a.ImporteCargoMonFE,a.ImporteCargoMNFE,a.ImporteNotaCreditoMonFE,a.ImporteNotaCreditoMNFE,a.ValorNetoMonFactEmb,a.ValorNetoMNFactEmb,a.IdentificadorCredito,
			a.MovimientoCredito,a.NoPago,a.ImporteCreditoMonPago,a.ImporteCreditoMNPago,a.PorcentajePagoFE,a.FacturaAnticipo,a.ImporteCargoMonFA,a.ImporteCargoMNFA,a.ImporteCreditoMonDep,a.ImporteCreditoMNDep,a.PorcentajePagoFA,
			a.FechaPago,a.MonedaPago,a.ImportePagoAjustado,a.PorcentajePagoAjustado,a.ClaProyecto,proy.nomproyecto,d.claClienteCuenta,d.nomClienteCuenta,cuc.claClienteUnico,cuc.NombreRazonSocial, ubi.ClaEmpresa		
		FROM #SoporteDetalleDepositos a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.identificadorfactura
		left join vtasch.VtaCatClienteCuentaVw d
		on d.ClaClienteCuenta = b.ClaCliente
		left join vtasch.vtaCatProyectoVw proy with(nolock)
		on proy.ClaProyecto = a.ClaProyecto
		left join dbo.VtaCatClienteUnicoCuVw Cuc with(nolock)
		on cuc.ClaClienteUnico = d.ClaClienteUnico
		left join dbo.tiCatUbicacion ubi with(nolock)
		on ubi.ClaUbicacion = b.ClaUbicacion



		INSERT into Ingetek_SimuladorFechasPago_FADet_tbl
		select	a.IdCargo,						a.ClaMovCargo,			a.FA,					a.ClaMonedaCargo,		a.ImpCargoMonCargo,			a.ImpCargoMN,				
				SUM(DISTINCT a.ImpNotaCreditoMonFA),		SUM(DISTINCT a.ImpNotaCreditoMNFA),	NULL,		
				MAX(a.NDeposito),		MAX(a.FechaDeposito),	a.ClaMonedaCreditoCargo,	SUM(a.ImpCreditoMonCargo),	SUM(a.ImpCreditoMN),	
				SUM(a.PorcentajePagoFA),		MAX(a.IdFichaDeposito),	a.IdAnticipo,			a.IdCargoFA,			a.claProyecto,				MAX(a.ClaMovCredito),		MAX(a.Observaciones),
				proy.nomproyecto,				d.claClienteCuenta,			d.nomClienteCuenta,		cuc.claClienteUnico,	cuc.NombreRazonSocial, b.fechaFactura, null, null, null, null, ubi.ClaEmpresa
		from #tmpFADetalle a
		left join vtasch.vtaTraFacturaVw b
		on b.idFactura = a.IdCargoFA
		left join vtasch.VtaCatClienteCuentaVw d
		on d.ClaClienteCuenta = b.ClaCliente
		left join vtasch.vtaCatProyectoVw proy with(nolock)
		on proy.ClaProyecto = a.ClaProyecto
		left join dbo.VtaCatClienteUnicoCuVw Cuc with(nolock)
		on cuc.ClaClienteUnico = d.ClaClienteUnico
		left join dbo.tiCatUbicacion ubi with(nolock)
		on ubi.ClaUbicacion = b.ClaUbicacion
		GROUP BY a.IdCargo,					a.ClaMovCargo,		a.FA,					a.ClaMonedaCargo,			a.ImpCargoMonCargo,		a.ImpCargoMN,		
				--a.ImpNotaCreditoMonFA,						a.ImpNotaCreditoMNFA,	a.ValorNetoPagoFA,	
				a.ClaMonedaCreditoCargo,	a.IdAnticipo,			a.IdCargoFA,		a.claProyecto,		
					proy.nomproyecto,		d.claClienteCuenta,	d.nomClienteCuenta,		cuc.claClienteUnico,		cuc.NombreRazonSocial, b.fechaFactura,
					ubi.claEmpresa


		PRINT 'anticipos'
		--anticipos
		EXEC CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel
		------------------------------------------------------------


		-------------------------RESULSETS----------------------------------------------
		IF @VerResultSet = 1
		BEGIN
			SELECT * FROM Ingetek_SimuladorFechasPago_Pagos_tbl ORDER BY idCargo
			SELECT * FROM Ingetek_SimuladorFechasPago_NC_FactEmb_tbl ORDER BY identificadorFactura
			SELECT * FROM Ingetek_SimuladorFechasPago_NC_FactAnt_tbl ORDER BY identificadorFa
			SELECT * FROM Ingetek_SimuladorFechasPago_PagoDet_tbl ORDER BY identificadorFactura
		END
		----------------------------------------------------------------------------------------
		DROP TABLE #tmpCargosArch, #tmpFactEmb, #tmpFactEmbCtrl, #tmpFA, #tmpFADetalle 
		DROP TABLE #tmpPagos, #tmpPagosTot, #tmpNotasFactEmb, #tmpNotasFA, #tmpDepositosFactEmb
		DROP TABLE #SoporteNotasCreditoFactEmb,#SoporteNotasCreditoFactAnt,#SoporteDetalleDepositos


		FinSP:
		SET NOCOUNT OFF
End
