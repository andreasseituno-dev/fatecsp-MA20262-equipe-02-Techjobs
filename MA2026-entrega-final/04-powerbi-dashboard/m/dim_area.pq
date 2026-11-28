// dim_area -- view dim_area da Etapa IV (= dArea da Etapa III)
// Area de atuacao em TI e sua familia (view dim_area = dArea).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT cod_area, area, familia
         FROM dim_area"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_area", type text},
        {"area", type text},
        {"familia", type text}}, "en-US")
in
    Tipos
