#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DATABASE="${DB_PATH:-$SCRIPT_DIR/eco.db}"
OUTPUT="${1:-$SCRIPT_DIR/tabla_hechos.csv}"

if [[ ! -f "$DATABASE" ]]; then
  printf 'No existe la base de datos: %s\n' "$DATABASE" >&2
  exit 1
fi

sqlite3 -header -csv "$DATABASE" > "$OUTPUT" <<'SQL'
SELECT
  mo.id AS movimiento_id,
  mo.fecha AS fecha_movimiento,
  i.id AS articulo_id,
  i.codigo AS codigo_articulo,
  i.descripcion AS descripcion_articulo,
  i.tipo AS categoria_inventario,
  mo.tipo AS tipo_movimiento,
  mo.cantidad AS cantidad_movimiento,
  CASE WHEN mo.tipo = 'salida' THEN mo.cantidad ELSE 0 END AS cantidad_retirada_en_movimiento,
  COALESCE(salidas.total_retirado, 0) AS total_retirado_articulo,
  s.cantidad AS stock_actual_articulo,
  ea.oc AS orden_compra_de_entrada,
  oc.proyecto_asignado AS proyecto_asignado_orden_compra,
  sa.autoriza AS autorizado_por,
  sa.entrega AS entregado_por,
  sa.recibe AS recibido_por,
  sa.destino AS destino_salida
FROM movimientos mo
JOIN inventario i ON i.id = mo.id_inventario
LEFT JOIN stock s ON s.id_inventario = i.id
LEFT JOIN entrada_ad ea ON ea.idm = mo.id
LEFT JOIN orden_de_compra oc ON oc.oc = ea.oc
LEFT JOIN salida_ad sa ON sa.idm = mo.id
LEFT JOIN (
  SELECT id_inventario, SUM(cantidad) AS total_retirado
  FROM movimientos
  WHERE tipo = 'salida'
  GROUP BY id_inventario
) salidas ON salidas.id_inventario = mo.id_inventario
ORDER BY mo.fecha DESC, mo.id DESC;
SQL

printf 'CSV exportado: %s\n' "$OUTPUT"