// fVagaTecnologia -- tabela fato (cópia fiel da tabela fVagaTecnologia da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "fVagaTecnologia", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"ID_Vaga", type text}, {"Cod_Tecnologia", type text}, {"Data_Publicacao", type date}, {"Cod_Fonte", type text}, {"Cod_Area", type text}, {"Senioridade", type text}, {"Modalidade", type text}, {"UF", type text}})
in
    Tipos
