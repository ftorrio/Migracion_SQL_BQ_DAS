# Reporte de Análisis de Dependencias

## Resumen General

- **Total de Stored Procedures:** 23
- **Procedures con OUTPUT:** 2
- **Procedures con tablas temporales:** 13
- **Procedures con transacciones:** 0
- **Procedures con cursores:** 1
- **Procedures con WHILE loops:** 5

## Tablas Identificadas

Total de tablas únicas: 208

- `10`
- `A`
- `B`
- `CARHISCREDITO`
- `CARSch.CarCatEnfoqueMovVw`
- `CarHisCargo`
- `CarHisCredito`
- `CarSch.CarCatEnfoqueMovVw`
- `CarSch.CarCatMovCartera`
- `CarSch.CarHisCargoIVAVw`
- `CarSch.CarRastrearAnticipoFichaFn`
- `CarSch.CarTraCargoFADescuento`
- `CarSch.CarTraFichaCheque`
- `CarSch.CarTraFichaDeposito`
- `CarSch.CarVtaCatMarcaVW`
- `CarSch.CarVtaCatOrganizacionWtVw`
- `Carsch.CarCatMovCartera`
- `Carsch.CarHiscargo`
- `Carsch.CarTraCancelacionCFDI`
- `DATE`
- `FESCH.conn_encabezado`
- `FleSch.FLECatTransporteCen`
- `FleSch.FLECatTransportistaCen`
- `FleSch.FleCatEstatusGuiaVw`
- `FleSch.FleCatTransportistaVw`
- `FleSch.FleCxpTraTabular`
- `FleSch.FleTesCatMonedaVw`
- `FleSch.FleTraConcentrado`
- `FleSch.FleTraGuia`
- `FleSch.FleTraTabular`
- `FleSch.FleTraTabularDet`
- `Ingetek_SimuladorFechasPago_Anticipo_tbl`
- `Ingetek_SimuladorFechasPago_FADet_tbl`
- `Ingetek_SimuladorFechasPago_Fabricaciones_tbl`
- `Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl`
- `Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl`
- `Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`
- `Ingetek_SimuladorFechasPago_NC_FactAnt_tbl`
- `Ingetek_SimuladorFechasPago_NC_FactEmb_tbl`
- `Ingetek_SimuladorFechasPago_PagoDet_tbl`
- `Ingetek_SimuladorFechasPago_Pagos_tbl`
- `Ingetek_SimuladorFechasPago_RMA_tbl`
- `Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl`
- `Ingetek_SimuladorFechasPago_Refacturacion_tbl`
- `Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl`
- `Ingetek_SimuladorFechasPago_Rel_ASA_OPE_tbl`
- `Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl`
- `Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`
- `Ingetek_SimuladorFechasPago_TabularArticulo`
- `Ingetek_SimuladorFechasPago_TabularPago`
- `Ingetek_SimuladorFechasPago_infoParaPagos_tbl`
- `ItkPago`
- `MaxQueryDuration`
- `OPeSch.opeTraViaje`
- `OpeSch.OpeASAProcessingTag`
- `OpeSch.OpeAsaJob`
- `OpeSch.OpeRelPlanCargaShipID`
- `OpeSch.OpeRelPlanCargaShipIDDet`
- `OpeSch.OpeRelProyectoVtaProyectoASA`
- `OpeSch.OpeTraPlanCargaRemisionEstimacion`
- `OpeSch.OpeTraRelFacturaRemisionEstimacionDet`
- `OpeSch.opeTraMovEntsal`
- `OpeSch.opetramoventsal`
- `OpeSch.opetramoventsaldet`
- `Opesch.OpeRelPlanCargaViajeVirtual`
- `Opesch.OpeTraViaje`
- `Proy`
- `RMASch.RmaTraReclamacion`
- `RMASch.RmaTraReclamacionDet`
- `T0`
- `T1`
- `Tally`
- `VTASCh.VtaTraGrupoProforma`
- `VTASch.VtaCatAgenteWt`
- `VTASch.VtaCatClienteCuentaVw`
- `VTASch.VtaCatCriterio`
- `VTASch.VtaCatEstadoWtVw`
- `VTASch.VtaCatValorCriterio12Vw`
- `VTASch.VtaCfgClaveProyectoEspecial`
- `VTASch.VtaTraControlProyecto`
- `VTASch.VtaTraControlProyectoBita`
- `VTASch.VtaTraGrupoProforma`
- `VTASch.VtaTraGrupoProformaDet`
- `VTASch.VtaTraProforma`
- `VTASch.VtaTraProformaDet`
- `VtaSch.CarHisCreditoVw`
- `VtaSch.VtaCatClasifProyecto`
- `VtaSch.VtaCatClienteCuentaVw`
- `VtaSch.VtaCatEstatusProyecto`
- `VtaSch.VtaCatProyectoVw`
- `VtaSch.VtaCatSectorProyecto`
- `VtaSch.VtaCatTipoProyecto`
- `VtaSch.VtaCatTipoZona`
- `VtaSch.VtaCatVerticalMarket`
- `VtaSch.VtaRelFabricacionProyectoVw`
- `VtaSch.VtaRelFacturaProformaDet`
- `VtaSch.VtaTraControlProyecto`
- `VtaSch.VtaTraControlProyectoDet`
- `VtaSch.VtaTraFabricacion`
- `VtaSch.VtaTraFabricacionDet`
- `VtaSch.VtaTraFacturaDetVw`
- `VtaSch.VtaTraFacturaVw`
- `VtaSch.VtaTraGrupoProforma`
- `VtaSch.VtaTraGrupoProformaDet`
- `VtaSch.VtaTraPodArchivo`
- `VtaSch.VtaTraProforma`
- `VtaSch.VtaTraProformaDet`
- `VtaSch.vtaCatProyectoVw`
- `VtaSch.vtaTraFacturaDetVw`
- `VtaSch.vtaTraFacturaVw`
- `Vtasch.VtaTraFabricacion`
- `a`
- `b`
- `carhiscargo`
- `carsch.CarCatMovCartera`
- `carsch.CarHisAnticipo`
- `carsch.CarHisCargo`
- `carsch.CarHisCredito`
- `carsch.CarHiscredito`
- `carsch.carcatmovcartera`
- `carsch.carhiscargo`
- `dbo.ArtCatArticuloVw`
- `dbo.ArtCatUnidadVw`
- `dbo.CarHisCredito`
- `dbo.CarHiscredito`
- `dbo.ConCatParidad`
- `dbo.ITK001Remision`
- `dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl`
- `dbo.Ingetek_SimuladorFechasPago_ASA_tbl`
- `dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_Distribucion_tbl`
- `dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_tbl`
- `dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl`
- `dbo.Ingetek_SimuladorFechasPago_TabularArticulo`
- `dbo.Ingetek_SimuladorFechasPago_TabularPago`
- `dbo.TesCatMoneda`
- `dbo.TiCatUbicacion`
- `dbo.TiTraUsuario`
- `dbo.VtaCatClienteUnicoCuVw`
- `dbo.VtaCatConsignadoVw`
- `dbo.VtaCatFormaPagoVw`
- `dbo.VtaCatGrupoEstadistico`
- `dbo.artCatARticuloVw`
- `dbo.artCatARticulovW`
- `dbo.artcatarticuloVw`
- `dbo.artcatunidadVw`
- `dbo.auditoriaSedena_ITKPagos_lperaza`
- `dbo.dtproperties`
- `dbo.sysdiagrams`
- `dbo.tiCatUbicacion`
- `dbo.tiCatubicacion`
- `dbo.tiTrausuario`
- `dbo.ticatUbicacion`
- `dds`
- `deaitknet04.itk`
- `deaitknet04.operacion`
- `deaofinet05.ventas`
- `derp.query_plan`
- `dorder`
- `fesch.conn_cancelados`
- `http`
- `inputbuffer_cursor`
- `msdb.dbo`
- `opesch.OPEASAControlCodeSummary`
- `opesch.OpeASAProcessingTag`
- `opesch.OpeASAScheduling`
- `opesch.OpeTraInfoViajeEstimacion`
- `opesch.opeTraMovEntsal`
- `opesch.opeTraViaje`
- `p`
- `pg`
- `q.Query_Plan`
- `sys.all_columns`
- `sys.all_objects`
- `sys.availability_replicas`
- `sys.databases`
- `sys.dm_db_task_space_usage`
- `sys.dm_exec_query_memory_grants`
- `sys.dm_exec_query_resource_semaphores`
- `sys.dm_exec_query_stats`
- `sys.dm_exec_requests`
- `sys.dm_exec_session_wait_stats`
- `sys.dm_exec_sessions`
- `sys.dm_hadr_availability_group_states`
- `sys.dm_os_performance_counters`
- `sys.dm_os_waiting_tasks`
- `sys.dm_tran_active_transactions`
- `sys.dm_tran_session_transactions`
- `sys.resource_governor_resource_pools`
- `sys.resource_governor_workload_groups`
- `sys.sysprocesses`
- `sysdiagrams`
- `t0`
- `vtaCatProyectoVw`
- `vtasch.VtaCatCiudad`
- `vtasch.VtaCatClienteCuentaVw`
- `vtasch.VtaTraFabricacion`
- `vtasch.VtaTraFabricacionDet`
- `vtasch.VtaTraFacturaVw`
- `vtasch.VtaTraProforma`
- `vtasch.vtaCatClienteCuentaVw`
- `vtasch.vtaCatProyectoVw`
- `vtasch.vtaTraFabricacion`
- `vtasch.vtaTraFabricacionDet`
- `vtasch.vtaTraFacturaDetVw`
- `vtasch.vtaTraFacturaVw`
- `vtasch.vtatrafacturaDetVw`
- `vtasch.vtatrafacturaVw`
- `vtasch.vtatraproforma`

