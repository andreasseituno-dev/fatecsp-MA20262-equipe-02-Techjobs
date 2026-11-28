// dim_fonte -- view dim_fonte da Etapa IV (= dFonte da Etapa III)
// Portal de vagas (view dim_fonte da Etapa IV = dFonte da Etapa III).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT cod_fonte, fonte, tipo, dominio
         FROM dim_fonte"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_fonte", type text},
        {"fonte", type text},
        {"tipo", type text},
        {"dominio", type text}}, "en-US")
in
    Tipos
