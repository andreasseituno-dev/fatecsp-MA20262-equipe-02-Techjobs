// dSenioridade -- dimensão (Tab_Senioridade da Etapa 1)
let
    Fonte = cad_Etapa1{[Item = "Tab_Senioridade", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Senioridade", type text}, {"Ordem", Int64.Type}, {"Grupo", type text}})
in
    Tipos
