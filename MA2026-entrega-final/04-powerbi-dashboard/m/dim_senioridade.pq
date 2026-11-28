// dim_senioridade -- view dim_senioridade da Etapa IV (= dSenioridade da Etapa III)
// Nivel de senioridade, com a ordem de carreira (view dim_senioridade).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT senioridade, ordem, grupo
         FROM dim_senioridade"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"senioridade", type text},
        {"ordem", Int64.Type},
        {"grupo", type text}}, "en-US")
in
    Tipos
