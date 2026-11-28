"""
modelo.py -- definicao UNICA do modelo semantico do painel TechJobs (Etapa V).

Daqui saem, sem copia manual:
  * m/*.pq                    (codigo M de cada consulta)
  * dax/medidas_finais.dax    (todas as medidas, formato DEFINE MEASURE)
  * TechJobs_Dashboard.SemanticModel/model.bim (o modelo que o Power BI abre)
Assim o .dax e o modelo nunca divergem (exigencia da Secao 8.2 do guia).
"""
from __future__ import annotations

from dataclasses import dataclass, field

DSN = "techjobs"

# ----------------------------------------------------------------------------
# Tipos: (tipo M, dataType do modelo)
# ----------------------------------------------------------------------------
TIPOS = {
    "text": ("type text", "string"),
    "int": ("Int64.Type", "int64"),
    "dec": ("type number", "double"),
    "cur": ("Currency.Type", "decimal"),
    "date": ("type date", "dateTime"),
}

FMT_INT = "#,0"
FMT_DEC2 = "#,0.00"
FMT_DEC1 = "#,0.0"
FMT_PCT = "0.0%"
FMT_PP = "+0.0%;-0.0%;0.0%"
FMT_BRL = '"R$" #,0.00'
FMT_DATA = "dd/MM/yyyy"


@dataclass
class Col:
    nome: str
    tipo: str = "text"
    oculta: bool = False
    formato: str | None = None
    ordenar_por: str | None = None
    resumo: str = "none"            # none | sum ...
    categoria: str | None = None    # Latitude, Longitude, StateOrProvince, Years, Months ...
    chave: bool = False
    descricao: str | None = None


@dataclass
class Tabela:
    nome: str
    grupo: str
    descricao: str
    colunas: list[Col]
    hierarquias: list[tuple[str, list[str]]] = field(default_factory=list)
    tabela_datas: bool = False