## Detalle por Stored Procedure

### Carsch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel

- **Archivo:** `sql_server\Carsch\CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel.sql`
- **Líneas de código:** 379
- **Tablas utilizadas:**
  - `vtasch.VtaTraProforma`
  - `Ingetek_SimuladorFechasPago_PagoDet_tbl`
  - `carsch.carhiscargo`
  - `carsch.carcatmovcartera`
  - `carhiscargo`
  - `a`
  - `Ingetek_SimuladorFechasPago_Anticipo_tbl`
  - `dbo.TesCatMoneda`
  - `b`
  - `Ingetek_SimuladorFechasPago_FADet_tbl`
  - `vtasch.vtaCatProyectoVw`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `VtaSch.VtaCatClienteCuentaVw`
- **Procedures llamados:**
  - `CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel`
  - `Carsch.CarObtenFactAnticipadas`
- **Características especiales:**
  - ⚠ OUTPUT parameters
  - ⚠ Tablas temporales

### Carsch.CarObtenFactAnticipadas

- **Archivo:** `sql_server\Carsch\CarObtenFactAnticipadas.sql`
- **Líneas de código:** 517
- **Tablas utilizadas:**
  - `CARSch.CarCatEnfoqueMovVw`
  - `CarSch.CarCatEnfoqueMovVw`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `CarSch.CarVtaCatOrganizacionWtVw`
  - `CARHISCREDITO`
  - `vtasch.VtaCatClienteCuentaVw`
  - `CarHisCredito`
  - `dbo.CarHisCredito`
  - `CarHisCargo`
  - `CarSch.CarTraCargoFADescuento`
