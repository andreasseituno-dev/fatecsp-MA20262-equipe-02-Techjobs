# -*- coding: utf-8 -*-
"""
exportar_csv_etapa2.py -- Etapa 4 (Banco de Dados & SQL) -- TechJobs Insight

Gera, a partir das tabelas TRATADAS da Etapa 2 (TechJobs_02_PowerQuery.xlsx),
os arquivos CSV que serao importados nas tabelas de staging do banco
(Secao 2.4 do guia). Equivale ao procedimento manual do guia
("Colar Especial > Valores e formatos de numero" + "Salvar como CSV UTF-8"):

  * codificacao UTF-8 com BOM (como o Excel grava "CSV UTF-8");
  * separador ";" (Excel em portugues), virgula decimal (6,5);
  * datas no formato dd/mm/aaaa;
  * celulas vazias viram campo vazio.

Nenhum dado e digitado: tudo sai da pasta de trabalho da Etapa 2.

Uso (a partir da raiz do repositorio ou de qualquer pasta):
    python MA2026-entrega-parcial/05-sql/scripts/exportar_csv_etapa2.py
    python .../exportar_csv_etapa2.py --etapa2 caminho/TechJobs_02_PowerQuery.xlsx
"""
import argparse
import csv
import datetime as dt
import math
import os
import sys

try:
    import openpyxl
except ImportError:  # pragma: no cover
    sys.exit("Instale o openpyxl: python -m pip install openpyxl")

AQUI = os.path.dirname(os.path.abspath(__file__))
PASTA_SQL = os.path.dirname(AQUI)                       # .../05-sql
PASTA_CSV = os.path.join(PASTA_SQL, "csv")
ETAPA2_PADRAO = os.path.normpath(os.path.join(
    PASTA_SQL, "..", "02-powerquery", "TechJobs_02_PowerQuery.xlsx"))

# tabela da Etapa 2 (nome da tabela estruturada) -> arquivo CSV
TABELAS = [
    ("fVagas", "fVagas.csv"),
    ("fVagaTecnologia", "fVagaTecnologia.csv"),
    ("fPesquisa", "fPesquisa.csv"),
    ("dFonte", "dFonte.csv"),
    ("dEmpresa", "dEmpresa.csv"),
    ("dArea", "dArea.csv"),
    ("dSenioridade", "dSenioridade.csv"),
    ("dModalidade", "dModalidade.csv"),
    ("dUF", "dUF.csv"),
    ("dTecnologia", "dTecnologia.csv"),
]


def formatar(valor):
    """Escreve o valor como o Excel pt-BR mostraria na celula."""
    if valor is None:
        return ""
    if isinstance(valor, bool):
        return "VERDADEIRO" if valor else "FALSO"
    if isinstance(valor, dt.datetime):
        return valor.strftime("%d/%m/%Y")
    if isinstance(valor, dt.date):
        return valor.strftime("%d/%m/%Y")
    if isinstance(valor, int):
        return str(valor)
    if isinstance(valor, float):
        if math.isnan(valor):
            return ""
        if valor.is_integer():
            return str(int(valor))
        texto = repr(valor)                       # sem notacao cientifica para os dados do projeto
        return texto.replace(".", ",")
    return str(valor)


def localizar_tabela(wb, nome):
    for ws in wb.worksheets:
        if nome in ws.tables:
            return ws, ws.tables[nome].ref
    raise KeyError(f"Tabela '{nome}' nao encontrada em {wb}")


def exportar(caminho_etapa2, pasta_saida):
    if not os.path.exists(caminho_etapa2):
        sys.exit(f"Arquivo da Etapa 2 nao encontrado: {caminho_etapa2}")
    os.makedirs(pasta_saida, exist_ok=True)
    wb = openpyxl.load_workbook(caminho_etapa2, read_only=False, data_only=True)
    resumo = []
    for tabela, arquivo in TABELAS:
        ws, ref = localizar_tabela(wb, tabela)
        linhas = list(ws[ref])
        destino = os.path.join(pasta_saida, arquivo)
        with open(destino, "w", encoding="utf-8-sig", newline="") as f:
            w = csv.writer(f, delimiter=";", quotechar='"',
                           quoting=csv.QUOTE_MINIMAL, lineterminator="\r\n")
            for linha in linhas:
                w.writerow([formatar(c.value) for c in linha])
        resumo.append((arquivo, len(linhas) - 1, len(linhas[0])))
    return resumo


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--etapa2", default=ETAPA2_PADRAO,
                    help="caminho de TechJobs_02_PowerQuery.xlsx (salvo e fechado)")
    ap.add_argument("--saida", default=PASTA_CSV, help="pasta de saida dos CSVs")
    args = ap.parse_args()
    for arquivo, linhas, colunas in exportar(args.etapa2, args.saida):
        print(f"{arquivo:<22} {linhas:>7} linhas de dados  {colunas:>3} colunas")


if __name__ == "__main__":
    main()