TABELAS: list[Tabela] = [
    # ------------------------------ dimensoes ------------------------------
    Tabela("dim_fonte", "02_Dimensoes", "Portal de vagas (view dim_fonte da Etapa IV = dFonte da Etapa III).", [
        Col("cod_fonte", oculta=True), Col("fonte"), Col("tipo"), Col("dominio")]),
    Tabela("dim_empresa", "02_Dimensoes", "Empresa anunciante (view dim_empresa = dEmpresa).", [
        Col("cod_empresa", oculta=True), Col("empresa"),
        Col("anuncios_coletados", "int", oculta=True, formato=FMT_INT)]),
    Tabela("dim_area", "02_Dimensoes", "Area de atuacao em TI e sua familia (view dim_area = dArea).", [
        Col("cod_area", oculta=True), Col("area"), Col("familia")]),
    Tabela("dim_senioridade", "02_Dimensoes", "Nivel de senioridade, com a ordem de carreira (view dim_senioridade).", [
        Col("senioridade", ordenar_por="ordem"), Col("ordem", "int", oculta=True), Col("grupo")]),
    Tabela("dim_modalidade", "02_Dimensoes", "Presencial, Hibrido, Remoto ou Nao informado (view dim_modalidade).", [
        Col("modalidade"), Col("descricao")]),
    Tabela("dim_uf", "02_Dimensoes", "UF (mais BR, EX e ND) com as coordenadas da capital (view dim_uf).", [
        Col("uf", categoria="StateOrProvince"), Col("estado"), Col("regiao"),
        Col("latitude", "dec", categoria="Latitude", formato="0.00000"),
        Col("longitude", "dec", categoria="Longitude", formato="0.00000")]),
    Tabela("dim_tecnologia", "02_Dimensoes", "Tecnologia ou competencia pedida nos anuncios (view dim_tecnologia).", [
        Col("cod_tecnologia", oculta=True), Col("tecnologia"), Col("tipo")]),
    Tabela("dim_tempo", "02_Dimensoes",
           "Calendario de 01/07 a 31/10/2026 (view dim_tempo = dCalendario). Marcada como tabela de datas.", [
        Col("data", "date", formato=FMT_DATA, chave=True),
        Col("ano", "int", categoria="Years", formato="0"),
        Col("mes", "int", oculta=True, categoria="MonthOfYear", formato="0"),
        Col("nome_mes", ordenar_por="mes", categoria="Months"),
        Col("mes_abrev", ordenar_por="mes"),
        Col("ano_mes"),
        Col("mes_inicio", "date", oculta=True, formato=FMT_DATA),
        Col("trimestre", categoria="Quarters"),
        Col("semana_ano", "int", formato="0"),
        Col("dia_semana", "int", oculta=True, formato="0"),
        Col("nome_dia", ordenar_por="dia_semana", categoria="DayOfWeek"),
        Col("fim_de_semana"), Col("feriado")],
        hierarquias=[("Calendário", ["ano", "trimestre", "nome_mes", "data"])],
        tabela_datas=True),
    # -------------------------------- fatos --------------------------------
    Tabela("fato_vagas", "03_Fatos", "Grao: um anuncio de vaga (view fato_vagas = fVagas).", [
        Col("id_vaga", oculta=True), Col("data", "date", oculta=True, formato=FMT_DATA),
        Col("cod_fonte", oculta=True), Col("cod_empresa", oculta=True), Col("cod_area", oculta=True),
        Col("senioridade", oculta=True), Col("modalidade", oculta=True), Col("uf", oculta=True),
        Col("cidade"), Col("titulo"),
        Col("qtd_skills", "int", oculta=True, formato=FMT_INT),
        Col("chave_vaga", oculta=True), Col("repostagem")]),
    Tabela("fato_vaga_tecnologia", "03_Fatos",
           "Grao: uma tecnologia pedida em um anuncio (view fato_vaga_tecnologia = fVagaTecnologia).", [
        Col("id_vaga", oculta=True), Col("cod_tecnologia", oculta=True),
        Col("data", "date", oculta=True, formato=FMT_DATA), Col("cod_fonte", oculta=True),
        Col("cod_area", oculta=True), Col("senioridade", oculta=True),
        Col("modalidade", oculta=True), Col("uf", oculta=True)]),
    Tabela("fato_pesquisa", "03_Fatos",
           "Grao: um profissional que respondeu a pesquisa salarial (view fato_pesquisa = fPesquisa).", [
        Col("id_resposta", oculta=True), Col("ano_pesquisa", "int", formato="0"),
        Col("data_resposta", "date", oculta=True, formato=FMT_DATA), Col("uf", oculta=True),
        Col("cod_area", oculta=True), Col("cargo_pesquisa"), Col("senioridade", oculta=True),
        Col("modalidade", oculta=True), Col("faixa_salarial", ordenar_por="ordem_faixa"),
        Col("salario_estimado", "cur", oculta=True, formato=FMT_BRL),
        Col("ordem_faixa", "int", oculta=True), Col("usa_sql", "int", oculta=True),
        Col("usa_python", "int", oculta=True), Col("usa_r", "int", oculta=True)]),
    Tabela("fato_vaga_global", "03_Fatos",
           "Grao: uma vaga remota internacional (API Remotive; SIMULADO ate a etapa de APIs).", [
        Col("id_vaga_global", oculta=True), Col("fonte_api"),
        Col("data", "date", formato=FMT_DATA), Col("data_coleta", "date", oculta=True, formato=FMT_DATA),
        Col("titulo"), Col("empresa"), Col("categoria"), Col("tipo_contrato"),
        Col("local_candidato"), Col("qtd_skills", "int", oculta=True, formato=FMT_INT)]),
    Tabela("fato_vaga_global_tecnologia", "03_Fatos",
           "Grao: uma tecnologia pedida em uma vaga remota internacional.", [
        Col("id_vaga_global", oculta=True), Col("cod_tecnologia", oculta=True),
        Col("fonte_api", oculta=True), Col("data", "date", oculta=True, formato=FMT_DATA),
        Col("categoria", oculta=True)]),
]

