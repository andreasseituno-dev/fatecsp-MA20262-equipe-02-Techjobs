// stg_Vagas_Validas -- todas as regras de limpeza das vagas (base de fVagas e de fVagaTecnologia)
let
    Origem = stg_Vagas_Bruto,
    // ---------- linhas em branco, ID e fonte ----------
    SemLinhasEmBranco = Table.SelectRows(Origem, each not List.IsEmpty(
        List.RemoveMatchingItems(Record.FieldValues(Record.SelectFields(_, ColunasAlvoVagas)), {"", null}))),
    SemIdVazio = Table.SelectRows(SemLinhasEmBranco, each [external_id] <> null and Text.Trim([external_id]) <> ""),
    TextosLimpos = Table.TransformColumns(SemIdVazio, {
        {"source", fnLimparTexto, type nullable text}, {"title", fnLimparTexto, type nullable text},
        {"company", fnLimparTexto, type nullable text}, {"area", fnLimparTexto, type nullable text},
        {"seniority", fnLimparTexto, type nullable text}, {"workplace_type", fnLimparTexto, type nullable text},
        {"location", fnLimparTexto, type nullable text}}),
    ChaveFonte = Table.AddColumn(TextosLimpos, "Chave_Fonte", each Text.Upper([source]), type text),
    MesclaFonte = Table.NestedJoin(ChaveFonte, {"Chave_Fonte"}, cad_DeParaFonte, {"Chave_Fonte"}, "DP", JoinKind.LeftOuter),
    ExpandeFonte = Table.ExpandTableColumn(MesclaFonte, "DP", {"Cod_Fonte"}, {"Cod_Fonte"}),
    ComFonte = Table.SelectRows(ExpandeFonte, each [Cod_Fonte] <> null),
    // chave do anúncio = fonte + ID externo (o mesmo nº pode existir em portais diferentes)
    IdVaga = Table.AddColumn(ComFonte, "ID_Vaga", each [Cod_Fonte] & "-" & Text.Trim([external_id]), type text),
    // ---------- data e período ----------
    Datas = Table.AddColumn(IdVaga, "Data_Publicacao", each fnData([published_date]), type nullable date),
    SemDataInvalida = Table.SelectRows(Datas, each [Data_Publicacao] <> null),
    NoPeriodo = Table.SelectRows(SemDataInvalida, each [Data_Publicacao] >= pDataInicio and [Data_Publicacao] <= pDataFim),
    // ---------- área, senioridade e modalidade (chaves de dimensão) ----------
    ChaveArea = Table.AddColumn(NoPeriodo, "Chave_Area", each Text.Upper([area]), type text),
    MesclaArea = Table.NestedJoin(ChaveArea, {"Chave_Area"}, cad_Areas, {"Chave_Area"}, "CA", JoinKind.LeftOuter),
    ExpandeArea = Table.ExpandTableColumn(MesclaArea, "CA", {"Cod_Area"}, {"Cod_Area"}),
    ComArea = Table.SelectRows(ExpandeArea, each [Cod_Area] <> null),
    Oficiais = Table.TransformColumns(ComArea, {
        {"seniority", each fnValorOficial(_, lst_Senioridade), type nullable text},
        {"workplace_type", each fnValorOficial(_, lst_Modalidade), type nullable text}}),
    SenioridadeValida = Table.SelectRows(Oficiais, each List.Contains(lst_Senioridade, [seniority])),
    ModalidadeValida = Table.SelectRows(SenioridadeValida, each List.Contains(lst_Modalidade, [workplace_type])),
    // ---------- empresa, local e chave da vaga ----------
    Empresa = Table.AddColumn(ModalidadeValida, "Chave_Empresa", each
        if [company] = null or [company] = "" then "NÃO INFORMADA" else Text.Upper([company]), type text),
    MesclaEmpresa = Table.NestedJoin(Empresa, {"Chave_Empresa"}, dEmpresa, {"Chave_Empresa"}, "DE", JoinKind.LeftOuter),
    ExpandeEmpresa = Table.ExpandTableColumn(MesclaEmpresa, "DE", {"Cod_Empresa"}, {"Cod_Empresa"}),
    UF = Table.AddColumn(ExpandeEmpresa, "UF", each fnUF([location]), type text),
    Cidade = Table.AddColumn(UF, "Cidade", each fnCidade([location], [UF]), type text),
    ChaveVaga = Table.AddColumn(Cidade, "Chave_Vaga", each Text.Upper([title]) & "|" & [Chave_Empresa] & "|" &
        Text.Upper(if [location] = null then "" else [location]), type text),
    // ---------- duplicidades (D8) ----------
    OrdemOriginal = Table.Buffer(Table.Sort(ChaveVaga, {{"Arquivo_Origem", Order.Ascending}, {"Linha_Origem", Order.Ascending}})),
    SemDuplicadaNoDia = Table.Distinct(OrdemOriginal, {"Cod_Fonte", "Chave_Vaga", "Data_Publicacao"}),
    SemIdRepetido = Table.Distinct(SemDuplicadaNoDia, {"ID_Vaga"}),
    // ---------- colunas personalizadas ----------
    QtdSkills = Table.AddColumn(SemIdRepetido, "Qtd_Skills", each
        if [skills] = null then 0 else List.Count(Text.Split([skills], ";")), Int64.Type),
    PrimeiraData = Table.Group(QtdSkills, {"Chave_Vaga"}, {{"Primeira_Data", each List.Min([Data_Publicacao]), type date}}),
    MesclaPrimeira = Table.NestedJoin(QtdSkills, {"Chave_Vaga"}, PrimeiraData, {"Chave_Vaga"}, "PD", JoinKind.LeftOuter),
    ExpandePrimeira = Table.ExpandTableColumn(MesclaPrimeira, "PD", {"Primeira_Data"}, {"Primeira_Data"}),
    Repostagem = Table.AddColumn(ExpandePrimeira, "Repostagem", each
        if [Data_Publicacao] > [Primeira_Data] then "Sim" else "Não", type text),
    Renomeada = Table.RenameColumns(Repostagem, {{"title", "Titulo"}, {"seniority", "Senioridade"},
        {"workplace_type", "Modalidade"}, {"skills", "Skills"}}),
    Final = Table.Sort(Renomeada, {{"Arquivo_Origem", Order.Ascending}, {"Linha_Origem", Order.Ascending}})
in
    Final
