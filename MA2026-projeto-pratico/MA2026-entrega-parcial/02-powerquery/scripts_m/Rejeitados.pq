// Rejeitados -- registros de vagas lidos que NÃO chegaram a fVagas, com o motivo
let
    Origem = stg_Vagas_Bruto,
    Mescla = Table.NestedJoin(Origem, {"Arquivo_Origem", "Linha_Origem"}, fVagas, {"Arquivo_Origem", "Linha_Origem"},
        "Aceita", JoinKind.LeftAnti),
    SoRejeitadas = Table.RemoveColumns(Mescla, {"Aceita"}),
    Chave = (v) => if v = null then null else Text.Upper(fnLimparTexto(v)),
    Fontes = List.Buffer(cad_DeParaFonte[Chave_Fonte]),
    Areas = List.Buffer(cad_Areas[Chave_Area]),
    Senioridades = List.Buffer(List.Transform(lst_Senioridade, Text.Upper)),
    Modalidades = List.Buffer(List.Transform(lst_Modalidade, Text.Upper)),
    ChavesAceitas = List.Buffer(Table.AddColumn(fVagas, "K", each [Cod_Fonte] & "|" & [Chave_Vaga] & "|" &
        Date.ToText([Data_Publicacao], "yyyy-MM-dd"))[K]),
    // mesma ordem de regras de stg_Vagas_Validas: o primeiro teste que falha é o motivo
    Diagnostico = (r as record) as text =>
        let
            Valores = List.RemoveMatchingItems(Record.FieldValues(Record.SelectFields(r, ColunasAlvoVagas)), {"", null}),
            Data = fnData(r[published_date]),
            CodFonte = Table.SelectRows(cad_DeParaFonte, each [Chave_Fonte] = Chave(r[source])),
            Empresa = let e = Chave(r[company]) in if e = null or e = "" then "NÃO INFORMADA" else e,
            Local = let l = Chave(r[location]) in if l = null then "" else l,
            K = (if Table.IsEmpty(CodFonte) then "" else CodFonte{0}[Cod_Fonte]) & "|" & Chave(r[title]) & "|" &
                Empresa & "|" & Local & "|" & (if Data = null then "" else Date.ToText(Data, "yyyy-MM-dd"))
        in
            if List.IsEmpty(Valores) then "Linha em branco"
            else if r[external_id] = null or Text.Trim(r[external_id]) = "" then "ID_Vaga vazio"
            else if not List.Contains(Fontes, Chave(r[source])) then "Fonte sem correspondência"
            else if r[published_date] = null then "Data ausente"
            else if Data = null then "Data inválida"
            else if Data < pDataInicio or Data > pDataFim then "Data fora do período"
            else if not List.Contains(Areas, Chave(r[area])) then "Área fora do cadastro"
            else if not List.Contains(Senioridades, Chave(r[seniority])) then "Senioridade fora da lista"
            else if not List.Contains(Modalidades, Chave(r[workplace_type])) then "Modalidade fora da lista"
            else if List.Contains(ChavesAceitas, K) then "Duplicada no mesmo dia"
            else "ID_Vaga repetido",
    ComMotivo = Table.AddColumn(SoRejeitadas, "Motivo", each Diagnostico(_), type text),
    Ordenada = Table.Sort(ComMotivo, {{"Arquivo_Origem", Order.Ascending}, {"Linha_Origem", Order.Ascending}})
in
    Ordenada
