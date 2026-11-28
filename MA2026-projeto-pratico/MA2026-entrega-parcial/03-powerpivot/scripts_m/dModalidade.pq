// dModalidade -- dimensão (cópia fiel da tabela dModalidade da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dModalidade", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Modalidade", type text}, {"Descricao", type text}})
in
    Tipos
