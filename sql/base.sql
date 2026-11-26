PRAGMA foreign_keys = ON;
CREATE TABLE inventario(
id integer PRIMARY KEY AUTOINCREMENT,
descripcion text NOT NULL,
tipo text CHECK (tipo in ('material', 'herramienta')),
-- codigo no depende de id pero se deja por motivos estructurales
codigo text NOT NULL
);

CREATE TABLE herramienta(
  id_inventario integer PRIMARY KEY,
  estado text CHECK (estado in ('bueno', 'malo', 'req mant', 'otro')),
  probado integer NOT NULL,
  constraint fk_he_pk
    foreign key (id_inventario)
    references inventario(id)
    on delete cascade
    on update cascade
);

CREATE VIEW vw_herramienta AS
  SELECT i.descripcion as descripcion, i.codigo as codigo, i.tipo as tipo, 
         h.estado as estado, h.probado as probado,
         mo.cantidad as cantidad
   FROM inventario i 
   JOIN herramienta h on h.id_inventario = i.id
   LEFT JOIN movimientos mo on mo.id_inventario = i.id;
;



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

CREATE VIEW vw_material AS
SELECT  i.descripcion as descripcion, i.codigo as codigo, i.tipo as tipo,
        m.tipo as tipo_de_material, m.unidad as unidad, 
        mo.cantidad as cantidad
from inventario i
JOIN material m on m.id_inventario = i.id
LEFT JOIN movimientos mo on mo.id_inventario = i.id;

CREATE TABLE movimientos(
id integer PRIMARY KEY AUTOINCREMENT,
id_inventario integer NOT NULL,
cantidad integer NOT NULL,
fecha text NOT NULL DEFAULT(datetime('now')),
  constraint inventory_mvnt
    foreign key (id_inventario)
    references inventario(id)
    on delete restrict
    on update cascade
);

CREATE TABLE salidas (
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

CREATE TABLE entradas(
idm integer PRIMARY KEY,
entrega text,
oc text,
  -- se recibe de algun proyecto, tienda, persona, etc...
recibe_de text,
ubc text NOT NULL,
ad text,
constraint fk_entradas_pk
    foreign key (idm)
    references movimientos(id)
    on delete restrict
    on update cascade
);


CREATE VIEW vw_general_inventario as 
SELECT i.id AS id,i.descripcion AS descripcion, i.codigo AS codigo, i.tipo as tipo,
       m.unidad AS unidad, m.tipo as tipo_de_material, 
       h.estado AS estado, h.probado AS probado
from inventario i 
 JOIN material m ON m.id_inventario = i.id
 JOIN herramienta h ON h.id_inventario = i.id;

CREATE TRIGGER tr_vw_he
INSTEAD OF INSERT ON vw_herramienta
BEGIN
  INSERT INTO inventario(descripcion, codigo, tipo)
  VALUES (new.descripcion, new.codigo, new.tipo);
  INSERT INTO herramienta(id_inventario, estado, probado)
  VALUES (last_insert_rowid(), new.estado, new.probado);
  INSERT INTO movimientos(id_inventario, cantidad)
  VALUES(last_insert_rowid(), new.cantidad);
END;

CREATE TRIGGER tr_vw_m
INSTEAD OF INSERT ON vw_material
BEGIN
  INSERT INTO inventario(descripcion, codigo, tipo)
  VALUES (new.descripcion, new.codigo, new.tipo);
  INSERT INTO material(id_inventario, unidad, tipo)
  VALUES (last_insert_rowid(), new.unidad, new.tipo_de_material);
  INSERT INTO movimientos(id_inventario, cantidad)
  VALUES(last_insert_rowid(), new.cantidad);
END;


CREATE VIEW stock AS 
SELECT i.id as id_inventario,
  i.descripcion as descripcion,
  COALESCE(SUM(m.cantidad), 0) as cantidad
  from inventario i
  LEFT JOIN movimientos m on m.id_inventario = i.id
  GROUP BY i.id, i.descripcion;

