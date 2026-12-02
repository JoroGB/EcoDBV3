use rusqlite::{Connection, Result};

use crate::{create_response, eco_connect};

#[test]
fn lote_guarda_datos_administrativos_de_entrada() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(include_str!("../../sql/base.sql"))?;
    con.execute(
        "INSERT INTO orden_de_compra (oc, proveedor, proyecto_asignado)
         VALUES (700, 'Proveedor OC', 'Proyecto OC')",
        [],
    )?;
    con.execute(
        "INSERT INTO lotes (numero_lote, oc, entrega, recibe_de)
         VALUES (800, 700, 'Ana', 'Recepción central')",
        [],
    )?;
    con.execute(
        "INSERT INTO vw_material
         (descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
          tipo_de_movimiento, numero_lote, ubicacion)
         VALUES ('Tubo PVC', 'MAT-LOTE-DATOS', 'material', 'pvc', 'unidad', 3,
                 'entrada', 800, 'Bodega')",
        [],
    )?;

    let datos_lote: (String, String) = con.query_row(
        "SELECT entrega, recibe_de FROM lotes WHERE numero_lote = 800",
        [],
        |row| Ok((row.get(0)?, row.get(1)?)),
    )?;
    let proveedor_orden: String = con.query_row(
        "SELECT oc.proveedor FROM orden_de_compra oc
         JOIN lotes l ON l.oc = oc.oc WHERE l.numero_lote = 800",
        [],
        |row| row.get(0),
    )?;
    let campos_antiguos_en_entrada: i64 = con.query_row(
        "SELECT COUNT(*) FROM pragma_table_info('entrada_ad')
         WHERE name IN ('entrega', 'recibe_de', 'oc')",
        [],
        |row| row.get(0),
    )?;
    let proveedor_en_orden: i64 = con.query_row(
        "SELECT COUNT(*) FROM pragma_table_info('orden_de_compra') WHERE name = 'proveedor'",
        [],
        |row| row.get(0),
    )?;

    assert_eq!(
        datos_lote,
        ("Ana".to_string(), "Recepción central".to_string())
    );
    assert_eq!(proveedor_orden, "Proveedor OC");
    assert_eq!(campos_antiguos_en_entrada, 0);
    assert_eq!(proveedor_en_orden, 1);
    Ok(())
}

#[test]
fn test_output() {
    let test_con = Connection::open("./db/testing.db").unwrap();
    eco_connect::get_tables(test_con).unwrap()
}

#[test]
fn get_m_logs() -> rusqlite::Result<()> {
    create_response!(MLogR {
        id: i32,
        cantidad: i32,
        desc: String,
        codigo: String,
        ubc: String,
        estado: String,
        oc: String,
        ad: String
    });
    let query = "Select * from m_logs";
    let test_con = Connection::open("./db/testing.db").unwrap();
    let mut stm = test_con.prepare(query)?;
    let rows_t = stm.query_map([], MLogR::f_row)?;
    for row in rows_t {
        println!("{}", row?)
    }
    Ok(())
}

