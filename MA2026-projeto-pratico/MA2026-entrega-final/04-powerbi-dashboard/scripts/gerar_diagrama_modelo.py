"""
gerar_diagrama_modelo.py -- desenha docs/diagrama_modelo.png a partir do model.bim.

Mostra as tabelas do modelo do Power BI, as colunas usadas nos relacionamentos e
os 19 relacionamentos (seta da dimensao, lado 1, para a fato, lado N: o sentido
em que o filtro anda). Uso: python scripts/gerar_diagrama_modelo.py (requer matplotlib)
"""
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

BASE = Path(__file__).resolve().parent.parent
L, LINHA, TOPO = 3.5, 0.32, 0.5
POS = {   # x, y do topo
    "dim_empresa": (0.0, 14.2), "dim_fonte": (4.4, 14.2), "dim_tempo": (8.8, 14.2),
    "dim_tecnologia": (17.6, 14.2),
    "fato_vagas": (2.2, 10.0), "fato_vaga_tecnologia": (11.0, 10.0),
    "fato_vaga_global_tecnologia": (17.6, 10.0), "fato_vaga_global": (17.6, 6.6),
    "dim_area": (0.0, 5.2), "dim_senioridade": (4.4, 5.2), "dim_modalidade": (8.8, 5.2),
    "dim_uf": (13.2, 5.2), "fato_pesquisa": (6.6, 2.2), "_Medidas": (17.6, 2.2),
}
COR = {"dim": ("#E8F1FB", "#2F6DB5"), "fato": ("#FDEEDC", "#C76B12"),
       "ext": ("#EDEDED", "#6B6B6B"), "med": ("#F3F3F3", "#9E9E9E")}


def grupo(nome):
    if nome == "_Medidas":
        return "med"
    if "global" in nome:
        return "ext"
    return "fato" if nome.startswith("fato") else "dim"


def ponto_na_borda(c, alvo, caixa):
    x, y, w, h = caixa
    dx, dy = alvo[0] - c[0], alvo[1] - c[1]
    t = min(abs((w / 2) / dx) if dx else 1e9, abs((h / 2) / dy) if dy else 1e9)
    return c[0] + dx * t, c[1] + dy * t


def main():
    bim = json.loads((BASE / "TechJobs_Dashboard.SemanticModel" / "model.bim").read_text(encoding="utf-8"))
    tabelas = {t["name"]: t for t in bim["model"]["tables"]}
    rels = bim["model"]["relationships"]
    chaves = {}
    for r in rels:
        chaves.setdefault(r["fromTable"], []).append(r["fromColumn"])
        chaves.setdefault(r["toTable"], []).append(r["toColumn"])
    fig, ax = plt.subplots(figsize=(22, 15), dpi=110)
    ax.set_xlim(-0.4, 21.4)
    ax.set_ylim(-0.4, 15.3)
    ax.axis("off")
    caixas = {}
    for nome, (x, y) in POS.items():
        t = tabelas[nome]
        if nome == "_Medidas":
            linhas = [f"{len(t.get('measures', []))} medidas em 9 pastas", "(sem relacionamento)"]
        else:
            ks = list(dict.fromkeys(chaves.get(nome, [])))
            outras = len(t["columns"]) - len(ks)
            linhas = list(ks) + ([f"+ {outras} coluna{'s' if outras > 1 else ''}"] if outras > 0 else [])
            if t.get("dataCategory") == "Time":
                linhas.append("tabela de datas · hierarquia Calendário")
        h = TOPO + LINHA * len(linhas) + 0.15
        fundo, borda = COR[grupo(nome)]
        ax.add_patch(FancyBboxPatch((x, y - h), L, h, boxstyle="round,pad=0.02", fc=fundo, ec=borda, lw=1.6, zorder=3))
        ax.add_patch(FancyBboxPatch((x, y - TOPO), L, TOPO, boxstyle="round,pad=0.02", fc=borda, ec=borda, lw=1.6, zorder=4))
        ax.text(x + 0.12, y - TOPO / 2, nome, color="white", weight="bold", va="center", fontsize=11, zorder=5)
        for i, s in enumerate(linhas):
            ax.text(x + 0.15, y - TOPO - LINHA * (i + 0.65), s, fontsize=9, va="center", zorder=5,
                    style="italic" if s.startswith(("+", "tabela", "(")) else "normal")
        caixas[nome] = (x, y - h, L, h)
    for i, r in enumerate(rels, start=1):
        f, d = caixas[r["fromTable"]], caixas[r["toTable"]]
        cf = (f[0] + f[2] / 2, f[1] + f[3] / 2)
        cd = (d[0] + d[2] / 2, d[1] + d[3] / 2)
        pf, pd = ponto_na_borda(cf, cd, f), ponto_na_borda(cd, cf, d)
        ax.annotate("", xy=pf, xytext=pd, zorder=2,
                    arrowprops=dict(arrowstyle="-|>,head_length=0.6,head_width=0.3", color="#8A8A8A", lw=1.1))
        mx, my = pd[0] + (pf[0] - pd[0]) * 0.5, pd[1] + (pf[1] - pd[1]) * 0.5
        ax.text(mx, my, f"R{i}", fontsize=7.5, color="#555555", ha="center", va="center", zorder=6,
                bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none"))
    ax.text(-0.3, 15.05, "TechJobs Insight -- modelo do Power BI (Etapa V): 13 tabelas das views + _Medidas, "
            "19 relacionamentos N:1 com filtro em direção única", fontsize=15, weight="bold")
    ax.text(-0.3, -0.25, "Seta: da dimensão (lado 1) para a fato (lado N) -- o sentido em que o filtro anda. "
            "Azul = dimensão, laranja = fato, cinza = dado externo (API Remotive; dados SIMULADOS; etapa de APIs descontinuada). "
            "Fatos nunca se ligam entre si.", fontsize=10, color="#333333")
    saida = BASE / "docs" / "diagrama_modelo.png"
    saida.parent.mkdir(exist_ok=True)
    fig.savefig(saida, bbox_inches="tight", facecolor="white")
    print(saida)


if __name__ == "__main__":
    main()
