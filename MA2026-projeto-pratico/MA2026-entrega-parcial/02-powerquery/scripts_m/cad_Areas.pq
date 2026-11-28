// cad_Areas -- área da coleta -> código da área
let
    ComChave = Table.AddColumn(dArea, "Chave_Area", each Text.Upper(fnLimparTexto([Area])), type text),
    Selecionadas = Table.SelectColumns(ComChave, {"Chave_Area", "Cod_Area"})
in
    Selecionadas
