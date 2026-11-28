// fnUF -- localização -> UF: 1) de-para de grafias especiais; 2) regra "Cidade, UF[ e Região]"; 3) "Não identificada"
(local as nullable text) as text =>
let
    L = fnLimparTexto(local),
    Resultado =
        if L = null or L = "" then "ND"
        else
            let
                DoDePara = Record.FieldOrDefault(rec_LocalUF, Text.Upper(L), null),
                Segmento = if Text.Contains(L, ",") then
                    fnLimparTexto(Text.Replace(Text.AfterDelimiter(L, ","), " e Região", "")) else "",
                PelaRegra = List.First(List.Select(lst_UF, each Text.Upper(_) = Text.Upper(Segmento)), "Não identificada")
            in
                if DoDePara <> null then DoDePara else PelaRegra
in
    Resultado