#[test]
fn destino_entrada_resuelve_oc_vinculada_desde_lote() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(include_str!("../../sql/base.sql"))?;
    con.execute_batch(
        "INSERT INTO inventario (id, descripcion, tipo, codigo)
         VALUES (1, 'Material de prueba', 'material', 'MAT-1');
         INSERT INTO movimientos (id, id_inventario, cantidad, tipo)
         VALUES (1, 1, 1, 'entrada'), (2, 1, 1, 'entrada');
         INSERT INTO orden_de_compra (oc, proyecto_asignado)
         VALUES (101, 'Proyecto OC');
         INSERT INTO lotes (numero_lote, oc)
         VALUES (201, 101), (202, NULL);
         INSERT INTO entrada_ad (idm, numero_lote, ubicacion)
         VALUES (1, 201, 'Bodega central'), (2, 202, 'Bodega central');",
    )?;

    let destino_oc: (Option<String>, Option<String>) = con.query_row(
        "SELECT tipo_destino_asignado, destino_asignado
         FROM vw_destino_entrada WHERE idm = 1",
        [],
        |row| Ok((row.get(0)?, row.get(1)?)),
    )?;
    let destino_lote: (Option<String>, Option<String>) = con.query_row(
        "SELECT tipo_destino_asignado, destino_asignado
         FROM vw_destino_entrada WHERE idm = 2",
        [],
        |row| Ok((row.get(0)?, row.get(1)?)),
    )?;
    let ordenes_creadas: i64 =
        con.query_row("SELECT COUNT(*) FROM orden_de_compra", [], |row| row.get(0))?;

    assert_eq!(
        destino_oc,
        (
            Some("proyecto".to_string()),
            Some("Proyecto OC".to_string())
        )
    );
    assert_eq!(destino_lote, (None, None));
    assert_eq!(ordenes_creadas, 1);
    Ok(())
}

#[test]
fn material_usa_tipo_de_material_en_tabla_y_vista() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(include_str!("../../sql/base.sql"))?;
    con.execute(
        "INSERT INTO vw_material
         (descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
          tipo_de_movimiento, numero_lote, ubicacion)
         VALUES ('Tubo PVC', 'MAT-PVC', 'material', 'pvc', 'unidad', 3,
                 'entrada', 800, 'Bodega')",
        [],
    )?;

    let tipo_de_material: (String, String) = con.query_row(
        "SELECT material.tipo_de_material, vw_material.tipo_de_material
         FROM material JOIN vw_material ON vw_material.codigo = 'MAT-PVC'",
        [],
        |row| Ok((row.get(0)?, row.get(1)?)),
    )?;

    assert_eq!(tipo_de_material, ("pvc".to_string(), "pvc".to_string()));
    Ok(())
}

