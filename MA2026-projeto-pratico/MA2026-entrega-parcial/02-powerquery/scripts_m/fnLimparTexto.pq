// fnLimparTexto -- equivalente do ARRUMAR: pontas, espaços repetidos e espaço não separável (160)
(valor as any) as nullable text =>
    if valor = null then null
    else
        let
            Texto = Text.Replace(Text.From(valor), Character.FromNumber(160), " "),
            Palavras = List.Select(Text.Split(Text.Trim(Texto), " "), each _ <> "")
        in
            Text.Combine(Palavras, " ")
