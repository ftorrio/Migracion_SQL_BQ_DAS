-- Deduplicación de refacturas: deja 1 fila por IdFacturaOrigen
-- Criterio: más reciente por FechaFacturaFinal; en empate, mayor VecesRefacturado y FacturaFinal

-- 1) Crear tabla deduplicada (no sobrescribe la original)
CREATE OR REPLACE TABLE `deasol-prj-sandbox.status_03_gold_layer_comercial.refacturas_dedup`
PARTITION BY DATE(FechaFacturaFinal)
CLUSTER BY IdFacturaOrigen, FacturaFinal AS
SELECT * EXCEPT(rn)
FROM (
  SELECT r.*, ROW_NUMBER() OVER (
    PARTITION BY IdFacturaOrigen
    ORDER BY FechaFacturaFinal DESC, VecesRefacturado DESC, FacturaFinal DESC
  ) rn
  FROM `deasol-prj-sandbox.status_03_gold_layer_comercial.refacturas` r
)
WHERE rn = 1;

-- 2) (Opcional) Reemplazar la tabla original con la versión deduplicada
-- Descomenta si quieres que la tabla principal quede sin duplicados
-- CREATE OR REPLACE TABLE `deasol-prj-sandbox.status_03_gold_layer_comercial.refacturas`
-- PARTITION BY DATE(FechaFacturaFinal)
-- CLUSTER BY IdFacturaOrigen, FacturaFinal AS
-- SELECT * FROM `deasol-prj-sandbox.status_03_gold_layer_comercial.refacturas_dedup`;




