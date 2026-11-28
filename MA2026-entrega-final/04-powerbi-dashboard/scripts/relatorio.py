"""
relatorio.py -- paginas e visuais do painel TechJobs (formato PBIR do Power BI).

Cada visual e descrito em Python (tipo, posicao, campos, titulo em forma de
pergunta) e convertido para o JSON oficial (visualContainer 2.4.0).
"""
from __future__ import annotations

SCHEMA = "https://developer.microsoft.com/json-schemas/fabric/item/report/definition"
S_VISUAL = f"{SCHEMA}/visualContainer/2.4.0/schema.json"
S_PAGE = f"{SCHEMA}/page/2.0.0/schema.json"
S_PAGES = f"{SCHEMA}/pagesMetadata/1.0.0/schema.json"
S_REPORT = f"{SCHEMA}/report/3.0.0/schema.json"
S_VERSION = f"{SCHEMA}/versionMetadata/1.0.0/schema.json"

LARGURA, ALTURA = 1280, 720
AZUL, AMBAR, TEAL, CINZA = "#2F6DB5", "#C8962E", "#2E8B8B", "#7F7F7F"


# ----------------------------------------------------------------------------
# Expressoes da consulta semantica
# ----------------------------------------------------------------------------
def col(tabela, coluna):
    return {"Column": {"Expression": {"SourceRef": {"Entity": tabela}}, "Property": coluna}}


def med(nome):
    return {"Measure": {"Expression": {"SourceRef": {"Entity": "_Medidas"}}, "Property": nome}}


def ref(campo):
    k = next(iter(campo))
    return f'{campo[k]["Expression"]["SourceRef"]["Entity"]}.{campo[k]["Property"]}'


def proj(campo, rotulo=None, ativo=None):
    k = next(iter(campo))
    d = {"field": campo, "queryRef": ref(campo), "nativeQueryRef": campo[k]["Property"]}
    if rotulo:
        d["displayName"] = rotulo
    if ativo is not None:
        d["active"] = ativo
    return d


def lit(v):
    if isinstance(v, bool):
        s = "true" if v else "false"
    elif isinstance(v, (int, float)):
        s = f"{v}D"
    else:
        s = "'" + str(v).replace("'", "''") + "'"
    return {"expr": {"Literal": {"Value": s}}}


def props(**kw):
    return {"properties": {k: (v if isinstance(v, dict) else lit(v)) for k, v in kw.items()}}


def cor_medida(nome):
    return {"solid": {"color": {"expr": med(nome)}}}


def cor_fixa(hexa):
    return {"solid": {"color": lit(hexa)}}


TODOS = {"data": [{"dataViewWildcard": {"matchingOption": 1}}]}


# ----------------------------------------------------------------------------
# Construtores de visuais
# ----------------------------------------------------------------------------
class V:
    """Um visual: nome unico, tipo, posicao (x, y, w, h) e papeis -> lista de projecoes."""

    def __init__(self, nome, tipo, pos, papeis=None, titulo=None, titulo_medida=None,
                 subtitulo_medida=None, objetos=None, dica_pagina=None, ordenar=None,
                 sync=None, oculto=False, link=None, sem_titulo=False):
        self.nome, self.tipo, self.pos = nome, tipo, pos
        self.papeis = papeis or {}
        self.titulo, self.titulo_medida, self.subtitulo_medida = titulo, titulo_medida, subtitulo_medida
        self.objetos = objetos or {}
        self.dica_pagina, self.ordenar, self.sync = dica_pagina, ordenar, sync
        self.oculto, self.link, self.sem_titulo = oculto, link, sem_titulo

    def campos(self):
        for lista in self.papeis.values():
            for p in lista:
                yield p["field"]

    def json(self, z):
        x, y, w, h = self.pos
        visual = {"visualType": self.tipo}
        if self.papeis:
            visual["query"] = {"queryState": {papel: {"projections": lista}
                                              for papel, lista in self.papeis.items()}}
            if self.ordenar:
                campo, direcao = self.ordenar
                visual["query"]["sortDefinition"] = {
                    "sort": [{"field": campo, "direction": direcao}], "isDefaultSort": False}
        if self.objetos:
            visual["objects"] = self.objetos
        vco = {}
        if self.titulo or self.titulo_medida:
            vco["title"] = [props(show=True, text=({"expr": med(self.titulo_medida)}
                                                   if self.titulo_medida else lit(self.titulo)))]
        elif self.sem_titulo:
            vco["title"] = [props(show=False)]
        if self.subtitulo_medida:
            vco["subTitle"] = [props(show=True, text={"expr": med(self.subtitulo_medida)})]
        if self.dica_pagina:
            vco["visualTooltip"] = [props(show=True, type="Canvas", section=self.dica_pagina)]
        if self.link:
            vco["visualLink"] = [props(show=True, type=self.link)]
        if vco:
            visual["visualContainerObjects"] = vco
        if self.sync:
            visual["syncGroup"] = {"groupName": self.sync, "fieldChanges": True, "filterChanges": True}
        visual["drillFilterOtherVisuals"] = True
        d = {"$schema": S_VISUAL, "name": self.nome,
             "position": {"x": x, "y": y, "z": z * 1000, "height": h, "width": w, "tabOrder": z * 1000},
             "visual": visual}
        if self.oculto:
            d["isHidden"] = True
        return d


