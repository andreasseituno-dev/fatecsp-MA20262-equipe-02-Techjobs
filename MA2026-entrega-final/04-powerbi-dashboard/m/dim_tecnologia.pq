// dim_tecnologia -- view dim_tecnologia da Etapa IV (= dTecnologia da Etapa III)
// Tecnologia ou competencia pedida nos anuncios (view dim_tecnologia).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT cod_tecnologia, tecnologia, tipo
         FROM dim_tecnologia"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_tecnologia", type text},
        {"tecnologia", type text},
        {"tipo", type text}}, "en-US")
in
    Tipos
