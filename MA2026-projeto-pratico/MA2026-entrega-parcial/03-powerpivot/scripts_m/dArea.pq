// dArea -- dimensão (cópia fiel da tabela dArea da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dArea", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Area", type text}, {"Area", type text}, {"Familia", type text}})
in
    Tipos