def cartao(nome, pos, medidas, titulo=None, titulo_medida=None, subtitulo_medida=None, **kw):
    return V(nome, "multiRowCard", pos, {"Values": [proj(med(m)) for m in medidas]},
             titulo=titulo, titulo_medida=titulo_medida, subtitulo_medida=subtitulo_medida, **kw)


def segmentacao(nome, pos, campo, rotulo, sync=None, oculto=False, unica=False):
    return V(nome, "slicer", pos, {"Values": [proj(campo, rotulo)]}, sem_titulo=True,
             objetos={"data": [props(mode="Dropdown")],
                      "selection": [props(selectAllCheckboxEnabled=True, singleSelect=unica)],
                      "header": [props(show=True)]},
             sync=sync, oculto=oculto)


def navegador(nome, pos):
    return V(nome, "pageNavigator", pos, sem_titulo=True)


def botao(nome, pos, texto, acao, icone="blank"):
    return V(nome, "actionButton", pos, sem_titulo=True, link=acao, objetos={
        "icon": [{**props(shapeType=icone), "selector": {"id": "default"}}],
        "text": [{**props(show=bool(texto), text=texto or ""), "selector": {"id": "default"}}],
        "outline": [{**props(show=True), "selector": {"id": "default"}}],
    })


def cabecalho(prefixo, slicers):
    """Navegador + Limpar filtros + segmentacoes (nao contam como visuais de dados)."""
    return [navegador(f"{prefixo}_nav", (16, 8, 560, 40)),
            botao(f"{prefixo}_limpar", (1100, 8, 164, 40), "Limpar filtros", "ClearAllSlicers")] + slicers


def seg_mes(prefixo, pos):
    return segmentacao(f"{prefixo}_seg_mes", pos, col("dim_tempo", "nome_mes"), "Mês", sync="Mes")


def seg_fonte(prefixo, pos, oculto=False):
    return segmentacao(f"{prefixo}_seg_fonte", pos, col("dim_fonte", "fonte"), "Fonte",
                       sync="Fonte", oculto=oculto)


# ----------------------------------------------------------------------------
# Paginas
# ----------------------------------------------------------------------------
class Pagina:
    def __init__(self, nome, titulo, visuais, interacoes=(), tipo=None, oculta=False,
                 largura=LARGURA, altura=ALTURA, campo_ligacao=None):
        self.nome, self.titulo, self.visuais = nome, titulo, visuais
        self.interacoes, self.tipo, self.oculta = interacoes, tipo, oculta
        self.largura, self.altura, self.campo_ligacao = largura, altura, campo_ligacao

    def json(self):
        d = {"$schema": S_PAGE, "name": self.nome, "displayName": self.titulo,
             "displayOption": "FitToPage", "height": self.altura, "width": self.largura}
        if self.campo_ligacao is not None:
            filtro = f"{self.nome}_filtro"
            d["filterConfig"] = {"filters": [{
                "name": filtro, "field": self.campo_ligacao, "type": "Categorical",
                "howCreated": "Drillthrough"}]}
            d["pageBinding"] = {"name": f"{self.nome}_ligacao", "type": self.tipo,
                                "parameters": [{"name": f"{self.nome}_param", "boundFilter": filtro,
                                                "fieldExpr": self.campo_ligacao}]}
        if self.tipo:
            d["type"] = self.tipo
        if self.oculta:
            d["visibility"] = "HiddenInViewMode"
        if self.interacoes:
            d["visualInteractions"] = [{"source": s, "target": t, "type": k} for s, t, k in self.interacoes]
        return d


