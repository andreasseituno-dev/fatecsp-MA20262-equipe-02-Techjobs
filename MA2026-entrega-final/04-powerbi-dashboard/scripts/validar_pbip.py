"""
validar_pbip.py -- confere o projeto PBIP sem abrir o Power BI.

1. Schemas: cada JSON do relatorio (.pbip, .pbir, .pbism, report, pages, visuais)
   e validado contra o schema oficial da Microsoft indicado no proprio "$schema"
   (baixado de github.com/microsoft/json-schemas e guardado em cache local).
2. Referencias cruzadas no model.bim: colunas de relacionamento, ordenacao e
   hierarquia existem; toda Tabela[coluna] e toda [Medida] citada no DAX existe.
3. Relatorio x modelo: todo campo usado em visual existe; dicas de ferramenta
   apontam para pagina do tipo Tooltip; no maximo 6 visuais de dados por pagina;
   todo titulo fixo termina em "?".
4. dax/medidas_finais.dax tem exatamente as medidas do modelo.

Uso (na pasta 04-powerbi-dashboard):  python scripts/validar_pbip.py
Requer: pip install jsonschema   (e internet na primeira execucao, para os schemas)
"""
from __future__ import annotations

import json
import os
import re
import sys
import tempfile
import urllib.request
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
NOME = "TechJobs_Dashboard"
CACHE = Path(tempfile.gettempdir()) / "techjobs_pbir_schemas"
MS = "https://developer.microsoft.com/json-schemas/"
GH = "https://raw.githubusercontent.com/microsoft/json-schemas/main/"
NAO_DADOS = {"slicer", "pageNavigator", "actionButton", "textbox", "shape", "image"}

erros: list[str] = []


def erro(msg):
    erros.append(msg)


# ----------------------------------------------------------------------------
# 1. Schemas
# ----------------------------------------------------------------------------
def baixar(uri: str):
    uri = uri.split("#")[0]
    CACHE.mkdir(exist_ok=True)
    arq = CACHE / uri.replace("https://", "").replace("/", "__")
    if not arq.exists():
        url = uri.replace(MS, GH) if uri.startswith(MS) else uri
        arq.write_bytes(urllib.request.urlopen(url, timeout=60).read())
    return json.loads(arq.read_text(encoding="utf-8-sig"))


def validar_schemas():
    try:
        import jsonschema
        from referencing import Registry, Resource
        from referencing.jsonschema import DRAFT7
    except ImportError:
        print("  (jsonschema nao instalado: etapa 1 pulada -- pip install jsonschema)")
        return 0
    registro = Registry(retrieve=lambda uri: Resource.from_contents(baixar(uri), default_specification=DRAFT7))
    arquivos = [BASE / f"{NOME}.pbip", BASE / f"{NOME}.Report" / "definition.pbir",
                BASE / f"{NOME}.SemanticModel" / "definition.pbism"]
    arquivos += sorted((BASE / f"{NOME}.Report" / "definition").rglob("*.json"))
    n = 0
    for arq in arquivos:
        doc = json.loads(arq.read_text(encoding="utf-8"))
        uri = doc.get("$schema")
        if not uri:
            erro(f"{arq.relative_to(BASE)}: sem $schema")
            continue
        schema = baixar(uri)
        cls = jsonschema.validators.validator_for(schema)
        for e in cls(schema, registry=registro).iter_errors(doc):
            caminho = "/".join(str(p) for p in e.absolute_path)
            erro(f"{arq.relative_to(BASE)} [{caminho}]: {e.message[:300]}")
        n += 1
    return n


# ----------------------------------------------------------------------------
# 2. Modelo
# ----------------------------------------------------------------------------
def carregar_modelo():
    bim = json.loads((BASE / f"{NOME}.SemanticModel" / "model.bim").read_text(encoding="utf-8"))
    tabelas = {t["name"]: t for t in bim["model"]["tables"]}
    colunas = {(t, c["name"]) for t, d in tabelas.items() for c in d.get("columns", [])}
    medidas = {m["name"]: m for d in tabelas.values() for m in d.get("measures", [])}
    return bim, tabelas, colunas, medidas


def texto(expr):
    return "\n".join(expr) if isinstance(expr, list) else expr


