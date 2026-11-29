-- SELECT i.* , m.ad FROM vw_inventario i LEFT JOIN entrada_ad m on entrada_ad.idm = ;
SELECT vi.* from vw_inventario vi
LEFT JOIN movimientos m on m.id_inventario = vi.id 
LEFT JOIN entrada_ad e on e.idm = m.id
WHERE vi.cantidad = 0;