EQUIVALENCIA = {   # nome na Etapa III (Power Pivot)
    "dim_fonte": "dFonte", "dim_empresa": "dEmpresa", "dim_area": "dArea",
    "dim_senioridade": "dSenioridade", "dim_modalidade": "dModalidade", "dim_uf": "dUF",
    "dim_tecnologia": "dTecnologia", "dim_tempo": "dCalendario", "fato_vagas": "fVagas",
    "fato_vaga_tecnologia": "fVagaTecnologia", "fato_pesquisa": "fPesquisa",
    "fato_vaga_global": "(novo: fator externo)", "fato_vaga_global_tecnologia": "(novo: fator externo)",
}

# ----------------------------------------------------------------------------
# Relacionamentos: muitos-para-um, direcao unica (lado N -> lado 1)
# ----------------------------------------------------------------------------
RELACIONAMENTOS = [
    # id, tabela N, coluna N, tabela 1, coluna 1, etapa III
    ("R1", "fato_vagas", "cod_fonte", "dim_fonte", "cod_fonte", "fVagas-dFonte"),
    ("R2", "fato_vagas", "cod_empresa", "dim_empresa", "cod_empresa", "fVagas-dEmpresa"),
    ("R3", "fato_vagas", "cod_area", "dim_area", "cod_area", "fVagas-dArea"),
    ("R4", "fato_vagas", "senioridade", "dim_senioridade", "senioridade", "fVagas-dSenioridade"),
    ("R5", "fato_vagas", "modalidade", "dim_modalidade", "modalidade", "fVagas-dModalidade"),
    ("R6", "fato_vagas", "uf", "dim_uf", "uf", "fVagas-dUF"),
    ("R7", "fato_vagas", "data", "dim_tempo", "data", "fVagas-dCalendario"),
    ("R8", "fato_vaga_tecnologia", "cod_tecnologia", "dim_tecnologia", "cod_tecnologia", "fVagaTecnologia-dTecnologia"),
    ("R9", "fato_vaga_tecnologia", "cod_fonte", "dim_fonte", "cod_fonte", "fVagaTecnologia-dFonte"),
    ("R10", "fato_vaga_tecnologia", "cod_area", "dim_area", "cod_area", "fVagaTecnologia-dArea"),
    ("R11", "fato_vaga_tecnologia", "senioridade", "dim_senioridade", "senioridade", "fVagaTecnologia-dSenioridade"),
    ("R12", "fato_vaga_tecnologia", "modalidade", "dim_modalidade", "modalidade", "fVagaTecnologia-dModalidade"),
    ("R13", "fato_vaga_tecnologia", "uf", "dim_uf", "uf", "fVagaTecnologia-dUF"),
    ("R14", "fato_vaga_tecnologia", "data", "dim_tempo", "data", "fVagaTecnologia-dCalendario"),
    ("R15", "fato_pesquisa", "cod_area", "dim_area", "cod_area", "fPesquisa-dArea"),
    ("R16", "fato_pesquisa", "senioridade", "dim_senioridade", "senioridade", "fPesquisa-dSenioridade"),
    ("R17", "fato_pesquisa", "modalidade", "dim_modalidade", "modalidade", "fPesquisa-dModalidade"),
    ("R18", "fato_pesquisa", "uf", "dim_uf", "uf", "fPesquisa-dUF"),
    ("R19", "fato_vaga_global_tecnologia", "cod_tecnologia", "dim_tecnologia", "cod_tecnologia", "(novo)"),
]

# ----------------------------------------------------------------------------
# Medidas: (pasta, nome, formula DAX, formato, descricao)
# As formulas das pastas 01-05 sao as da Etapa III com os nomes do banco.
# ----------------------------------------------------------------------------
M = []


def medida(pasta, nome, formula, formato=None, descricao=""):
    M.append((pasta, nome, formula.strip("\n"), formato, descricao))