#[test]
fn material_usa_lote_obligatorio_y_datos_administrativos_separados() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(include_str!("../../sql/base.sql"))?;
    let columnas_administrativas_en_vista: i64 = con.query_row(
        "SELECT COUNT(*) FROM pragma_table_info('vw_material')
         WHERE name IN ('entrega', 'recibe_de', 'ad', 'proyecto_asignado', 'proveedor', 'oc')",
        [],
        |row| row.get(0),
    )?;
    let oc_en_entrada_ad: i64 = con.query_row(
        "SELECT COUNT(*) FROM pragma_table_info('entrada_ad') WHERE name = 'oc'",
        [],
        |row| row.get(0),
    )?;
    con.execute(
        "INSERT INTO orden_de_compra (oc, proveedor, proyecto_asignado)
         VALUES (700, 'Proveedor OC', 'Proyecto OC')",
        [],
    )?;
    con.execute(
        "INSERT INTO lotes (numero_lote, oc, entrega, recibe_de)
         VALUES (800, 700, 'Ana', 'Proveedor')",
        [],
    )?;
    con.execute(
        "INSERT INTO vw_material
         (descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
          tipo_de_movimiento, fecha, numero_lote, ubicacion)
         VALUES ('Tubo PVC', 'MAT-LOTE', 'material', 'pvc', 'unidad', 3,
                 'entrada', '2026-12-01', 800, 'Bodega')",
        [],
    )?;

    let id_entrada: i64 = con.query_row(
        "SELECT idm FROM entrada_ad WHERE numero_lote = 800",
        [],
        |row| row.get(0),
    )?;
    con.execute(
        "UPDATE entrada_ad SET ad = 'Factura 123' WHERE idm = ?1",
        [id_entrada],
    )?;
    con.execute(
        "INSERT INTO salida_por_lote (numero_lote, autoriza, entrega, recibe)
         VALUES (800, 'Jefe', 'Ana', 'Luis')",
        [],
    )?;
    con.execute(
        "INSERT INTO vw_material
         (descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
          tipo_de_movimiento, numero_lote, ubicacion)
         VALUES ('Tornillo', 'MAT-DESTINO', 'material', 'otro', 'unidad', 1,
                 'entrada', 801, 'Bodega')",
        [],
    )?;
    assert!(con
        .execute(
            "INSERT INTO salida_por_lote (numero_lote, autoriza, entrega, recibe)
             VALUES (801, 'Jefe', 'Ana', 'Luis')",
            [],
        )
        .is_err());
    con.execute(
        "INSERT INTO salida_por_lote (numero_lote, autoriza, entrega, recibe, destino)
         VALUES (801, 'Jefe', 'Ana', 'Luis', 'Almacenamiento central')",
        [],
    )?;

    let destino_salida: String = con.query_row(
        "SELECT destino FROM salida_ad
         JOIN movimientos ON movimientos.id = salida_ad.idm
         WHERE movimientos.id_salida_por_lote IS NOT NULL",
        [],
        |row| row.get(0),
    )?;
    let datos_entrada: (String, String, String, String) = con.query_row(
        "SELECT l.entrega, l.recibe_de, oc.proveedor, ea.ad
         FROM entrada_ad ea JOIN lotes l ON l.numero_lote = ea.numero_lote
         JOIN orden_de_compra oc ON oc.oc = l.oc
         WHERE ea.idm = ?1",
        [id_entrada],
        |row| Ok((row.get(0)?, row.get(1)?, row.get(2)?, row.get(3)?)),
    )?;
    let lote_sin_numero: bool = con
        .execute(
            "INSERT INTO vw_material
             (descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
              tipo_de_movimiento, ubicacion)
             VALUES ('Sin lote', 'MAT-SIN-LOTE', 'material', 'otro', 'unidad', 1,
                     'entrada', 'Bodega')",
            [],
        )
        .is_err();
    let destino_lote_sin_oc: String = con.query_row(
        "SELECT salida_ad.destino
         FROM salida_ad
         JOIN movimientos ON movimientos.id = salida_ad.idm
         WHERE movimientos.id_salida_por_lote = (
           SELECT id FROM salida_por_lote WHERE numero_lote = 801
         )",
        [],
        |row| row.get(0),
    )?;

    assert_eq!(destino_salida, "Proyecto OC");
    assert_eq!(
        datos_entrada,
        (
            "Ana".into(),
            "Proveedor".into(),
            "Proveedor OC".into(),
            "Factura 123".into()
        )
    );
    assert_eq!(destino_lote_sin_oc, "Almacenamiento central");
    assert_eq!(columnas_administrativas_en_vista, 0);
    assert_eq!(oc_en_entrada_ad, 0);
    assert!(lote_sin_numero);
    Ok(())
}

#[test]
fn migracion_lote_conserva_destinos_y_actualiza_trigger() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(
        "CREATE TABLE lote_entrada (numero_lote INTEGER PRIMARY KEY, proyecto_asignado TEXT);
         CREATE TABLE orden_de_compra (
           oc INTEGER PRIMARY KEY,
           proveedor TEXT,
           proyecto_asignado TEXT
         );
         CREATE TABLE entrada_ad (idm INTEGER PRIMARY KEY, numero_lote INTEGER, oc INTEGER);
         INSERT INTO lote_entrada (numero_lote, proyecto_asignado)
         VALUES (201, 'Proyecto lote');
         INSERT INTO orden_de_compra (oc, proveedor, proyecto_asignado)
         VALUES (101, 'Proveedor', 'Proyecto OC');
         INSERT INTO entrada_ad (idm, numero_lote, oc) VALUES (1, 201, 101);",
    )?;
    con.execute_batch(include_str!("../../sql/migrate_lote_destino.sql"))?;

    let destino_migrado: String = con.query_row(
        "SELECT tipo_destino || ':' || destino FROM lote_entrada WHERE numero_lote = 201",
        [],
        |row| row.get(0),
    )?;
    let destino_efectivo: String = con.query_row(
        "SELECT destino_asignado FROM vw_destino_entrada WHERE idm = 1",
        [],
        |row| row.get(0),
    )?;
    con.execute(
        "INSERT INTO entrada_ad (idm, numero_lote, oc) VALUES (2, 202, NULL)",
        [],
    )?;
    let ordenes_creadas: i64 =
        con.query_row("SELECT COUNT(*) FROM orden_de_compra", [], |row| row.get(0))?;

    assert_eq!(destino_migrado, "proyecto:Proyecto lote");
    assert_eq!(destino_efectivo, "Proyecto OC");
    assert_eq!(ordenes_creadas, 1);
    Ok(())
}

