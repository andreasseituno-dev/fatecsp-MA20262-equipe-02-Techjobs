// Conf_Colunas -- colunas-alvo AUSENTES em cada arquivo (deve ficar vazio: prova de que o D10 foi resolvido)
let
    Ler = (pasta as text, alvo as list, padroniza as function) =>
        let
            Arquivos = Table.SelectRows(Folder.Files(pasta), each Text.Lower([Extension]) = ".csv"),
            Faltando = Table.AddColumn(Arquivos, "Colunas_Alvo_Ausentes", each
                Text.Combine(List.Difference(alvo, Table.ColumnNames(padroniza(fnLerCsv([Content])))), ", "), type text)
        in
            Table.SelectColumns(Faltando, {"Name", "Colunas_Alvo_Ausentes"}),
    V = Ler(pPastaVagas, ColunasAlvoVagas, (t) => Table.TransformColumnNames(t, Text.Trim)),
    P = Ler(pPastaPesquisa, ColunasAlvoPesquisa, fnPadronizarPesquisa),
    Resultado = Table.Combine({V, P})
in
    Resultado