- **Procedures llamados:**
  - `Carsch.CarObtenFactAnticipadas`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.IngetekInforme_SimuladorFechasPago_SP

- **Archivo:** `sql_server\dbo\IngetekInforme_SimuladorFechasPago_SP.sql`
- **Líneas de código:** 3829
- **Tablas utilizadas:**
  - `carsch.CarCatMovCartera`
  - `CarSch.CarCatEnfoqueMovVw`
  - `FESCH.conn_encabezado`
  - `deaitknet04.operacion`
  - `VtaSch.VtaTraProforma`
  - `vtasch.VtaCatClienteCuentaVw`
  - `CarSch.CarVtaCatMarcaVW`
  - `dbo.ArtCatArticuloVw`
  - `CarSch.CarRastrearAnticipoFichaFn`
  - `VTASch.VtaTraProforma`
  - `VTASch.VtaTraGrupoProformaDet`
  - `ItkPago`
  - `Carsch.CarHiscargo`
  - `Carsch.CarCatMovCartera`
  - `carsch.CarHiscredito`
  - `VtaSch.VtaRelFabricacionProyectoVw`
  - `CarSch.CarTraFichaDeposito`
  - `a`
  - `dbo.ITK001Remision`
  - `dbo.tiCatUbicacion`
  - `dbo.VtaCatConsignadoVw`
  - `dbo.TesCatMoneda`
  - `T0`
  - `VTASch.VtaTraGrupoProforma`
  - `deaofinet05.ventas`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `VtaSch.VtaTraProformaDet`
  - `VtaSch.VtaRelFacturaProformaDet`
  - `carsch.CarHisCredito`
  - `dbo.VtaCatFormaPagoVw`
  - `p`
  - `pg`
  - `CarSch.CarHisCargoIVAVw`
  - `VtaSch.VtaTraFacturaVw`
  - `VtaSch.VtaTraFacturaDetVw`
  - `VTASch.VtaTraProformaDet`
  - `VtaSch.vtaTraFacturaVw`
  - `CarSch.CarTraFichaCheque`
  - `carsch.CarHisAnticipo`
  - `dbo.auditoriaSedena_ITKPagos_lperaza`
  - `vtasch.vtaTraFacturaVw`
  - `Carsch.CarTraCancelacionCFDI`
  - `CarSch.CarCatMovCartera`
  - `vtasch.vtaCatProyectoVw`
  - `carsch.CarHisCargo`