DICA = "dica_area"            # nome interno da pagina de dica de ferramenta
AREA = col("dim_area", "area")
FAMILIA = col("dim_area", "familia")
TEC = col("dim_tecnologia", "tecnologia")

# ---------------- Pagina 1 -- Visao Executiva ----------------
p1 = Pagina("p1_visao_executiva", "Visão Executiva", cabecalho("p1", [
    seg_mes("p1", (892, 56, 180, 60)),
    seg_fonte("p1", (1084, 56, 180, 60)),
]) + [
    cartao("p1_v1_kpis", (16, 56, 860, 112),
           ["Anúncios", "Vagas Distintas", "Empresas Anunciantes", "% Remoto (Vagas)", "Skills por Vaga"],
           titulo_medida="Título Executiva", subtitulo_medida="Período Selecionado"),
    V("p1_v2_linha", "lineChart", (16, 180, 620, 264),
      {"Category": [proj(col("dim_tempo", "nome_mes"), "Mês", ativo=True),
                    proj(col("dim_tempo", "data"), "Dia", ativo=False)],
       "Y": [proj(med("Anúncios"))],
       "Tooltips": [proj(med("Cresc. MoM %")), proj(med("Anúncios Mês Anterior"))]},
      titulo="Como a oferta de vagas evolui mês a mês?",
      objetos={"labels": [props(show=True)],
               "dataPoint": [props(fill=cor_fixa(AZUL))]}),
    V("p1_v3_areas", "clusteredBarChart", (648, 180, 616, 264),
      {"Category": [proj(AREA, "Área")], "Y": [proj(med("Anúncios"))],
       "Tooltips": [proj(med("% Remoto (Vagas)")), proj(med("Vagas Distintas"))]},
      titulo="Quais áreas de TI mais anunciam vagas?",
      ordenar=(med("Anúncios"), "Descending"), dica_pagina=DICA,
      objetos={"dataPoint": [{**props(fill=cor_medida("Cor Família")), "selector": TODOS}],
               "labels": [props(show=True)]}),
    V("p1_v4_mapa", "scatterChart", (16, 456, 420, 252),
      {"Category": [proj(col("dim_uf", "uf"), "UF")], "X": [proj(med("Longitude UF"))],
       "Y": [proj(med("Latitude UF"))], "Size": [proj(med("Anúncios"))],
       "Tooltips": [proj(med("% Remoto (Vagas)"))]},
      titulo="Em que estados estão as vagas (bolhas nas capitais)?",
      objetos={"categoryAxis": [props(show=False)], "valueAxis": [props(show=False)],
               "categoryLabels": [props(show=True)],
               "dataPoint": [props(fill=cor_fixa(AZUL))]}),
    V("p1_v5_calor", "pivotTable", (448, 456, 816, 252),
      {"Rows": [proj(AREA, "Área")], "Columns": [proj(col("dim_tempo", "nome_mes"), "Mês")],
       "Values": [proj(med("% da Média Mensal"), "% da média mensal")]},
      titulo="Em que meses cada área teve oferta abaixo da sua média?", dica_pagina=DICA,
      objetos={"values": [{**props(backColor=cor_medida("Cor % da Média Mensal")),
                           "selector": {**TODOS, "metadata": "_Medidas.% da Média Mensal"}}]}),
], interacoes=[
    ("p1_v3_areas", "p1_v2_linha", "DataFilter"),
    ("p1_v3_areas", "p1_v5_calor", "DataFilter"),
    ("p1_v3_areas", "p1_v1_kpis", "DataFilter"),
    ("p1_v3_areas", "p1_v4_mapa", "HighlightFilter"),
    ("p1_v5_calor", "p1_v2_linha", "NoFilter"),
])

