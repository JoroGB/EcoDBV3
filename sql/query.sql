-- SELECT i.* , m.ad FROM vw_inventario i LEFT JOIN entrada_ad m on entrada_ad.idm = ;
SELECT vi.* from vw_inventario vi
LEFT JOIN movimientos m on m.id_inventario = vi.id 
LEFT JOIN entrada_ad e on e.idm = m.id
WHERE vi.cantidad = 0;




-- -- si se requieren crear tabla, orden de compra
-- CREATE TABLE orden_de_compra(
--     id integer PRIMARY KEY,
--     proveedor text,
--     proyecto_asignado text not null,
-- );


-- -- si se necesita agregarle precio
-- create table precio(
--     id_inventario integer PRIMARY KEY NOT NULL,
--     precio_unitario INTEGER NOT NULL,
--     constraint inventario_precio
--         foreign key (id_inventario)
--         references inventario(id)
--         on delete cascade
--         on update cascade
-- )


-- Consulta relevantes

SELECT i.descripcion as descripcion, l.oc from inventario i
LEFT JOIN movimientos mo on i.id = mo.id_inventario
LEFT JOIN entrada_ad ad on ad.idm = mo.id
LEFT JOIN lotes l on l.numero_lote = ad.numero_lote;

-- Registros de entradas  de este ultimo mes
SELECT i.descripcion as descripcion , i.tipo as tipo, m.cantidad as cantidad, 
        m.tipo as tipo_de_movimiento, m.fecha as fecha from movimientos m 
        LEFT JOIN inventario i on i.id = m.id_inventario where fecha >= date('now', '-30 days');
-- Registros de entradas de este ultiimo mes 
SELECT i.descripcion, mo.cantidad, mo.fecha from movimientos mo left join inventario i on i.id = mo.id_inventario
where mo.fecha >= date('now', '-1 months');
-- Total de salidas este ultimo mes
SELECT count(mo.id) from  movimientos where fecha >= date('now', '-1 months');
-- Cantidad total de salida de material y de herramientas este mes

SELECT count(mo.id) from  movimientos left join inventario i on i.id = mo.id_inventario
 where fecha >= date('now', '-1 months') and i.tipo = 'material';
-- Cantidad total de entradas de material y de herramientas este mes

SELECT count(mo.id) from  movimientos left join inventario i on i.id = mo.id_inventario
 where fecha >= date('now', '-1 months') and i.tipo = 'herramienta';


-- Los 10 tipos con mayor cantida en inventario
SELECT i.descripcion, s.cantidad, m.unidad from inventario i 
LEFT JOIN stock s on s.id_inventario = i.id 
LEFT JOIN material m on m.id_inventario = i.id
ORDER BY s.cantidad DESC LIMIT 10;
-- Los 10 tipos con menor cantidad en inventario mayores a 0

SELECT i.descripcion, s.cantidad, m.unidad from inventario i 
LEFT JOIN stock s on s.id_inventario = i.id 
LEFT JOIN material m on m.id_inventario = i.id
WHERE s.cantidad > 0 ORDER BY s.cantidad i.descripcion  LIMIT 10;
-- Obtener los proyectos con mas salida este mes
SELECT de.destino_asignado AS proyecto_asignado, COUNT(*) as cantidad_salidas
FROM movimientos mo
JOIN vw_destino_entrada de ON de.idm = mo.id
WHERE de.tipo_destino_asignado = 'proyecto'
GROUP BY de.destino_asignado
Order by cantidad_salidas
limit 3;

-- seleccionar por orden de compra

SELECT i.descripcion, s.cantidad, m.unidad, oc.oc, oc.proyecto_asignado,
       de.destino_asignado, de.tipo_destino_asignado from inventario i
LEFT JOIN stock s on s.id_inventario = i.id
LEFT JOIN material m on m.id_inventario = i.id
LEFT JOIN movimientos mo on mo.id_inventario = i.id 
LEFT JOIN entrada_ad ad on mo.id = ad.idm
LEFT JOIN lotes l on l.numero_lote = ad.numero_lote
LEFT JOIN orden_de_compra oc on oc.oc = l.oc
LEFT JOIN vw_destino_entrada de on de.idm = ad.idm
WHERE oc.oc = -2;


-- VER ordenes_de_compra que han ingresado en bodega

SELECT * from orden_de_compra WHERE oc > 1;


-- SALIDA POR ORDEN DE COMPRA

-- Tabla de hechos: movimientos, cantidades retiradas y saldo actual por artículo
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
  lote.oc AS orden_compra_de_entrada,
  ea.numero_lote AS lote_de_entrada,
  lote.entrega AS entregado_por_lote,
  lote.recibe_de AS recibido_de_lote,
  oc.proveedor AS proveedor_orden_compra,
  oc.proyecto_asignado AS proyecto_asignado_orden_compra,
  de.destino_asignado,
  de.tipo_destino_asignado,
  sa.autoriza AS autorizado_por,
  sa.entrega AS entregado_por,
  sa.recibe AS recibido_por,
  sa.destino AS destino_salida
FROM movimientos mo
JOIN inventario i ON i.id = mo.id_inventario
LEFT JOIN stock s ON s.id_inventario = i.id
LEFT JOIN entrada_ad ea ON ea.idm = mo.id
LEFT JOIN lotes lote ON lote.numero_lote = ea.numero_lote
LEFT JOIN orden_de_compra oc ON oc.oc = lote.oc
LEFT JOIN vw_destino_entrada de ON de.idm = ea.idm
LEFT JOIN salida_ad sa ON sa.idm = mo.id
LEFT JOIN (
  SELECT id_inventario, SUM(cantidad) AS total_retirado
  FROM movimientos
  WHERE tipo = 'salida'
  GROUP BY id_inventario
) salidas ON salidas.id_inventario = mo.id_inventario
ORDER BY mo.fecha DESC, mo.id DESC;