- **Procedures llamados:**
  - `sp_executesql`
- **Características especiales:**
  - ⚠ Tablas temporales
  - ⚠ WHILE loops

### dbo.Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto.sql`
- **Líneas de código:** 241
- **Tablas utilizadas:**
  - `B`
  - `VTASch.VtaTraControlProyectoBita`
  - `dbo.TiTraUsuario`
  - `VtaSch.vtaCatProyectoVw`
  - `VtaSch.VtaCatEstatusProyecto`
- **Características especiales:**
  - ⚠ Tablas temporales
  - ⚠ WHILE loops

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1.sql`
- **Líneas de código:** 1607
- **Tablas utilizadas:**
  - `Vtasch.VtaTraFabricacion`
  - `FESCH.conn_encabezado`
  - `dbo.Ingetek_SimuladorFechasPago_TabularArticulo`
  - `OpeSch.OpeTraPlanCargaRemisionEstimacion`
  - `dbo.artcatarticuloVw`
  - `vtasch.VtaCatClienteCuentaVw`
  - `dbo.ArtCatArticuloVw`
  - `VtaSch.VtaRelFabricacionProyectoVw`
  - `vtasch.vtatraproforma`
  - `a`
  - `opesch.OpeTraInfoViajeEstimacion`
  - `dbo.tiCatUbicacion`
  - `vtasch.VtaTraFabricacionDet`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`
  - `dbo.TiCatUbicacion`
  - `Ingetek_SimuladorFechasPago_Fabricaciones_tbl`
  - `dbo.VtaCatConsignadoVw`
  - `fesch.conn_cancelados`
  - `Opesch.OpeRelPlanCargaViajeVirtual`
  - `OpeSch.opetramoventsaldet`
  - `OpeSch.OpeTraRelFacturaRemisionEstimacionDet`
  - `T0`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `dbo.artCatARticulovW`
  - `VtaSch.VtaTraProformaDet`
  - `OpeSch.opetramoventsal`
  - `dbo.VtaCatFormaPagoVw`
  - `Opesch.OpeTraViaje`
  - `vtasch.vtaTraFabricacionDet`
  - `vtasch.vtaTraFacturaDetVw`
  - `dbo.artcatunidadVw`
  - `VtaSch.VtaTraPodArchivo`
  - `VtaSch.VtaCatClienteCuentaVw`
  - `dbo.ticatUbicacion`
  - `OpeSch.opeTraMovEntsal`
  - `Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`
  - `A`
  - `vtasch.vtaTraFabricacion`
  - `Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl`
  - `Ingetek_SimuladorFechasPago_TabularPago`
  - `vtasch.vtatrafacturaVw`
  - `vtasch.vtatrafacturaDetVw`
  - `vtasch.vtaTraFacturaVw`
  - `VtaSch.vtaTraFacturaDetVw`
  - `vtasch.vtaCatProyectoVw`