def validar_modelo(bim, tabelas, colunas, medidas):
    for r in bim["model"]["relationships"]:
        for t, c in ((r["fromTable"], r["fromColumn"]), (r["toTable"], r["toColumn"])):
            if (t, c) not in colunas:
                erro(f"relacionamento {r['name']}: {t}[{c}] nao existe")
    # lado 1 nao pode repetir dimensao/fato do mesmo par
    pares = [(r["fromTable"], r["toTable"]) for r in bim["model"]["relationships"]]
    if len(pares) != len(set(pares)):
        erro("dois relacionamentos entre o mesmo par de tabelas (um ficaria inativo)")
    for t, d in tabelas.items():
        nomes = {c["name"] for c in d.get("columns", [])}
        for c in d.get("columns", []):
            if c.get("sortByColumn") and c["sortByColumn"] not in nomes:
                erro(f"{t}[{c['name']}]: sortByColumn {c['sortByColumn']} nao existe")
        for h in d.get("hierarchies", []):
            for lv in h["levels"]:
                if lv["column"] not in nomes:
                    erro(f"hierarquia {t}.{h['name']}: coluna {lv['column']} nao existe")
    datas = [t for t, d in tabelas.items() if d.get("dataCategory") == "Time"]
    if datas != ["dim_tempo"]:
        erro(f"tabela de datas deveria ser so dim_tempo: {datas}")
    ref_col = re.compile(r"(?:'([^']+)'|\b([A-Za-z_][A-Za-z0-9_]*))\[([^\]]+)\]")
    ref_med = re.compile(r"(?<![\w'\]])\[([^\]]+)\]")
    for nome, m in medidas.items():
        dax = texto(m["expression"])
        sem_strings = re.sub(r'"[^"]*"', '""', dax)
        for t1, t2, c in ref_col.findall(sem_strings):
            t = t1 or t2
            if t not in tabelas:
                erro(f"[{nome}]: tabela {t} nao existe")
            elif (t, c) not in colunas and not (t == "_Medidas" and c in medidas):
                erro(f"[{nome}]: coluna {t}[{c}] nao existe")
        for c in ref_med.findall(re.sub(r"(?:'[^']+'|\b[A-Za-z_]\w*)\[[^\]]+\]", "", sem_strings)):
            if c not in medidas:
                erro(f"[{nome}]: medida [{c}] nao existe")
        if dax.count("(") != dax.count(")"):
            erro(f"[{nome}]: parenteses desbalanceados")
    # dependencias circulares entre medidas
    deps = {n: set(ref_med.findall(re.sub(r"(?:'[^']+'|\b[A-Za-z_]\w*)\[[^\]]+\]", "",
                                          re.sub(r'"[^"]*"', '""', texto(m["expression"])))))
            for n, m in medidas.items()}
    visit, pilha = set(), set()

    def dfs(n):
        if n in pilha:
            erro(f"dependencia circular envolvendo [{n}]")
            return
        if n in visit:
            return
        pilha.add(n)
        for d in deps.get(n, ()):
            if d in deps:
                dfs(d)
        pilha.discard(n)
        visit.add(n)

    for n in deps:
        dfs(n)
    return len(medidas)


# ----------------------------------------------------------------------------
# 3. Relatorio x modelo
# ----------------------------------------------------------------------------
def campos(obj):
    if isinstance(obj, dict):
        for k in ("Column", "Measure", "HierarchyLevel"):
            if k in obj and isinstance(obj[k], dict) and "Property" in obj[k]:
                yield k, obj[k]["Expression"]["SourceRef"]["Entity"], obj[k]["Property"]
        for v in obj.values():
            yield from campos(v)
    elif isinstance(obj, list):
        for v in obj:
            yield from campos(v)


