// fVagas -- tabela fato: um anúncio de vaga por linha (período, códigos oficiais e rastreabilidade)
let
    Origem = stg_Vagas_Validas,
    FormatoFinal = Table.SelectColumns(Origem, {"ID_Vaga", "Data_Publicacao", "Cod_Fonte", "Cod_Empresa", "Cod_Area",
        "Senioridade", "Modalidade", "UF", "Cidade", "Titulo", "Qtd_Skills", "Chave_Vaga", "Repostagem",
        "Arquivo_Origem", "Linha_Origem"})
in
    FormatoFinal
