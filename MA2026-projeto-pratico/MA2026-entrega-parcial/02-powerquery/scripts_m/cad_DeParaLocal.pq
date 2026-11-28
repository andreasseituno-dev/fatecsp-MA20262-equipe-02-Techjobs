// cad_DeParaLocal -- grafias de localização que a regra "Cidade, UF" não resolve
let
    Fonte = cad_Etapa1{[Item = "Tab_DePara_Local", Kind = "Table"]}[Data],
    ComChave = Table.AddColumn(Fonte, "Chave_Local", each Text.Upper(fnLimparTexto([Nome_Origem])), type text)
in
    ComChave
