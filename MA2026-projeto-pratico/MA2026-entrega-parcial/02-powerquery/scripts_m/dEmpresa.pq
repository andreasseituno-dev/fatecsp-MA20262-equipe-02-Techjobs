// dEmpresa -- dimensão construída a partir dos dados: uma linha por empresa (nome sem diferença de caixa/espaços)
let
    Origem = stg_Vagas_Bruto,
    Nome = Table.AddColumn(Origem, "Empresa", each
        let e = fnLimparTexto([company]) in if e = null or e = "" then "Não informada" else e, type text),
    ComChave = Table.AddColumn(Nome, "Chave_Empresa", each Text.Upper([Empresa]), type text),
    // a grafia exibida é a da 1ª ocorrência (ordem dos arquivos/linhas)
    Agrupada = Table.Group(ComChave, {"Chave_Empresa"}, {{"Empresa", each [Empresa]{0}, type text},
        {"Anuncios_Coletados", each Table.RowCount(_), Int64.Type}}),
    Ordenada = Table.Sort(Agrupada, {{"Chave_Empresa", Order.Ascending}}),
    ComIndice = Table.AddIndexColumn(Ordenada, "Indice", 1, 1, Int64.Type),
    ComCodigo = Table.AddColumn(ComIndice, "Cod_Empresa", each "E" & Text.PadStart(Text.From([Indice]), 5, "0"), type text),
    Final = Table.SelectColumns(ComCodigo, {"Cod_Empresa", "Empresa", "Chave_Empresa", "Anuncios_Coletados"})
in
    Final
