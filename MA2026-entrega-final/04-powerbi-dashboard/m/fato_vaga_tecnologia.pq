// fato_vaga_tecnologia -- view fato_vaga_tecnologia da Etapa IV (= fVagaTecnologia da Etapa III)
// Grao: uma tecnologia pedida em um anuncio (view fato_vaga_tecnologia = fVagaTecnologia).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id_vaga, cod_tecnologia, data, cod_fonte, cod_area, senioridade,
                modalidade, uf
         FROM fato_vaga_tecnologia"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_vaga", type text},
        {"cod_tecnologia", type text},
        {"data", type date},
        {"cod_fonte", type text},
        {"cod_area", type text},
        {"senioridade", type text},
        {"modalidade", type text},
        {"uf", type text}}, "en-US")
in
    Tipos