P1, P2, P3, P4, P5, P6, P7, P8, P99 = ("01 Vagas", "02 Tempo", "03 Modalidade", "04 Tecnologias",
                                      "05 Pesquisa", "06 Global", "07 Mapa", "08 Rótulos",
                                      "99 Conferência")

# ---------------- 01 Vagas ----------------
medida(P1, "Anúncios", "COUNTROWS ( fato_vagas )", FMT_INT,
       "Anúncios de vaga aceitos (Etapa III: [Anúncios]).")
medida(P1, "Vagas Distintas", "DISTINCTCOUNT ( fato_vagas[chave_vaga] )", FMT_INT,
       "A mesma vaga publicada em datas/portais diferentes conta uma vez.")
medida(P1, "% Repostagem", """
DIVIDE ( CALCULATE ( [Anúncios], fato_vagas[repostagem] = "Sim" ), [Anúncios] )""", FMT_PCT)
medida(P1, "Empresas Anunciantes", "DISTINCTCOUNT ( fato_vagas[cod_empresa] )", FMT_INT)
medida(P1, "Média Mensal da Área", """
DIVIDE (
    CALCULATE ( [Anúncios], ALL ( dim_tempo ) ),
    CALCULATE ( DISTINCTCOUNT ( dim_tempo[ano_mes] ), ALL ( dim_tempo ) )
)""", FMT_DEC1, "Anúncios por mês no período inteiro (base da consulta C5).")
medida(P1, "% da Média Mensal", """
IF (
    NOT ISBLANK ( [Média Mensal da Área] ),
    DIVIDE ( [Anúncios] + 0, [Média Mensal da Área] )
)""", FMT_PCT, "Mês com oferta abaixo de 50% da média = exceção da C5 (meses sem anúncio aparecem como 0%).")
medida(P1, "Cor % da Média Mensal", """
VAR p = [% da Média Mensal]
RETURN
    SWITCH (
        TRUE (),
        ISBLANK ( p ), "#EDEDED",
        p < 0.5, "#E8A0A0",
        p < 1, "#F6D98B",
        "#A9D6A3"
    )""", None, "Fundo do mapa de calor: vermelho abaixo de 50% da média (C5), amarelo abaixo da média, verde acima.")

# ---------------- 02 Tempo ----------------
medida(P2, "Anúncios Mês Anterior", """
CALCULATE ( [Anúncios], DATEADD ( dim_tempo[data], -1, MONTH ) )""", FMT_INT)
medida(P2, "Cresc. MoM %", """
VAR Atual = [Anúncios]
VAR Anterior = [Anúncios Mês Anterior]
RETURN
    IF ( NOT ISBLANK ( Atual ), DIVIDE ( Atual - Anterior, Anterior ) )""", FMT_PP,
       "Use só com mês no eixo ou na dica (atenção da Seção 6.2 do guia).")
medida(P2, "Anúncios Acumulados no Ano", "TOTALYTD ( [Anúncios], dim_tempo[data] )", FMT_INT)

# ---------------- 03 Modalidade ----------------
medida(P3, "Anúncios Remotos", """
CALCULATE ( [Anúncios], dim_modalidade[modalidade] = "Remoto" )""", FMT_INT)
medida(P3, "Anúncios com Modalidade", """
CALCULATE ( [Anúncios], dim_modalidade[modalidade] <> "Não informado" )""", FMT_INT)
medida(P3, "% Remoto (Vagas)", "DIVIDE ( [Anúncios Remotos], [Anúncios com Modalidade] )", FMT_PCT,
       "Base: anúncios que informam a modalidade (Etapa III).")
medida(P3, "% Modalidade Informada", """
DIVIDE ( [Anúncios com Modalidade], CALCULATE ( [Anúncios], ALL ( dim_modalidade ) ) )""", FMT_PCT)
medida(P3, "% do Total de Modalidades", """
DIVIDE ( [Anúncios], CALCULATE ( [Anúncios], ALL ( dim_modalidade ) ) )""", FMT_PCT)

