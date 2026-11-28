// Conf_Motivos -- linhas rejeitadas por origem e motivo
let
    V = Table.AddColumn(Table.Group(Rejeitados, {"Motivo"}, {{"Linhas", each Table.RowCount(_), Int64.Type}}), "Origem", each "Vagas", type text),
    P = Table.AddColumn(Table.Group(Rejeitados_Pesquisa, {"Motivo"}, {{"Linhas", each Table.RowCount(_), Int64.Type}}), "Origem", each "Pesquisa", type text),
    Juntas = Table.Combine({V, P}),
    Ordenada = Table.Sort(Table.SelectColumns(Juntas, {"Origem", "Motivo", "Linhas"}),
        {{"Origem", Order.Descending}, {"Linhas", Order.Descending}, {"Motivo", Order.Ascending}})
in
    Ordenada
