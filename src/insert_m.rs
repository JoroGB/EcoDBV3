use std::fs;

use ecodbv3::params_de;
use rusqlite::Connection;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let con = rusqlite::Connection::open("./sql/eco.db")?;
    let reset_db  = true;
    use ecodbv3::create_response;
    create_response!(VwMaterial {
        descripcion: String,
        codigo: String,
        tipo_de_material: String,
        unidad: String,
        cantidad: f64,
        tipo_de_movimiento: String,
        entrega: String,
        oc: f64,
        recibe_de: String,
        ubicacion: String,
        ad: String
    });
    create_response!(VwMaterialDate {
        descripcion: String,
        codigo: String,
        tipo_de_material: String,
        unidad: String,
        cantidad: f64,
        tipo_de_movimiento: String,
        entrega: String,
        oc: String,
        recibe_de: String,
        ubicacion: String,
        fecha:String,
        ad: String
    });
    create_response!(OrdenC{
        oc:String,
        proyecto_asignado:String
    });


    create_response!(VwHerramienta {
        descripcion: String,
        codigo: String,
        estado: String,
        probado: String,
        cantidad: String,
        tipo_de_movimiento: String,
        entrega: String,
        oc: String,
        se_recibe_de: String,
        ubicacion: String,
        ad: String
    });

    if reset_db{
        let _ = std::fs::remove_file("./sql/eco.db");
        std::fs::File::create("./sql/eco.db")?;
        let sql = fs::read_to_string("./sql/base.sql")?;
        con.execute_batch(&sql)?;
    }
    let rows = VwMaterial::open_file("./prueba.csv", ',', false)?;
let query = "INSERT INTO vw_material(descripcion, 
        codigo, tipo_de_material, unidad, 
        cantidad, tipo_de_movimiento,entrega, oc, recibe_de, ubicacion, ad, fecha)
        Values (:descripcion, :codigo, :tipo_de_material, :unidad,:cantidad,:tipo_de_movimiento,
        :entrega, :oc, :recibe_de,:ubicacion,:ad, NULL)";
    for n in rows {
        con.execute(
            query,
            params_de! {&n,descripcion,codigo,tipo_de_material,unidad,cantidad,
            tipo_de_movimiento,entrega,oc,recibe_de,ubicacion,ad},
        )?;
    }

let query = "INSERT INTO vw_material(descripcion, 
        codigo, tipo_de_material, unidad, 
        cantidad, tipo_de_movimiento,entrega, oc, recibe_de, ubicacion, fecha, ad)
        Values (:descripcion, :codigo, :tipo_de_material, :unidad,:cantidad,:tipo_de_movimiento,
        :entrega, :oc, :recibe_de,:ubicacion, :fecha,:ad)";
    let new_rows = VwMaterialDate::open_file("./values_with_date.csv", ',', false)?;
    for row in new_rows {
        con.execute(
            query,
            params_de! {&row,descripcion,codigo,tipo_de_material,unidad,cantidad,
            tipo_de_movimiento,entrega,oc,recibe_de,ubicacion,fecha,ad},
        )?;
    }

    let ocs =OrdenC::open_file("./proyectos_oc.csv", ',', false)?;
    let query = " UPDATE orden_de_compra SET proyecto_asignado = :proyecto_asignado
    where oc = :oc";
    for oc in ocs {
        con.execute(query, params_de!(&oc, oc, proyecto_asignado))?;
    }

    Ok(())
}
