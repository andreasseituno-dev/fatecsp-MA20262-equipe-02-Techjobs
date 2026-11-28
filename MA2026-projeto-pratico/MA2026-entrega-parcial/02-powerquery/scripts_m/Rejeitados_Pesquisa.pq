// Rejeitados_Pesquisa -- respostas lidas que NÃO chegaram a fPesquisa, com o motivo
let
    Origem = stg_Pesquisa_Bruto,
    Mescla = Table.NestedJoin(Origem, {"Arquivo_Origem", "Linha_Origem"}, fPesquisa, {"Arquivo_Origem", "Linha_Origem"},
        "Aceita", JoinKind.LeftAnti),
    SoRejeitadas = Table.RemoveColumns(Mescla, {"Aceita"}),
    IdsAceitos = List.Buffer(fPesquisa[ID_Resposta]),
    Niveis = List.Buffer(cad_NivelPesquisa[Nivel_Pesquisa]),
    Cargos = List.Buffer(cad_CargoPesquisa[Cargo_Pesquisa]),
    Diagnostico = (r as record) as text =>
        if r[ID_Resposta] = null then "ID_Resposta vazio"
        else if List.Contains(IdsAceitos, r[ID_Resposta]) then "ID_Resposta repetido"
        else if r[Faixa_Salarial] = null then "Sem faixa salarial (não está trabalhando)"
        else if fnFaixaSalarial(r[Faixa_Salarial]) = null then "Faixa salarial inválida"
        else if r[Cargo_Gestor] = null and not List.Contains(Niveis, r[Nivel]) then "Nível não informado"
        else if r[Cargo_Gestor] = null and not List.Contains(Cargos, r[Cargo]) then "Cargo sem correspondência"
        else "ID_Resposta repetido",
    ComMotivo = Table.AddColumn(SoRejeitadas, "Motivo", each Diagnostico(_), type text),
    Selecionadas = Table.SelectColumns(ComMotivo, {"Arquivo_Origem", "Linha_Origem", "ID_Resposta", "Situacao_Trabalho",
        "Cargo", "Nivel", "Faixa_Salarial", "Motivo"})
in
    Selecionadas
