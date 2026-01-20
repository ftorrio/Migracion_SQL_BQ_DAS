-- Tabla de trabajo para stored procedure
-- Origen: dbo.Ingetek_SimuladorFechasPago_TabularArticulo
-- Destino: deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularArticulo

CREATE TABLE IF NOT EXISTS `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_TabularArticulo` (
  claUbicacion INT64,
  idTabular INT64,
  ClatipoTabular INT64,
  FechaTabular TIMESTAMP,
  claEmpresa INT64,
  ClaTransportista INT64,
  idViaje STRING,
  idBoleta STRING,
  ClaMoneda INT64,
  NomMoneda STRING,
  TipoCambio FLOAT64,
  ClaArticulo INT64,
  clavearticulo STRING,
  nomarticulo STRING,
  ImporteConvenio FLOAT64,
  ImporteSinIVA FLOAT64,
  ImporteAgregados FLOAT64 NOT NULL,
  PorcIVA FLOAT64,
  PorcRetencion FLOAT64,
  ImportePagarFinal FLOAT64,
  KmsReal FLOAT64,
  MontoKm FLOAT64,
  KmsPagar FLOAT64,
  EficienciaCarga FLOAT64,
  EficienciaViaje FLOAT64,
  ClaCiudadOrigen INT64,
  NomCiudadOrigen STRING,
  ClaCiudadDestino INT64,
  NomCiudadDestino STRING,
  claTransporte INT64,
  NomTransporte STRING,
  Nomtransportista STRING,
  NumTransportista INT64
);
