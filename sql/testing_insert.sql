-- ============================================================
-- Datos de prueba para ecodbv3
-- 10 registros en cada una de las 9 tablas solicitadas:
--   m_logs, mk_logs, he_logs
--   m_inputs, mk_inputs, he_inputs
--   m_outputs, mk_outputs, he_outputs
-- ------------------------------------------------------------
-- Ejecutar DESPUÉS de base.sql.
-- Se asume una base de datos vacía: los logs toman los ids 1..10
-- y los inputs/outputs referencian esos ids.
-- Los triggers de base.sql actualizan "cantidad" y alimentan
-- registro_entradas / registro_salidas automáticamente.
-- ============================================================


-- ------------------------------------------------------------
-- LOGS
-- ------------------------------------------------------------

INSERT INTO m_logs (id, cantidad, unidad, "desc", codigo, ubc, estado, oc, ad) VALUES
  (1,  100, 'kg',  'Cemento Portland',          'MAT-001', 'A1-01', 'disponible', 'OC-1001', 'Almacén principal'),
  (2,  100, 'kg',  'Arena fina',                'MAT-002', 'A1-02', 'disponible', 'OC-1001', 'Almacén principal'),
  (3,  100, 'm3',  'Grava',                     'MAT-003', 'A2-01', 'disponible', 'OC-1002', 'Patio de agregados'),
  (4,  100, 'kg',  'Varilla corrugada',         'MAT-004', 'A2-02', 'disponible', 'OC-1002', 'Patio de agregados'),
  (5,  100, 'kg',  'Alambre de amarre',         'MAT-005', 'A3-01', 'disponible', 'OC-1003', 'Almacén principal'),
  (6,  100, 'pz',  'Ladrillo rojo',             'MAT-006', 'A3-02', 'disponible', 'OC-1003', 'Almacén principal'),
  (7,  100, 'pz',  'Block de concreto',         'MAT-007', 'A4-01', 'disponible', 'OC-1004', 'Patio de agregados'),
  (8,  100, 'kg',  'Cal hidratada',             'MAT-008', 'A4-02', 'disponible', 'OC-1004', 'Almacén principal'),
  (9,  100, 'kg',  'Yeso',                      'MAT-009', 'A5-01', 'disponible', 'OC-1005', 'Almacén principal'),
  (10, 100, 'pz',  'Madera de construcción',    'MAT-010', 'A5-02', 'disponible', 'OC-1005', 'Almacén principal');

INSERT INTO mk_logs (id, cantidad, "desc", codigo, ubc, estado, probado, oc, ad) VALUES
  (1,  10, 'Excavadora',            'MK-001', 'B1-01', 'disponible', 'si', 'OC-2001', 'Patio de maquinaria'),
  (2,  10, 'Retroexcavadora',       'MK-002', 'B1-02', 'disponible', 'si', 'OC-2001', 'Patio de maquinaria'),
  (3,  10, 'Compactador',           'MK-003', 'B2-01', 'disponible', 'si', 'OC-2002', 'Patio de maquinaria'),
  (4,  10, 'Grúa torre',            'MK-004', 'B2-02', 'en uso',     'si', 'OC-2002', 'Obra norte'),
  (5,  10, 'Mezcladora',            'MK-005', 'B3-01', 'disponible', 'si', 'OC-2003', 'Patio de maquinaria'),
  (6,  10, 'Bomba de concreto',     'MK-006', 'B3-02', 'disponible', 'no', 'OC-2003', 'Patio de maquinaria'),
  (7,  10, 'Vibrador',              'MK-007', 'B4-01', 'disponible', 'si', 'OC-2004', 'Almacén de equipos'),
  (8,  10, 'Cortadora',             'MK-008', 'B4-02', 'disponible', 'si', 'OC-2004', 'Almacén de equipos'),
  (9,  10, 'Taladro',               'MK-009', 'B5-01', 'disponible', 'no', 'OC-2005', 'Almacén de equipos'),
  (10, 10, 'Soldadora',             'MK-010', 'B5-02', 'disponible', 'si', 'OC-2005', 'Almacén de equipos');

