"""
conferir_dax.py -- prova que as medidas DAX do painel reproduzem o SQL da Etapa IV.

1. Le o banco 05-sql/techjobs.db:
   * roda K4, K5 e C1-C6 (os mesmos scripts da Etapa IV) -> valores ESPERADOS;
   * exporta as 13 views para CSV (entrada do teste).
2. Executa scripts/executar_dax_excel.ps1: o Excel (Power Pivot, mesmo motor DAX
   do Power BI) carrega as views, recria relacionamentos e medidas a partir do
   model.bim e roda cada consulta de dax/validacao.dax.
3. Compara, celula a celula, o resultado DAX com o SQL e grava:
   evidencias/validacao_esperada.md    (o que o Power BI tem de mostrar)
   evidencias/validacao_resultados.md  (resultado obtido + diferencas)

Uso (na pasta 04-powerbi-dashboard):  python scripts/conferir_dax.py
       python scripts/conferir_dax.py --so-esperado   (sem Excel: so o arquivo esperado)
Requer Windows + Excel com Power Pivot para o passo 2.
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import sqlite3
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent.parent
SQL = RAIZ / "MA2026-entrega-parcial" / "05-sql"
BANCO = SQL / "techjobs.db"
EVID = BASE / "evidencias"
MARCADOR = re.compile(r"^--\s*([A-Z]\d+)\)\s*(.*)$", re.M)

# consulta DAX -> (consulta SQL, renomeacao de colunas SQL -> DAX, colunas comparadas)
PARES = {
    "V-K4": ("K4", {}, ["cod_fonte", "fonte", "anuncios", "vagas_distintas", "empresas",
                        "anuncios_com_skills", "mencoes"]),
    "V-C1": ("C1", {}, None),
    "V-TOP10": ("C1", {}, ["tecnologia", "pct_vagas_que_pedem"]),
    "V-C2": ("C2", {}, None),
    "V-C3": ("C3", {"respondentes": "n_respondentes"}, None),
    "V-C4": ("C4", {}, None),
    "V-C5": ("C5", {}, None),
    "V-C6": ("C6", {"respondentes": "n_respondentes"}, None),
}
K5_PARA_DAX = [  # ordem do K5 -> nome da coluna no ROW da V-K5
    "anuncios", "vagas_distintas", "empresas_anunciantes", "pct_repostagem", "anuncios_remotos",
    "anuncios_com_modalidade", "pct_remoto_vagas", "pct_modalidade_informada", "anuncios_com_skills",
    "mencoes_de_tecnologia", "skills_por_vaga", "pct_vagas_pedem_python", "pct_vagas_pedem_sql",
    "n_respondentes", "salario_medio", "salario_mediano", "salario_junior", "variacao_salarial",
    "pct_remoto_profissionais", "gap_remoto", "pct_usa_python", "pct_usa_sql",
]
VIEWS = ["dim_fonte", "dim_empresa", "dim_area", "dim_senioridade", "dim_modalidade", "dim_uf",
         "dim_tecnologia", "dim_tempo", "fato_vagas", "fato_vaga_tecnologia", "fato_pesquisa",
         "fato_vaga_global", "fato_vaga_global_tecnologia"]


def blocos(arquivo):
    sql = (SQL / arquivo).read_text(encoding="utf-8")
    achados = list(MARCADOR.finditer(sql))
    out = {}
    for i, m in enumerate(achados):
        fim = achados[i + 1].start() if i + 1 < len(achados) else len(sql)
        corpo = "\n".join(l for l in sql[m.end():fim].splitlines() if not l.strip().startswith("--"))
        out[m.group(1)] = (m.group(2).strip(), corpo.strip().rstrip(";"))
    return out


def esperado(con):
    consultas = {**blocos("techjobs_consultas.sql"), **blocos("techjobs_conferencia.sql")}
    res = {}
    for dax, (cod, ren, manter) in PARES.items():
        cur = con.execute(consultas[cod][1])
        nomes = [ren.get(d[0], d[0]) for d in cur.description]
        linhas = cur.fetchall()
        if cod == "K4":   # sem a linha REDE (total), que a V-K4 nao tem
            linhas = [l for l in linhas if l[0] != "REDE"]
        if manter:
            idx = [nomes.index(c) for c in manter]
            linhas = [tuple(l[i] for i in idx) for l in linhas]
            nomes = manter
        res[dax] = (cod, consultas[cod][0], nomes, linhas)
    k5 = con.execute(consultas["K5"][1]).fetchall()
    res["V-K5"] = ("K5", consultas["K5"][0], K5_PARA_DAX, [tuple(r[1] for r in k5)])
    conta = lambda t: con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
    conf = ["linhas_vagas", "linhas_ponte", "linhas_pesquisa", "linhas_global"]
    zeros = ["vagas_sem_fonte", "vagas_sem_empresa", "vagas_sem_area", "vagas_sem_senioridade",
             "vagas_sem_modalidade", "vagas_sem_uf", "vagas_sem_data", "ponte_sem_tecnologia",
             "ponte_sem_data", "pesquisa_sem_area", "pesquisa_sem_senioridade", "pesquisa_sem_modalidade",
             "pesquisa_sem_uf", "global_sem_tecnologia", "pk_duplicada", "dif_skills"]
    res["V-CONF"] = ("K1/K3", "Contagens de linhas e órfãs", conf + zeros,
                     [tuple([conta("fato_vagas"), conta("fato_vaga_tecnologia"), conta("fato_pesquisa"),
                             conta("fato_vaga_global")] + [0] * len(zeros))])
    return res


def exportar_views(con, pasta: Path):
    pasta.mkdir(parents=True, exist_ok=True)
    for v in VIEWS:
        cur = con.execute(f"SELECT * FROM {v}")
        with open(pasta / f"{v}.csv", "w", encoding="utf-8", newline="") as f:
            w = csv.writer(f)
            w.writerow([d[0] for d in cur.description])
            for l in cur:
                w.writerow(["" if x is None else x for x in l])


def ler_dax(arq: Path):
    with open(arq, encoding="utf-8-sig", newline="") as f:
        linhas = list(csv.reader(f, delimiter=";"))
    cab = [re.sub(r"^.*\[|\]$", "", c) for c in linhas[0]]
    return cab, linhas[1:]


def num(x):
    if x is None or x == "":
        return None
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


def igual(a, b):
    na, nb = num(a), num(b)
    if na is not None or nb is not None:
        if na is None or nb is None:
            return (na or 0) == 0 and (nb or 0) == 0 and False
        return abs(na - nb) <= 1e-6 * max(1.0, abs(na), abs(nb))
    return ("" if a is None else str(a)) == ("" if b is None else str(b))


def fmt(v):
    n = num(v)
    if n is None:
        return "" if v is None else str(v)
    if n == int(n) and abs(n) < 1e12:
        return str(int(n))
    return f"{n:.6f}".rstrip("0").rstrip(".")


def tabela_md(nomes, linhas, limite=40):
    out = ["| " + " | ".join(nomes) + " |", "|" + "---|" * len(nomes)]
    for l in linhas[:limite]:
        out.append("| " + " | ".join(fmt(v).replace("|", "\\|") for v in l) + " |")
    if len(linhas) > limite:
        out.append(f"\n_... mais {len(linhas) - limite} linhas._")
    return "\n".join(out) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--so-esperado", action="store_true")
    args = ap.parse_args()
    con = sqlite3.connect(BANCO)
    esp = esperado(con)
    EVID.mkdir(exist_ok=True)
    ordem = ["V-K4", "V-K5", "V-C1", "V-TOP10", "V-C2", "V-C3", "V-C4", "V-C5", "V-C6", "V-CONF"]

    md = ["# Valores esperados das consultas DAX (Etapa V)", "",
          f"Gerado por `scripts/conferir_dax.py` em {datetime.now():%d/%m/%Y %H:%M}, a partir de "
          "`05-sql/techjobs.db`, com as consultas SQL da Etapa IV. Cada bloco de `dax/validacao.dax`, executado "
          "na exibição [DAX] do Power BI depois de **Atualizar**, tem de devolver exatamente estas linhas.", ""]
    for k in ordem:
        cod, desc, nomes, linhas = esp[k]
        md += [f"## {k} (= {cod}) {desc}", "", tabela_md(nomes, linhas)]
    (EVID / "validacao_esperada.md").write_text("\n".join(md), encoding="utf-8")
    print("evidencias/validacao_esperada.md gravado")
    if args.so_esperado:
        return

    with tempfile.TemporaryDirectory(prefix="techjobs_dax_") as tmp:
        tmp = Path(tmp)
        exportar_views(con, tmp / "csv")
        print("views exportadas; abrindo o Excel (alguns minutos) ...")
        ps = subprocess.run(
            ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File",
             str(BASE / "scripts" / "executar_dax_excel.ps1"),
             "-Bim", str(BASE / "TechJobs_Dashboard.SemanticModel" / "model.bim"),
             "-Csv", str(tmp / "csv"), "-Dax", str(BASE / "dax" / "validacao.dax"),
             "-Saida", str(tmp / "dax")],
            capture_output=True, text=True, encoding="utf-8", errors="replace")
        log = ps.stdout + ps.stderr
        print(log)
        resultados = {}
        for k in ordem:
            arq = tmp / "dax" / f"{k}.csv"
            resultados[k] = ler_dax(arq) if arq.exists() else None
        medidas_total = []
        mt = tmp / "dax" / "medidas_total.csv"
        if mt.exists():
            with open(mt, encoding="utf-8-sig", newline="") as f:
                medidas_total = list(csv.reader(f, delimiter=";"))[1:]

    falhas = [l for l in log.splitlines() if l.startswith("FALHA")]
    md = ["# Resultado das consultas de validação DAX (Etapa V)", "",
          f"Executado por `scripts/conferir_dax.py` em {datetime.now():%d/%m/%Y %H:%M}.", "",
          "**Onde rodou:** motor DAX do **Power Pivot (Excel)**, o mesmo VertiPaq do Power BI. As 13 views foram "
          "carregadas de `techjobs.db`, e os 19 relacionamentos e as medidas foram lidos do `model.bim` do projeto. "
          "As consultas são as de `dax/validacao.dax`, sem alteração.",
          "",
          "Motor: " + (" ".join(l.split(":", 1)[1].strip() for l in log.splitlines() if l.startswith("motor:")) or "?")
          + " (Analysis Services 13.0 = Excel 2016/2019). Esse motor não tem SELECTEDVALUE nem ISINSCOPE, que o "
          "Power BI tem. Só neste teste, as medidas abaixo foram executadas com os equivalentes HASONEVALUE/VALUES; "
          "no modelo do painel elas ficam como no guia: "
          + (", ".join(l.split("[", 1)[1].rstrip("]") for l in log.splitlines() if l.startswith("ADAPTADA")) or "nenhuma")
          + ".", "",
          "Este teste não substitui a rodada no Power BI Desktop. Depois de abrir o `.pbip` e clicar em "
          "**Atualizar**, cole `dax/validacao.dax` na exibição [DAX] e confira com `validacao_esperada.md`.", ""]
    total_dif = 0
    resumo = ["| Consulta | SQL | Linhas DAX | Linhas SQL | Células diferentes |", "|---|---|---|---|---|"]
    detalhes = []
    for k in ordem:
        cod, desc, nomes, linhas = esp[k]
        r = resultados.get(k)
        if r is None:
            resumo.append(f"| {k} | {cod} | — | {len(linhas)} | consulta não executou |")
            total_dif += 1
            continue
        cab, dl = r
        difs = []
        if len(dl) != len(linhas):
            difs.append(f"número de linhas: DAX {len(dl)} x SQL {len(linhas)}")
        for i, (ld, ls) in enumerate(zip(dl, linhas)):
            for j, nome in enumerate(nomes):
                if nome not in cab:
                    difs.append(f"coluna {nome} ausente no resultado DAX")
                    continue
                vd = ld[cab.index(nome)]
                if not igual(vd, ls[j]) and not (ls[j] is None and vd == ""):
                    difs.append(f"linha {i + 1}, {nome}: DAX {fmt(vd)} x SQL {fmt(ls[j])}")
        total_dif += len(difs)
        resumo.append(f"| {k} | {cod} | {len(dl)} | {len(linhas)} | {len(difs)} |")
        detalhes += [f"## {k} (= {cod}) {desc}", ""]
        detalhes += ["Resultado DAX:", "", tabela_md(cab, dl)]
        if difs:
            detalhes += ["**Diferenças:**", ""] + [f"- {d}" for d in difs[:50]] + [""]
    md += ["## Resumo", ""] + resumo + [""]
    md.append(f"**{'APROVADO' if total_dif == 0 and not falhas else 'REPROVADO'}**: "
              f"{total_dif} célula(s) diferente(s), {len(falhas)} falha(s) de execução.")
    if falhas:
        md += [""] + [f"- {f}" for f in falhas]
    md += ["", *detalhes]
    if medidas_total:
        md += ["## Todas as medidas no total do modelo (CUBEVALUE)", "",
               "Prova de que cada uma das medidas calcula sem erro. As medidas que dependem de contexto, como "
               "[Ranking Tecnologia], ficam vazias no total.", "",
               "| Medida | Valor no total |", "|---|---|"]
        md += [f"| {n} | {fmt(v)} |" for n, v in medidas_total]
    (EVID / "validacao_resultados.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print(f"evidencias/validacao_resultados.md gravado -- {total_dif} diferenca(s), {len(falhas)} falha(s)")
    sys.exit(1 if total_dif or falhas else 0)


if __name__ == "__main__":
    main()
