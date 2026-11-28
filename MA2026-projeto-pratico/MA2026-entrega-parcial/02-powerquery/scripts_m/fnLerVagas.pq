// fnLerVagas -- lê UM arquivo de coleta de vagas, mantém as colunas do dicionário e numera os registros
(conteudo as binary) as table =>
let
    Tabela = fnLerCsv(conteudo),
    CabecalhosLimpos = Table.TransformColumnNames(Tabela, Text.Trim),
    NoFormatoAlvo = Table.SelectColumns(CabecalhosLimpos, ColunasAlvoVagas, MissingField.UseNull),
    // Linha_Origem = nº do registro no arquivo (cabeçalho = 1); descrições com quebra de linha contam como 1 registro
    ComLinha = Table.AddIndexColumn(NoFormatoAlvo, "Linha_Origem", 2, 1, Int64.Type)
in
    ComLinha
