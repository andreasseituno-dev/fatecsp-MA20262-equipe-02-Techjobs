// stg_Pesquisa_Bruto -- lê as edições da pesquisa (2024 e 2025-2026), padroniza as colunas e anexa
let
    Origem = Folder.Files(pPastaPesquisa),
    SoCsv = Table.SelectRows(Origem, each Text.Lower([Extension]) = ".csv" and not Text.StartsWith([Name], "~$")),
    ComDados = Table.AddColumn(SoCsv, "Dados", each fnLerPesquisa([Content])),
    SoNomeEDados = Table.SelectColumns(ComDados, {"Name", "Dados"}),
    Renomeada = Table.RenameColumns(SoNomeEDados, {{"Name", "Arquivo_Origem"}}),
    Anexada = Table.ExpandTableColumn(Renomeada, "Dados", ColunasAlvoPesquisa & {"Linha_Origem"}),
    Ordenada = Table.Sort(Anexada, {{"Arquivo_Origem", Order.Ascending}, {"Linha_Origem", Order.Ascending}})
in
    Ordenada