- **Procedures llamados:**
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo`
  - `dbo.Ingetek_SimuladorFechasPago_RMA_SP_Paso4`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1`
  - `sp_rename`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5.sql`
- **Líneas de código:** 273
- **Tablas utilizadas:**
  - `VTASch.VtaTraControlProyecto`
  - `dbo.ArtCatArticuloVw`
  - `VtaSch.VtaCatTipoZona`
  - `VtaSch.VtaCatProyectoVw`
  - `VtaSch.VtaCatClasifProyecto`
  - `dbo.ArtCatUnidadVw`
  - `VTASch.VtaCatCriterio`
  - `dbo.TesCatMoneda`
  - `vtasch.vtaCatClienteCuentaVw`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `dbo.VtaCatFormaPagoVw`
  - `VtaSch.VtaCatVerticalMarket`
  - `dbo.tiTrausuario`
  - `VtaSch.VtaCatTipoProyecto`
  - `b`
  - `VTASch.VtaCatAgenteWt`
  - `dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_tbl`
  - `VtaSch.VtaCatSectorProyecto`
  - `VtaSch.VtaTraControlProyecto`
  - `VtaSch.VtaCatEstatusProyecto`
  - `VTASch.VtaCatClienteCuentaVw`
  - `VtaSch.VtaTraControlProyectoDet`
  - `dbo.TiTraUsuario`
  - `VTASch.VtaCfgClaveProyectoEspecial`
  - `VTASch.VtaCatEstadoWtVw`
  - `VTASch.VtaCatValorCriterio12Vw`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1.sql`
- **Líneas de código:** 247
- **Tablas utilizadas:**
  - `VTASch.VtaCatValorCriterio12Vw`
  - `VtaSch.vtaTraFacturaVw`
  - `T1`
  - `dbo.ArtCatUnidadVw`
  - `Proy`
  - `dbo.VtaCatGrupoEstadistico`
  - `VTASch.VtaCatCriterio`
  - `VtaSch.CarHisCreditoVw`
  - `dbo.ArtCatArticuloVw`
  - `VtaSch.VtaTraControlProyectoDet`
  - `VtaSch.VtaTraFabricacion`
  - `sys.all_objects`
  - `VtaSch.VtaTraFacturaDetVw`
  - `VTASch.VtaCfgClaveProyectoEspecial`
  - `dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_Distribucion_tbl`
  - `VtaSch.VtaTraControlProyecto`
  - `Tally`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1_Distribucion_ProyComercial

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1_Distribucion_ProyComercial.sql`
- **Líneas de código:** 245
- **Tablas utilizadas:**
  - `VTASch.VtaCatValorCriterio12Vw`
  - `VtaSch.vtaTraFacturaVw`
  - `T1`
  - `dbo.ArtCatUnidadVw`
  - `Proy`
  - `dbo.VtaCatGrupoEstadistico`
  - `VTASch.VtaCatCriterio`
  - `VtaSch.CarHisCreditoVw`
  - `dbo.ArtCatArticuloVw`
  - `VtaSch.VtaTraControlProyectoDet`
  - `VtaSch.VtaTraFabricacion`
  - `sys.all_objects`
  - `VtaSch.VtaTraFacturaDetVw`
  - `VTASch.VtaCfgClaveProyectoEspecial`
  - `dbo.Ingetek_SimuladorFechasPago_ProyectoComercial_Distribucion_tbl`
  - `VtaSch.VtaTraControlProyecto`
  - `Tally`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago.sql`
- **Líneas de código:** 405
- **Tablas utilizadas:**
  - `dbo.tiCatUbicacion`
  - `FleSch.FleCatEstatusGuiaVw`
  - `FleSch.FleTesCatMonedaVw`
  - `FleSch.FLECatTransportistaCen`
  - `FleSch.FleTraConcentrado`
  - `a`
  - `Ingetek_SimuladorFechasPago_TabularPago`
  - `dbo.TesCatMoneda`
  - `FleSch.FLECatTransporteCen`
  - `dbo.ConCatParidad`
  - `FleSch.FleTraGuia`
  - `FleSch.FleTraTabular`
  - `FleSch.FleCatTransportistaVw`
  - `vtasch.VtaCatCiudad`
  - `FleSch.FleCxpTraTabular`
  - `dbo.tiCatubicacion`
  - `deaitknet04.itk`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo.sql`
- **Líneas de código:** 131
- **Tablas utilizadas:**
  - `dbo.tiCatUbicacion`
  - `dbo.Ingetek_SimuladorFechasPago_TabularArticulo`
  - `dbo.Ingetek_SimuladorFechasPago_TabularPago`
  - `dbo.TesCatMoneda`
  - `dbo.ArtCatArticuloVw`
  - `dbo.ConCatParidad`
  - `FleSch.FleTraTabularDet`
  - `FleSch.FleTraTabular`
  - `Ingetek_SimuladorFechasPago_TabularArticulo`
  - `a`

### dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA.sql`
- **Líneas de código:** 439
- **Tablas utilizadas:**
  - `dbo.Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl`
  - `OpeSch.OpeASAProcessingTag`
  - `Ingetek_SimuladorFechasPago_Rel_ASA_OPE_tbl`
  - `opesch.opeTraMovEntsal`
  - `opesch.OPEASAControlCodeSummary`
  - `OpeSch.OpeRelProyectoVtaProyectoASA`
  - `dbo.Ingetek_SimuladorFechasPago_ASA_tbl`
  - `opesch.OpeASAProcessingTag`
  - `opesch.opeTraViaje`
  - `OPeSch.opeTraViaje`
  - `a`
  - `dbo.Ingetek_SimuladorFechasPago_ASA_Articulo_tbl`
  - `dorder`
  - `OpeSch.OpeAsaJob`
  - `Ingetek_SimuladorFechasPago_Rel_ASA_OPE_Articulo_tbl`
  - `opesch.OpeASAScheduling`
  - `OpeSch.OpeRelPlanCargaShipIDDet`
  - `OpeSch.OpeRelPlanCargaShipID`
