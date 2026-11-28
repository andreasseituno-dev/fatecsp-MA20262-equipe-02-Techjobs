"""
gerar_pbip.py -- gera o projeto Power BI (PBIP) do painel TechJobs e os arquivos de apoio.

Saidas (na pasta 04-powerbi-dashboard):
  TechJobs_Dashboard.pbip                  abre no Power BI Desktop (Arquivo > Abrir)
  TechJobs_Dashboard.SemanticModel/        modelo: consultas M, 19 relacionamentos, medidas
  TechJobs_Dashboard.Report/               relatorio: 6 paginas (formato PBIR)
  m/*.pq                                   codigo M de cada consulta
  dax/medidas_finais.dax                   todas as medidas (DEFINE MEASURE + teste rapido)
  tema/tema_techjobs.json                  tema do relatorio

Uso (na pasta 04-powerbi-dashboard):  python scripts/gerar_pbip.py
Depois:  python scripts/validar_pbip.py   (confere o JSON contra os schemas da Microsoft)
Requer apenas a biblioteca padrao do Python 3.9+.
"""
from __future__ import annotations

import json
import shutil
import uuid
from pathlib import Path

import modelo as mdl
import relatorio as rel

BASE = Path(__file__).resolve().parent.parent
NOME = "TechJobs_Dashboard"
SM = BASE / f"{NOME}.SemanticModel"
RP = BASE / f"{NOME}.Report"
NS = uuid.UUID("6f1c2a52-9d0e-4f3b-8a51-2c7d1e0b9a10")   # GUIDs estaveis entre geracoes


def guid(*partes) -> str:
    return str(uuid.uuid5(NS, "|".join(partes)))


def gravar(caminho: Path, conteudo, eh_json=True):
    caminho.parent.mkdir(parents=True, exist_ok=True)
    texto = json.dumps(conteudo, ensure_ascii=False, indent=2) + "\n" if eh_json else conteudo
    caminho.write_text(texto, encoding="utf-8", newline="\n")


def linhas(texto: str):
    return texto.split("\n")


# ----------------------------------------------------------------------------
# Tema
# ----------------------------------------------------------------------------
TEMA = {
    "name": "TechJobs Insight Fatec SP",
    "dataColors": ["#2F6DB5", "#C8962E", "#2E8B8B", "#7B3FA0", "#B5452B", "#6E8B3D",
                   "#D46A9F", "#7F7F7F"],
    "background": "#FFFFFF",
    "foreground": "#252423",
    "tableAccent": "#2F6DB5",
    "good": "#2E7D32",
    "neutral": "#F9A825",
    "bad": "#B20000",
    "maximum": "#2E7D32",
    "center": "#F9A825",
    "minimum": "#B20000",
    "textClasses": {
        "title": {"fontFace": "Segoe UI Semibold", "fontSize": 12, "color": "#B20000"},
        "header": {"fontFace": "Segoe UI Semibold", "fontSize": 11, "color": "#252423"},
        "label": {"fontFace": "Segoe UI", "fontSize": 10, "color": "#252423"},
        "callout": {"fontFace": "Segoe UI Semibold", "fontSize": 22, "color": "#252423"},
    },
    "visualStyles": {
        "page": {"*": {"background": [{"color": {"solid": {"color": "#F4F6F9"}}, "transparency": 0}]}},
        "*": {"*": {"background": [{"show": True, "color": {"solid": {"color": "#FFFFFF"}}, "transparency": 0}],
                    "border": [{"show": False}],
                    "dropShadow": [{"show": False}]}},
    },
}


# ----------------------------------------------------------------------------
# Modelo semantico (model.bim, TMSL)
# ----------------------------------------------------------------------------
def coluna_bim(t, c):
    d = {"name": c.nome, "dataType": mdl.TIPOS[c.tipo][1], "sourceColumn": c.nome,
         "lineageTag": guid("col", t.nome, c.nome), "summarizeBy": c.resumo}
    if c.formato:
        d["formatString"] = c.formato
    if c.oculta:
        d["isHidden"] = True
    if c.ordenar_por:
        d["sortByColumn"] = c.ordenar_por
    if c.categoria:
        d["dataCategory"] = c.categoria
    if c.chave:
        d["isKey"] = True
    if c.descricao:
        d["description"] = c.descricao
    d["annotations"] = [{"name": "SummarizationSetBy", "value": "User"}]
    return d


