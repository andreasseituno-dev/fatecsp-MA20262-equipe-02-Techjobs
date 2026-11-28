"""
montar_banco.py -- monta o banco techjobs.db do zero e gera as evidencias (Etapa 4)

Faz, em ordem, o mesmo que o guia manda fazer no DB Browser for SQLite:
  1. techjobs_ddl.sql                (estrutura + staging)
  2. importa csv/*.csv nas stg_*     (Arquivo > Importar > Tabela de CSV)
  3. techjobs_diagnostico.sql        (D1..D6: a staging esta pronta?)
  4. techjobs_carga.sql              (numa transacao: tudo ou nada)
  5. techjobs_remotive_SIMULADO.sql  (dado externo de demonstracao; APIs descontinuadas)
  6. techjobs_views.sql              (camada em estrela para o Power BI)
  7. techjobs_consultas.sql          (C1..C6)
  8. techjobs_conferencia.sql        (K1..K5: tudo tem de dar diferenca 0)
  9. techjobs_teste_restricoes.sql   (T1..T12: tudo tem de FALHAR; sempre desfeito)
Grava evidencias/ (RESULTADOS.md, estrutura.md, plano_c5.txt e um CSV por consulta,
com os nomes do guia: c1_ranking.csv ... k5_kpis.csv) e termina com erro se alguma
conferencia nao fechar.

Uso (na pasta 05-sql):  python scripts/montar_banco.py
Opcoes: --banco caminho.db   --sem-simulado   (deixa vaga_global vazia)
Requer apenas a biblioteca padrao do Python 3.9+ (modulo sqlite3).
"""
from __future__ import annotations

import argparse
import csv
import re
import sqlite3
import sys
from datetime import datetime
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent          # .../05-sql
CSV_DIR = BASE / "csv"
EVID = BASE / "evidencias"

STAGING = {                       # tabela de staging -> arquivo CSV
    "stg_vagas": "fVagas.csv",
    "stg_vaga_tecnologia": "fVagaTecnologia.csv",
    "stg_pesquisa": "fPesquisa.csv",
    "stg_fonte": "dFonte.csv",
    "stg_empresa": "dEmpresa.csv",
    "stg_area": "dArea.csv",
    "stg_senioridade": "dSenioridade.csv",
    "stg_modalidade": "dModalidade.csv",
    "stg_uf": "dUF.csv",
    "stg_tecnologia": "dTecnologia.csv",
    "stg_uf_coord": "ref_uf_coordenadas.csv",
}

EVIDENCIA = {                     # codigo da consulta -> nome do CSV em evidencias/ (padrao do guia)
    "D1": "d1_linhas_staging", "D2": "d2_chaves_duplicadas", "D3": "d3_campos_vazios",
    "D4": "d4_datas", "D5": "d5_codigos_orfaos", "D6": "d6_dependencias",
    "C1": "c1_ranking", "C2": "c2_fonte_mes", "C3": "c3_salario_senioridade",
    "C4": "c4_local_global", "C5": "c5_abaixo_media", "C6": "c6_remoto_area",
    "K1": "k1_batimento", "K2": "k2_fk_check", "K3": "k3_orfas", "K4": "k4_batimento",
    "K5": "k5_kpis",
}

MARCADOR = re.compile(r"^--\s*([A-Z]\d+)\)\s*(.*)$", re.M)


def ler(nome: str) -> str:
    return (BASE / nome).read_text(encoding="utf-8")


def blocos(sql: str) -> list[tuple[str, str, str]]:
    """Divide um script em (codigo, titulo, comando) pelos marcadores '-- C1) ...'."""
    achados = list(MARCADOR.finditer(sql))
    saida = []
    for i, m in enumerate(achados):
        fim = achados[i + 1].start() if i + 1 < len(achados) else len(sql)
        corpo = sql[m.end():fim]
        # tira linhas de comentario e o ';' final -> um unico comando
        linhas = [l for l in corpo.splitlines() if not l.strip().startswith("--")]
        comando = "\n".join(linhas).strip().rstrip(";").strip()
        saida.append((m.group(1), m.group(2).strip(), comando))
    return saida


