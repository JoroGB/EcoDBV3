PRAGMA foreign_keys = ON;
CREATE TABLE inventario(
id integer PRIMARY KEY AUTOINCREMENT,
descripcion text NOT NULL,
tipo text CHECK (tipo in ('material', 'herramienta')),
-- codigo no depende de id pero se deja por motivos estructurales
codigo text NOT NULL
);

CREATE TABLE movimientos(
id integer PRIMARY KEY AUTOINCREMENT,
id_inventario integer NOT NULL, 
cantidad integer NOT NULL,
tipo text NOT NULL CHECK (tipo in ('entrada','salida')),
fecha text NOT NULL DEFAULT(date('now')),
  constraint inventory_mvnt
    foreign key (id_inventario)
    references inventario(id)
    on delete restrict
    on update cascade
);



CREATE TABLE stock(
id_inventario PRIMARY KEY,
cantidad NOT NULL ,
constraint inventario_stock
  foreign key (id_inventario)
  references inventario(id)
  on delete cascade
  on update cascade
);

CREATE TABLE herramienta(
  id_inventario integer PRIMARY KEY,
  estado text CHECK (estado in ('bueno', 'malo', 'req mant', 'otro')),
  probado integer NOT NULL CHECK (probado in (0,1)),
  constraint fk_he_pk
    foreign key (id_inventario)
    references inventario(id)
    on delete cascade
    on update cascade
);


CREATE TABLE material(
  id_inventario integer PRIMARY KEY,
  unidad text NOT NULL,
  tipo text NOT NULL CHECK (tipo in ('pvc', 'ferreo', 'muebles', 'electrodomesticos', 'otro', 'no verificado')),
  constraint fk_m_pk
    foreign key (id_inventario)
    references inventario(id)
    on delete cascade
    on update cascade
);
-- Detalles adicionales de una salida
CREATE TABLE salida_ad(
  idm integer PRIMARY KEY,
  autoriza text NOT NULL,
  entrega text NOT NULL,
  recibe text NOT NULL,
  destino text NOT NULL,
  constraint fk_salidas_pk
  foreign key (idm)
  references movimientos(id)
  on delete restrict
  on update cascade

);


-- detalles adicionales de una entrada
CREATE TABLE entrada_ad(
  idm integer PRIMARY KEY,
  entrega text,
  oc integer NOT NULL,
  -- se recibe de algun proyecto, tienda, persona, etc...
  recibe_de text,
  ubicacion text NOT NULL,
  ad text,
  constraint fk_entradas_pk
  foreign key (idm)
  references movimientos(id)
  on delete restrict
  on update cascade,

  constraint fk_oc
  foreign key (oc)
  references orden_de_compra(oc)
  on delete restrict
  on update cascade
);
-- si se requieren crear tabla, orden de compra
CREATE TABLE orden_de_compra(
    oc integer PRIMARY KEY,
    proveedor text,
    proyecto_asignado text
);

CREATE VIEW vw_salida AS
SELECT m.id_inventario as id_inventario, m.cantidad as cantidad, m.tipo as tipo_de_movimiento, 
       s.autoriza as autoriza, s.entrega as entrega, s.recibe as recibe, s.destino as destino
  from movimientos m 
 JOIN salida_ad s on s.idm = m.id_inventario;

CREATE VIEW vw_herramienta AS
SELECT i.descripcion as descripcion, i.codigo as codigo, i.tipo as tipo, 
      h.estado as estado, h.probado as probado,
      s.cantidad as cantidad,
      mo.tipo as tipo_de_movimiento, mo.fecha as fecha ,
      en.entrega as entrega, en.oc as oc, 
        en.recibe_de as recibe_de, en.ubicacion as ubicacion, en.ad as ad
FROM inventario i 
JOIN herramienta h on h.id_inventario = i.id
JOIN movimientos mo on mo.id_inventario = i.id
JOIN stock s on s.id_inventario = i.id
JOIN entrada_ad en on en.idm = mo.id_inventario;

CREATE VIEW vw_material AS
SELECT  i.descripcion as descripcion, i.codigo as codigo, i.tipo as tipo,
        m.tipo as tipo_de_material, m.unidad as unidad, 
        s.cantidad as cantidad,
        mo.tipo as tipo_de_movimiento, mo.fecha as fecha,
        en.entrega as entrega, en.oc as oc, 
          en.recibe_de as recibe_de, en.ubicacion as ubicacion, en.ad as ad
from inventario i
JOIN material m on m.id_inventario = i.id
JOIN movimientos mo on mo.id_inventario = i.id
JOIN stock s on s.id_inventario = i.id
JOIN entrada_ad en on en.idm = mo.id_inventario;

