// dSenioridade -- dimensão (cópia fiel da tabela dSenioridade da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dSenioridade", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Senioridade", type text}, {"Ordem", Int64.Type}, {"Grupo", type text}})
in
    Tipos
