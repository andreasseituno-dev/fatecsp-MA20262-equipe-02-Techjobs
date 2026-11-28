// dFonte -- dimensão (Tab_Fontes da Etapa 1)
let
    Fonte = cad_Etapa1{[Item = "Tab_Fontes", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Fonte", type text}, {"Fonte", type text}, {"Tipo", type text}, {"Dominio", type text}})
in
    Tipos
