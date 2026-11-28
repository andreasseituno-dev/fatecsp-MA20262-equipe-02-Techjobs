"""
gerar_diagrama_er.py -- desenha docs/diagrama_er.png a partir do proprio banco.

Le tabelas, colunas, PKs e FKs de techjobs.db (PRAGMA table_info / foreign_key_list),
entao o diagrama nunca fica diferente do DDL.
Uso (na pasta 05-sql, depois de montar_banco.py):  python scripts/gerar_diagrama_er.py
Requer matplotlib.
"""
import sqlite3
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

BASE = Path(__file__).resolve().parent.parent
LINHA = 0.34          # altura de uma coluna no desenho
LARG = 3.6            # largura da caixa
TOPO = 0.55           # faixa do nome da tabela

# posicao (x, y do topo) de cada tabela e o grupo (cor)
LAYOUT = {
    "fonte":                  (0.0, 15.6, "dim"),
    "empresa":                (4.4, 15.6, "dim"),
    "calendario":             (8.8, 15.6, "dim"),
    "senioridade":            (13.2, 15.6, "dim"),
    "modalidade":             (17.6, 15.6, "dim"),
    "area":                   (0.0, 10.4, "dim"),
    "vaga":                   (5.6, 10.0, "fato"),
    "vaga_tecnologia":        (11.0, 9.0, "fato"),
    "tecnologia":             (15.4, 9.0, "dim"),
    "vaga_global_tecnologia": (19.8, 9.0, "ext"),
    "vaga_global":            (19.8, 6.6, "ext"),
    "uf":                     (0.0, 4.6, "dim"),
    "cargo_pesquisa":         (4.4, 2.6, "dim"),
    "pesquisa_resposta":      (8.8, 4.6, "fato"),
    "faixa_salarial":         (13.2, 2.6, "dim"),
}
CORES = {"dim": ("#E8F1FB", "#2F6DB5"), "fato": ("#FDEEDC", "#C76B12"), "ext": ("#EDEDED", "#6B6B6B")}


def ponto_na_borda(centro, alvo, caixa):
    """Ponto onde o segmento centro->alvo sai do retangulo da caixa."""
    x, y, w, h = caixa
    dx, dy = alvo[0] - centro[0], alvo[1] - centro[1]
    t = min(abs((w / 2) / dx) if dx else float("inf"), abs((h / 2) / dy) if dy else float("inf"))
    return centro[0] + dx * t, centro[1] + dy * t


def main():
    con = sqlite3.connect(BASE / "techjobs.db")
    caixas = {}
    fig, ax = plt.subplots(figsize=(24, 16), dpi=110)
    ax.set_xlim(-0.5, 24.0)
    ax.set_ylim(-0.6, 16.6)
    ax.axis("off")

    for tab, (x, y, grupo) in LAYOUT.items():
        cols = list(con.execute(f"PRAGMA table_info({tab})"))
        fks = {r[3] for r in con.execute(f"PRAGMA foreign_key_list({tab})")}
        altura = TOPO + LINHA * len(cols) + 0.1
        fundo, borda = CORES[grupo]
        ax.add_patch(FancyBboxPatch((x, y - altura), LARG, altura, boxstyle="round,pad=0.02",
                                    fc=fundo, ec=borda, lw=1.6, zorder=3))
        ax.add_patch(FancyBboxPatch((x, y - TOPO), LARG, TOPO, boxstyle="round,pad=0.02",
                                    fc=borda, ec=borda, lw=1.6, zorder=4))
        n = con.execute(f"SELECT COUNT(*) FROM {tab}").fetchone()[0]
        ax.text(x + 0.12, y - TOPO / 2, tab, color="white", weight="bold", va="center",
                fontsize=11, zorder=5)
        ax.text(x + LARG - 0.12, y - TOPO / 2, f"{n:,}".replace(",", "."), color="white",
                va="center", ha="right", fontsize=9, zorder=5)
        for i, c in enumerate(cols):
            yy = y - TOPO - LINHA * (i + 0.6)
            marca = ("PK " if c[5] else "") + ("FK" if c[1] in fks else "")
            ax.text(x + 0.12, yy, marca.strip(), fontsize=8, color=borda, weight="bold",
                    va="center", zorder=5)
            ax.text(x + 0.85, yy, c[1], fontsize=9, va="center", zorder=5,
                    weight="bold" if c[5] else "normal")
            ax.text(x + LARG - 0.12, yy, c[2].lower(), fontsize=7.5, color="#555555",
                    va="center", ha="right", zorder=5)
        caixas[tab] = (x, y - altura, LARG, altura)

    # relacionamentos: N (filha, com a FK) --- 1 (mae)
    for tab in LAYOUT:
        for r in con.execute(f"PRAGMA foreign_key_list({tab})"):
            mae = r[2]
            if mae not in caixas:
                continue
            x1, y1, w1, h1 = caixas[tab]
            x2, y2, w2, h2 = caixas[mae]
            c1 = (x1 + w1 / 2, y1 + h1 / 2)
            c2 = (x2 + w2 / 2, y2 + h2 / 2)
            p1 = ponto_na_borda(c1, c2, caixas[tab])
            p2 = ponto_na_borda(c2, c1, caixas[mae])
            ax.annotate("", xy=p2, xytext=p1, zorder=2,
                        arrowprops=dict(arrowstyle="-|>,head_length=0.6,head_width=0.3",
                                        color="#7A7A7A", lw=1.2, shrinkA=0, shrinkB=0))
            ax.plot(*p1, "o", color="#7A7A7A", ms=4, zorder=2)

    ax.text(-0.3, 16.35, "TechJobs Insight -- modelo relacional do banco techjobs.db (Etapa 4)",
            fontsize=16, weight="bold")
    ax.text(-0.3, -0.35,
            "Linha: sai da tabela filha (ponto = lado N, com a chave estrangeira) e a seta "
            "aponta para a tabela mae (lado 1).  "
            "Azul = cadastro/dimensao   Laranja = fato   Cinza = dado externo (API Remotive; "
            "dados SIMULADOS; etapa de APIs descontinuada).  Numero no titulo = linhas.",
            fontsize=10, color="#333333")
    saida = BASE / "docs" / "diagrama_er.png"
    saida.parent.mkdir(exist_ok=True)
    fig.savefig(saida, bbox_inches="tight", facecolor="white")
    print(saida)


if __name__ == "__main__":
    main()
