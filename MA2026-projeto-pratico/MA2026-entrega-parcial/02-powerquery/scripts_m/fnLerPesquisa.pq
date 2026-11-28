// fnLerPesquisa -- lê UMA edição da pesquisa State of Data, padroniza e numera as respostas
(conteudo as binary) as table =>
let
    Tabela = fnLerCsv(conteudo),
    Padronizada = fnPadronizarPesquisa(Tabela),
    ComLinha = Table.AddIndexColumn(Padronizada, "Linha_Origem", 2, 1, Int64.Type)
in
    ComLinha
