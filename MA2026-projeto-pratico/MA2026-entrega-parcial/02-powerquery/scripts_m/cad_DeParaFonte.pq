// cad_DeParaFonte -- nome da fonte na coleta -> código oficial (chave em MAIÚSCULAS)
let
    Fonte = cad_Etapa1{[Item = "Tab_DePara_Fonte", Kind = "Table"]}[Data],
    ComChave = Table.AddColumn(Fonte, "Chave_Fonte", each Text.Upper(fnLimparTexto([Nome_Origem])), type text),
    Selecionadas = Table.SelectColumns(ComChave, {"Chave_Fonte", "Cod_Fonte"})
in
    Selecionadas