# ---------------- Pagina 2 -- Tecnologias & Mix ----------------
p2 = Pagina("p2_tecnologias_mix", "Tecnologias & Mix", cabecalho("p2", [
    seg_mes("p2", (892, 56, 180, 60)),
    segmentacao("p2_seg_familia", (1084, 56, 180, 60), FAMILIA, "Família da área", sync="Familia"),
    seg_fonte("p2", (1084, 120, 180, 40), oculto=True),
]) + [
    cartao("p2_v5_kpis", (16, 56, 860, 112),
           ["% Vagas Pedem Python", "% Vagas Pedem SQL", "Skills por Vaga", "Anúncios com Skills"],
           titulo="Quanto as vagas pedem das linguagens-base do mercado?"),
    V("p2_v1_top10", "clusteredBarChart", (16, 180, 400, 528),
      {"Category": [proj(TEC, "Tecnologia")],
       "Y": [proj(med("% Vagas que Pedem (Top 10)"), "% das vagas que pedem")],
       "Tooltips": [proj(med("Menções de Tecnologia")), proj(med("Ranking Tecnologia"))]},
      titulo="Quais são as 10 tecnologias mais pedidas nos anúncios?",
      ordenar=(med("% Vagas que Pedem (Top 10)"), "Descending"),
      objetos={"labels": [props(show=True)], "dataPoint": [props(fill=cor_fixa(AZUL))]}),
    V("p2_v3_treemap", "treemap", (428, 180, 420, 264),
      {"Group": [proj(col("dim_tecnologia", "tipo"), "Categoria técnica")],
       "Details": [proj(TEC, "Tecnologia")],
       "Values": [proj(med("Menções de Tecnologia"))]},
      titulo="Qual o peso de cada categoria técnica nas menções?"),
    V("p2_v4_dispersao", "scatterChart", (860, 180, 404, 264),
      {"Category": [proj(AREA, "Área")], "Series": [proj(FAMILIA, "Família")],
       "X": [proj(med("Skills por Vaga"))], "Y": [proj(med("% Remoto (Vagas)"))],
       "Size": [proj(med("Anúncios"))]},
      titulo="Áreas que pedem mais tecnologias oferecem mais remoto?", dica_pagina=DICA),
    V("p2_v2_matriz", "pivotTable", (428, 456, 836, 252),
      {"Rows": [proj(col("dim_tecnologia", "tipo"), "Categoria técnica"), proj(TEC, "Tecnologia")],
       "Columns": [proj(FAMILIA, "Família da área")],
       "Values": [proj(med("% Vagas que Pedem"), "% das vagas")]},
      titulo="Como a demanda por categoria técnica muda entre as famílias de áreas?"),
], interacoes=[
    ("p2_v1_top10", "p2_v4_dispersao", "DataFilter"),
    ("p2_v3_treemap", "p2_v4_dispersao", "DataFilter"),
])