#[test]
fn vistas_separan_entradas_y_salidas_y_vw_salida_lee_por_movimiento() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(include_str!("../../sql/base.sql"))?;

    assert!(con
        .execute(
            "INSERT INTO vw_material
             (descripcion, codigo, tipo, tipo_de_material, unidad, cantidad,
              tipo_de_movimiento, numero_lote, ubicacion)
             VALUES ('Material', 'MAT-1', 'material', 'otro', 'u', 1,
                     'salida', 800, 'bodega')",
            [],
        )
        .is_err());
    assert!(con
        .execute(
            "INSERT INTO vw_herramienta
             (descripcion, codigo, tipo, estado, probado, cantidad,
              tipo_de_movimiento, numero_lote, ubicacion)
             VALUES ('Herramienta', 'HER-1', 'herramienta', 'bueno', 1, 1,
                     'salida', 800, 'bodega')",
            [],
        )
        .is_err());
    assert!(con
        .execute(
            "INSERT INTO vw_herramienta
             (descripcion, codigo, tipo, estado, probado, cantidad,
              tipo_de_movimiento, ubicacion)
             VALUES ('Herramienta sin lote', 'HER-SIN-LOTE', 'herramienta', 'bueno', 1, 1,
                     'entrada', 'bodega')",
            [],
        )
        .is_err());
    let articulos_creados: i64 =
        con.query_row("SELECT COUNT(*) FROM inventario", [], |row| row.get(0))?;
    assert_eq!(articulos_creados, 0);

    con.execute_batch(
        "INSERT INTO inventario (id, descripcion, tipo, codigo)
         VALUES (77, 'Salida manual', 'material', 'MAT-2');
         INSERT INTO stock (id_inventario, cantidad) VALUES (77, 5);
         INSERT INTO movimientos (id, id_inventario, cantidad, tipo)
         VALUES (1001, 77, 1, 'salida');
         INSERT INTO salida_ad (idm, autoriza, entrega, recibe, destino)
         VALUES (1001, 'Autoriza', 'Entrega', 'Recibe', 'Proyecto');",
    )?;

    let salida: (i64, i64) = con.query_row(
        "SELECT id_movimiento, id_inventario FROM vw_salida",
        [],
        |row| Ok((row.get(0)?, row.get(1)?)),
    )?;
    assert_eq!(salida, (1001, 77));

    assert!(con
        .execute(
            "INSERT INTO vw_salida
             (id_inventario, cantidad, tipo_de_movimiento, autoriza, entrega, recibe, destino)
             VALUES (77, 6, 'salida', 'Autoriza', 'Entrega', 'Recibe', 'Proyecto')",
            [],
        )
        .is_err());
    let stock: i64 = con.query_row(
        "SELECT cantidad FROM stock WHERE id_inventario = 77",
        [],
        |row| row.get(0),
    )?;
    assert_eq!(stock, 4);
    Ok(())
}