# ---------------- 04 Tecnologias ----------------
medida(P4, "Menções de Tecnologia", "COUNTROWS ( fato_vaga_tecnologia )", FMT_INT)
medida(P4, "Anúncios com Skills", "DISTINCTCOUNT ( fato_vaga_tecnologia[id_vaga] )", FMT_INT)
medida(P4, "% Vagas que Pedem", """
DIVIDE ( [Anúncios com Skills], CALCULATE ( [Anúncios com Skills], ALL ( dim_tecnologia ) ) )""", FMT_PCT,
       "Base: anúncios que listam pelo menos uma tecnologia (Etapa III; consulta C1).")
medida(P4, "Ranking Tecnologia", """
IF (
    ISINSCOPE ( dim_tecnologia[tecnologia] ),
    RANKX ( ALLSELECTED ( dim_tecnologia[tecnologia] ), [Menções de Tecnologia], , DESC, DENSE )
)""", FMT_INT, "DENSE: empates na mesma posição (a C1 desempata pelo código). Use com "
                "dim_tecnologia[tecnologia] no eixo, sem o código: o código no mesmo visual isola cada linha.")
medida(P4, "% Vagas que Pedem (Top 10)", """
VAR Posicao = [Ranking Tecnologia]
RETURN
    IF ( NOT ISBLANK ( Posicao ) && Posicao <= 10, [% Vagas que Pedem] )""", FMT_PCT,
       "Mostra só as 10 primeiras do ranking (substitui o filtro N superior; empate no 10º pode trazer 11).")
medida(P4, "Skills por Vaga", "DIVIDE ( [Menções de Tecnologia], [Anúncios com Skills] )", FMT_DEC2)
medida(P4, "% Vagas Pedem Python", """
CALCULATE ( [% Vagas que Pedem], dim_tecnologia[tecnologia] = "Python" )""", FMT_PCT)
medida(P4, "% Vagas Pedem SQL", """
CALCULATE ( [% Vagas que Pedem], dim_tecnologia[tecnologia] = "SQL" )""", FMT_PCT)
medida(P4, "Cor Família", """
SWITCH (
    SELECTEDVALUE ( dim_area[familia] ),
    "Desenvolvimento", "#2F6DB5",
    "Dados & IA", "#7B3FA0",
    "Infraestrutura & Cloud", "#2E8B8B",
    "Suporte & Hardware", "#C8962E",
    "Qualidade & Segurança", "#B5452B",
    "Sistemas & Negócio", "#6E8B3D",
    "Design", "#D46A9F",
    "#7F7F7F"
)""", None, "Uma cor fixa por família de área, em todas as páginas.")

# ---------------- 05 Pesquisa ----------------
medida(P5, "Respondentes", "COUNTROWS ( fato_pesquisa )", FMT_INT)
medida(P5, "Salário Médio (Pesquisa)", "AVERAGE ( fato_pesquisa[salario_estimado] )", FMT_BRL)
medida(P5, "Salário Mediano (Pesquisa)", "MEDIAN ( fato_pesquisa[salario_estimado] )", FMT_BRL)
medida(P5, "Salário Júnior (Pesquisa)", """
CALCULATE ( [Salário Médio (Pesquisa)], dim_senioridade[senioridade] = "Júnior" )""", FMT_BRL)
medida(P5, "Variação Salarial 2024-2025 %", """
VAR S25 = CALCULATE ( [Salário Médio (Pesquisa)], fato_pesquisa[ano_pesquisa] = 2025 )
VAR S24 = CALCULATE ( [Salário Médio (Pesquisa)], fato_pesquisa[ano_pesquisa] = 2024 )
RETURN
    DIVIDE ( S25 - S24, S24 )""", FMT_PP)
medida(P5, "% Remoto (Profissionais)", """
DIVIDE (
    CALCULATE ( [Respondentes], dim_modalidade[modalidade] = "Remoto" ),
    CALCULATE ( [Respondentes], dim_modalidade[modalidade] <> "Não informado" )
)""", FMT_PCT)
medida(P5, "Gap Remoto (p.p.)", """
VAR Prof = [% Remoto (Profissionais)]
VAR Vagas = [% Remoto (Vagas)]
RETURN
    IF ( NOT ISBLANK ( Prof ) && NOT ISBLANK ( Vagas ), Prof - Vagas )""", FMT_PP,
       "Positivo: os profissionais trabalham mais em remoto do que as vagas oferecem (consulta C6).")