# ---------------- Pagina 3 -- Remoto & Global ----------------
p3 = Pagina("p3_remoto_global", "Remoto & Global", cabecalho("p3", [
    seg_mes("p3", (892, 56, 180, 60)),
    segmentacao("p3_seg_area", (1084, 56, 180, 60), AREA, "Área"),
    seg_fonte("p3", (1084, 120, 180, 40), oculto=True),
]) + [
    V("p3_v0_aviso", "card", (16, 56, 860, 44), {"Values": [proj(med("Status Dados Globais"), "Aviso")]},
      sem_titulo=True,
      objetos={"labels": [props(fontSize=12, color=cor_fixa("#7A4E00"))],
               "categoryLabels": [props(show=False)]}),
    cartao("p3_v4_kpis", (16, 104, 860, 76),
           ["% Remoto (Vagas)", "% Remoto (Profissionais)", "Gap Remoto (p.p.)", "Vagas Globais"],
           titulo="O trabalho remoto anunciado acompanha a realidade dos profissionais?"),
    V("p3_v1_remoto_area", "clusteredBarChart", (16, 192, 420, 516),
      {"Category": [proj(AREA, "Área")],
       "Y": [proj(med("% Remoto (Vagas)"), "% remoto nas vagas"),
             proj(med("% Remoto (Profissionais)"), "% remoto dos profissionais")],
       "Tooltips": [proj(med("Gap Remoto (p.p.)")), proj(med("Anúncios")), proj(med("Respondentes"))]},
      titulo="Em que áreas as vagas oferecem menos remoto do que os profissionais têm?",
      ordenar=(med("% Remoto (Vagas)"), "Descending"), dica_pagina=DICA,
      objetos={"dataPoint": [{**props(fill=cor_fixa(AZUL)), "selector": {"metadata": "_Medidas.% Remoto (Vagas)"}},
                             {**props(fill=cor_fixa(TEAL)),
                              "selector": {"metadata": "_Medidas.% Remoto (Profissionais)"}}]}),
    V("p3_v2_global", "clusteredBarChart", (448, 192, 420, 516),
      {"Category": [proj(TEC, "Tecnologia")],
       "Y": [proj(med("% Vagas que Pedem (com Demanda Global)"), "% nas vagas do Brasil"),
             proj(med("% Vagas Globais que Pedem"), "% nas vagas globais")],
       "Tooltips": [proj(med("Gap Global (p.p.)"))]},
      titulo="Que tecnologias pesam mais nas vagas remotas internacionais do que no Brasil?",
      ordenar=(med("% Vagas Globais que Pedem"), "Descending"),
      objetos={"dataPoint": [
          {**props(fill=cor_fixa(AZUL)), "selector": {"metadata": "_Medidas.% Vagas que Pedem (com Demanda Global)"}},
          {**props(fill=cor_fixa(AMBAR)), "selector": {"metadata": "_Medidas.% Vagas Globais que Pedem"}}]}),
    V("p3_v5_categorias", "clusteredBarChart", (880, 192, 384, 250),
      {"Category": [proj(col("fato_vaga_global", "categoria"), "Categoria")],
       "Y": [proj(med("Vagas Globais"))]},
      titulo="Que tipo de vaga remota internacional está aberta?",
      ordenar=(med("Vagas Globais"), "Descending"),
      objetos={"labels": [props(show=True)], "dataPoint": [props(fill=cor_fixa(AMBAR))]}),
    V("p3_v3_modalidade", "pivotTable", (880, 454, 384, 254),
      {"Rows": [proj(col("dim_modalidade", "modalidade"), "Modalidade")],
       "Values": [proj(med("Anúncios")), proj(med("% do Total de Modalidades"), "% dos anúncios"),
                  proj(med("Respondentes"))]},
      titulo="Como os anúncios e os profissionais se dividem por modalidade?"),
], interacoes=[
    # filtrar por modalidade tornaria o % remoto 0% ou 100%: sem efeito nesses visuais
    ("p3_v3_modalidade", "p3_v1_remoto_area", "NoFilter"),
    ("p3_v3_modalidade", "p3_v4_kpis", "NoFilter"),
    ("p3_v1_remoto_area", "p3_v2_global", "DataFilter"),
])

# ---------------- Detalhe da Area (drill-through) ----------------
p4 = Pagina("p4_detalhe_area", "Detalhe da Área", [
    botao("p4_voltar", (16, 8, 48, 40), "", "Back", icone="back"),
    cartao("p4_v1_kpis", (72, 8, 1192, 112),
           ["Anúncios", "Vagas Distintas", "Empresas Anunciantes", "% Remoto (Vagas)", "Skills por Vaga"],
           titulo_medida="Título Detalhe Área", subtitulo_medida="Período Selecionado"),
    V("p4_v2_top10", "clusteredBarChart", (16, 132, 620, 576),
      {"Category": [proj(TEC, "Tecnologia")],
       "Y": [proj(med("% Vagas que Pedem (Top 10)"), "% das vagas da área que pedem")]},
      titulo="Quais tecnologias esta área mais pede?",
      ordenar=(med("% Vagas que Pedem (Top 10)"), "Descending"),
      objetos={"labels": [props(show=True)], "dataPoint": [props(fill=cor_fixa(AZUL))]}),
    V("p4_v3_senioridade", "clusteredColumnChart", (648, 132, 616, 280),
      {"Category": [proj(col("dim_senioridade", "senioridade"), "Senioridade")],
       "Y": [proj(med("Anúncios"))], "Tooltips": [proj(med("Salário Médio (Pesquisa)"))]},
      titulo="Para que nível de carreira são as vagas desta área?",
      objetos={"labels": [props(show=True)], "dataPoint": [props(fill=cor_fixa(AZUL))]}),
    V("p4_v4_modalidade", "pivotTable", (648, 424, 616, 284),
      {"Rows": [proj(col("dim_modalidade", "modalidade"), "Modalidade")],
       "Values": [proj(med("Anúncios")), proj(med("% do Total de Modalidades"), "% dos anúncios")]},
      titulo="Como as vagas desta área se dividem por modalidade?"),
], tipo="Drillthrough", campo_ligacao=AREA)