def importar_staging(con: sqlite3.Connection) -> dict[str, int]:
    contagem = {}
    for tabela, arquivo in STAGING.items():
        colunas = [r[1] for r in con.execute(f"PRAGMA table_info({tabela})")]
        with open(CSV_DIR / arquivo, encoding="utf-8-sig", newline="") as f:
            leitor = csv.reader(f, delimiter=";")
            cabecalho = [c.strip() for c in next(leitor)]
            if cabecalho != colunas:
                raise SystemExit(f"{arquivo}: colunas {cabecalho} diferem de {tabela} {colunas}")
            linhas = []
            for n, linha in enumerate(leitor, start=2):
                if not any(c.strip() for c in linha):
                    continue
                if len(linha) != len(colunas):
                    raise SystemExit(f"{arquivo} linha {n}: {len(linha)} campos, esperado {len(colunas)}")
                linhas.append(linha)
        marcas = ",".join("?" * len(colunas))
        con.executemany(f"INSERT INTO {tabela} VALUES ({marcas})", linhas)
        contagem[tabela] = len(linhas)
    con.commit()
    return contagem


def consultar(con, comando):
    cur = con.execute(comando)
    nomes = [d[0] for d in cur.description] if cur.description else []
    return nomes, cur.fetchall()


def fmt(v) -> str:
    if v is None:
        return ""
    if isinstance(v, float):
        return f"{v:.6f}".rstrip("0").rstrip(".") if v != int(v) or abs(v) < 1e15 else str(v)
    return str(v)


def tabela_md(nomes, linhas, limite=60) -> str:
    if not nomes:
        return "_(sem colunas)_\n"
    out = ["| " + " | ".join(nomes) + " |", "|" + "---|" * len(nomes)]
    for l in linhas[:limite]:
        out.append("| " + " | ".join(fmt(v).replace("|", "\\|") for v in l) + " |")
    if not linhas:
        out.append("| " + " | ".join(["_(nenhuma linha)_"] + [""] * (len(nomes) - 1)) + " |")
    if len(linhas) > limite:
        out.append(f"\n_... {len(linhas) - limite} linhas omitidas (ver CSV)._")
    return "\n".join(out) + "\n"


