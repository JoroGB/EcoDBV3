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
idm_entrada_origen integer,
id_salida_por_oc integer,
id_salida_por_lote integer,
  CHECK (
    (idm_entrada_origen IS NULL AND id_salida_por_oc IS NULL AND id_salida_por_lote IS NULL)
    OR (tipo = 'salida' AND idm_entrada_origen IS NOT NULL AND
        ((id_salida_por_oc IS NOT NULL AND id_salida_por_lote IS NULL)
         OR (id_salida_por_oc IS NULL AND id_salida_por_lote IS NOT NULL)))
  ),
  constraint inventory_mvnt
    foreign key (id_inventario)
    references inventario(id)
    on delete restrict
    on update cascade,
  constraint fk_movimiento_entrada_origen
    foreign key (idm_entrada_origen)
    references movimientos(id)
    on delete restrict
    on update cascade,
  constraint fk_movimiento_salida_oc
    foreign key (id_salida_por_oc)
    references salida_por_oc(id)
    on delete restrict
    on update cascade,
  constraint fk_movimiento_salida_lote
    foreign key (id_salida_por_lote)
    references salida_por_lote(id)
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
  estado text CHECK (estado in ('bueno', 'malo', 'req mant', 'indefinido')),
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
  tipo_de_material text NOT NULL CHECK (tipo_de_material in ('pvc', 'ferreo', 'muebles', 'electrodomesticos', 'otro', 'no verificado')),
  estado text,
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


CREATE TABLE orden_de_compra(
    oc integer PRIMARY KEY,
    proveedor text,
    proyecto_asignado text
);

CREATE TABLE lotes(
  numero_lote integer PRIMARY KEY,
  entrega text,
  recibe_de text,
  oc integer,
  constraint fk_lote_oc
    foreign key (oc)
    references orden_de_compra(oc)
    on delete restrict
    on update cascade
);

-- detalles adicionales de una entrada
CREATE TABLE entrada_ad(
  idm integer PRIMARY KEY,
  numero_lote integer NOT NULL,
  ubicacion text NOT NULL,
  ad text,
  constraint fk_entradas_pk
  foreign key (idm)
  references movimientos(id)
  on delete restrict
  on update cascade,

  constraint fk_entrada_lote
  foreign key (numero_lote)
  references lotes(numero_lote)
  on delete restrict
  on update cascade
);

CREATE VIEW vw_destino_entrada AS
SELECT
  ea.idm,
  le.oc,
  ea.numero_lote,
  oc.proyecto_asignado AS destino_asignado,
  CASE
    WHEN oc.proyecto_asignado IS NOT NULL THEN 'proyecto'
    ELSE NULL
  END AS tipo_destino_asignado
FROM entrada_ad ea
JOIN lotes le ON le.numero_lote = ea.numero_lote
LEFT JOIN orden_de_compra oc ON oc.oc = le.oc;

CREATE TABLE salida_por_oc(
  id integer PRIMARY KEY,
  oc integer UNIQUE NOT NULL,
  fecha text not null DEFAULT(date('now')),
  autoriza text NOT NULL,
  entrega text NOT NULL,
  recibe text NOT NULL,
  constraint fk_salida_por_oc
  foreign key (oc)
  references orden_de_compra(oc)
  on delete restrict
  on update cascade
);
CREATE TABLE salida_por_lote(
  id integer PRIMARY KEY,
  numero_lote integer UNIQUE NOT NULL,
  fecha text not null DEFAULT(date('now')),
  autoriza text NOT NULL,
  entrega text NOT NULL,
  recibe text NOT NULL,
  destino text,
  constraint fk_salida_por_lote
  foreign key (numero_lote)
  references lotes(numero_lote)
  on delete restrict
  on update cascade
);

