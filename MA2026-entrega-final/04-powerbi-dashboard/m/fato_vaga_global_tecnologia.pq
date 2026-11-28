// fato_vaga_global_tecnologia -- view fato_vaga_global_tecnologia da Etapa IV (novo: fator externo)
// Grao: uma tecnologia pedida em uma vaga remota internacional.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id_vaga_global, cod_tecnologia, fonte_api, data, categoria
         FROM fato_vaga_global_tecnologia"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_vaga_global", type text},
        {"cod_tecnologia", type text},
        {"fonte_api", type text},
        {"data", type date},
        {"categoria", type text}}, "en-US")
in
    Tipos
