
INSERT INTO vw_material (
  descripcion,
  codigo,
  tipo,
  tipo_de_material,
  unidad,
  cantidad,
  tipo_de_movimiento,
  entrega,
  oc,
  numero_lote,
  recibe_de,
  ubicacion,
  ad
  
) VALUES 
  ( 'material 1', '1', 'material', 'pvc','und',100, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 2', '12', 'material', 'pvc','und',200, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 3', '123', 'material', 'pvc','und', 300, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 4', '1234', 'material', 'pvc','und', 400, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 5', '12345', 'material', 'pvc','und', 500, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 6', '1234567', 'material', 'pvc','und', 600, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 7', '12345689', 'material', 'pvc','und', 700, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 8', '1234568910', 'material', 'pvc','und', 800, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt'),
  ( 'material 9','123456891011', 'material', 'pvc','und', 900, 'entrada', 'joro', '2233', 501, 'obs', 'bodega 2', 'nt');


INSERT INTO vw_herramienta (
descripcion,
codigo,
tipo,
estado,
probado,
cantidad,
tipo_de_movimiento,
entrega,
oc,
numero_lote,
recibe_de,
ubicacion, 
ad
) VALUES
  ('herramienta 1', 'a', 'herramienta', 'bueno', 1, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt'),
  ('herramienta 2', 'ab', 'herramienta', 'bueno', 1, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt'),
  ('herramienta 3', 'abc', 'herramienta', 'bueno', 0, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt'),
  ('herramienta 4', 'abcd', 'herramienta', 'bueno', 1, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt'),
  ('herramienta 5', 'abcde', 'herramienta', 'bueno', 0, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt'),
  ('herramienta 6', 'abcdef', 'herramienta', 'bueno', 1, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt'),
  ('herramienta 7', 'abcdefg', 'herramienta', 'bueno', 1, 100, 'entrada', 'epa', '2239', 501, 'epa', 'bodega 2', 'nt');

INSERT INTO  vw_salida(
  id_inventario, 
  cantidad,
  tipo_de_movimiento,
  autoriza,
  entrega,
  recibe,
  destino
)VALUES
  (3, 50, 'salida', 'edgardo','joro', 'rafa', 'obs'),
  (4, 50, 'salida', 'edgardo','joro', 'rafa', 'obs'),
  (6, 50, 'salida', 'edgardo','joro', 'rafa', 'obs'),
  (7, 50, 'salida', 'edgardo','joro', 'rafa', 'obs'),
  (1, 50, 'salida', 'edgardo','joro', 'rafa', 'obs'),
  (9, 50, 'salida', 'edgardo','joro', 'rafa', 'obs');
