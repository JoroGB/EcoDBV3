-- Ejecutar una sola vez sobre una base creada con el esquema anterior.
-- Conserva el valor existente de proyecto_asignado y lo clasifica como proyecto.
BEGIN TRANSACTION;

ALTER TABLE lote_entrada RENAME COLUMN proyecto_asignado TO destino;
ALTER TABLE lote_entrada
  ADD COLUMN tipo_destino text CHECK (tipo_destino IN ('proyecto', 'almacenamiento'));

UPDATE lote_entrada
SET tipo_destino = 'proyecto'
WHERE destino IS NOT NULL;

DROP VIEW IF EXISTS vw_destino_entrada;
CREATE VIEW vw_destino_entrada AS
SELECT
  ea.idm,
  ea.oc,
  ea.numero_lote,
  COALESCE(oc.proyecto_asignado, le.destino) AS destino_asignado,
  CASE
    WHEN oc.proyecto_asignado IS NOT NULL THEN 'proyecto'
    ELSE le.tipo_destino
  END AS tipo_destino_asignado
FROM entrada_ad ea
LEFT JOIN orden_de_compra oc ON oc.oc = ea.oc
LEFT JOIN lote_entrada le ON le.numero_lote = ea.numero_lote;

DROP TRIGGER IF EXISTS tr_en_ad;
CREATE TRIGGER tr_en_ad
BEFORE INSERT ON entrada_ad
BEGIN
  INSERT INTO lote_entrada(numero_lote)
    SELECT new.numero_lote
    WHERE new.numero_lote IS NOT NULL
    ON CONFLICT(numero_lote) DO NOTHING;
  INSERT INTO orden_de_compra(oc)
    SELECT new.oc
    WHERE new.oc IS NOT NULL
    ON CONFLICT(oc) DO NOTHING;
END;

COMMIT;