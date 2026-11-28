// dModalidade -- dimensão (Tab_Modalidade da Etapa 1)
let
    Fonte = cad_Etapa1{[Item = "Tab_Modalidade", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Modalidade", type text}, {"Descricao", type text}})
in
    Tipos