def tabela_bim(t):
    d = {"name": t.nome, "description": t.descricao, "lineageTag": guid("tab", t.nome),
         "columns": [coluna_bim(t, c) for c in t.colunas],
         "partitions": [{"name": t.nome, "mode": "import", "queryGroup": t.grupo,
                         "source": {"type": "m", "expression": linhas(mdl.m_consulta(t))}}],
         "annotations": [{"name": "PBI_ResultType", "value": "Table"},
                         {"name": "PBI_NavigationStepName", "value": "Navegação"}]}
    if t.tabela_datas:
        d["dataCategory"] = "Time"
    if t.hierarquias:
        d["hierarchies"] = [{"name": nome, "lineageTag": guid("hier", t.nome, nome),
                             "levels": [{"name": n, "ordinal": i, "column": n,
                                         "lineageTag": guid("lvl", t.nome, nome, n)}
                                        for i, n in enumerate(niveis)]}
                            for nome, niveis in t.hierarquias]
    return d


def tabela_medidas_bim():
    medidas = []
    for pasta, nome, formula, formato, descricao in mdl.MEDIDAS:
        m = {"name": nome, "expression": linhas(formula) if "\n" in formula else formula,
             "displayFolder": pasta, "lineageTag": guid("med", nome)}
        if formato:
            m["formatString"] = formato
        if descricao:
            m["description"] = descricao
        medidas.append(m)
    return {"name": "_Medidas", "description": "Tabela só de medidas (Seção 4.5 do guia).",
            "lineageTag": guid("tab", "_Medidas"),
            "columns": [{"name": "Coluna1", "dataType": "string", "sourceColumn": "Coluna1",
                         "isHidden": True, "summarizeBy": "none",
                         "lineageTag": guid("col", "_Medidas", "Coluna1")}],
            "measures": medidas,
            "partitions": [{"name": "_Medidas", "mode": "import",
                            "source": {"type": "m", "expression": linhas(mdl.M_MEDIDAS)}}],
            "annotations": [{"name": "PBI_ResultType", "value": "Table"}]}


def model_bim():
    tabelas = [tabela_medidas_bim()] + [tabela_bim(t) for t in mdl.TABELAS]
    rels = [{"name": guid("rel", r[0]), "fromTable": r[1], "fromColumn": r[2],
             "toTable": r[3], "toColumn": r[4]} for r in mdl.RELACIONAMENTOS]
    ordem = ["pConexaoODBC", "tst_Conexao", "_Medidas"] + [t.nome for t in mdl.TABELAS]
    return {
        "name": NOME,
        "compatibilityLevel": 1567,
        "model": {
            "culture": "pt-BR",
            "dataAccessOptions": {"legacyRedirects": True, "returnErrorValuesAsNull": True},
            "defaultPowerBIDataSourceVersion": "powerBI_V3",
            "sourceQueryCulture": "pt-BR",
            "tables": tabelas,
            "relationships": rels,
            "expressions": [
                {"name": "pConexaoODBC", "kind": "m", "expression": linhas(mdl.M_PARAMETRO),
                 "queryGroup": "01_Parametros", "lineageTag": guid("expr", "pConexaoODBC"),
                 "annotations": [{"name": "PBI_ResultType", "value": "Text"},
                                 {"name": "PBI_NavigationStepName", "value": "Navegação"}]},
                {"name": "tst_Conexao", "kind": "m", "expression": linhas(mdl.m_teste()),
                 "queryGroup": "99_Diagnostico", "lineageTag": guid("expr", "tst_Conexao"),
                 "annotations": [{"name": "PBI_ResultType", "value": "Table"},
                                 {"name": "PBI_NavigationStepName", "value": "Navegação"}]},
            ],
            "queryGroups": [{"folder": g, "annotations": [{"name": "PBI_QueryGroupOrder", "value": str(i)}]}
                            for i, g in enumerate(mdl.GRUPOS)],
            "annotations": [
                {"name": "__PBI_TimeIntelligenceEnabled", "value": "0"},
                {"name": "PBI_QueryOrder", "value": json.dumps(ordem, ensure_ascii=False)},
                {"name": "PBI_ProTooling", "value": json.dumps(["DevMode"])},
            ],
        },
    }