CREATE TRIGGER validar_salida_por_oc
BEFORE INSERT ON salida_por_oc
WHEN NOT EXISTS (
  SELECT 1 FROM orden_de_compra
  WHERE oc = NEW.oc AND NULLIF(TRIM(proyecto_asignado), '') IS NOT NULL
)
BEGIN
  SELECT RAISE(ABORT, 'la orden de compra debe tener un destino asignado');
END;

CREATE TRIGGER validar_salida_por_lote
BEFORE INSERT ON salida_por_lote
BEGIN
  SELECT CASE
    WHEN (SELECT oc FROM lotes WHERE numero_lote = NEW.numero_lote) IS NULL
      AND NULLIF(TRIM(NEW.destino), '') IS NULL
    THEN RAISE(ABORT, 'la salida por lote requiere un destino')
    WHEN (SELECT oc.proyecto_asignado
          FROM lotes le JOIN orden_de_compra oc ON oc.oc = le.oc
          WHERE le.numero_lote = NEW.numero_lote) IS NULL
      AND (SELECT oc FROM lotes WHERE numero_lote = NEW.numero_lote) IS NOT NULL
    THEN RAISE(ABORT, 'la orden de compra del lote debe tener un destino asignado')
  END;
END;

CREATE VIEW vw_salida AS
SELECT m.id as id_movimiento, m.id_inventario as id_inventario,
       m.cantidad as cantidad, m.tipo as tipo_de_movimiento,
       m.idm_entrada_origen as id_entrada_origen,
       m.id_salida_por_oc as id_salida_por_oc,
       m.id_salida_por_lote as id_salida_por_lote,
       s.autoriza as autoriza, s.entrega as entrega, s.recibe as recibe, s.destino as destino
  from movimientos m
 LEFT JOIN salida_ad s on s.idm = m.id
 WHERE m.tipo = 'salida';

CREATE VIEW vw_herramienta AS
SELECT i.descripcion as descripcion, i.codigo as codigo, i.tipo as tipo,
      h.estado as estado, h.probado as probado,
      s.cantidad as cantidad,
      mo.tipo as tipo_de_movimiento, mo.fecha as fecha ,
      en.numero_lote as numero_lote,
      en.ubicacion as ubicacion, en.ad as ad
FROM inventario i
JOIN herramienta h on h.id_inventario = i.id
JOIN movimientos mo on mo.id_inventario = i.id
JOIN stock s on s.id_inventario = i.id
JOIN entrada_ad en on en.idm = mo.id AND mo.tipo = 'entrada';

CREATE VIEW vw_material AS
SELECT  mo.id as id_movimiento,
        i.descripcion as descripcion, i.codigo as codigo,
        m.tipo_de_material as tipo_de_material, m.estado as estado, m.unidad as unidad,
        s.cantidad as cantidad,
        mo.tipo as tipo_de_movimiento, mo.fecha as fecha,
        en.numero_lote as numero_lote, en.ubicacion as ubicacion
from inventario i
JOIN material m on m.id_inventario = i.id
JOIN movimientos mo on mo.id_inventario = i.id
JOIN stock s on s.id_inventario = i.id
JOIN entrada_ad en on en.idm = mo.id AND mo.tipo = 'entrada';

CREATE VIEW vw_inventario as
SELECT i.id AS id,i.descripcion AS descripcion, s.cantidad as cantidad, i.tipo as tipo,
       m.unidad AS unidad, m.tipo_de_material as tipo_de_material,
       h.estado AS estado, h.probado AS probado
from inventario i
  LEFT JOIN material m ON m.id_inventario = i.id
  LEFT JOIN herramienta h ON h.id_inventario = i.id
  LEFT JOIN stock s ON s.id_inventario = i.id;

CREATE TRIGGER tr_vw_sa
  INSTEAD OF INSERT ON vw_salida
BEGIN
SELECT CASE
  WHEN COALESCE(NEW.tipo_de_movimiento, '') <> 'salida'
  THEN RAISE(ABORT, 'vw_salida solo admite salidas')
