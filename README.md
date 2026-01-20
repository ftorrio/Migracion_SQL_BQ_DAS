# Migración SQL Server a BigQuery
## Proyecto: Ingetek_Das Store Procedures

### Objetivo
Migrar la lógica de stored procedures desde SQL Server (DEAFILIALES) a BigQuery (deasol-prj-sandbox.sandbox)

### Información de Conexión

**SQL Server (Origen):**
- Servidor: DEAFILIALES
- Base de Datos: Ingetek_Das
- Usuario: Integrafil
- Password: k#jM3l0!

**BigQuery (Destino):**
- Proyecto: deasol-prj-sandbox
- Dataset: sandbox

### Estructura del Proyecto

```
/
├── sql_server/           # Stored procedures originales extraídos de SQL Server
├── bigquery/            # Stored procedures convertidos para BigQuery
├── mappings/            # Mapeos de tablas y funciones
├── scripts/             # Scripts de extracción y deployment
└── docs/                # Documentación de la migración
```

### Estado de Migración

| Stored Procedure | Status | Notas |
|-----------------|--------|-------|
| Carsch.CAR_CU4_Pag1_Grid_FacturasAnticipadas_Sel | Pendiente | |
| Carsch.CarObtenFactAnticipadas | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1 | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5 | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1 | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_5_1_Distribucion_ProyComercial | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_7_TabularPago | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_8_TabularArticulo | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_9_ASA | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_Pagos_SP_Paso3 | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_Refacturacion_SP_Paso2 | Pendiente | |
| dbo.Ingetek_SimuladorFechasPago_RMA_SP_Paso4 | Pendiente | |
| dbo.IngetekInforme_SimuladorFechasPago_SP | Pendiente | |
| dbo.Obtenerproyecto | Pendiente | |
| dbo.sp_BlitzWho | Pendiente | |

### Próximos Pasos

1. ✅ Crear estructura del proyecto
2. 🔄 Extraer stored procedures desde SQL Server
3. ⏳ Mapear tablas
4. ⏳ Convertir sintaxis
5. ⏳ Deploy a BigQuery



