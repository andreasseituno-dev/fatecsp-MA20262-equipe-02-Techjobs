// fVagas -- tabela fato (cópia fiel da tabela fVagas da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "fVagas", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"ID_Vaga", type text}, {"Data_Publicacao", type date}, {"Cod_Fonte", type text}, {"Cod_Empresa", type text}, {"Cod_Area", type text}, {"Senioridade", type text}, {"Modalidade", type text}, {"UF", type text}, {"Cidade", type text}, {"Titulo", type text}, {"Qtd_Skills", Int64.Type}, {"Chave_Vaga", type text}, {"Repostagem", type text}, {"Arquivo_Origem", type text}, {"Linha_Origem", Int64.Type}})
in
    Tipos