#[test]
fn salidas_por_oc_y_lote_atribuyen_y_consumen_cada_entrada_una_vez() -> Result<()> {
    let con = Connection::open_in_memory()?;
    con.execute_batch(include_str!("../../sql/base.sql"))?;
    con.execute_batch(
        "INSERT INTO inventario (id, descripcion, tipo, codigo)
         VALUES (20, 'Entrada OC', 'material', 'MAT-20'),
                (21, 'Entrada lote', 'material', 'MAT-21');
         INSERT INTO orden_de_compra (oc, proyecto_asignado)
         VALUES (700, 'Proyecto A'), (701, 'Proyecto B');
         INSERT INTO lotes (numero_lote, oc)
         VALUES (800, 700), (801, 701);
         INSERT INTO movimientos (id, id_inventario, cantidad, tipo)
         VALUES (200, 20, 10, 'entrada'), (201, 21, 7, 'entrada');
         INSERT INTO entrada_ad (idm, numero_lote, ubicacion)
         VALUES (200, 800, 'Bodega'), (201, 801, 'Bodega');",
    )?;

    con.execute(
        "INSERT INTO salida_por_oc (oc, autoriza, entrega, recibe)
         VALUES (700, 'Autoriza OC', 'Entrega OC', 'Recibe OC')",
        [],
    )?;
    con.execute(
        "INSERT INTO salida_por_lote (numero_lote, autoriza, entrega, recibe)
         VALUES (800, 'Autoriza lote', 'Entrega lote', 'Recibe lote')",
        [],
    )?;
    con.execute(
        "INSERT INTO salida_por_lote (numero_lote, autoriza, entrega, recibe)
         VALUES (801, 'Autoriza lote', 'Entrega lote', 'Recibe lote')",
        [],
    )?;
    con.execute(
        "INSERT INTO salida_por_oc (oc, autoriza, entrega, recibe)
         VALUES (701, 'Autoriza OC', 'Entrega OC', 'Recibe OC')",
        [],
    )?;

    let movimientos_atribuidos: i64 = con.query_row(
        "SELECT COUNT(*) FROM movimientos
         WHERE (idm_entrada_origen = 200 AND id_salida_por_oc IS NOT NULL
                AND id_salida_por_lote IS NULL AND cantidad = 10)
            OR (idm_entrada_origen = 201 AND id_salida_por_lote IS NOT NULL
                AND id_salida_por_oc IS NULL AND cantidad = 7)",
        [],
        |row| row.get(0),
    )?;
    let salida_doble: i64 = con.query_row(
        "SELECT COUNT(*) FROM movimientos
         WHERE idm_entrada_origen IN (200, 201)
           AND ((idm_entrada_origen = 200 AND id_salida_por_lote IS NOT NULL)
             OR (idm_entrada_origen = 201 AND id_salida_por_oc IS NOT NULL))",
        [],
        |row| row.get(0),
    )?;
    let stock_final: i64 = con.query_row(
        "SELECT SUM(cantidad) FROM stock WHERE id_inventario IN (20, 21)",
        [],
        |row| row.get(0),
    )?;
    let salidas_visibles: i64 = con.query_row(
        "SELECT COUNT(*) FROM vw_salida WHERE id_entrada_origen IN (200, 201)",
        [],
        |row| row.get(0),
    )?;
    let salidas_con_datos_administrativos: i64 = con.query_row(
        "SELECT COUNT(*) FROM vw_salida
         WHERE (id_entrada_origen = 200 AND autoriza = 'Autoriza OC'
                AND entrega = 'Entrega OC' AND recibe = 'Recibe OC'
                AND destino = 'Proyecto A')
            OR (id_entrada_origen = 201 AND autoriza = 'Autoriza lote'
                AND entrega = 'Entrega lote' AND recibe = 'Recibe lote'
                AND destino = 'Proyecto B')",
        [],
        |row| row.get(0),
    )?;

    assert_eq!(movimientos_atribuidos, 2);
    assert_eq!(salida_doble, 0);
    assert_eq!(stock_final, 0);
    assert_eq!(salidas_visibles, 2);
    assert_eq!(salidas_con_datos_administrativos, 2);
    assert!(con
        .execute(
            "INSERT INTO salida_por_oc (oc, autoriza, entrega, recibe)
             VALUES (999, 'Autoriza', 'Entrega', 'Recibe')",
            [],
        )
        .is_err());
    Ok(())
}
