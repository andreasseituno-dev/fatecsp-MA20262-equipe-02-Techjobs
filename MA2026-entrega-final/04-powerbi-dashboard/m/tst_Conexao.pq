// tst_Conexao -- diagnostico da conexao (nao carregar no modelo)
// Mostra a versao do SQLite e quantas linhas cada view devolve.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT sqlite_version() AS versao,
        (SELECT COUNT(*) FROM dim_fonte) AS dim_fonte,
        (SELECT COUNT(*) FROM dim_empresa) AS dim_empresa,
        (SELECT COUNT(*) FROM dim_area) AS dim_area,
        (SELECT COUNT(*) FROM dim_senioridade) AS dim_senioridade,
        (SELECT COUNT(*) FROM dim_modalidade) AS dim_modalidade,
        (SELECT COUNT(*) FROM dim_uf) AS dim_uf,
        (SELECT COUNT(*) FROM dim_tecnologia) AS dim_tecnologia,
        (SELECT COUNT(*) FROM dim_tempo) AS dim_tempo,
        (SELECT COUNT(*) FROM fato_vagas) AS fato_vagas,
        (SELECT COUNT(*) FROM fato_vaga_tecnologia) AS fato_vaga_tecnologia,
        (SELECT COUNT(*) FROM fato_pesquisa) AS fato_pesquisa,
        (SELECT COUNT(*) FROM fato_vaga_global) AS fato_vaga_global,
        (SELECT COUNT(*) FROM fato_vaga_global_tecnologia) AS fato_vaga_global_tecnologia")
in
    Fonte
