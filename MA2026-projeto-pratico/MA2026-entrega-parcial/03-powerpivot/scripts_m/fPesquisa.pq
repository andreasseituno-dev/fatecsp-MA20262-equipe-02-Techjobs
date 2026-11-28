// fPesquisa -- tabela fato (cópia fiel da tabela fPesquisa da Etapa 2, com tipos explícitos)
let
    Fonte = cad_Etapa2{[Item = "fPesquisa", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {{"ID_Resposta", type text}, {"Ano_Pesquisa", Int64.Type}, {"Data_Resposta", type date}, {"UF", type text}, {"Cod_Area", type text}, {"Cargo_Pesquisa", type text}, {"Senioridade", type text}, {"Modalidade", type text}, {"Faixa_Salarial", type text}, {"Salario_Estimado", Currency.Type}, {"Usa_SQL", Int64.Type}, {"Usa_Python", Int64.Type}, {"Usa_R", Int64.Type}, {"Arquivo_Origem", type text}, {"Linha_Origem", Int64.Type}})
in
    Tipos
