PRAGMA foreign_keys = ON;
CREATE TABLE m_logs(
  id integer primary key AUTOINCREMENT,
  cantidad integer DEFAULT 0 CHECK (cantidad >= 0),
  unidad text,
  desc text NOT NULL,
  codigo text,
  ubc text,
  estado text,
  oc text,
  ad text
);

create table mk_logs(
  id integer primary key AUTOINCREMENT,
  cantidad integer DEFAULT 0 CHECK (cantidad >= 0),
  desc text NOT NULL,
  codigo text,
  ubc text,
  estado text,
  probado text,
  oc text,
  ad text
);


create table he_logs(
  id integer primary key AUTOINCREMENT,
  cantidad integer DEFAULT 0 CHECK (cantidad >= 0),
  desc text NOT NULL,
  codigo text,
  ubc text,
  estado text,
  probado text,
  oc text,
  ad text
);

create table m_inputs(
  id integer primary key AUTOINCREMENT,
  idm integer NOT NULL,
  cantidad integer ,
  fecha text NOT NULL DEFAULT(datetime('now')),
  estado text,
  probado integer,
  oc integer,
  ad text,

  CONSTRAINT fk_m_inputs_m_logs
    FOREIGN KEY (idm)
    REFERENCES m_logs(id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

-- for new values in m_logs values
CREATE TRIGGER trg_new_logs_m_table
AFTER INSERT ON m_logs
BEGIN
INSERT INTO registro_entradas (tipo, tipo_id, nuevo)
VALUES ('material', new.id, 1);
END;
--


create table mk_inputs(
  id integer primary key AUTOINCREMENT,
  idmk integer NOT NULL,
  cantidad integer,
  fecha text,
  estado text,
  probado integer,
  oc text,
  CONSTRAINT fk_mk_inputs_mk_logs
  FOREIGN KEY (idmk)
  REFERENCES mk_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
);

-- for new values in m_logs values
CREATE TRIGGER trg_new_logs_mk_table
AFTER INSERT ON mk_logs
BEGIN
INSERT INTO registro_entradas (tipo, tipo_id, nuevo)
VALUES ('maquinaria', new.id, 1);
END;
--

create table he_inputs(
  id integer primary key AUTOINCREMENT,
  idhe integer NOT NULL,
  cantidad integer,
  oc text,
  fecha text,
  estado text,
  probado integer,
  ad text,
  CONSTRAINT fk_he_inputs_he_logs
  FOREIGN KEY (idhe)
  REFERENCES he_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
);
-- for new values in m_logs values
CREATE TRIGGER trg_new_logs_he_table
AFTER INSERT ON he_logs
BEGIN
INSERT INTO registro_entradas (tipo, tipo_id, nuevo)
VALUES ('herramienta', new.id, 1);
END;
--

create table registro_entradas(
  id integer primary key AUTOINCREMENT,
  tipo text CHECK ( tipo in ('material', 'herramienta', 'maquinaria','otro')),
  tipo_id integer,
  nuevo integer NOT NULL,
  fecha text NOT NULL DEFAULT (datetime('now'))
);


create table m_outputs(
  id integer primary key AUTOINCREMENT,
  idm integer NOT NULL,
  cantidad integer NOT NULL,
  oc text,
  ad text,
  fecha text NOT NULL DEFAULT(datetime('now')),
  destino text,
  recibe text,
  autoriza text,
  CONSTRAINT fk_m_ouputs_m_logs
  FOREIGN KEY (idm)
  REFERENCES m_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
    
);

-- TRIGGER FOR M LOGS WHEN LOGS OUPUTS
CREATE TRIGGER trg_m_outputs
AFTER INSERT ON m_outputs
BEGIN
  UPDATE m_logs
  set cantidad = (cantidad - new.cantidad)
    WHERE new.idm = m_logs.id;

    INSERT INTO registro_salidas (
      tipo,
      tipo_id
    ) VALUES ( 'material', new.idm);
END;
-- TRIGGER FOR M LOGS WHEN LOGS INPUTS
CREATE TRIGGER trg_m_inputs
AFTER INSERT ON m_inputs
BEGIN
  UPDATE m_logs
    set cantidad = ( cantidad + new.cantidad )
    WHERE new.idm = m_logs.id;
  
    INSERT INTO registro_entradas (
      tipo,
      tipo_id,
      nuevo
    ) VALUES ( 'material', new.idm, 0);
END;
--

create table mk_outputs(
  id integer primary key AUTOINCREMENT,
  idmk integer NOT NULL,
  cantidad integer NOT NULL,
  estado text,
  oc text,
  ad text,
  fecha text DEFAULT(datetime('now')),
  destino text,
  recibe text,
  autoriza text,
  CONSTRAINT fk_mk_ouputs_mk_logs
  FOREIGN KEY (idmk)
  REFERENCES mk_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
 
);

-- TRIGGER FOR MK LOGS WHEN LOGS OUPUTS
CREATE TRIGGER trg_mk_outputs
AFTER INSERT ON mk_outputs
BEGIN
  UPDATE mk_logs
  set cantidad = ( cantidad - new.cantidad )
    WHERE new.idmk = mk_logs.id;
  INSERT INTO registro_salidas(
     tipo,tipo_id
   ) VALUES ( 'maquinaria', new.idmk );
  
END;
-- TRIGGER FOR MK  LOGS WHEN LOGS INPUTS
CREATE TRIGGER trg_mk_inputs
AFTER INSERT ON mk_inputs
BEGIN
  UPDATE mk_logs
    set cantidad = ( cantidad + new.cantidad )
    WHERE new.idmk = mk_logs.id;
  
  INSERT INTO registro_entradas (
    tipo,
    tipo_id,
    nuevo
  ) VALUES ( 'maquinaria', new.idmk, 0 );
END;
-- 

create table he_outputs(
id integer primary key AUTOINCREMENT,
  idhe integer NOT NULL,
  cantidad integer NOT NULL,
  estado text,
  oc text,
  ad text,
  fecha text DEFAULT(datetime('now')),
  destino text,
  recibe text,
  autoriza text,
  CONSTRAINT fk_he_ouputs_he_logs
  FOREIGN KEY (idhe)
  REFERENCES m_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
);
-- TRIGGER FOR HE LOGS WHEN LOGS OUPUTS
CREATE TRIGGER trg_he_outputs
AFTER INSERT ON he_outputs
BEGIN
  UPDATE he_logs
  set cantidad = ( cantidad - new.cantidad )
    WHERE new.idhe = he_logs.id;
  INSERT INTO registro_salidas (
    tipo,tipo_id
  ) VALUES ( 'herramienta',new.idhe);
END;
-- TRIGGER FOR MK  LOGS WHEN LOGS INPUTS
CREATE TRIGGER trg_he_inputs
AFTER INSERT ON he_inputs
BEGIN
  UPDATE he_logs
    set cantidad = ( cantidad + new.cantidad )
    WHERE new.idhe = he_logs.id;

  INSERT INTO registro_entradas (
  tipo,tipo_id,nuevo) 
  VALUES ('herramienta', new.idhe, 0);
  END;
--

create table registro_salidas(
  id integer primary key AUTOINCREMENT,
  tipo text CHECK ( tipo in ('material', 'herramienta', 'maquinaria','otro')),
  tipo_id integer,
  fecha text NOT NULL DEFAULT(datetime('now'))
);


