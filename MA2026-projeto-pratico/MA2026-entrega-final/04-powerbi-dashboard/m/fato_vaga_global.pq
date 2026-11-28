// fato_vaga_global -- view fato_vaga_global da Etapa IV (novo: fator externo)
// Grao: uma vaga remota internacional (API Remotive; dados SIMULADOS -- etapa de APIs descontinuada).
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id_vaga_global, fonte_api, data, data_coleta, titulo, empresa,
                categoria, tipo_contrato, local_candidato, qtd_skills
         FROM fato_vaga_global"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_vaga_global", type text},
        {"fonte_api", type text},
        {"data", type date},
        {"data_coleta", type date},
        {"titulo", type text},
        {"empresa", type text},
        {"categoria", type text},
        {"tipo_contrato", type text},
        {"local_candidato", type text},
        {"qtd_skills", Int64.Type}}, "en-US")
in
    Tipos
