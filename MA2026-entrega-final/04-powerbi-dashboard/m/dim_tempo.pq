// dim_tempo -- view dim_tempo da Etapa IV (= dCalendario da Etapa III)
// Calendario de 01/07 a 31/10/2026 (view dim_tempo = dCalendario). Marcada como tabela de datas.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT data, ano, mes, nome_mes, mes_abrev, ano_mes, mes_inicio, trimestre,
                semana_ano, dia_semana, nome_dia, fim_de_semana, feriado
         FROM dim_tempo"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"data", type date},
        {"ano", Int64.Type},
        {"mes", Int64.Type},
        {"nome_mes", type text},
        {"mes_abrev", type text},
        {"ano_mes", type text},
        {"mes_inicio", type date},
        {"trimestre", type text},
        {"semana_ano", Int64.Type},
        {"dia_semana", Int64.Type},
        {"nome_dia", type text},
        {"fim_de_semana", type text},
        {"feriado", type text}}, "en-US")
in
    Tipos
