// dUF -- dimensão (Tab_UF da Etapa 1)
let
    Fonte = cad_Etapa1{[Item = "Tab_UF", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"UF", type text}, {"Estado", type text}, {"Regiao", type text}})
in
    Tipos
