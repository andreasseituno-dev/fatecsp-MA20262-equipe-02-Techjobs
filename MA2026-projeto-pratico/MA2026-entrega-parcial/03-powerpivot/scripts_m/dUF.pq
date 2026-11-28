// dUF -- dimensão (cópia fiel da tabela dUF da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dUF", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"UF", type text}, {"Estado", type text}, {"Regiao", type text}})
in
    Tipos