END;
INSERT INTO movimientos(id_inventario, cantidad, tipo)
  VALUES (new.id_inventario, new.cantidad, new.tipo_de_movimiento);

INSERT INTO salida_ad(idm, autoriza, entrega, recibe, destino)
VALUES (last_insert_rowid(), new.autoriza, new.entrega, new.recibe, new.destino);
END;

CREATE TRIGGER tr_vw_s_oc
AFTER INSERT ON salida_por_oc
--entrada = movimientos con entrada_ad y lotes where lote.oc = lote_a_insertar y entrada.tipo es 'entrada' y entrada.candidad sea mayor que
--salida = movimientos = entrada where tipo  = salida
BEGIN
  INSERT INTO movimientos(
    id_inventario, cantidad, tipo, fecha, idm_entrada_origen, id_salida_por_oc
  )
  SELECT
    -- id
    entrada.id_inventario,
    --cantidad
    entrada.cantidad - COALESCE((
      SELECT SUM(salida.cantidad)
      FROM movimientos salida
      WHERE salida.idm_entrada_origen = entrada.id
        AND salida.tipo = 'salida'
    ), 0),
    --tipo
    'salida',
    --fecha
    COALESCE(NULLIF(TRIM(NEW.fecha), ''), date('now')),
    --idm_entrada_origen
    entrada.id,
    --id_salida_por_oc
    NEW.id
  FROM movimientos entrada
  JOIN entrada_ad ad ON ad.idm = entrada.id
  JOIN lotes lote ON lote.numero_lote = ad.numero_lote
  WHERE lote.oc = NEW.oc
    AND entrada.tipo = 'entrada'
    AND entrada.cantidad > COALESCE((
      SELECT SUM(salida.cantidad)
      FROM movimientos salida
      WHERE salida.idm_entrada_origen = entrada.id
        AND salida.tipo = 'salida'
    ), 0);

  INSERT INTO salida_ad(idm, autoriza, entrega, recibe, destino)
  SELECT salida.id, NEW.autoriza, NEW.entrega, NEW.recibe,
         destino.destino_asignado
  FROM movimientos salida
  LEFT JOIN vw_destino_entrada destino ON destino.idm = salida.idm_entrada_origen
  WHERE salida.id_salida_por_oc = NEW.id;
END;

CREATE TRIGGER tr_vw_s_lote
AFTER INSERT ON salida_por_lote
BEGIN
  INSERT INTO movimientos(
    id_inventario, cantidad, tipo, fecha, idm_entrada_origen, id_salida_por_lote
  )
  SELECT
    entrada.id_inventario,
    entrada.cantidad - COALESCE((
      SELECT SUM(salida.cantidad)
      FROM movimientos salida
      WHERE salida.idm_entrada_origen = entrada.id
        AND salida.tipo = 'salida'
    ), 0),
    'salida',
    COALESCE(NULLIF(TRIM(NEW.fecha), ''), date('now')),
    entrada.id,
    NEW.id
  FROM movimientos entrada
  JOIN entrada_ad ad ON ad.idm = entrada.id
  WHERE ad.numero_lote = NEW.numero_lote
    AND entrada.tipo = 'entrada'
    AND entrada.cantidad > COALESCE((
      SELECT SUM(salida.cantidad)
      FROM movimientos salida
      WHERE salida.idm_entrada_origen = entrada.id
        AND salida.tipo = 'salida'
    ), 0);

  INSERT INTO salida_ad(idm, autoriza, entrega, recibe, destino)
  SELECT salida.id, NEW.autoriza, NEW.entrega, NEW.recibe,
         COALESCE(
           (SELECT oc.proyecto_asignado
            FROM lotes le
            JOIN orden_de_compra oc ON oc.oc = le.oc
            WHERE le.numero_lote = NEW.numero_lote),
           NEW.destino
         )
  FROM movimientos salida
  WHERE salida.id_salida_por_lote = NEW.id;
