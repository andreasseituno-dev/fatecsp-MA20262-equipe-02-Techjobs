// stg_Vagas_Bruto -- lê TODOS os CSV da pasta de vagas e anexa
let
    Origem = Folder.Files(pPastaVagas),
    SoCsv = Table.SelectRows(Origem, each Text.Lower([Extension]) = ".csv" and not Text.StartsWith([Name], "~$")),
    ComDados = Table.AddColumn(SoCsv, "Dados", each fnLerVagas([Content])),
    SoNomeEDados = Table.SelectColumns(ComDados, {"Name", "Dados"}),
    Renomeada = Table.RenameColumns(SoNomeEDados, {{"Name", "Arquivo_Origem"}}),
    Anexada = Table.ExpandTableColumn(Renomeada, "Dados", ColunasAlvoVagas & {"Linha_Origem"}),
    Ordenada = Table.Sort(Anexada, {{"Arquivo_Origem", Order.Ascending}, {"Linha_Origem", Order.Ascending}})
in
    Ordenada