# ----------------------------------------------------------------------------
# Arquivos de texto (m/, dax/)
# ----------------------------------------------------------------------------
def gravar_m():
    pasta = BASE / "m"
    if pasta.exists():
        shutil.rmtree(pasta)
    gravar(pasta / "pConexaoODBC.pq", mdl.M_PARAMETRO + "\n", False)
    gravar(pasta / "tst_Conexao.pq", mdl.m_teste() + "\n", False)
    gravar(pasta / "_Medidas.pq", mdl.M_MEDIDAS + "\n", False)
    for t in mdl.TABELAS:
        gravar(pasta / f"{t.nome}.pq", mdl.m_consulta(t) + "\n", False)


def gravar_dax():
    out = [
        "// =============================================================",
        "// medidas_finais.dax -- Etapa V (Power BI) -- TechJobs Insight",
        "// ILP590 -- Fatec Sao Paulo. Origem: medidas da Etapa III (Power Pivot),",
        "// com fVagas -> fato_vagas, fVagaTecnologia -> fato_vaga_tecnologia,",
        "// fPesquisa -> fato_pesquisa, dCalendario -> dim_tempo, d* -> dim_* (views da Etapa IV).",
        "// GERADO por scripts/gerar_pbip.py a partir de scripts/modelo.py: e exatamente",
        "// o que esta no modelo (TechJobs_Dashboard.SemanticModel). Cole na exibicao",
        "// [DAX] do Power BI: o EVALUATE no fim mostra os KPIs da rede (= K5 da Etapa IV).",
        "// =============================================================",
        "DEFINE",
    ]
    pasta_atual = None
    for pasta, nome, formula, formato, descricao in mdl.MEDIDAS:
        if pasta != pasta_atual:
            out.append(f"    // ---------- {pasta} ----------")
            pasta_atual = pasta
        corpo = formula.split("\n")
        if len(corpo) == 1:
            out.append(f"    MEASURE '_Medidas'[{nome}] = {corpo[0]}")
        else:
            out.append(f"    MEASURE '_Medidas'[{nome}] =")
            out += ["        " + l for l in corpo]
    out += ["", "// Teste rapido: KPIs da rede (devem bater com K5 da Etapa IV)", "EVALUATE", "ROW ("]
    itens = [f'    "{rot}", [{m}]' for rot, m in mdl.TESTE_RAPIDO]
    out.append(",\n".join(itens))
    out.append(")")
    gravar(BASE / "dax" / "medidas_finais.dax", "\n".join(out) + "\n", False)


# ----------------------------------------------------------------------------
# Projeto PBIP
# ----------------------------------------------------------------------------
def gravar_modelo():
    if SM.exists():
        shutil.rmtree(SM)
    gravar(SM / "definition.pbism", {
        "$schema": "https://developer.microsoft.com/json-schemas/fabric/item/semanticModel/definitionProperties/1.0.0/schema.json",
        "version": "4.2", "settings": {}})
    gravar(SM / "model.bim", model_bim())
    gravar(SM / ".platform", {
        "$schema": "https://developer.microsoft.com/json-schemas/fabric/gitIntegration/platformProperties/2.0.0/schema.json",
        "metadata": {"type": "SemanticModel", "displayName": NOME},
        "config": {"version": "2.0", "logicalId": guid("logical", "SemanticModel")}})


def gravar_relatorio():
    if RP.exists():
        shutil.rmtree(RP)
    gravar(RP / "definition.pbir", {
        "$schema": "https://developer.microsoft.com/json-schemas/fabric/item/report/definitionProperties/2.0.0/schema.json",
        "version": "4.0",
        "datasetReference": {"byPath": {"path": f"../{NOME}.SemanticModel"}}})
    gravar(RP / ".platform", {
        "$schema": "https://developer.microsoft.com/json-schemas/fabric/gitIntegration/platformProperties/2.0.0/schema.json",
        "metadata": {"type": "Report", "displayName": NOME},
        "config": {"version": "2.0", "logicalId": guid("logical", "Report")}})
    gravar(RP / "StaticResources" / "RegisteredResources" / "tema_techjobs.json", TEMA)

    d = RP / "definition"
    gravar(d / "version.json", {"$schema": rel.S_VERSION, "version": "2.0.0"})
    gravar(d / "report.json", {
        "$schema": rel.S_REPORT,
        "themeCollection": {"customTheme": {
            "name": "tema_techjobs.json",
            "reportVersionAtImport": {"visual": "2.4.0", "page": "2.0.0", "report": "3.0.0"},
            "type": "RegisteredResources"}},
        "resourcePackages": [{"name": "RegisteredResources", "type": "RegisteredResources",
                              "items": [{"name": "tema_techjobs.json", "path": "tema_techjobs.json",
                                         "type": "CustomTheme"}]}],
        "objects": {"section": [rel.props(verticalAlignment="Top")]},
    })
    gravar(d / "pages" / "pages.json", {"$schema": rel.S_PAGES,
                                         "pageOrder": [p.nome for p in rel.PAGINAS],
                                         "activePageName": rel.PAGINA_INICIAL})
    for p in rel.PAGINAS:
        gravar(d / "pages" / p.nome / "page.json", p.json())
        for z, v in enumerate(p.visuais):
            gravar(d / "pages" / p.nome / "visuals" / v.nome / "visual.json", v.json(z))