END;


CREATE TRIGGER tr_vw_he
INSTEAD OF INSERT ON vw_herramienta
BEGIN
  SELECT CASE
    WHEN COALESCE(NEW.tipo_de_movimiento, '') <> 'entrada'
    THEN RAISE(ABORT, 'vw_herramienta solo admite entradas')
  END;
  SELECT CASE
    WHEN NEW.numero_lote IS NULL
    THEN RAISE(ABORT, 'vw_herramienta requiere numero_lote')
  END;
  INSERT INTO inventario(descripcion, codigo, tipo)
  VALUES (new.descripcion, new.codigo, new.tipo);
  INSERT INTO herramienta(id_inventario, estado, probado)
  VALUES (last_insert_rowid(), new.estado, new.probado);
  INSERT INTO movimientos(id_inventario, cantidad, tipo, fecha)
  VALUES(last_insert_rowid(), new.cantidad, new.tipo_de_movimiento, COALESCE(NULLIF(TRIM(NEW.fecha), ''), date('now')));
  INSERT INTO entrada_ad(idm, numero_lote, ubicacion, ad)
  VALUES(last_insert_rowid(), new.numero_lote, new.ubicacion, new.ad);
END;

CREATE TRIGGER tr_en_ad
BEFORE INSERT ON entrada_ad
BEGIN
  SELECT CASE
    WHEN NEW.numero_lote IS NULL
    THEN RAISE(ABORT, 'toda entrada requiere un numero_lote')
  END;
INSERT INTO lotes(numero_lote)
  SELECT new.numero_lote
  ON CONFLICT(numero_lote) DO NOTHING;
END;

CREATE TRIGGER tr_vw_m
INSTEAD OF INSERT ON vw_material
BEGIN
  SELECT CASE
    WHEN COALESCE(NEW.tipo_de_movimiento, '') <> 'entrada'
    THEN RAISE(ABORT, 'vw_material solo admite entradas')
  END;
  SELECT CASE
    WHEN NEW.numero_lote IS NULL
    THEN RAISE(ABORT, 'vw_material requiere numero_lote')
  END;

  INSERT INTO inventario(descripcion, codigo, tipo)
  VALUES (new.descripcion, new.codigo, "material");
  INSERT INTO material(id_inventario, unidad, tipo_de_material, estado)
  VALUES (last_insert_rowid(), new.unidad, new.tipo_de_material, new.estado);
  INSERT INTO movimientos(id_inventario, cantidad, tipo, fecha)
  VALUES(last_insert_rowid(), new.cantidad, new.tipo_de_movimiento, COALESCE(NULLIF(TRIM(NEW.fecha), ''), date('now')));
  INSERT INTO entrada_ad(idm, numero_lote, ubicacion)
  VALUES(last_insert_rowid(), new.numero_lote, new.ubicacion);
END;

CREATE TRIGGER stock_entrada
AFTER INSERT ON movimientos
WHEN NEW.tipo = 'entrada'
BEGIN
  INSERT INTO stock (id_inventario, cantidad)
  VALUES (NEW.id_inventario, NEW.cantidad)
  ON CONFLICT(id_inventario) DO UPDATE SET cantidad = cantidad + NEW.cantidad;
END;

CREATE TRIGGER stock_salida_suficiente
BEFORE INSERT ON movimientos
WHEN NEW.tipo = 'salida'
  AND NEW.cantidad > COALESCE((
    SELECT cantidad FROM stock WHERE id_inventario = NEW.id_inventario
  ), 0)
BEGIN
  SELECT RAISE(ABORT, 'stock insuficiente para la salida');
END;

CREATE TRIGGER stock_salida
AFTER INSERT ON movimientos
WHEN NEW.tipo = 'salida'
BEGIN
  UPDATE stock SET cantidad = cantidad - NEW.cantidad
  WHERE id_inventario = NEW.id_inventario;
END;
