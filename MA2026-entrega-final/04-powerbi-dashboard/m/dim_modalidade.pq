// dim_modalidade -- view dim_modalidade da Etapa IV (= dModalidade da Etapa III)
// Presencial, Hibrido, Remoto ou Nao informado (view dim_modalidade).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT modalidade, descricao
         FROM dim_modalidade"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"modalidade", type text},
        {"descricao", type text}}, "en-US")
in
    Tipos
