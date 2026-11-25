use rusqlite::{Connection, Result};

use crate::{create_response, eco_connect};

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
