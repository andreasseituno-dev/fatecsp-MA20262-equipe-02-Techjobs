// dTecnologia -- dimensão (Tab_Tecnologias da Etapa 1)
let
    Fonte = cad_Etapa1{[Item = "Tab_Tecnologias", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Tecnologia", type text}, {"Tecnologia", type text}, {"Tipo", type text}})
in
    Tipos
