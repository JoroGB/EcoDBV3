use crate::create_response;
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

create_response!(MkLogR {
    id: i32,
    cantidad: i32,
    desc: String,
    codigo: String,
    ubc: String,
    estado: String,
    probado: i32,
    oc: String,
    ad: String
});

create_response!(HeLogR {
    id: i32,
    cantidad: i32,
    desc: String,
    codigo: String,
    ubc: String,
    estado: String,
    probado: i32,
    oc: String,
    ad: String
});

create_response!(MInputR {
    id: i32,
    idm: i32,
    cantidad: i32,
    fecha: String,
    estado: String,
    probado: i32,
    oc: i32,
    ad: String
});

create_response!(MkInputR {
    id: i32,
    idmk: i32,
    cantidad: i32,
    fecha: String,
    estado: String,
    probado: i32,
    oc: String
});

create_response!(HeInputR {
    id: i32,
    idhe: i32,
    cantidad: i32,
    oc: String,
    fecha: String,
    estado: String,
    probado: i32,
    ad: String
});

create_response!(RegistroEntradaR {
    id: i32,
    tipo: String,
    tipo_id: i32,
    nuevo: i32,
    fecha: String
});

create_response!(MOutputR {
    id: i32,
    idm: i32,
    cantidad: i32,
    oc: String,
    ad: String,
    fecha: String,
    destino: String,
    recibe: String,
    autoriza: String
});

create_response!(MkOutputR {
    id: i32,
    idmk: i32,
    cantidad: i32,
    estado: String,
    oc: String,
    ad: String,
    fecha: String,
    destino: String,
    recibe: String,
    autoriza: String
});

create_response!(HeOutputR {
    id: i32,
    idhe: i32,
    cantidad: i32,
    estado: String,
    oc: String,
    ad: String,
    fecha: String,
    destino: String,
    recibe: String,
    autoriza: String
});

create_response!(RegistroSalidaR {
    id: i32,
    tipo: String,
    tipo_id: i32,
    fecha: String
});

pub mod query {}
