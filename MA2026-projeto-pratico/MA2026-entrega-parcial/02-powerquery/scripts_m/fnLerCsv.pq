// fnLerCsv -- lê um CSV UTF-8 separado por vírgula (aspas padrão), promove cabeçalhos e troca "" por null
(conteudo as binary) as table =>
let
    Csv = Csv.Document(conteudo, [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]),
    ComCabecalho = Table.PromoteHeaders(Csv, [PromoteAllScalars = true]),
    SemVazios = Table.ReplaceValue(ComCabecalho, "", null, Replacer.ReplaceValue, Table.ColumnNames(ComCabecalho))
in
    SemVazios
