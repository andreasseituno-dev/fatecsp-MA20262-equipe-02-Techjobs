// fnPadronizarPesquisa -- resolve o D10 real: os códigos das perguntas mudam entre as edições 2024 e 2025-2026
(tabela as table) as table =>
let
    CabecalhosLimpos = Table.TransformColumnNames(tabela, Text.Trim),
    Pares = List.Zip({DeParaColunasPesquisa[Nome_Origem], DeParaColunasPesquisa[Nome_Alvo]}),
    Renomeada = Table.RenameColumns(CabecalhosLimpos, Pares, MissingField.Ignore),
    NoFormatoAlvo = Table.SelectColumns(Renomeada, ColunasAlvoPesquisa, MissingField.UseNull)
in
    NoFormatoAlvo
