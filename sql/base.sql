PRAGMA foreign_keys = ON;



CREATE TABLE inventario(
id integer PRIMARY KEY AUTOINCREMENT,
tipo text CHECK ( tipo in ('material', 'herramienta', 'maquinaria','otro')),
dec text NOT NULL,
cantidad integer DEFAULT 0 CHECK (cantidad >= 0),
codigo text,
ubc text NOT NULL,
oc text,
ad text
);

CREATE TABLE movimientos(
id integer PRIMARY KEY AUTOINCREMENT,
idi integer NOT NULL, 
tipo text CHECK ( tipo in ('entrada', 'salida')),
cantidad integer NOT NULL,
autoriza text NOT NULL,
entrega text NOT NULL,
recibe text NOT NULL,
destino text NOT NULL,
fecha text NOT NULL DEFAULT(datetime('now')),
  CONSTRAINT inventory_mvnt
    FOREIGN KEY (idi)
    REFERENCES inventario(id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE material(
  idi integer PRIMARY KEY
    REFERENCES inventario(id) ON DELETE CASCADE,
  und text NOT NULL
);

CREATE TABLE herramienta(
  idi integer PRIMARY KEY
    REFERENCES inventario(id) ON DELETE CASCADE,
  estado text NOT NULL,
  probado text NOT NULL
);

CREATE VIEW vista_general_inventario as 
SELECT i.id AS id, i.tipo AS tipo, i.dec AS dec, i.cantidad AS cantidad, i.codigo AS codigo,
  i.ubc AS ubc, i.oc AS oc, i.ad AS ad, m.und AS und, h.estado AS estado, h.probado AS probado
from inventario i 
LEFT JOIN material m ON m.idi = i.id
LEFT JOIN herramienta h ON h.idi = i.id;

CREATE TRIGGER vw_tr_insert
INSTEAD OF INSERT ON vista_general_inventario
BEGIN
  SELECT CASE
    WHEN new.tipo IS NULL OR new.tipo NOT IN ('material', 'herramienta')
    THEN RAISE(ABORT, 'tipo no soportado por la vista')
  END;

  INSERT INTO inventario (tipo, dec, cantidad, codigo, ubc, oc, ad)
  VALUES (new.tipo, new.dec, new.cantidad, new.codigo, new.ubc, new.oc, new.ad);

  INSERT INTO material (idi, und)
  SELECT last_insert_rowid(), new.und;

  INSERT INTO herramienta (idi, estado, probado)
  SELECT last_insert_rowid(), new.estado, new.probado;
END;



-- for values in inventario outputs
CREATE TRIGGER trg_mvnt_output
AFTER INSERT ON movimientos
BEGIN
  UPDATE inventario
  set cantidad = (cantidad - new.cantidad)
    WHERE new.idi = inventario.id AND new.tipo = 'salida';
END;
--- for values in inventario inputs
CREATE TRIGGER trg_mvnt_input
AFTER INSERT ON movimientos
BEGIN
  UPDATE inventario
  set cantidad = (cantidad + new.cantidad)
    WHERE new.idi = inventario.id AND new.tipo = 'entrada';
END;
--

