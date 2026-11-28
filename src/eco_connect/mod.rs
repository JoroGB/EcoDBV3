// que funciones necesitamos?
pub mod eco_tables;
use rusqlite::params_from_iter;

/// Consulta las el nombre de las tablas existenten en la base de datos
pub fn get_tables(con: rusqlite::Connection) -> rusqlite::Result<()> {
    let query = "SELECT name FROM sqlite_schema WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name";
    let mut stm = con.prepare(query)?;
    let tables = stm.query_map([], |row| {
        let table: String = row.get(0)?;
        Ok(table)
    })?;
    for n in tables {
        println!("{}", n?)
    }

    Ok(())
}

/// Enum con los distintos valores disponibles en storage
pub enum WhareHauseValues {
    Material,
    Maquinaria,
    Herramienta,
    Otro,
}

// insertar valores en una tabla
// pub fn insert_values(
//     con: rusqlite::Connection,
//     values: Vec<Vec<String>>,
//     wht: WhareHauseValues,
// ) -> rusqlite::Result<()> {
//     let query: &str;
//     match wht {
//         Material => query = "INSERT INTO ",
//         Maquinaria => query = "",
//         Herramienta => query = "",
//         _ => query = "",
//     };
//     let _ = query;
//
//     Ok(())
// }
//

/// los placeholders van con '?' seguido con un numero entero positivo por cada uno, '?1','?2',
/// los valores de los placeholders se conlocan en los parametros, a la hora de ingresar la query
pub fn insert_and_execute(
    mut con: rusqlite::Connection,
    query: &str,
    values: Vec<Vec<String>>,
) -> rusqlite::Result<()> {
    let tx = con.transaction()?;
    {
        let mut stmt = tx.prepare(query)?;

        for row in values {
            stmt.execute(params_from_iter(row.iter()))?;
        }
    }
    tx.commit()?;
    Ok(())
}

// pub fn query_db(mut con: rusqlite::Connection, query: &str) -> rusqlite::Result<()> {
//     let mut stm = con.prepare(query)?;
//     let query = stm.query_map([], |row| {
//         let table: String = row.;
//         Ok(table)
//     })?;
//     for n in query {
//         println!("{}", n?)
//     }
//     Ok(())
// }
#[macro_export]
macro_rules! params_de {
    ($s:expr, $($campo:ident),+ $(,)?) => {
        &[
            $((concat!(":", stringify!($campo)), &$s.$campo as &dyn rusqlite::ToSql)),+
        ] as &[(&str, &dyn rusqlite::ToSql)]
    };
}

#[macro_export]
macro_rules! create_response {
    ($name:ident{
        $($field:ident:$type:ty),*$(,)?
    }) => {
        #[derive( Debug, serde::Deserialize)]
        pub struct $name {
        $($field:$type,)*
        }
            impl $name {
            #[allow(clippy::too_many_arguments)]
            pub fn _new($($field:$type,)*) -> Self{
                Self{
                $($field,)*
                }

            }
            /// from row, este metodo crea un formato a la hora de mepear entre tipo Row, lo que se
            /// busca es reutilizar los tipos cuyos resultados de query coincidan con los el volor
            /// este tipo, realizar "create_table!" no por cada tabla si no por cada resultado
            /// que devuelva la query realizada en este caso es para usar con query_map de rusqlite
            pub fn f_row(row:&rusqlite::Row) -> rusqlite::Result<Self>{
            Ok(
            Self{
            $($field:row.get(stringify!($field))?,)*
                }
            )

            }

            pub fn open_file(
                path: &str,
                delimiter: char,
                header:bool,
            ) -> Result<Vec<$name>, Box<dyn std::error::Error>> {
                let delimiter_u8: u8 = {
                    if delimiter == ' ' {
                        b',' // Evita el panic y pone por defecto ',' como delimitador
                    } else {
                        delimiter as u8 // 104, entra en pánico si está vacío
                    }
                };

                let mut list_input = vec![];

                let mut rdr = csv::ReaderBuilder::new()
                    .delimiter(delimiter_u8)
                    .has_headers(header)
                    .from_path(path)?;
                for result in rdr.deserialize() {
                    // The iterator yields Result<StringRecord, Error>
                    let string_record = result?;
                    list_input.push(string_record)
                }

                Ok(list_input)
            }
            // pub fn insert(&self, conn: &Connection) -> rusqlite::Result<usize>{
            //     let query = "INSERT INTO vw_material(descripcion,
            //             codigo, tipo_de_material, unidad,
            //             cantidad, tipo_de_movimiento,entrega, oc, recibe_de, ubicacion, ad)
            //             Values (:descripcion, :codigo, :tipo_de_material, :unidad,:cantidad,:tipo_de_movimiento,
            //             :entrega, :oc, :recibe_de,:ubicacion, :ad)";
            //     conn.execute(query, params_de!(self,$(field),*))
            //     }
            //
            // }
            //
        }
        impl std::fmt::Display for $name {
            fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
                let mut row = Vec::new();
                $(row.push(format!("{}",self.$field));)*
                write!(f, "{}", row.join("\t"))
        }



    }
    }



}