INSERT INTO he_logs (id, cantidad, "desc", codigo, ubc, estado, probado, oc, ad) VALUES
  (1,  50, 'Martillo',              'HE-001', 'C1-01', 'disponible', 'si', 'OC-3001', 'Almacén de herramientas'),
  (2,  50, 'Destornillador',        'HE-002', 'C1-02', 'disponible', 'si', 'OC-3001', 'Almacén de herramientas'),
  (3,  50, 'Llave ajustable',       'HE-003', 'C2-01', 'disponible', 'si', 'OC-3002', 'Almacén de herramientas'),
  (4,  50, 'Cinta métrica',         'HE-004', 'C2-02', 'disponible', 'no', 'OC-3002', 'Almacén de herramientas'),
  (5,  50, 'Nivel de burbuja',      'HE-005', 'C3-01', 'disponible', 'si', 'OC-3003', 'Almacén de herramientas'),
  (6,  50, 'Espátula',              'HE-006', 'C3-02', 'disponible', 'si', 'OC-3003', 'Almacén de herramientas'),
  (7,  50, 'Sierra manual',         'HE-007', 'C4-01', 'disponible', 'no', 'OC-3004', 'Almacén de herramientas'),
  (8,  50, 'Escuadra',              'HE-008', 'C4-02', 'disponible', 'si', 'OC-3004', 'Almacén de herramientas'),
  (9,  50, 'Pala',                  'HE-009', 'C5-01', 'disponible', 'si', 'OC-3005', 'Almacén de herramientas'),
  (10, 50, 'Barrena',               'HE-010', 'C5-02', 'disponible', 'no', 'OC-3005', 'Almacén de herramientas');

-- ------------------------------------------------------------
-- INPUTS (entradas)
-- ------------------------------------------------------------

INSERT INTO m_inputs (idm, cantidad, fecha, estado, probado, oc, ad) VALUES
  (1,  20, '2026-11-01 08:00:00', 'recibido', 1, 'OC-1001', 'Entrega parcial'),
  (2,  21, '2026-11-01 09:15:00', 'recibido', 1, 'OC-1001', 'Entrega parcial'),
  (3,  22, '2026-11-02 08:30:00', 'recibido', 1, 'OC-1002', 'Entrega completa'),
  (4,  23, '2026-11-02 10:00:00', 'recibido', 1, 'OC-1002', 'Entrega completa'),
  (5,  24, '2026-11-03 08:45:00', 'recibido', 0, 'OC-1003', 'Pendiente de revisión'),
  (6,  25, '2026-11-03 11:20:00', 'recibido', 1, 'OC-1003', 'Entrega completa'),
  (7,  26, '2026-11-04 09:00:00', 'recibido', 1, 'OC-1004', 'Entrega parcial'),
  (8,  27, '2026-11-04 12:10:00', 'recibido', 1, 'OC-1004', 'Entrega parcial'),
  (9,  28, '2026-11-05 08:05:00', 'recibido', 0, 'OC-1005', 'Pendiente de revisión'),
  (10, 29, '2026-11-05 13:30:00', 'recibido', 1, 'OC-1005', 'Entrega completa');

INSERT INTO mk_inputs (idmk, cantidad, fecha, estado, probado, oc) VALUES
  (1,  2, '2026-11-01 08:10:00', 'recibido', 1, 'OC-2001'),
  (2,  2, '2026-11-01 09:25:00', 'recibido', 1, 'OC-2001'),
  (3,  2, '2026-11-02 08:40:00', 'recibido', 1, 'OC-2002'),
  (4,  2, '2026-11-02 10:15:00', 'recibido', 1, 'OC-2002'),
  (5,  2, '2026-11-03 08:55:00', 'recibido', 0, 'OC-2003'),
  (6,  2, '2026-11-03 11:30:00', 'recibido', 1, 'OC-2003'),
  (7,  2, '2026-11-04 09:10:00', 'recibido', 1, 'OC-2004'),
  (8,  2, '2026-11-04 12:20:00', 'recibido', 1, 'OC-2004'),
  (9,  2, '2026-11-05 08:15:00', 'recibido', 0, 'OC-2005'),
  (10, 2, '2026-11-05 13:40:00', 'recibido', 1, 'OC-2005');

