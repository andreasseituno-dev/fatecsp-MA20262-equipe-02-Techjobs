// dim_empresa -- view dim_empresa da Etapa IV (= dEmpresa da Etapa III)
// Empresa anunciante (view dim_empresa = dEmpresa).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT cod_empresa, empresa, anuncios_coletados
         FROM dim_empresa"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_empresa", type text},
        {"empresa", type text},
        {"anuncios_coletados", Int64.Type}}, "en-US")
in
    Tipos
