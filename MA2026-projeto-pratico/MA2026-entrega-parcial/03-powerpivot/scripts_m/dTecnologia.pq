// dTecnologia -- dimensão (cópia fiel da tabela dTecnologia da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dTecnologia", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Tecnologia", type text}, {"Tecnologia", type text}, {"Tipo", type text}})
in
    Tipos
