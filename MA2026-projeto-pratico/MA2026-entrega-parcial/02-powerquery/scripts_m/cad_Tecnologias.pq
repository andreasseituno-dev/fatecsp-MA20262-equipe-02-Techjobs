// cad_Tecnologias -- skill -> código da tecnologia
let
    ComChave = Table.AddColumn(dTecnologia, "Chave_Tecnologia", each Text.Upper(fnLimparTexto([Tecnologia])), type text),
    Selecionadas = Table.SelectColumns(ComChave, {"Chave_Tecnologia", "Cod_Tecnologia"})
in
    Selecionadas
