// fnFaixaSalarial -- "de R$ 8.001/mês a R$ 12.000/mês" -> 10000 (ponto médio); regra das faixas abertas:
// "Menos de R$ 1.000/mês" -> 750 ; "Acima de R$ 40.001/mês" -> 45000 ; faixa incoerente (fim < início) -> null
(faixa as nullable text) as nullable number =>
if faixa = null then null
else
    let
        T = Text.Lower(Text.Trim(faixa)),
        Partes = Text.SplitAny(Text.Remove(faixa, {"."}), " /"),
        Numeros = List.Transform(List.Select(Partes, each (try Number.From(_, "pt-BR") otherwise null) <> null),
            each Number.From(_, "pt-BR"))
    in
        if Text.StartsWith(T, "menos") then 750
        else if Text.StartsWith(T, "acima") then 45000
        else if List.Count(Numeros) = 2 and Numeros{1} > Numeros{0}
            then Number.Round((Numeros{0} + Numeros{1}) / 2, 0)
        else null