medida(P5, "% Usa Python (Profissionais)", """
DIVIDE (
    CALCULATE ( [Respondentes], fato_pesquisa[usa_python] = 1 ),
    CALCULATE ( [Respondentes], NOT ISBLANK ( fato_pesquisa[usa_python] ) )
)""", FMT_PCT)
medida(P5, "% Usa SQL (Profissionais)", """
DIVIDE (
    CALCULATE ( [Respondentes], fato_pesquisa[usa_sql] = 1 ),
    CALCULATE ( [Respondentes], NOT ISBLANK ( fato_pesquisa[usa_sql] ) )
)""", FMT_PCT)

# ---------------- 06 Global (fator externo) ----------------
medida(P6, "Vagas Globais", "COUNTROWS ( fato_vaga_global )", FMT_INT,
       "Vagas remotas internacionais (API Remotive). Não respondem a filtros de mês/área/fonte.")
medida(P6, "Vagas Globais com Skills", "DISTINCTCOUNT ( fato_vaga_global_tecnologia[id_vaga_global] )", FMT_INT)
medida(P6, "Menções Globais", "COUNTROWS ( fato_vaga_global_tecnologia )", FMT_INT)
medida(P6, "% Vagas Globais que Pedem", """
DIVIDE (
    [Vagas Globais com Skills],
    CALCULATE ( [Vagas Globais com Skills], ALL ( dim_tecnologia ) )
)""", FMT_PCT, "Mesma regra de [% Vagas que Pedem], sobre as vagas globais (consulta C4).")
medida(P6, "% Vagas que Pedem (com Demanda Global)", """
IF ( NOT ISBLANK ( [Vagas Globais com Skills] ), [% Vagas que Pedem] + 0 )""", FMT_PCT,
       "% local só para as tecnologias que aparecem nas vagas globais (eixo da C4).")
medida(P6, "Gap Global (p.p.)", """
IF (
    NOT ISBLANK ( [% Vagas Globais que Pedem] ),
    [% Vagas Globais que Pedem] - ( [% Vagas que Pedem] + 0 )
)""", FMT_PP, "Positivo: a tecnologia pesa mais nas vagas globais do que na oferta local.")
medida(P6, "Status Dados Globais", """
VAR Simulados = CALCULATE ( COUNTROWS ( fato_vaga_global ), fato_vaga_global[fonte_api] = "SIMULADO" )
VAR Coleta = MAX ( fato_vaga_global[data_coleta] )
RETURN
    SWITCH (
        TRUE (),
        ISBLANK ( [Vagas Globais] ), "Sem vagas globais carregadas -- etapa de APIs pendente",
        Simulados > 0, "Vagas globais SIMULADAS -- etapa de APIs pendente (não tire conclusões)",
        "Vagas globais reais -- API Remotive, coleta de " & FORMAT ( Coleta, "dd/MM/yyyy" )
    )""", None, "Faixa de aviso da página Remoto & Global (lê fonte_api; some sozinha com dados reais).")

# ---------------- 07 Mapa ----------------
medida(P7, "Latitude UF", """
IF ( NOT ISBLANK ( [Anúncios] ), MIN ( dim_uf[latitude] ) )""", "0.00000",
       "Latitude da capital da UF (mapa esquemático; BR, EX e ND ficam fora).")
medida(P7, "Longitude UF", """
IF ( NOT ISBLANK ( [Anúncios] ), MIN ( dim_uf[longitude] ) )""", "0.00000")

# ---------------- 08 Rótulos ----------------
medida(P8, "Título Executiva", """
"Como está a oferta de vagas de TI? -- "
    & SELECTEDVALUE ( dim_area[area], "todas as áreas" )""")