INSERT INTO he_inputs (idhe, cantidad, oc, fecha, estado, probado, ad) VALUES
  (1,  5,  'OC-3001', '2026-11-01 08:20:00', 'recibido', 1, 'Paquete de 5 piezas'),
  (2,  6,  'OC-3001', '2026-11-01 09:35:00', 'recibido', 1, 'Paquete de 6 piezas'),
  (3,  7,  'OC-3002', '2026-11-02 08:50:00', 'recibido', 1, 'Paquete de 7 piezas'),
  (4,  8,  'OC-3002', '2026-11-02 10:25:00', 'recibido', 0, 'Pendiente de revisión'),
  (5,  9,  'OC-3003', '2026-11-03 09:05:00', 'recibido', 1, 'Paquete de 9 piezas'),
  (6,  10, 'OC-3003', '2026-11-03 11:40:00', 'recibido', 1, 'Paquete de 10 piezas'),
  (7,  11, 'OC-3004', '2026-11-04 09:20:00', 'recibido', 0, 'Pendiente de revisión'),
  (8,  12, 'OC-3004', '2026-11-04 12:30:00', 'recibido', 1, 'Paquete de 12 piezas'),
  (9,  13, 'OC-3005', '2026-11-05 08:25:00', 'recibido', 1, 'Paquete de 13 piezas'),
  (10, 14, 'OC-3005', '2026-11-05 13:50:00', 'recibido', 1, 'Paquete de 14 piezas');

-- ------------------------------------------------------------
-- OUTPUTS (salidas)
-- ------------------------------------------------------------

INSERT INTO m_outputs (idm, cantidad, oc, ad, fecha, destino, recibe, autoriza) VALUES
  (1,  5,  'SAL-1001', 'Salida parcial',   '2026-11-06 08:00:00', 'Obra norte',    'Juan Pérez',   'Supervisor'),
  (2,  6,  'SAL-1001', 'Salida parcial',   '2026-11-06 09:00:00', 'Obra norte',    'Juan Pérez',   'Supervisor'),
  (3,  7,  'SAL-1002', 'Salida completa',  '2026-11-07 08:30:00', 'Obra sur',      'María López',  'Jefe de obra'),
  (4,  8,  'SAL-1002', 'Salida completa',  '2026-11-07 10:30:00', 'Obra sur',      'María López',  'Jefe de obra'),
  (5,  9,  'SAL-1003', 'Salida parcial',   '2026-11-08 08:15:00', 'Obra este',     'Carlos Ruiz',  'Supervisor'),
  (6,  10, 'SAL-1003', 'Salida parcial',   '2026-11-08 11:15:00', 'Obra este',     'Carlos Ruiz',  'Supervisor'),
  (7,  11, 'SAL-1004', 'Salida completa',  '2026-11-09 09:00:00', 'Obra oeste',    'Ana Torres',   'Jefe de obra'),
  (8,  12, 'SAL-1004', 'Salida completa',  '2026-11-09 12:00:00', 'Obra oeste',    'Ana Torres',   'Jefe de obra'),
  (9,  13, 'SAL-1005', 'Salida parcial',   '2026-11-10 08:45:00', 'Almacén obra',  'Luis Gómez',   'Supervisor'),
  (10, 14, 'SAL-1005', 'Salida parcial',   '2026-11-10 13:45:00', 'Almacén obra',  'Luis Gómez',   'Supervisor');

