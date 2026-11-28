// fato_pesquisa -- view fato_pesquisa da Etapa IV (= fPesquisa da Etapa III)
// Grao: um profissional que respondeu a pesquisa salarial (view fato_pesquisa = fPesquisa).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id_resposta, ano_pesquisa, data_resposta, uf, cod_area, cargo_pesquisa,
                senioridade, modalidade, faixa_salarial, salario_estimado, ordem_faixa,
                usa_sql, usa_python, usa_r
         FROM fato_pesquisa"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_resposta", type text},
        {"ano_pesquisa", Int64.Type},
        {"data_resposta", type date},
        {"uf", type text},
        {"cod_area", type text},
        {"cargo_pesquisa", type text},
        {"senioridade", type text},
        {"modalidade", type text},
        {"faixa_salarial", type text},
        {"salario_estimado", Currency.Type},
        {"ordem_faixa", Int64.Type},
        {"usa_sql", Int64.Type},
        {"usa_python", Int64.Type},
        {"usa_r", Int64.Type}}, "en-US")
in
    Tipos
