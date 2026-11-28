use ecodbv3::params_de;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let con = rusqlite::Connection::open("./sql/testing.db")?;
    use ecodbv3::create_response;
    create_response!(VwMaterial {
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
        ad: String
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
    let query = "INSERT INTO vw_material(descripcion, 
        codigo, tipo_de_material, unidad, 
        cantidad, tipo_de_movimiento,entrega, oc, recibe_de, ubicacion, ad)
        Values (:descripcion, :codigo, :tipo_de_material, :unidad,:cantidad,:tipo_de_movimiento,
        :entrega, :oc, :recibe_de,:ubicacion, :ad)";
    let rows = VwMaterial::open_file("./prueba.csv", ',', false)?;

    for n in rows {
        con.execute(
            query,
            params_de! {&n,descripcion,codigo,tipo_de_material,unidad,cantidad,
            tipo_de_movimiento,entrega,oc,recibe_de,ubicacion,ad},
        )?;
    }

    Ok(())
}
