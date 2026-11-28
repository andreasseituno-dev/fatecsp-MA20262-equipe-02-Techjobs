// dArea -- dimensão (Tab_Areas da Etapa 1)
let
    Fonte = cad_Etapa1{[Item = "Tab_Areas", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Area", type text}, {"Area", type text}, {"Familia", type text}})
in
    Tipos