- **Características especiales:**
  - ⚠ Tablas temporales

### dbo.Ingetek_SimuladorFechasPago_Pagos_SP_Paso3

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_Pagos_SP_Paso3.sql`
- **Líneas de código:** 1383
- **Tablas utilizadas:**
  - `carsch.CarCatMovCartera`
  - `CarSch.CarCatEnfoqueMovVw`
  - `vtasch.VtaCatClienteCuentaVw`
  - `CarSch.CarVtaCatMarcaVW`
  - `CarSch.CarRastrearAnticipoFichaFn`
  - `Carsch.CarHiscargo`
  - `ItkPago`
  - `Carsch.CarCatMovCartera`
  - `CarSch.CarTraFichaDeposito`
  - `dbo.tiCatUbicacion`
  - `Ingetek_SimuladorFechasPago_Pagos_tbl`
  - `dbo.TesCatMoneda`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `Ingetek_SimuladorFechasPago_NC_FactEmb_tbl`
  - `dbo.CarHiscredito`
  - `p`
  - `pg`
  - `Ingetek_SimuladorFechasPago_NC_FactAnt_tbl`
  - `CarSch.CarHisCargoIVAVw`
  - `Ingetek_SimuladorFechasPago_FADet_tbl`
  - `Ingetek_SimuladorFechasPago_PagoDet_tbl`
  - `CarSch.CarTraFichaCheque`
  - `carsch.CarHisAnticipo`
  - `vtasch.vtaTraFacturaVw`
  - `CarSch.CarCatMovCartera`
  - `Ingetek_SimuladorFechasPago_infoParaPagos_tbl`
  - `vtasch.vtaCatProyectoVw`
  - `carsch.CarHisCargo`
- **Procedures llamados:**
  - `CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel`
  - `Ingetek_SimuladorFechasPago_Pagos_SP_Paso3`
  - `sp_executesql`
- **Características especiales:**
  - ⚠ Tablas temporales
  - ⚠ WHILE loops

### dbo.Ingetek_SimuladorFechasPago_RMA_SP_Paso4

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_RMA_SP_Paso4.sql`
- **Líneas de código:** 149
- **Tablas utilizadas:**
  - `RMASch.RmaTraReclamacionDet`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `dbo.TiCatUbicacion`
  - `RMASch.RmaTraReclamacion`
  - `vtasch.VtaCatClienteCuentaVw`
  - `dbo.ArtCatArticuloVw`
  - `VTASch.VtaTraProforma`
  - `VTASch.VtaTraGrupoProforma`
  - `VtaSch.VtaTraFabricacionDet`
  - `VtaSch.VtaTraFabricacion`
  - `VtaSch.VtaTraFacturaVw`
  - `vtasch.vtaTraFacturaVw`
  - `a`
  - `VTASch.VtaTraProformaDet`
  - `Ingetek_SimuladorFechasPago_RMA_tbl`
  - `vtasch.vtaCatProyectoVw`
  - `VtaSch.VtaCatProyectoVw`

### dbo.Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2