medida(P8, "Período Selecionado", """
VAR Ini = CALCULATE ( MIN ( fato_vagas[data] ) )
VAR Fim = CALCULATE ( MAX ( fato_vagas[data] ) )
RETURN
    IF (
        ISBLANK ( Ini ),
        "Sem anúncios no período",
        "Anúncios publicados de " & FORMAT ( Ini, "dd/MM/yyyy" ) & " a " & FORMAT ( Fim, "dd/MM/yyyy" )
    )""")
medida(P8, "Título Detalhe Área", """
"Por que a área " & SELECTEDVALUE ( dim_area[area], "selecionada" ) & " está assim?" """)
medida(P8, "Título Dica Área", """
SELECTEDVALUE ( dim_area[area], "Várias áreas" )""")


# ---------------- 99 Conferência ----------------
def _conf_orfas(nome, fato, dim, col):
    medida(P99, nome, f"""
COUNTROWS ( FILTER ( {fato}, ISBLANK ( RELATED ( {dim}[{col}] ) ) ) ) + 0""", FMT_INT, "Deve ser 0.")


medida(P99, "Conf Linhas fato_vagas", "COUNTROWS ( fato_vagas )", FMT_INT, "K1: 9.564.")
medida(P99, "Conf Linhas fato_vaga_tecnologia", "COUNTROWS ( fato_vaga_tecnologia )", FMT_INT, "K1: 62.796.")
medida(P99, "Conf Linhas fato_pesquisa", "COUNTROWS ( fato_pesquisa )", FMT_INT, "K1: 8.087.")
medida(P99, "Conf Linhas fato_vaga_global", "COUNTROWS ( fato_vaga_global ) + 0", FMT_INT,
       "24 com o SIMULADO.")
_conf_orfas("Conf Vagas sem Fonte", "fato_vagas", "dim_fonte", "fonte")
_conf_orfas("Conf Vagas sem Empresa", "fato_vagas", "dim_empresa", "empresa")
_conf_orfas("Conf Vagas sem Área", "fato_vagas", "dim_area", "area")
_conf_orfas("Conf Vagas sem Senioridade", "fato_vagas", "dim_senioridade", "ordem")
_conf_orfas("Conf Vagas sem Modalidade", "fato_vagas", "dim_modalidade", "descricao")
_conf_orfas("Conf Vagas sem UF", "fato_vagas", "dim_uf", "regiao")
_conf_orfas("Conf Vagas sem Data", "fato_vagas", "dim_tempo", "mes")
_conf_orfas("Conf Ponte sem Tecnologia", "fato_vaga_tecnologia", "dim_tecnologia", "tecnologia")
_conf_orfas("Conf Ponte sem Data", "fato_vaga_tecnologia", "dim_tempo", "mes")
_conf_orfas("Conf Pesquisa sem Área", "fato_pesquisa", "dim_area", "area")
_conf_orfas("Conf Pesquisa sem Senioridade", "fato_pesquisa", "dim_senioridade", "ordem")
_conf_orfas("Conf Pesquisa sem Modalidade", "fato_pesquisa", "dim_modalidade", "descricao")
_conf_orfas("Conf Pesquisa sem UF", "fato_pesquisa", "dim_uf", "regiao")
_conf_orfas("Conf Global sem Tecnologia", "fato_vaga_global_tecnologia", "dim_tecnologia", "tecnologia")
medida(P99, "Conf PK Duplicada", """
( COUNTROWS ( dim_fonte ) - DISTINCTCOUNT ( dim_fonte[cod_fonte] ) )
    + ( COUNTROWS ( dim_empresa ) - DISTINCTCOUNT ( dim_empresa[cod_empresa] ) )
    + ( COUNTROWS ( dim_area ) - DISTINCTCOUNT ( dim_area[cod_area] ) )
    + ( COUNTROWS ( dim_senioridade ) - DISTINCTCOUNT ( dim_senioridade[senioridade] ) )
    + ( COUNTROWS ( dim_modalidade ) - DISTINCTCOUNT ( dim_modalidade[modalidade] ) )
    + ( COUNTROWS ( dim_uf ) - DISTINCTCOUNT ( dim_uf[uf] ) )
    + ( COUNTROWS ( dim_tecnologia ) - DISTINCTCOUNT ( dim_tecnologia[cod_tecnologia] ) )
    + ( COUNTROWS ( dim_tempo ) - DISTINCTCOUNT ( dim_tempo[data] ) )""", FMT_INT, "Deve ser 0.")
