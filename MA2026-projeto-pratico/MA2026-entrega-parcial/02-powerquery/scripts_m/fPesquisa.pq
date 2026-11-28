// fPesquisa -- uma resposta da pesquisa State of Data por linha, com salário estimado e chaves compartilhadas
let
    Origem = stg_Pesquisa_Bruto,
    SemIdVazio = Table.SelectRows(Origem, each [ID_Resposta] <> null),
    SemIdRepetido = Table.Distinct(SemIdVazio, {"ID_Resposta"}),
    // quem não informou faixa salarial não está trabalhando (desempregado/estudante): fora da análise salarial
    ComFaixa = Table.SelectRows(SemIdRepetido, each [Faixa_Salarial] <> null),
    Salario = Table.AddColumn(ComFaixa, "Salario_Estimado", each fnFaixaSalarial([Faixa_Salarial]), type nullable number),
    FaixaValida = Table.SelectRows(Salario, each [Salario_Estimado] <> null),
    Ano = Table.AddColumn(FaixaValida, "Ano_Pesquisa", each Date.Year(fnData([Data_Envio])), Int64.Type),
    DataEnvio = Table.AddColumn(Ano, "Data_Resposta", each fnData([Data_Envio]), type date),
    // gestores não respondem o nível: viram "Gestão"
    Nivel = Table.NestedJoin(DataEnvio, {"Nivel"}, cad_NivelPesquisa, {"Nivel_Pesquisa"}, "NV", JoinKind.LeftOuter),
    ExpandeNivel = Table.ExpandTableColumn(Nivel, "NV", {"Senioridade"}, {"Senioridade_Mapeada"}),
    Senioridade = Table.AddColumn(ExpandeNivel, "Senioridade", each
        if [Cargo_Gestor] <> null then "Gestão" else [Senioridade_Mapeada], type nullable text),
    ComSenioridade = Table.SelectRows(Senioridade, each [Senioridade] <> null),
    Cargo = Table.NestedJoin(ComSenioridade, {"Cargo"}, cad_CargoPesquisa, {"Cargo_Pesquisa"}, "CG", JoinKind.LeftOuter),
    ExpandeCargo = Table.ExpandTableColumn(Cargo, "CG", {"Cod_Area"}, {"Cod_Area_Mapeada"}),
    Area = Table.AddColumn(ExpandeCargo, "Cod_Area", each
        if [Cargo_Gestor] <> null then "A06" else [Cod_Area_Mapeada], type nullable text),
    ComArea = Table.SelectRows(Area, each [Cod_Area] <> null),
    Modelo = Table.NestedJoin(ComArea, {"Modelo_Trabalho"}, cad_ModeloPesquisa, {"Modelo_Pesquisa"}, "MD", JoinKind.LeftOuter),
    ExpandeModelo = Table.ExpandTableColumn(Modelo, "MD", {"Modalidade"}, {"Modalidade_Mapeada"}),
    Modalidade = Table.AddColumn(ExpandeModelo, "Modalidade", each
        if [Modalidade_Mapeada] = null then "Não informado" else [Modalidade_Mapeada], type text),
    UFTratada = Table.TransformColumns(Modalidade, {{"UF", each if _ = null then "ND" else Text.Upper(Text.Trim(_)), type text}}),
    Flags = Table.TransformColumns(UFTratada, {
        {"Usa_SQL", each if _ = null then null else Number.From(_), type nullable number},
        {"Usa_Python", each if _ = null then null else Number.From(_), type nullable number},
        {"Usa_R", each if _ = null then null else Number.From(_), type nullable number}}),
    Cargo_Pesquisa = Table.AddColumn(Flags, "Cargo_Pesquisa", each if [Cargo_Gestor] <> null then [Cargo_Gestor] else [Cargo], type text),
    Ordenada = Table.Sort(Cargo_Pesquisa, {{"Arquivo_Origem", Order.Ascending}, {"Linha_Origem", Order.Ascending}}),
    FormatoFinal = Table.SelectColumns(Ordenada, {"ID_Resposta", "Ano_Pesquisa", "Data_Resposta", "UF", "Cod_Area",
        "Cargo_Pesquisa", "Senioridade", "Modalidade", "Faixa_Salarial", "Salario_Estimado", "Usa_SQL", "Usa_Python",
        "Usa_R", "Arquivo_Origem", "Linha_Origem"})
in
    FormatoFinal
