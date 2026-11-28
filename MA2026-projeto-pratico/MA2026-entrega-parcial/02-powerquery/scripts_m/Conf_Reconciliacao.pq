// Conf_Reconciliacao -- lidas = aceitas + rejeitadas, para as duas fontes (diferenças devem ser 0)
let
    LV = Table.RowCount(stg_Vagas_Bruto), AV = Table.RowCount(fVagas), RV = Table.RowCount(Rejeitados),
    LP = Table.RowCount(stg_Pesquisa_Bruto), AP = Table.RowCount(fPesquisa), RP = Table.RowCount(Rejeitados_Pesquisa),
    SkillsComSkills = List.Sum(List.Transform(Table.SelectRows(stg_Vagas_Validas, each [Skills] <> null)[Skills],
        each List.Count(List.Select(List.Distinct(List.Transform(Text.Split(_, ";"), each Text.Upper(fnLimparTexto(_)))),
            each _ <> "")))),
    Resultado = #table(type table [Indicador = text, Linhas = Int64.Type], {
        {"V1. Vagas: registros lidos", LV},
        {"V2. Vagas: aceitos em fVagas", AV},
        {"V3. Vagas: registrados em Rejeitados", RV},
        {"V4. Vagas: diferença (V1 - V2 - V3) = 0", LV - AV - RV},
        {"V5. Skills das vagas aceitas sem código (= 0)", SkillsComSkills - Table.RowCount(fVagaTecnologia)},
        {"P1. Pesquisa: respostas lidas", LP},
        {"P2. Pesquisa: aceitas em fPesquisa", AP},
        {"P3. Pesquisa: registradas em Rejeitados_Pesquisa", RP},
        {"P4. Pesquisa: diferença (P1 - P2 - P3) = 0", LP - AP - RP}})
in
    Resultado