# ---------------- Dica de ferramenta ----------------
p5 = Pagina(DICA, "Dica Área", [
    cartao("p5_v1_dica", (0, 0, 320, 240),
           ["Anúncios", "% Remoto (Vagas)", "Skills por Vaga", "Respondentes", "Salário Médio (Pesquisa)"],
           titulo_medida="Título Dica Área"),
], tipo="Tooltip", oculta=True, largura=320, altura=240, campo_ligacao=AREA)

# ---------------- Conferencia (oculta) ----------------
p6 = Pagina("p6_conferencia", "Conferência", [
    cartao("p6_v1_conf", (16, 16, 1248, 330),
           [m for m in (
               "Conf Linhas fato_vagas", "Conf Linhas fato_vaga_tecnologia", "Conf Linhas fato_pesquisa",
               "Conf Linhas fato_vaga_global", "Conf Vagas sem Fonte", "Conf Vagas sem Empresa",
               "Conf Vagas sem Área", "Conf Vagas sem Senioridade", "Conf Vagas sem Modalidade",
               "Conf Vagas sem UF", "Conf Vagas sem Data", "Conf Ponte sem Tecnologia",
               "Conf Ponte sem Data", "Conf Pesquisa sem Área", "Conf Pesquisa sem Senioridade",
               "Conf Pesquisa sem Modalidade", "Conf Pesquisa sem UF", "Conf Global sem Tecnologia",
               "Conf PK Duplicada", "Conf Dif Skills")],
           titulo="Todas as medidas Conf devem ser 0, exceto as contagens de linhas "
                  "(9.564 / 62.796 / 8.087 / 24). Compare a tabela com K4 de 05-sql/evidencias."),
    V("p6_v2_k4", "tableEx", (16, 358, 760, 350),
      {"Values": [proj(col("dim_fonte", "cod_fonte"), "cod_fonte"), proj(col("dim_fonte", "fonte"), "fonte"),
                  proj(med("Anúncios"), "anuncios"), proj(med("Vagas Distintas"), "vagas_distintas"),
                  proj(med("Empresas Anunciantes"), "empresas"),
                  proj(med("Anúncios com Skills"), "anuncios_com_skills"),
                  proj(med("Menções de Tecnologia"), "mencoes")]},
      titulo="Os anúncios por fonte batem com a K4 da Etapa IV?",
      objetos={"total": [props(totals=True)]}),
    cartao("p6_v3_k5", (788, 358, 476, 350),
           ["Anúncios", "Vagas Distintas", "% Repostagem", "Empresas Anunciantes", "% Remoto (Vagas)",
            "% Modalidade Informada", "Anúncios com Skills", "Menções de Tecnologia", "Skills por Vaga",
            "% Vagas Pedem Python", "% Vagas Pedem SQL", "Respondentes", "Salário Médio (Pesquisa)",
            "Salário Mediano (Pesquisa)", "Salário Júnior (Pesquisa)", "Variação Salarial 2024-2025 %",
            "% Remoto (Profissionais)", "Gap Remoto (p.p.)", "% Usa Python (Profissionais)",
            "% Usa SQL (Profissionais)"],
           titulo="Os KPIs batem com a K5 da Etapa IV (Gabarito da Etapa III)?"),
], oculta=True)

PAGINAS = [p1, p2, p3, p4, p5, p6]
PAGINA_INICIAL = p1.nome