def salvar_csv(pasta: Path, codigo: str, nomes, linhas):
    pasta.mkdir(parents=True, exist_ok=True)
    with open(pasta / f"{EVIDENCIA.get(codigo, codigo.lower())}.csv", "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(nomes)
        for l in linhas:
            w.writerow([fmt(v).replace(".", ",") if isinstance(v, float) else fmt(v) for v in l])


def checar(codigo, nomes, linhas, falhas: list[str]):
    """Regras de aceite: D2..D6 e K3 -> ocorrencias 0; K1, K4, K5 -> diferenca 0; K2 vazio."""
    if codigo == "K2":
        if linhas:
            falhas.append(f"K2: {len(linhas)} violacoes de FK")
        return
    col = None
    if "ocorrencias" in nomes and (codigo in {"K3"} or (codigo.startswith("D") and codigo != "D1")):
        col = nomes.index("ocorrencias")
    elif "diferenca" in nomes and codigo in {"K1", "K4", "K5"}:
        col = nomes.index("diferenca")
    if col is None:
        return
    for l in linhas:
        v = l[col]
        if v is None or abs(float(v)) > 1e-9:
            falhas.append(f"{codigo}: '{l[0]}' = {v}")


def estrutura_md(con) -> str:
    out = ["# Estrutura do banco techjobs.db", "",
           f"Gerado por `scripts/montar_banco.py` em {datetime.now():%d/%m/%Y %H:%M}. "
           f"SQLite {sqlite3.sqlite_version}.", ""]
    tabelas = [r[0] for r in con.execute(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' "
        "AND name NOT LIKE 'stg_%' ORDER BY name")]
    out += ["## Tabelas", "", "| tabela | linhas | colunas | chave primaria | chaves estrangeiras |",
            "|---|---|---|---|---|"]
    for t in tabelas:
        cols = list(con.execute(f"PRAGMA table_info({t})"))
        pk = ", ".join(c[1] for c in sorted(cols, key=lambda c: c[5]) if c[5])
        fks = "; ".join(f"{r[3]} -> {r[2]}.{r[4]}" for r in con.execute(f"PRAGMA foreign_key_list({t})"))
        n = con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
        out.append(f"| {t} | {n} | {len(cols)} | {pk} | {fks or '-'} |")
    out += ["", "## Colunas", ""]
    for t in tabelas:
        out.append(f"### {t}")
        out.append("")
        out.append("| coluna | tipo | obrigatoria | PK |")
        out.append("|---|---|---|---|")
        for c in con.execute(f"PRAGMA table_info({t})"):
            out.append(f"| {c[1]} | {c[2]} | {'sim' if c[3] else 'nao'} | {'sim' if c[5] else ''} |")
        out.append("")
    out += ["## Views (camada analitica para o Power BI)", "",
            "| view | linhas | colunas |", "|---|---|---|"]
    for (v,) in con.execute("SELECT name FROM sqlite_master WHERE type='view' ORDER BY name"):
        cols = [c[1] for c in con.execute(f"PRAGMA table_info({v})")]
        n = con.execute(f"SELECT COUNT(*) FROM {v}").fetchone()[0]
        out.append(f"| {v} | {n} | {', '.join(cols)} |")
    out += ["", "## Indices", "", "| indice | tabela | colunas |", "|---|---|---|"]
    for nome, tab in con.execute("SELECT name, tbl_name FROM sqlite_master WHERE type='index' "
                                 "AND name NOT LIKE 'sqlite_%' ORDER BY tbl_name, name"):
        cols = ", ".join(r[2] for r in con.execute(f"PRAGMA index_info({nome})"))
        out.append(f"| {nome} | {tab} | {cols} |")
    return "\n".join(out) + "\n"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--banco", default=str(BASE / "techjobs.db"))
    ap.add_argument("--sem-simulado", action="store_true")
    args = ap.parse_args()

    banco = Path(args.banco)
    if banco.exists():
        banco.unlink()
    con = sqlite3.connect(banco)
    con.execute("PRAGMA foreign_keys = ON")
    falhas: list[str] = []
    relatorio = ["# Evidencias da Etapa 4 -- Banco de Dados & SQL", "",
                 f"Banco `{banco.name}` montado por `scripts/montar_banco.py` em "
                 f"{datetime.now():%d/%m/%Y %H:%M} (SQLite {sqlite3.sqlite_version}).", ""]

    print("1/9 DDL")
    con.executescript(ler("techjobs_ddl.sql"))

    print("2/9 importando CSVs na staging")
    cont = importar_staging(con)
    relatorio += ["## Importacao dos CSVs (staging)", "", "| tabela | arquivo | linhas |", "|---|---|---|"]
    relatorio += [f"| {t} | csv/{STAGING[t]} | {n} |" for t, n in cont.items()]
    relatorio.append("")

    secoes = []
    print("3/9 diagnostico")
    secoes.append(("Diagnostico da staging (antes da carga)", "techjobs_diagnostico.sql"))
    resultados = {}

    def rodar(titulo, arquivo):
        relatorio.extend([f"## {titulo}", "", f"Script: `{arquivo}`", ""])
        for codigo, desc, comando in blocos(ler(arquivo)):
            nomes, linhas = consultar(con, comando)
            resultados[codigo] = (nomes, linhas)
            salvar_csv(EVID, codigo, nomes, linhas)
            checar(codigo, nomes, linhas, falhas)
            relatorio.extend([f"### {codigo}) {desc}", "", tabela_md(nomes, linhas)])
            print(f"   {codigo}: {len(linhas)} linhas")

    rodar(*secoes[0])
    if falhas:
        raise SystemExit("Diagnostico da staging falhou:\n  " + "\n  ".join(falhas))

    print("4/9 carga (transacao unica)")
    con.executescript("BEGIN;\n" + ler("techjobs_carga.sql") + "\nCOMMIT;")
    con.execute("PRAGMA foreign_keys = ON")

    if not args.sem_simulado:
        print("5/9 dado externo SIMULADO")
        con.executescript("BEGIN;\n" + ler("techjobs_remotive_SIMULADO.sql") + "\nCOMMIT;")
        con.execute("PRAGMA foreign_keys = ON")

    print("6/9 views")
    con.executescript(ler("techjobs_views.sql"))

    print("7/9 consultas")
    rodar("Consultas de analise", "techjobs_consultas.sql")
    print("8/9 conferencia")
    rodar("Conferencia (o banco reproduz as Etapas 2 e 3?)", "techjobs_conferencia.sql")

    print("9/9 teste de restricoes")
    relatorio += ["## Teste das restricoes (cada comando deve ser RECUSADO)", "",
                  "Script: `techjobs_teste_restricoes.sql`. Cada comando roda num SAVEPOINT "
                  "que e sempre desfeito.", "", "| teste | resultado | mensagem do SQLite |",
                  "|---|---|---|"]
    con.isolation_level = None
    for codigo, desc, comando in blocos(ler("techjobs_teste_restricoes.sql")):
        con.execute("SAVEPOINT teste")
        try:
            cur = con.execute(comando)
            if cur.rowcount == 0:
                resultado, msg = "FALHA no teste", "nenhuma linha afetada"
            else:
                resultado, msg = "ACEITO (erro!)", f"{cur.rowcount} linha(s) gravada(s)"
            falhas.append(f"{codigo}: comando aceito ({desc})")
        except sqlite3.DatabaseError as e:
            resultado, msg = "recusado (ok)", str(e)
        finally:
            con.execute("ROLLBACK TO teste")
            con.execute("RELEASE teste")
        relatorio.append(f"| {codigo} {desc} | {resultado} | `{msg}` |")
        print(f"   {codigo}: {resultado} - {msg}")
    relatorio.append("")

    # Plano de execucao: prova do uso dos indices nas consultas mais pesadas
    planos = []
    for codigo in ("C5", "C1", "C4", "C6"):
        comando = next(c for k, _, c in blocos(ler("techjobs_consultas.sql")) if k == codigo)
        planos.append(f"== {codigo} ==")
        planos += [f"  {r[3]}" for r in con.execute("EXPLAIN QUERY PLAN " + comando)]
        planos.append("")
    EVID.mkdir(exist_ok=True)
    (EVID / "plano_c5.txt").write_text("\n".join(planos), encoding="utf-8")

    relatorio += ["## Resultado", ""]
    if falhas:
        relatorio += ["**REPROVADO** -- conferencias que nao fecharam:", ""] + [f"- {f}" for f in falhas]
    else:
        relatorio.append("**APROVADO** -- D2..D6 e K3 sem ocorrencias, K1/K4/K5 com diferenca 0, "
                         "K2 sem violacoes de FK e as 12 restricoes testadas recusaram o dado invalido.")
    (EVID / "RESULTADOS.md").write_text("\n".join(relatorio) + "\n", encoding="utf-8")
    (EVID / "estrutura.md").write_text(estrutura_md(con), encoding="utf-8")

    con.execute("VACUUM")
    con.close()
    print(f"\nBanco: {banco}  ({banco.stat().st_size / 1e6:.1f} MB)")
    print(f"Evidencias: {EVID}")
    if falhas:
        print("REPROVADO:\n  " + "\n  ".join(falhas))
        sys.exit(1)
    print("APROVADO: todas as conferencias fecharam.")


if __name__ == "__main__":
    main()