def validar_relatorio(tabelas, colunas, medidas):
    d = BASE / f"{NOME}.Report" / "definition" / "pages"
    paginas = {p.parent.name: json.loads(p.read_text(encoding="utf-8")) for p in d.glob("*/page.json")}
    ordem = json.loads((d / "pages.json").read_text(encoding="utf-8"))["pageOrder"]
    if set(ordem) != set(paginas):
        erro(f"pages.json lista {ordem}, pastas {sorted(paginas)}")
    nomes_visuais = set()
    n_vis = 0
    for nome, pg in paginas.items():
        for k, t, p in campos(pg):
            if (k == "Measure" and p not in medidas) or (k == "Column" and (t, p) not in colunas):
                erro(f"pagina {nome}: campo {t}[{p}] nao existe no modelo")
        dados = 0
        visuais_pg = {}
        for vf in (d / nome / "visuals").glob("*/visual.json"):
            v = json.loads(vf.read_text(encoding="utf-8"))
            n_vis += 1
            if v["name"] in nomes_visuais:
                erro(f"nome de visual repetido: {v['name']}")
            nomes_visuais.add(v["name"])
            visuais_pg[v["name"]] = v
            tipo = v["visual"]["visualType"]
            if tipo not in NAO_DADOS and not v.get("isHidden"):
                dados += 1
            for k, t, p in campos(v):
                if k == "Measure" and (t != "_Medidas" or p not in medidas):
                    erro(f"{nome}/{v['name']}: medida {t}[{p}] nao existe")
                if k == "Column" and (t, p) not in colunas:
                    erro(f"{nome}/{v['name']}: coluna {t}[{p}] nao existe")
            vco = v["visual"].get("visualContainerObjects", {})
            for tt in vco.get("visualTooltip", []):
                sec = tt["properties"].get("section", {}).get("expr", {}).get("Literal", {}).get("Value", "")
                alvo = sec.strip("'")
                if alvo not in paginas or paginas[alvo].get("type") != "Tooltip":
                    erro(f"{v['name']}: dica de ferramenta aponta para {alvo}, que nao e pagina Tooltip")
            for tit in vco.get("title", []):
                lit = tit["properties"].get("text", {}).get("expr", {}).get("Literal", {}).get("Value")
                if lit and not lit.rstrip("'").rstrip().endswith("?") and pg.get("visibility") != "HiddenInViewMode":
                    erro(f"{v['name']}: titulo nao e pergunta: {lit}")
            x, y = v["position"]["x"], v["position"]["y"]
            if x + v["position"]["width"] > pg["width"] + 1 or y + v["position"]["height"] > pg["height"] + 1:
                erro(f"{v['name']}: sai da pagina {nome}")
        if dados > 6:
            erro(f"pagina {nome}: {dados} visuais de dados (maximo 6)")
        for it in pg.get("visualInteractions", []):
            for k in ("source", "target"):
                if it[k] not in visuais_pg:
                    erro(f"pagina {nome}: interacao com visual inexistente {it[k]}")
    return len(paginas), n_vis


# ----------------------------------------------------------------------------
# 4. medidas_finais.dax x modelo
# ----------------------------------------------------------------------------
def validar_dax(medidas):
    dax = (BASE / "dax" / "medidas_finais.dax").read_text(encoding="utf-8")
    no_arquivo = re.findall(r"MEASURE '_Medidas'\[([^\]]+)\]", dax)
    if sorted(no_arquivo) != sorted(medidas):
        faltam = set(medidas) - set(no_arquivo)
        sobram = set(no_arquivo) - set(medidas)
        erro(f"medidas_finais.dax diverge do modelo: faltam {faltam}, sobram {sobram}")
    for nome, m in medidas.items():
        corpo = texto(m["expression"])
        if all(l.strip() in dax for l in corpo.split("\n") if l.strip()) is False:
            erro(f"[{nome}]: formula no .dax diferente da do modelo")
    val = (BASE / "dax" / "validacao.dax").read_text(encoding="utf-8")
    for c in re.findall(r"(?<![\w'\]])\[([^\]]+)\]", re.sub(r'"[^"]*"', '""',
                        re.sub(r"(?:'[^']+'|\b[A-Za-z_]\w*)\[[^\]]+\]", "", val))):
        if c not in medidas and not c.islower():
            erro(f"validacao.dax: medida [{c}] nao existe")
    return len(no_arquivo)


def main():
    os.chdir(BASE)
    print("1/4 schemas oficiais do PBIR ...")
    n_json = validar_schemas()
    print(f"    {n_json} arquivos JSON conferidos")
    bim, tabelas, colunas, medidas = carregar_modelo()
    print("2/4 modelo (model.bim) ...")
    n_med = validar_modelo(bim, tabelas, colunas, medidas)
    print(f"    {len(tabelas)} tabelas, {len(bim['model']['relationships'])} relacionamentos, {n_med} medidas")
    print("3/4 relatorio x modelo ...")
    n_pg, n_vis = validar_relatorio(tabelas, colunas, medidas)
    print(f"    {n_pg} paginas, {n_vis} visuais")
    print("4/4 dax/medidas_finais.dax e dax/validacao.dax ...")
    n_dax = validar_dax(medidas)
    print(f"    {n_dax} medidas no arquivo .dax")
    if erros:
        print(f"\nREPROVADO: {len(erros)} problema(s)")
        for e in erros:
            print("  -", e)
        sys.exit(1)
    print("\nAPROVADO: nenhum problema encontrado.")


if __name__ == "__main__":
    main()
