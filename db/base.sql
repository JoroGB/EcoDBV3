PRAGMA foreign_keys = ON;



CREATE TABLE inventario(
id integer PRIMARY KEY AUTOINCREMENT,
tipo text CHECK ( tipo in ('material', 'herramienta', 'maquinaria','otro')),
desc text NOT NULL,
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
  id integer PRIMARY KEY AUTOINCREMENT,
  idi integer NOT NULL,
  und text NOT NULL,
  CONSTRAINT fk_ma_und
    FOREIGN KEY (idi)
    REFERENCES inventario(id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE herramienta(
id integer PRIMARY KEY AUTOINCREMENT,
idi integer NOT NULL,
estado text NOT NULL,
probado text NOT NULL,

  CONSTRAINT fk_her_stado
    FOREIGN KEY (idi)
    REFERENCES inventario(id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE VIEW vista_general_inventario as 
SELECT i.tipo AS tipo, i.desc AS decs, i.cantidad AS cantidad, i.codigo AS codigo,
  i.ubc AS ubc, i.oc AS oc, i.ad AS ad, m.und AS und, h.estado AS estado, h.probado AS probado
from inventario i 
JOIN material m ON m.idi = i.id
JOIN herramienta h ON h.idi = i.id;

CREATE TRIGGER vw_tr_push_og_t
INSTEAD OF INSERT ON vista_general_inventario
FOR EACH ROW
BEGIN
INSERT INTO inventario (tipo, desc, cantidad, codigo, ubc, oc, ad)
            VAlUES(new.tipo, new.desc, new.cantidad, new.codigo, new.ubc, new.oc, new.ad);
INSERT INTO material (idi, und)
            VAlUES((SELECT id from inventario WHERE desc = new.desc ORDER BY id desc limit 1),  new.und);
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

