// fato_vagas -- view fato_vagas da Etapa IV (= fVagas da Etapa III)
// Grao: um anuncio de vaga (view fato_vagas = fVagas).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id_vaga, data, cod_fonte, cod_empresa, cod_area, senioridade,
                modalidade, uf, cidade, titulo, qtd_skills, chave_vaga, repostagem
         FROM fato_vagas"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_vaga", type text},
        {"data", type date},
        {"cod_fonte", type text},
        {"cod_empresa", type text},
        {"cod_area", type text},
        {"senioridade", type text},
        {"modalidade", type text},
        {"uf", type text},
        {"cidade", type text},
        {"titulo", type text},
        {"qtd_skills", Int64.Type},
        {"chave_vaga", type text},
        {"repostagem", type text}}, "en-US")
in
    Tipos
