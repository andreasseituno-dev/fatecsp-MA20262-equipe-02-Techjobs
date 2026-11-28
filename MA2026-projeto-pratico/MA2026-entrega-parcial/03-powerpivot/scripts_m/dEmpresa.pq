// dEmpresa -- dimensão (cópia fiel da tabela dEmpresa da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "dEmpresa", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"Cod_Empresa", type text}, {"Empresa", type text}, {"Chave_Empresa", type text}, {"Anuncios_Coletados", Int64.Type}})
in
    Tipos
