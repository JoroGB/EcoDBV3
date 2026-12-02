-- Ejecutar desde la raíz del proyecto después de cargar sql/base.sql.
CREATE TEMP TABLE csv_proyectos_oc (
  oc TEXT,
  proyecto_asignado TEXT
);
CREATE TEMP TABLE csv_values_with_date (
  descripcion TEXT,
  codigo TEXT,
  tipo_de_material TEXT,
  unidad TEXT,
  cantidad TEXT,
  tipo_de_movimiento TEXT,
  proveedor TEXT,
  oc TEXT,
  recibe_de TEXT,
  ubicacion TEXT,
  fecha TEXT,
  estado TEXT
);

.mode csv
.import assets/proyectos_oc.csv csv_proyectos_oc
.import assets/values_with_date.csv csv_values_with_date
.mode list

CREATE TEMP TABLE prueba_lotes AS
WITH proyectos AS (
  SELECT
    CAST(REPLACE(TRIM(oc), char(65279), '') AS INTEGER) AS oc,
    MIN(NULLIF(TRIM(proyecto_asignado), '')) AS proyecto_asignado
  FROM csv_proyectos_oc
  WHERE NULLIF(TRIM(oc), '') IS NOT NULL
  GROUP BY CAST(REPLACE(TRIM(oc), char(65279), '') AS INTEGER)
),
ordenes_candidatas AS (
  SELECT
    p.oc,
    p.proyecto_asignado,
    COUNT(*) AS cantidad_entradas,
    MIN(NULLIF(TRIM(v.proveedor), '')) AS proveedor
  FROM proyectos p
  JOIN csv_values_with_date v
    ON p.oc = CAST(REPLACE(TRIM(v.oc), char(65279), '') AS INTEGER)
  WHERE NULLIF(TRIM(v.descripcion), '') IS NOT NULL
    AND LOWER(TRIM(v.tipo_de_movimiento)) = 'entrada'
    AND p.proyecto_asignado <> '--'
  GROUP BY p.oc, p.proyecto_asignado
  ORDER BY cantidad_entradas DESC, p.oc
  LIMIT 10
)
SELECT
  ROW_NUMBER() OVER (ORDER BY cantidad_entradas DESC, oc) AS orden_prueba,
  990000 + ROW_NUMBER() OVER (ORDER BY cantidad_entradas DESC, oc) AS numero_lote,
  oc,
  proyecto_asignado,
  proveedor
FROM ordenes_candidatas;

INSERT INTO orden_de_compra (oc, proveedor, proyecto_asignado)
SELECT oc, proveedor, proyecto_asignado
FROM prueba_lotes;

INSERT INTO lotes (numero_lote, oc)
SELECT numero_lote, oc
FROM prueba_lotes;

CREATE TEMP TABLE prueba_entradas AS
WITH valores AS (
  SELECT
    v.rowid AS fila_csv,
    v.descripcion,
    v.codigo,
    v.tipo_de_material,
    v.unidad,
    CAST(TRIM(v.cantidad) AS INTEGER) AS cantidad,
    CAST(REPLACE(TRIM(v.oc), char(65279), '') AS INTEGER) AS oc,
    v.ubicacion,
    v.fecha,
    v.estado
  FROM csv_values_with_date v
  WHERE NULLIF(TRIM(v.descripcion), '') IS NOT NULL
    AND LOWER(TRIM(v.tipo_de_movimiento)) = 'entrada'
    AND CAST(TRIM(v.cantidad) AS INTEGER) > 0
),
entradas_ordenadas AS (
  SELECT
    v.*,
    l.orden_prueba,
    l.numero_lote,
    l.proyecto_asignado,
    ROW_NUMBER() OVER (PARTITION BY v.oc ORDER BY v.fila_csv) AS fila_de_oc
  FROM valores v
  JOIN prueba_lotes l ON l.oc = v.oc
)
SELECT
  fila_csv,
  orden_prueba,
  numero_lote,
  proyecto_asignado,
  COALESCE(NULLIF(TRIM(descripcion), ''), 'Artículo CSV ' || fila_csv) AS descripcion,
  COALESCE(NULLIF(TRIM(codigo), ''), 'TEST-CSV-' || fila_csv) AS codigo,
  COALESCE(NULLIF(TRIM(tipo_de_material), ''), 'otro') AS tipo_de_material,
  COALESCE(NULLIF(TRIM(unidad), ''), 'unidad') AS unidad,
  cantidad,
  COALESCE(NULLIF(TRIM(ubicacion), ''), 'Bodega de prueba') AS ubicacion,
  NULLIF(TRIM(fecha), '') AS fecha,
  NULLIF(TRIM(estado), '') AS estado
FROM entradas_ordenadas
WHERE fila_de_oc <= 5;

INSERT INTO vw_material (
  descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
  tipo_de_movimiento, fecha, numero_lote, ubicacion, estado
)
SELECT
  descripcion, codigo, 'material', tipo_de_material, unidad, cantidad,
  'entrada', fecha, numero_lote, ubicacion, estado
FROM prueba_entradas
ORDER BY fila_csv;

-- Salida manual: usa un artículo de la tercera OC de prueba.
INSERT INTO vw_salida (
  id_inventario, cantidad, tipo_de_movimiento, autoriza, entrega, recibe, destino
)
SELECT
  i.id, 1, 'salida', 'Prueba manual CSV', 'Bodega', 'Proyecto', e.proyecto_asignado
FROM prueba_entradas e
JOIN inventario i ON i.codigo = e.codigo
WHERE e.orden_prueba = 3
ORDER BY e.fila_csv
LIMIT 1;

-- Las salidas agrupadas usan lotes distintos para no consumir dos veces las entradas.
INSERT INTO salida_por_lote (numero_lote, autoriza, entrega, recibe, destino)
SELECT numero_lote, 'Prueba por lote CSV', 'Bodega', 'Proyecto', proyecto_asignado
FROM prueba_lotes
WHERE orden_prueba = 1;

INSERT INTO salida_por_oc (oc, autoriza, entrega, recibe)
SELECT oc, 'Prueba por OC CSV', 'Bodega', 'Proyecto'
FROM prueba_lotes
WHERE orden_prueba = 2;

SELECT 'lotes creados', COUNT(*) FROM prueba_lotes;
SELECT 'entradas cargadas', COUNT(*) FROM prueba_entradas;
SELECT 'salidas manuales', COUNT(*) FROM vw_salida
WHERE autoriza = 'Prueba manual CSV';
SELECT 'salidas por lote', COUNT(*) FROM vw_salida
WHERE autoriza = 'Prueba por lote CSV';
SELECT 'salidas por OC', COUNT(*) FROM vw_salida
WHERE autoriza = 'Prueba por OC CSV';
