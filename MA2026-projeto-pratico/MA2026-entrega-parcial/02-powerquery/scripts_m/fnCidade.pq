// fnCidade -- cidade da vaga (mesma regra da coluna Cidade da Etapa 1)
(local as nullable text, uf as text) as text =>
let
    L = fnLimparTexto(local),
    DoDePara = if L = null then null else Record.FieldOrDefault(rec_LocalCidade, Text.Upper(L), null)
in
    if uf = "ND" then "Não informada"
    else if DoDePara <> null then DoDePara
    else if Text.Contains(L, ",") then fnLimparTexto(Text.BeforeDelimiter(L, ","))
    else L
