// fVagaTecnologia -- ponte vaga x tecnologia (skills separadas por ";" viram uma linha cada)
let
    Origem = Table.SelectColumns(stg_Vagas_Validas, {"ID_Vaga", "Skills", "Data_Publicacao", "Cod_Fonte", "Cod_Area",
        "Senioridade", "Modalidade", "UF"}),
    ComSkills = Table.SelectRows(Origem, each [Skills] <> null),
    Lista = Table.TransformColumns(ComSkills, {{"Skills", each List.Transform(Text.Split(_, ";"), fnLimparTexto)}}),
    UmaPorLinha = Table.ExpandListColumn(Lista, "Skills"),
    SemVazias = Table.SelectRows(UmaPorLinha, each [Skills] <> null and [Skills] <> ""),
    Chave = Table.AddColumn(SemVazias, "Chave_Tecnologia", each Text.Upper([Skills]), type text),
    Mescla = Table.NestedJoin(Chave, {"Chave_Tecnologia"}, cad_Tecnologias, {"Chave_Tecnologia"}, "CT", JoinKind.LeftOuter),
    Expande = Table.ExpandTableColumn(Mescla, "CT", {"Cod_Tecnologia"}, {"Cod_Tecnologia"}),
    ComCodigo = Table.SelectRows(Expande, each [Cod_Tecnologia] <> null),
    SemRepeticao = Table.Distinct(ComCodigo, {"ID_Vaga", "Cod_Tecnologia"}),
    FormatoFinal = Table.SelectColumns(SemRepeticao, {"ID_Vaga", "Cod_Tecnologia", "Data_Publicacao", "Cod_Fonte",
        "Cod_Area", "Senioridade", "Modalidade", "UF"})
in
    FormatoFinal
