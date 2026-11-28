// dim_uf -- view dim_uf da Etapa IV (= dUF da Etapa III)
// UF (mais BR, EX e ND) com as coordenadas da capital (view dim_uf).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT uf, estado, regiao, latitude, longitude
         FROM dim_uf"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"uf", type text},
        {"estado", type text},
        {"regiao", type text},
        {"latitude", type number},
        {"longitude", type number}}, "en-US")
in
    Tipos
