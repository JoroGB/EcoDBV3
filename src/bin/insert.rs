use ecodbv3::{create_response, params_de};
use rusqlite::Connection;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    if true {
        let con = Connection::open("./sql/testing.db")?;
        create_response!(OrdenDeCompra {
            oc: i32,
            proveedor: String,
            proyecto_asignado: String
        });

        create_response!(Lotes {
            numero_lote: u32,
            entrega: String,
            oc: i32,
            recibe_de: String,
        });

        create_response!(VwMaterial {
            descripcion: String,
            codigo: String,
            tipo_de_material: String,
            estado: String,
            unidad: String,
            cantidad: f64,
            tipo_de_movimiento: String,
            fecha: String,
            numero_lote: i32,
            ubicacion: String
        });
        let oc_file = OrdenDeCompra::open_file("./assets/real_assets/oc.csv", ',', false)?;
        let insert_oc = "INSERT INTO orden_de_compra(oc, proveedor, proyecto_asignado) VALUES(:oc, :proveedor, :proyecto_asignado)";
        println!("PASSING OC FILE");
        let lotes_file = Lotes::open_file("./assets/real_assets/lotes.csv", ',', false)?;
        let insert_lotes = "INSERT INTO lotes(numero_lote,entrega,oc,recibe_de) VALUES(:numero_lote, :entrega, :oc, :recibe_de)";
        println!("PASSING LOTES FILE");
        let bodega_file = VwMaterial::open_file("./assets/real_assets/bodega.csv", ',', false)?;
        println!("PASSING BODEGA FILE");
        let entrada_bodega_file =
            VwMaterial::open_file("./assets/real_assets/entrada_bodega.csv", ',', false)?;
        println!("PASSING ENTRADA BODEGA FILE");

        let insert_bodega = "INSERT INTO vw_material(descripcion, codigo, tipo_de_material, estado, unidad, cantidad, tipo_de_movimiento, fecha, numero_lote, ubicacion) VALUES
                                    (:descripcion, :codigo, 'otro', :estado, :unidad, :cantidad, :tipo_de_movimiento, :fecha, :numero_lote, :ubicacion)";

        if true {
            for n in oc_file {
                con.execute(insert_oc, params_de!(&n, oc, proveedor, proyecto_asignado))?;
            }
            println!("\n\nPASSING OC");
            for n in lotes_file {
                con.execute(
                    insert_lotes,
                    params_de!(&n, numero_lote, entrega, recibe_de, oc),
                )?;
            }
            println!("PASSING LOTES");

            for n in bodega_file {
                con.execute(
                    insert_bodega,
                    params_de!(
                        &n,
                        descripcion,
                        codigo,
                        estado,
                        unidad,
                        cantidad,
                        tipo_de_movimiento,
                        fecha,
                        numero_lote,
                        ubicacion
                    ),
                )?;
            }
            println!("PASSING BODEGA");
            for n in entrada_bodega_file {
                con.execute(
                    insert_bodega,
                    params_de!(
                        &n,
                        descripcion,
                        codigo,
                        estado,
                        unidad,
                        cantidad,
                        tipo_de_movimiento,
                        fecha,
                        numero_lote,
                        ubicacion
                    ),
                )?;
            }
            println!("PASSING BODEGA ENTRADA");
        }
        println!("\n\n\tInserciones Completadas Exitosamente!");
    }
    Ok(())
}