medida(P99, "Conf Dif Skills", """
SUM ( fato_vagas[qtd_skills] ) - [Menções de Tecnologia]""", FMT_INT,
       "Coluna da view (qtd_skills) x medida (linhas da ponte): deve ser 0.")

MEDIDAS = M

# consulta de teste no fim de medidas_finais.dax (= K5 da Etapa IV)
TESTE_RAPIDO = [
    ("Anuncios", "Anúncios"), ("Vagas Distintas", "Vagas Distintas"),
    ("Pct Remoto Vagas", "% Remoto (Vagas)"), ("Skills por Vaga", "Skills por Vaga"),
    ("Salario Medio", "Salário Médio (Pesquisa)"), ("Gap Remoto", "Gap Remoto (p.p.)"),
]


# ----------------------------------------------------------------------------
# Codigo M
# ----------------------------------------------------------------------------
def m_consulta(t: Tabela) -> str:
    cols = [c.nome for c in t.colunas]
    linhas_sel = []
    atual = ""
    for c in cols:
        prox = (atual + ", " if atual else "") + c
        if len(prox) > 70:
            linhas_sel.append(atual + ",")
            atual = c
        else:
            atual = prox
    linhas_sel.append(atual)
    sel = ("\n" + " " * 16).join(linhas_sel)
    tipos = ",\n        ".join(f'{{"{c.nome}", {TIPOS[c.tipo][0]}}}' for c in t.colunas)
    eq = EQUIVALENCIA[t.nome]
    return (
        f"// {t.nome} -- view {t.nome} da Etapa IV ({'= ' + eq + ' da Etapa III' if not eq.startswith('(') else eq[1:-1]})\n"
        f"// {t.descricao}\n"
        "let\n"
        "    Fonte = Odbc.Query(pConexaoODBC,\n"
        f'        "SELECT {sel}\n'
        f'         FROM {t.nome}"),\n'
        "    Tipos = Table.TransformColumnTypes(Fonte, {\n"
        f"        {tipos}}}, \"en-US\")\n"
        "in\n"
        "    Tipos"
    )


M_PARAMETRO = (
    "// pConexaoODBC -- unica linha do arquivo que diz ONDE estao os dados.\n"
    f'// Com DSN: "dsn={DSN}"\n'
    '// Sem DSN: "Driver={SQLite3 ODBC Driver};Database=C:\\caminho\\05-sql\\techjobs.db;"\n'
    f'"dsn={DSN}" meta [IsParameterQuery = true, Type = "Text", IsParameterQueryRequired = true]'
)


def m_teste() -> str:
    contagens = ",\n        ".join(f"(SELECT COUNT(*) FROM {t.nome}) AS {t.nome}" for t in TABELAS)
    return (
        "// tst_Conexao -- diagnostico da conexao (nao carregar no modelo)\n"
        "// Mostra a versao do SQLite e quantas linhas cada view devolve.\n"
        "let\n"
        "    Fonte = Odbc.Query(pConexaoODBC,\n"
        '        "SELECT sqlite_version() AS versao,\n'
        f'        {contagens}")\n'
        "in\n"
        "    Fonte"
    )


M_MEDIDAS = (
    "// _Medidas -- tabela vazia que so guarda as medidas DAX (Secao 4.5 do guia)\n"
    "let\n"
    "    Fonte = #table(type table [Coluna1 = text], {})\n"
    "in\n"
    "    Fonte"
)

GRUPOS = ["01_Parametros", "02_Dimensoes", "03_Fatos", "99_Diagnostico"]
