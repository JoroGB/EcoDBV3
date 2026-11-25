PRAGMA foreign_keys = ON;
CREATE TABLE inventario(
id integer PRIMARY KEY AUTOINCREMENT,
dec text NOT NULL,
-- codigo no depende de id pero se deja por motivos estructurales
codigo text
);

CREATE TABLE herramienta(
  idi integer PRIMARY KEY,
  estado text CHECK (estado in ('bueno', 'malo', 'req mant', 'otro')),
  probado integer NOT NULL,
  constraint fk_he_pk
    foreign key (idi)
    references inventario(id)
    on delete cascade
    on update cascade
);

CREATE VIEW vw_herramienta AS
  SELECT i.dec as descripcion, i.codigo as codigo, 
         h.estado as estado, h.probado as probado,
         mo.cantidad as cantidad, mo.fecha as fecha
  from inventario i 
  LEFT JOIN herramienta h on h.idi = i.id
  LEFT JOIN movimientos mo on mo.idi = i.id;
;




CREATE TABLE material(
  idi integer PRIMARY KEY,
  und text NOT NULL,
  tipo text NOT NULL CHECK (tipo in ('pvc', 'ferreo', 'muebles', 'electrodomesticos', 'otro', 'no vereficado')),
  constraint fk_m_pk
    foreign key (idi)
    references inventario(id)
    on delete cascade
    on update cascade
);

CREATE VIEW vw_material AS
SELECT  i.dec as descripcion, i.codigo as codigo,
        m.tipo as tipo, m.und as und, 
        mo.cantidad as cantidad, mo.fecha as fecha
from inventario i 
LEFT JOIN material m on m.idi = i.id
LEFT JOIN movimientos mo on mo.idi = i.id;

CREATE TABLE movimientos(
id integer PRIMARY KEY AUTOINCREMENT,
idi integer NOT NULL, 
cantidad integer NOT NULL,
fecha text NOT NULL DEFAULT(datetime('now')),
  constraint inventory_mvnt
    foreign key (idi)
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
constraint fk_salidas_pk
    foreign key (idm)
    references movimientos(id)
    on delete restrict
    on update cascade
);


CREATE VIEW vw_general_inventario as 
SELECT i.id AS id,i.dec AS dec, i.codigo AS codigo,
       m.und AS und, m.tipo as tipo, 
       h.estado AS estado, h.probado AS probado
from inventario i 
LEFT JOIN material m ON m.idi = i.id
LEFT JOIN herramienta h ON h.idi = i.id;

CREATE TRIGGER tr_vw_he
INSTEAD OF INSERT ON vw_herramienta
BEGIN
  INSERT INTO inventario(dec, codigo)
  VALUES (new.descripcion, new.codigo);
  INSERT INTO herramienta(idi, estado, probado)
  VALUES (last_insert_rowid(), new.estado, new.probado);
  INSERT INTO movimientos(idi, cantidad)
  VALUES(last_insert_rowid(), new.cantidad);
END;

CREATE TRIGGER tr_vw_m
INSTEAD OF INSERT ON vw_material
BEGIN
  INSERT INTO inventario(dec, codigo)
  VALUES (new.descripcion, new.codigo);
  INSERT INTO material(idi, und, tipo)
  VALUES (last_insert_rowid(), new.und, new.tipo);
  INSERT INTO movimientos(idi, cantidad)
  VALUES(last_insert_rowid(), new.cantidad);
END;


CREATE VIEW stock AS 
SELECT i.id as idi,
  i.dec as descripcion,
  COALESCE(SUM(m.cantidad), 0) as cantidad
  from inventario i
  LEFT JOIN movimientos m on m.idi = i.id
  GROUP BY i.id, i.dec;