def gravar_pbip():
    gravar(BASE / f"{NOME}.pbip", {
        "$schema": "https://developer.microsoft.com/json-schemas/fabric/pbip/pbipProperties/1.0.0/schema.json",
        "version": "1.0",
        "artifacts": [{"report": {"path": f"{NOME}.Report"}}],
        "settings": {"enableAutoRecovery": True}})


TITULOS_PAPEL = {"Category": "Eixo/Categoria", "Y": "Valores (Y)", "X": "Eixo X", "Size": "Tamanho",
                 "Series": "Legenda", "Tooltips": "Dicas", "Values": "Valores", "Rows": "Linhas",
                 "Columns": "Colunas", "Group": "Categoria", "Details": "Detalhes"}
TIPO_VISUAL = {"multiRowCard": "Cartão de várias linhas", "card": "Cartão", "lineChart": "Gráfico de linhas",
               "clusteredBarChart": "Barras clusterizadas", "clusteredColumnChart": "Colunas clusterizadas",
               "scatterChart": "Dispersão", "pivotTable": "Matriz", "tableEx": "Tabela", "treemap": "Treemap",
               "slicer": "Segmentação", "pageNavigator": "Navegador de páginas", "actionButton": "Botão"}


def gravar_doc_modelo():
    import sqlite3
    banco = BASE.parent.parent / "MA2026-entrega-parcial" / "05-sql" / "techjobs.db"
    linhas_tab = {}
    if banco.exists():
        con = sqlite3.connect(banco)
        linhas_tab = {t.nome: con.execute(f"SELECT COUNT(*) FROM {t.nome}").fetchone()[0] for t in mdl.TABELAS}
    o = ["# Modelo do Power BI -- TechJobs Insight (Etapa V)", "",
         "> Gerado por `scripts/gerar_pbip.py` a partir de `scripts/modelo.py` e `scripts/relatorio.py` -- "
         "as mesmas definições que geram o `.pbip`. Não edite à mão: altere os scripts e gere de novo.", "",
         "![Diagrama do modelo](diagrama_modelo.png)", "",
         "## 1. Tabelas (uma consulta M por view da Etapa IV)", "",
         "| Tabela no Power BI | View da Etapa IV | Etapa III | Grupo | Linhas | Colunas visíveis | Colunas ocultas |",
         "|---|---|---|---|---:|---|---|"]
    for t in mdl.TABELAS:
        vis = ", ".join(c.nome for c in t.colunas if not c.oculta) or "--"
        oc = ", ".join(c.nome for c in t.colunas if c.oculta) or "--"
        o.append(f"| {t.nome} | {t.nome} | {mdl.EQUIVALENCIA[t.nome]} | {t.grupo} | "
                 f"{linhas_tab.get(t.nome, '?'):,} | {vis} | {oc} |".replace(",", "X").replace("X ", ", ")
                 .replace("X", "."))
    o += ["| _Medidas | -- (tabela vazia) | (medidas da Etapa III) | -- | 0 | -- | Coluna1 |", "",
          "Todas as consultas usam `Odbc.Query(pConexaoODBC, \"SELECT ...\")` com as colunas listadas e "
          "`Table.TransformColumnTypes(..., \"en-US\")` (ponto decimal e data ISO do SQLite). "
          "`pConexaoODBC` (= `\"dsn=techjobs\"`) e `tst_Conexao` não são carregadas no modelo.", "",
          "## 2. Relacionamentos (todos muitos-para-um, filtro em direção única, ativos)", "",
          "| Id | De (lado N) | Para (lado 1) | Etapa III |", "|---|---|---|---|"]
    for r in mdl.RELACIONAMENTOS:
        o.append(f"| {r[0]} | {r[1]}[{r[2]}] | {r[3]}[{r[4]}] | {r[5]} |")
    o += ["",
          "- R1–R18 são os 18 relacionamentos do modelo da Etapa III, com os nomes do banco. "
          "R19 é novo: liga a ponte das vagas globais (API Remotive) a `dim_tecnologia`, o que permite comparar a "
          "demanda local com a global por tecnologia.",
          "- `fato_vaga_global` não se liga a nenhuma dimensão. Ela é uma fotografia das vagas remotas "
          "internacionais: não responde a mês, área ou fonte, e as medidas da pasta 06 avisam isso na descrição.",
          "- Duas fatos nunca se ligam diretamente. `fato_pesquisa[data_resposta]` (2024–2025) não se liga a "
          "`dim_tempo` (jul–out/2026), pela mesma razão da Etapa IV.", "",
          "## 3. Tabela de datas, ordenação e categorias", "",
          "- `dim_tempo` marcada como tabela de datas (coluna `data`). Data/hora automática desligada "
          "(`__PBI_TimeIntelligenceEnabled = 0`).",
          "- Hierarquia **Calendário**: ano → trimestre → nome_mes → data.",
          "- Classificar por coluna: " + "; ".join(f"`{t.nome}[{c.nome}]` por `{c.ordenar_por}`"
                                                    for t in mdl.TABELAS for c in t.colunas if c.ordenar_por) + ".",
          "- Categorias de dados: " + "; ".join(f"`{t.nome}[{c.nome}]` = {c.categoria}"
                                                for t in mdl.TABELAS for c in t.colunas if c.categoria) + ".",
          "- Todas as colunas numéricas têm Resumo = Não resumir: todo número do painel vem de uma medida explícita.", "",
          "## 4. Medidas (`_Medidas`, por pasta de exibição)", "",
          "As fórmulas completas estão em [`../dax/medidas_finais.dax`](../dax/medidas_finais.dax).", "",
          "| Pasta | Medida | Formato | Observação |", "|---|---|---|---|"]
    for pasta, nome, formula, formato, descricao in mdl.MEDIDAS:
        o.append(f"| {pasta} | [{nome}] | `{formato or 'texto'}` | {descricao} |")
    o += ["", "## 5. Páginas e visuais", ""]
    for p in rel.PAGINAS:
        extra = {"Drillthrough": " -- detalhamento (drill-through) por `dim_area[area]`",
                 "Tooltip": " -- dica de ferramenta (320 × 240) por `dim_area[area]`"}.get(p.tipo, "")
        o += [f"### {p.titulo}{extra}{' (oculta)' if p.oculta else ''}", "",
              "| Visual | Tipo | Título / pergunta | Campos |", "|---|---|---|---|"]
        for v in p.visuais:
            campos = "; ".join(f"{TITULOS_PAPEL.get(pp, pp)}: " + ", ".join(
                (f"[{x['field']['Measure']['Property']}]" if "Measure" in x["field"]
                 else f"{x['field']['Column']['Expression']['SourceRef']['Entity']}[{x['field']['Column']['Property']}]")
                for x in lista) for pp, lista in v.papeis.items())
            titulo = v.titulo or (f"fx [{v.titulo_medida}]" if v.titulo_medida else "")
            if v.sync:
                titulo += f" (sincronizada: grupo {v.sync}{', oculta nesta página' if v.oculto else ''})"
            if v.link:
                titulo += f" (ação: {v.link})"
            if v.dica_pagina:
                titulo += " -- dica: Dica Área"
            o.append(f"| {v.nome} | {TIPO_VISUAL.get(v.tipo, v.tipo)} | {titulo} | {campos} |")
        if p.interacoes:
            o += ["", "Interações editadas: " + "; ".join(f"{s} → {t}: {k}" for s, t, k in p.interacoes) + "."]
        o.append("")
    gravar(BASE / "docs" / "modelo_powerbi.md", "\n".join(o), False)


def main():
    gravar_m()
    gravar_dax()
    gravar_doc_modelo()
    gravar(BASE / "tema" / "tema_techjobs.json", TEMA)
    gravar_modelo()
    gravar_relatorio()
    gravar_pbip()
    n_vis = sum(len(p.visuais) for p in rel.PAGINAS)
    print(f"{len(mdl.TABELAS) + 1} tabelas, {len(mdl.RELACIONAMENTOS)} relacionamentos, "
          f"{len(mdl.MEDIDAS)} medidas, {len(rel.PAGINAS)} paginas, {n_vis} visuais.")
    print(f"Projeto: {BASE / (NOME + '.pbip')}")


if __name__ == "__main__":
    main()
