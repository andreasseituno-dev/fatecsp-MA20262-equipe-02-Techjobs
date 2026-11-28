// DeParaColunasPesquisa -- código da pergunta em cada edição -> nome-alvo (D10 real entre 2024 e 2025-2026)
let
    Tabela = #table(type table [Nome_Origem = text, Nome_Alvo = text], {
        {"0.a_token",                    "ID_Resposta"},
        {"0.d_data/hora_envio",          "Data_Envio"},
        {"1.i.1_uf_onde_mora",           "UF"},
        {"2.a_situação_de_trabalho",     "Situacao_Trabalho"},
        {"2.e_cargo_como_gestor",        "Cargo_Gestor"},
        {"2.f_cargo_atual",              "Cargo"},
        {"2.g_nivel",                    "Nivel"},
        {"2.h_faixa_salarial",           "Faixa_Salarial"},
        {"2.r_modelo_de_trabalho_atual", "Modelo_Trabalho"},   // edição 2024
        {"2.q_modelo_de_trabalho_atual", "Modelo_Trabalho"},   // edição 2025-2026
        {"4.d.1_SQL",                    "Usa_SQL"},           // edição 2024
        {"4.d.2_R",                      "Usa_R"},
        {"4.d.3_Python",                 "Usa_Python"},
        {"4.c.1_SQL",                    "Usa_SQL"},           // edição 2025-2026
        {"4.c.2_R",                      "Usa_R"},
        {"4.c.3_Python",                 "Usa_Python"}
    })
in
    Tabela
