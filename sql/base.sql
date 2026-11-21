PRAGMA foreign_keys = ON;
CREATE TABLE m_logs(
  id integer primary key AUTOINCREMENT,
  cantidad integer,
  unidad text,
  desc text NOT NULL,
  codigo text,
  ubc text,
  estado text,
  ad text,
);

create table mk_logs(
  id integer primary key AUTOINCREMENT,
  cantidad integer,
  desc text NOT NULL,
  codigo text,
  ubc text,
  estado text,
  probado text,
  ad text,
);

create table he_logs(
  id integer primary key AUTOINCREMENT,
  cantidad integer,
  desc text NOT NULL,
  codigo text,
  ubc text,
  estado text,
  probado text,
  ad text,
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
  FOREING KEY (idm)
  REFERENCES m_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
);

create table mk_inputs(
  id integer primary key AUTOINCREMENT,
  idmk integer NOT NULL,
  cantidad integer,
  fecha text,
  estado text,
  probado integer,
  oc text,
  ad integer,

  CONSTRAINT fk_mk_inputs_mk_logs
  FOREING KEY (idmk)
  REFERENCES mk_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
);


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
  FOREING KEY (idhe)
  REFERENCES he_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
);


create table registro_entradas(
  id integer primary key AUTOINCREMENT,
  tipo text CHECK ( tipo in ('material', 'herramienta', 'maquinaria','otro')),
  fecha text,
  oc text,
);


create table m_ouputs(
  id integer primary key AUTOINCREMENT,
  idm integer NOT NULL,
  cantidad integer NOT NULL,
  oc text,
  ad text,
  fecha text DEFAULT(datetime('now')),
  destino text,
  recibe text,
  aurotiza text,
  CONSTRAINT fk_m_ouputs_m_logs
  FOREING KEY (idm)
  REFERENCES m_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
    
);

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
  aurotiza text,
  CONSTRAINT fk_mk_ouputs_mk_logs
  FOREING KEY (idmk)
  REFERENCES mk_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
 
);


create table he_ouputs(
id integer primary key AUTOINCREMENT,
  idhe integer NOT NULL,
  cantidad integer NOT NULL,
  estado text,
  oc text,
  ad text,
  fecha text DEFAULT(datetime('now')),
  destino text,
  recibe text,
  aurotiza text,
  CONSTRAINT fk_he_ouputs_he_logs
  FOREING KEY (idhe)
  REFERENCES m_logs(id)
  ON DELETE RESTRICT
  ON UPDATE CASCADE
 
);


create table registro_salidas(
  id integer primary key AUTOINCREMENT,
  tipo text CHECK ( tipo in ('material', 'herramienta', 'maquinaria','otro')),
  fecha text,
  oc text,
  ad text,
)


