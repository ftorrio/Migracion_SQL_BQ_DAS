-- DEBUG: ¿Por qué una factura directa tiene remisiones?
-- Reemplaza 'TU_FACTURA' con el número de factura que ves como directa con remisión

DECLARE factura_problema STRING DEFAULT 'QH13256';  -- ← CAMBIA ESTE NÚMERO

-- Ver si esta factura está en RemisionesQS
SELECT 
    'RemisionesQS' as fuente,
    fact.idfactura,
    fact.idfacturaalfanumerico,
    mov.idfacturaalfanumerico as remision,
    movdet.PesoEmbarcado
FROM `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraPlanCargaRemisionEstimacion` est
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraMovEntSal` mov 
    ON est.claubicacionventa = mov.claubicacion 
    AND est.idviajeventa = mov.idviaje 
    AND clamotivoEntrada = 1
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OPETraMovEntSalDet` movdet 
    ON mov.idmoventsal = movdet.idmoventsal
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.OpeSch_OpeTraRelFacturaRemisionEstimacionDet` det 
    ON det.remisionalfanumerico = mov.idfacturaalfanumerico
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_vtaTraProforma` pro 
    ON det.folioproforma = pro.idproforma
INNER JOIN `dfor-prj-prod.dlabsbd01_kraken_abt.VtaSch_VtaCTraFactura` fact 
    ON pro.idfacturanueva = fact.idfactura
WHERE fact.idfacturaalfanumerico = factura_problema;

-- Ver si esta factura tiene remisiones físicas reales
SELECT 
    'Verificación' as nota,
    'Si este query retorna filas, la factura SÍ tiene remisiones (debería ser QH)' as interpretacion,
    'Si este query retorna 0 filas, hay un error en el join' as interpretacion2;

