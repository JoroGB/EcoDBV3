-- SELECT i.* , m.ad FROM vw_inventario i LEFT JOIN entrada_ad m on entrada_ad.idm = ;
SELECT vi.* from vw_inventario vi
LEFT JOIN movimientos m on m.id_inventario = vi.id 
LEFT JOIN entrada_ad e on e.idm = m.id
WHERE vi.cantidad = 0;




-- -- si se requieren crear tabla, orden de compra
-- CREATE TABLE orden_de_compra(
--     id integer PRIMARY KEY,
--     proveedor text not null,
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

SELECT i.descripcion as descripcion, ad.oc from inventario i 
LEFT JOIN movimientos mo on i.id = mo.id_inventario
LEFT JOIN entrada_ad ad on ad.idm = mo.id;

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
SELECT oc.proyecto_asignado, COUNT(*) as cantidad_salidas from movimientos mo 
left join entrada_ad ad on ad.idm = mo.id 
LEFT JOIN orden_de_compra oc on ad.oc = oc.oc
GROUP BY  oc.proyecto_asignado 
Order by cantidad_salidas
limit 3;


