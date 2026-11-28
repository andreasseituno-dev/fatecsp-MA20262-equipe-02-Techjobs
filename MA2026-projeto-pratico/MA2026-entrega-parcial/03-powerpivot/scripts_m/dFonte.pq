// dFonte -- dimensão (cópia fiel da tabela dFonte da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dFonte", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Fonte", type text}, {"Fonte", type text}, {"Tipo", type text}, {"Dominio", type text}})
in
    Tipos