CREATE VIEW vw_inventario as 
SELECT i.id AS id,i.descripcion AS descripcion, s.cantidad as cantidad, i.tipo as tipo,
       m.unidad AS unidad, m.tipo as tipo_de_material, 
       h.estado AS estado, h.probado AS probado
from inventario i 
  LEFT JOIN material m ON m.id_inventario = i.id
  LEFT JOIN herramienta h ON h.id_inventario = i.id
  LEFT JOIN stock s ON s.id_inventario = i.id;

CREATE TRIGGER tr_vw_sa
  INSTEAD OF INSERT ON vw_salida
BEGIN
INSERT INTO movimientos(id_inventario, cantidad, tipo)
  VALUES (new.id_inventario, new.cantidad, new.tipo_de_movimiento);

INSERT INTO salida_ad(idm, autoriza, entrega, recibe, destino) 
VALUES (last_insert_rowid(), new.autoriza, new.entrega, new.recibe, new.destino);
END;
-- TODO: Crear salidas por orden de compra

-- CREATE VIEW vw_salidas_por_oc as 
-- Select ad.oc mo.fecha from entradas_ad LEFT JOIN movimientos mo on mo.id = ad.idm;
-- CREATE TRIGGER tr_vw_s_oc 
-- INSTEAD OF INSERT ON  vw_salidas_por_oc
-- BEGIN
-- END;


CREATE TRIGGER tr_vw_he
INSTEAD OF INSERT ON vw_herramienta
BEGIN
  INSERT INTO inventario(descripcion, codigo, tipo)
  VALUES (new.descripcion, new.codigo, new.tipo);
  INSERT INTO herramienta(id_inventario, estado, probado)
  VALUES (last_insert_rowid(), new.estado, new.probado);
  INSERT INTO movimientos(id_inventario, cantidad, tipo, fecha)
  VALUES(last_insert_rowid(), new.cantidad, new.tipo_de_movimiento, COALESCE(NULLIF(TRIM(NEW.fecha), ''), date('now')));
  INSERT INTO entrada_ad(idm, entrega, oc, recibe_de, ubicacion, ad)
  VALUES(last_insert_rowid(), new.entrega, new.oc, new.recibe_de, new.ubicacion, new.ad);
END;

CREATE TRIGGER tr_en_ad
BEFORE INSERT ON entrada_ad
BEGIN
INSERT INTO orden_de_compra(oc)
  VALUES(new.oc)
  ON CONFLICT(oc) DO NOTHING;
END;

CREATE TRIGGER tr_vw_m
INSTEAD OF INSERT ON vw_material
BEGIN
  INSERT INTO inventario(descripcion, codigo, tipo)
  VALUES (new.descripcion, new.codigo, new.tipo);
  INSERT INTO material(id_inventario, unidad, tipo)
  VALUES (last_insert_rowid(), new.unidad, new.tipo_de_material);
  INSERT INTO movimientos(id_inventario, cantidad, tipo, fecha)
  VALUES(last_insert_rowid(), new.cantidad, new.tipo_de_movimiento, COALESCE(NULLIF(TRIM(NEW.fecha), ''), date('now')));
  INSERT INTO entrada_ad(idm, entrega, oc, recibe_de, ubicacion, ad)
  VALUES(last_insert_rowid(), new.entrega, new.oc, new.recibe_de, new.ubicacion, new.ad);
END;

CREATE TRIGGER stock_entrada
AFTER INSERT ON movimientos
WHEN NEW.tipo = 'entrada'
BEGIN
  INSERT INTO stock (id_inventario, cantidad)
  VALUES (NEW.id_inventario, NEW.cantidad)
  ON CONFLICT(id_inventario) DO UPDATE SET cantidad = cantidad + NEW.cantidad;
END;

CREATE TRIGGER stock_salida
AFTER INSERT ON movimientos
WHEN NEW.tipo = 'salida'
BEGIN
  UPDATE stock SET cantidad = cantidad - NEW.cantidad
  WHERE id_inventario = NEW.id_inventario;
END;


-- TODO: CREATE TABLE STOCK to management stock
-- CREATE VIEW stock AS 
-- SELECT i.id as id_inventario,
--   i.descripcion as descripcion,
--   COALESCE((SUM( CASE WHEN m.tipo = 'entrada' THEN m.cantidad ELSE 0 END) -
--   SUM (CASE WHEN m.tipo = 'salida' THEN m.cantidad ELSE 0 END)), 0) as cantidad
--   from inventario i
--   LEFT JOIN movimientos m on m.id_inventario = i.id
--   GROUP BY i.id, i.descripcion;

