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

-- Registros de entradas  de este ultimo mes
-- Registros de entradas de este ultiimo mes 
-- Total de salidas este ultimo mes
-- Cantidad total de salida de material y de herramientas este mes
-- Cantidad total de entradas de material y de herramientas este mes


-- Los 10 tipos con mayor cantida en inventario
-- Los 10 tipos con menor cantidad en inventario mayores a 0

-- Obtener los proyectos con mas salida este mes