- **Archivo:** `sql_server\dbo\Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2.sql`
- **Líneas de código:** 1957
- **Tablas utilizadas:**
  - `vtasch.VtaTraProforma`
  - `FESCH.conn_encabezado`
  - `VtaSch.VtaTraProforma`
  - `vtasch.VtaCatClienteCuentaVw`
  - `Ingetek_SimuladorFechasPago_Refacturacion_Articulo_tbl`
  - `VtaSch.VtaTraGrupoProforma`
  - `VTASch.VtaTraProforma`
  - `VTASch.VtaTraGrupoProformaDet`
  - `VtaSch.VtaTraGrupoProformaDet`
  - `dbo.ArtCatArticuloVw`
  - `a`
  - `dbo.artCatARticuloVw`
  - `t0`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl`
  - `Ingetek_SimuladorFechasPago_Refacturacion_tbl`
  - `fesch.conn_cancelados`
  - `T0`
  - `VTASch.VtaTraGrupoProforma`
  - `dbo.VtaCatClienteUnicoCuVw`
  - `VtaSch.VtaTraProformaDet`
  - `VtaSch.VtaRelFacturaProformaDet`
  - `dbo.VtaCatFormaPagoVw`
  - `vtasch.VtaTraFabricacion`
  - `VtaSch.VtaTraFacturaVw`
  - `VtaSch.VtaTraFacturaDetVw`
  - `VTASch.VtaTraProformaDet`
  - `dbo.ticatUbicacion`
  - `VtaSch.vtaTraFacturaVw`
  - `vtasch.VtaTraFacturaVw`
  - `Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl`
  - `VTASCh.VtaTraGrupoProforma`
  - `Ingetek_SimuladorFechasPago_FacturaEmbarque_articulo_tbl`
  - `vtasch.vtaTraFacturaVw`
  - `Ingetek_SimuladorFechasPago_infoParaPagos_tbl`
  - `vtasch.vtaCatProyectoVw`
- **Procedures llamados:**
  - `Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2`
- **Características especiales:**
  - ⚠ Tablas temporales
  - ⚠ WHILE loops

### dbo.Obtenerproyecto

- **Archivo:** `sql_server\dbo\Obtenerproyecto.sql`
- **Líneas de código:** 39
- **Tablas utilizadas:**
  - `vtaCatProyectoVw`

### dbo.sp_BlitzWho

- **Archivo:** `sql_server\dbo\sp_BlitzWho.sql`
- **Líneas de código:** 2775
- **Tablas utilizadas:**
  - `sys.dm_tran_session_transactions`
  - `msdb.dbo`
  - `sys.resource_governor_workload_groups`
  - `sys.dm_hadr_availability_group_states`
  - `sys.dm_exec_query_stats`
  - `http`
  - `MaxQueryDuration`
  - `sys.dm_tran_active_transactions`
  - `derp.query_plan`
  - `sys.dm_os_waiting_tasks`
  - `sys.dm_exec_requests`
  - `sys.all_objects`
  - `sys.dm_os_performance_counters`
  - `sys.resource_governor_resource_pools`
  - `sys.databases`
  - `sys.availability_replicas`
  - `sys.dm_db_task_space_usage`
  - `sys.dm_exec_session_wait_stats`
  - `q.Query_Plan`
  - `sys.dm_exec_query_memory_grants`
  - `10`
  - `sys.dm_exec_query_resource_semaphores`
  - `sys.sysprocesses`
  - `DATE`
  - `sys.all_columns`
  - `sys.dm_exec_sessions`
  - `inputbuffer_cursor`
- **Procedures llamados:**
  - `sp_executesql`
  - `as`
  - `NVARCHAR`
- **Características especiales:**
  - ⚠ OUTPUT parameters
  - ⚠ Tablas temporales
  - ⚠ Cursores
  - ⚠ WHILE loops

### dbo.sp_alterdiagram

- **Archivo:** `sql_server\dbo\sp_alterdiagram.sql`
- **Líneas de código:** 135
- **Tablas utilizadas:**
  - `dds`
  - `dbo.sysdiagrams`
- **Procedures llamados:**
  - `AS`
  - `as`

### dbo.sp_creatediagram

- **Archivo:** `sql_server\dbo\sp_creatediagram.sql`
- **Líneas de código:** 121
- **Tablas utilizadas:**
  - `dbo.sysdiagrams`
- **Procedures llamados:**
  - `AS`
  - `as`

### dbo.sp_dropdiagram

- **Archivo:** `sql_server\dbo\sp_dropdiagram.sql`
- **Líneas de código:** 87
- **Tablas utilizadas:**
  - `dbo.sysdiagrams`
- **Procedures llamados:**
  - `AS`

### dbo.sp_helpdiagramdefinition

- **Archivo:** `sql_server\dbo\sp_helpdiagramdefinition.sql`
- **Líneas de código:** 85
- **Tablas utilizadas:**
  - `dbo.sysdiagrams`
- **Procedures llamados:**
  - `AS`
  - `as`

### dbo.sp_helpdiagrams

- **Archivo:** `sql_server\dbo\sp_helpdiagrams.sql`
- **Líneas de código:** 67
- **Tablas utilizadas:**
  - `sysdiagrams`
- **Procedures llamados:**
  - `AS`

### dbo.sp_renamediagram

- **Archivo:** `sql_server\dbo\sp_renamediagram.sql`
- **Líneas de código:** 129
- **Tablas utilizadas:**
  - `dbo.sysdiagrams`
- **Procedures llamados:**
  - `AS`

### dbo.sp_upgraddiagrams

- **Archivo:** `sql_server\dbo\sp_upgraddiagrams.sql`
- **Líneas de código:** 125
- **Tablas utilizadas:**
  - `dbo.dtproperties`
  - `dbo.sysdiagrams`

## Dependencias entre Procedures

```mermaid
graph TD
  Carsch_CarObtenFactAnticipadas[Carsch.CarObtenFactAnticipadas] --> Carsch_CarObtenFactAnticipadas[Carsch.CarObtenFactAnticipadas]
  Carsch_CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel[Carsch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel] --> CarSch_CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel[CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel]
  Carsch_CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel[Carsch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel] --> Carsch_CarObtenFactAnticipadas[Carsch.CarObtenFactAnticipadas]
  dbo_IngetekInforme_SimuladorFechasPago_SP[dbo.IngetekInforme_SimuladorFechasPago_SP] --> sp_executesql[sp_executesql]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> dbo_Ingetek_SimuladorFechasPago_RMA_SP_Paso4[dbo.Ingetek_SimuladorFechasPago_RMA_SP_Paso4]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> sp_rename[sp_rename]
  dbo_Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1[dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1] --> Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5[Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5]
  dbo_Ingetek_SimuladorFechasPago_Pagos_SP_Paso3[dbo.Ingetek_SimuladorFechasPago_Pagos_SP_Paso3] --> CarSch_CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel[CarSch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel]
  dbo_Ingetek_SimuladorFechasPago_Pagos_SP_Paso3[dbo.Ingetek_SimuladorFechasPago_Pagos_SP_Paso3] --> Ingetek_SimuladorFechasPago_Pagos_SP_Paso3[Ingetek_SimuladorFechasPago_Pagos_SP_Paso3]
  dbo_Ingetek_SimuladorFechasPago_Pagos_SP_Paso3[dbo.Ingetek_SimuladorFechasPago_Pagos_SP_Paso3] --> sp_executesql[sp_executesql]
  dbo_Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2[dbo.Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2] --> Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2[Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2]
  dbo_sp_alterdiagram[dbo.sp_alterdiagram] --> AS[AS]
  dbo_sp_alterdiagram[dbo.sp_alterdiagram] --> as[as]
  dbo_sp_BlitzWho[dbo.sp_BlitzWho] --> sp_executesql[sp_executesql]
  dbo_sp_BlitzWho[dbo.sp_BlitzWho] --> as[as]
  dbo_sp_BlitzWho[dbo.sp_BlitzWho] --> NVARCHAR[NVARCHAR]
  dbo_sp_creatediagram[dbo.sp_creatediagram] --> AS[AS]
  dbo_sp_creatediagram[dbo.sp_creatediagram] --> as[as]
  dbo_sp_dropdiagram[dbo.sp_dropdiagram] --> AS[AS]
  dbo_sp_helpdiagramdefinition[dbo.sp_helpdiagramdefinition] --> AS[AS]
  dbo_sp_helpdiagramdefinition[dbo.sp_helpdiagramdefinition] --> as[as]
  dbo_sp_helpdiagrams[dbo.sp_helpdiagrams] --> AS[AS]
  dbo_sp_renamediagram[dbo.sp_renamediagram] --> AS[AS]
```