INSERT INTO mk_outputs (idmk, cantidad, estado, oc, ad, fecha, destino, recibe, autoriza) VALUES
  (1,  1, 'salida', 'SAL-2001', 'Traslado temporal', '2026-11-06 08:20:00', 'Obra norte',   'Juan Pérez',   'Supervisor'),
  (2,  1, 'salida', 'SAL-2001', 'Traslado temporal', '2026-11-06 09:20:00', 'Obra norte',   'Juan Pérez',   'Supervisor'),
  (3,  1, 'salida', 'SAL-2002', 'Traslado temporal', '2026-11-07 08:40:00', 'Obra sur',     'María López',  'Jefe de obra'),
  (4,  1, 'en uso', 'SAL-2002', 'Asignada a obra',   '2026-11-07 10:40:00', 'Obra sur',     'María López',  'Jefe de obra'),
  (5,  1, 'salida', 'SAL-2003', 'Traslado temporal', '2026-11-08 08:25:00', 'Obra este',    'Carlos Ruiz',  'Supervisor'),
  (6,  1, 'salida', 'SAL-2003', 'Traslado temporal', '2026-11-08 11:25:00', 'Obra este',    'Carlos Ruiz',  'Supervisor'),
  (7,  1, 'salida', 'SAL-2004', 'Traslado temporal', '2026-11-09 09:20:00', 'Obra oeste',   'Ana Torres',   'Jefe de obra'),
  (8,  1, 'salida', 'SAL-2004', 'Traslado temporal', '2026-11-09 12:20:00', 'Obra oeste',   'Ana Torres',   'Jefe de obra'),
  (9,  1, 'en uso', 'SAL-2005', 'Asignada a obra',   '2026-11-10 08:55:00', 'Almacén obra', 'Luis Gómez',   'Supervisor'),
  (10, 1, 'salida', 'SAL-2005', 'Traslado temporal', '2026-11-10 13:55:00', 'Almacén obra', 'Luis Gómez',   'Supervisor');

INSERT INTO he_outputs (idhe, cantidad, estado, oc, ad, fecha, destino, recibe, autoriza) VALUES
  (1,  2,  'salida', 'SAL-3001', 'Entrega a cuadrilla', '2026-11-06 08:30:00', 'Obra norte',   'Juan Pérez',   'Supervisor'),
  (2,  3,  'salida', 'SAL-3001', 'Entrega a cuadrilla', '2026-11-06 09:30:00', 'Obra norte',   'Juan Pérez',   'Supervisor'),
  (3,  4,  'salida', 'SAL-3002', 'Entrega a cuadrilla', '2026-11-07 08:50:00', 'Obra sur',     'María López',  'Jefe de obra'),
  (4,  5,  'en uso', 'SAL-3002', 'Uso en obra',         '2026-11-07 10:50:00', 'Obra sur',     'María López',  'Jefe de obra'),
  (5,  6,  'salida', 'SAL-3003', 'Entrega a cuadrilla', '2026-11-08 08:35:00', 'Obra este',    'Carlos Ruiz',  'Supervisor'),
  (6,  7,  'salida', 'SAL-3003', 'Entrega a cuadrilla', '2026-11-08 11:35:00', 'Obra este',    'Carlos Ruiz',  'Supervisor'),
  (7,  8,  'salida', 'SAL-3004', 'Entrega a cuadrilla', '2026-11-09 09:30:00', 'Obra oeste',   'Ana Torres',   'Jefe de obra'),
  (8,  9,  'salida', 'SAL-3004', 'Entrega a cuadrilla', '2026-11-09 12:30:00', 'Obra oeste',   'Ana Torres',   'Jefe de obra'),
  (9,  10, 'en uso', 'SAL-3005', 'Uso en obra',         '2026-11-10 09:05:00', 'Almacén obra', 'Luis Gómez',   'Supervisor'),
  (10, 11, 'salida', 'SAL-3005', 'Entrega a cuadrilla', '2026-11-10 14:05:00', 'Almacén obra', 'Luis Gómez',   'Supervisor');

