# Etapa V — Dashboard no Power BI (TechJobs Insight)

## Objetivo

O painel tem três páginas e responde à pergunta central do projeto:

> Quais linguagens e categorias técnicas são mais demandadas, e como a distribuição de vagas remotas (inclusive as internacionais) afeta a oferta de empregos em tecnologia?

| Página | Pergunta que responde |
|---|---|
| **Visão Executiva** | Quanto o mercado anuncia, em que áreas, onde e em que ritmo? Em que meses cada área ficou abaixo da própria média (C5)? |
| **Tecnologias & Mix** | Quais são as 10 tecnologias mais pedidas (C1)? Qual o peso de cada categoria técnica? Áreas que pedem mais tecnologias oferecem mais trabalho remoto? |
| **Remoto & Global** | O remoto anunciado acompanha o remoto dos profissionais (C6)? Que tecnologias pesam mais nas vagas remotas internacionais do que no Brasil (C4, fator externo)? |
| Detalhe da Área | Página de detalhamento (drill-through): KPIs, top 10 tecnologias, senioridade e modalidade de uma área. |
| Dica Área (oculta) | Dica de ferramenta: anúncios, % remoto, skills por vaga, respondentes e salário médio da área. |
| Conferência (oculta) | Medidas `Conf …` e tabelas de batimento com K4 e K5 da Etapa IV. |

## Situação da entrega

| Item | Situação |
|---|---|
| Projeto do painel (`TechJobs_Dashboard.pbip`: modelo + relatório) | **Pronto e validado** (ver “Validação feita”). |
| `dax/medidas_finais.dax`, `dax/validacao.dax`, `m/*.pq`, `tema/tema_techjobs.json` | **Prontos**. São gerados das mesmas definições do projeto, então não divergem dele. |
| `docs/modelo_powerbi.md`, `docs/diagrama_modelo.png` | **Prontos**. |
| `evidencias/validacao_esperada.md` (o que o painel tem de mostrar) | **Pronto**, gerado do `techjobs.db`. |
| `evidencias/validacao_resultados.md` | **Pronto**: as 10 consultas DAX rodadas no motor do Power Pivot batem com o SQL, com 0 diferença. |
| `TechJobs_Dashboard.pbix`, `TechJobs_Dashboard.pdf`, capturas `p1…p3`, `detalhe_area.png`, `conferencia.png` | **Pendente.** Exige o Power BI Desktop (Windows), que não estava disponível no ambiente em que o projeto foi gerado. Siga os passos 1–7 abaixo, que levam uns 15 minutos. |

## Fonte e conexão

- **Banco:** `../../MA2026-entrega-parcial/05-sql/techjobs.db` (SQLite), via ODBC.
- **Driver:** SQLite3 ODBC Driver, 64 bits (`sqliteodbc_w64.exe`, ch-werner.de/sqliteodbc).
  - DSN de usuário: `techjobs`.
  - Parâmetro do Power BI: `pConexaoODBC = "dsn=techjobs"`. É o único lugar do arquivo que diz onde estão os dados.
- **Importado:** as 13 views da Etapa IV (`dim_*` e `fato_*`, inclusive `fato_vaga_global*`).
  - Modo Importar, com `Odbc.Query` e as colunas listadas.
  - Tipos definidos com `Table.TransformColumnTypes(..., "en-US")`.
  - Nenhum dado é digitado no Power BI.

## Como abrir, atualizar e gerar o .pbix e o PDF

1. **Driver e DSN.**
   - Instale o `sqliteodbc_w64.exe`.
   - Abra **Fontes de Dados ODBC (64 bits)** → **DSN de Usuário** → **Adicionar** → **SQLite3 ODBC Driver**.
   - Data Source Name: `techjobs`. Database Name: o `techjobs.db` do seu clone (`...\MA2026-projeto-pratico\MA2026-entrega-parcial\05-sql\techjobs.db`).
   - Marque **No Creat**.
2. **Banco atualizado** (opcional). Rode `python scripts/montar_banco.py` em `05-sql`.
   - Feche o DB Browser antes de atualizar o Power BI, senão aparece `database is locked`.
3. **Abrir.** No Power BI Desktop (2025 ou posterior), use **Arquivo → Abrir** → `TechJobs_Dashboard.pbip`.
   - Em versões anteriores a 2025, ative antes as opções de visualização “Power BI Project (.pbip)” e “Armazenar relatórios no formato PBIR”, em Opções → Recursos de visualização.
4. **Atualizar.** Use **Página Inicial → Atualizar**.
   - Se aparecer o aviso de consulta nativa, clique em **Executar**.
   - Credencial do ODBC: **Padrão ou Personalizado**, sem usuário e senha.
   - Confira as contagens na exibição [Tabela]: `fato_vagas` 9.564, `fato_vaga_tecnologia` 62.796, `fato_pesquisa` 8.087, `fato_vaga_global` 24. A consulta `tst_Conexao` mostra todas de uma vez.
5. **Validar.**
   - Na exibição [DAX], cole `dax/validacao.dax` e execute um bloco por vez.
   - Compare cada resultado com `evidencias/validacao_esperada.md`; a diferença tem de ser 0.
   - Abra a página oculta **Conferência**: todas as `Conf …` devem ser 0, exceto as contagens de linhas.
6. **Salvar como .pbix:** **Arquivo → Salvar como** → `TechJobs_Dashboard.pbix`, nesta pasta.
7. **PDF e capturas.**
   - **Arquivo → Exportar → Exportar para PDF** → `TechJobs_Dashboard.pdf`.
   - Capture as telas `evidencias/p1_visao_executiva.png`, `p2_tecnologias_mix.png`, `p3_remoto_global.png`, `detalhe_area.png` e `conferencia.png`.
   - Antes de salvar, deixe todas as segmentações em “Selecionar tudo”.

> Para refazer o projeto a partir das definições, rode `python scripts/gerar_pbip.py`. Ele sobrescreve as pastas `.SemanticModel` e `.Report`, `m/`, `dax/medidas_finais.dax`, `tema/` e `docs/modelo_powerbi.md`. Alterações feitas no Power BI Desktop e salvas no `.pbip` devem ser levadas para `scripts/modelo.py` e `scripts/relatorio.py`; se não forem, a próxima geração as apaga.

## Modelo

O modelo tem 13 tabelas, importadas das views, mais a tabela `_Medidas`:

- **Relacionamentos:** 19 (R1–R19), todos N:1, com filtro em direção única. R1–R18 são os mesmos da Etapa III; R19 liga as vagas globais a `dim_tecnologia`.
- **Tabela de datas:** `dim_tempo`, com a hierarquia **Calendário** (ano → trimestre → mês → data). A data/hora automática está desligada.
- **Medidas:** 66, em 9 pastas de exibição: Vagas, Tempo, Modalidade, Tecnologias, Pesquisa, Global, Mapa, Rótulos e Conferência.

O detalhe está em [`docs/modelo_powerbi.md`](docs/modelo_powerbi.md) e o diagrama em [`docs/diagrama_modelo.png`](docs/diagrama_modelo.png).

## Batimento

As colunas Etapa III e Etapa IV vêm do Gabarito e de K4/K5. A coluna DAX é o resultado do `validacao.dax` executado no motor do Power Pivot (`evidencias/validacao_resultados.md`).

| Indicador | Etapa III (DAX) | Etapa IV (SQL) | DAX do painel | Power BI | Diferença |
|---|---:|---:|---:|---:|---:|
| Anúncios | 9.564 | K5 9564 | 9.564 | _preencher_ | 0 |
| Vagas Distintas | 8.278 | K5 8278 | 8.278 | _preencher_ | 0 |
| Empresas Anunciantes | 4.171 | K5 4171 | 4.171 | _preencher_ | 0 |
| % Remoto (Vagas) | 14,36% | K5 0.143620 | 14,36% | _preencher_ | 0 |
| Anúncios com Skills | 8.981 | K5 8981 | 8.981 | _preencher_ | 0 |
| Menções de Tecnologia | 62.796 | K5 62796 | 62.796 | _preencher_ | 0 |
| Skills por Vaga | 6,99 | K5 6.992094 | 6,99 | _preencher_ | 0 |
| % Vagas Pedem SQL | 19,66% | K5 0.196637 | 19,66% | _preencher_ | 0 |
| Salário Médio (Pesquisa) | R$ 12.503,83 | K5 12503.83 | R$ 12.503,83 | _preencher_ | 0 |
| Salário Mediano (Pesquisa) | R$ 10.000,00 | K5 10000 | R$ 10.000,00 | _preencher_ | 0 |
| Gap Remoto (p.p.) | +28,9 p.p. | K5 0.289297 | +28,9 p.p. | _preencher_ | 0 |
| Anúncios por fonte (10 fontes) | Gabarito, quadro 1 | K4 | V-K4 | _preencher_ | 0 em todas |
| Top 10 tecnologias | — | C1 | V-C1 e V-TOP10 | _preencher_ | 0 |
| Fonte × mês | TD_Validacao | C2 | V-C2 (37 linhas) | _preencher_ | 0 |
| Salário por senioridade | Gabarito | C3 | V-C3 | _preencher_ | 0 |
| Local × global por tecnologia | — | C4 (SIMULADO) | V-C4 | _preencher_ | 0 |
| Área × mês abaixo de 50% da média | — | C5 (15 linhas) | V-C5 | _preencher_ | 0 |
| Remoto: vagas × profissionais por área | — | C6 | V-C6 | _preencher_ | 0 |
| Conferências `Conf …` | aba Conferencia | K1/K3 | V-CONF: 9564 / 62796 / 8087 / 24 e zeros | _preencher_ | 0 |

## Validação feita (sem o Power BI Desktop)

| Teste | Como reexecutar | Resultado |
|---|---|---|
| Os 51 JSON do relatório (`.pbip`, `.pbir`, `.pbism`, report, páginas, visuais) contra os **schemas oficiais da Microsoft** | `python scripts/validar_pbip.py` | APROVADO |
| Referências cruzadas: todo campo de visual, toda `Tabela[coluna]` e toda `[Medida]` do DAX existem; sem dependência circular; no máximo 6 visuais de dados por página; títulos em forma de pergunta; `.dax` igual ao modelo | idem | APROVADO |
| `model.bim` aberto pela **biblioteca do próprio Power BI** (TOM): 14 tabelas, 19 relacionamentos N:1 de direção única e ativos, `dim_tempo` como tabela de datas, `Validate()` sem erros | `powershell -ExecutionPolicy Bypass -File scripts\validar_modelo_tom.ps1` | APROVADO |
| **Execução real do DAX:** o Excel (Power Pivot) carrega as 13 views, recria os 19 relacionamentos e as 66 medidas a partir do `model.bim` e roda o `validacao.dax`; o resultado é comparado célula a célula com K4, K5 e C1–C6 | `python scripts/conferir_dax.py` | APROVADO: 10 consultas, 0 diferença |

**Limite do teste no Excel.** O Excel deste ambiente tem o motor DAX 13.0 (2016), que não tem `SELECTEDVALUE` nem `ISINSCOPE`. Por isso, só nesse teste:

- 5 medidas de rótulo, cor e ranking rodaram com os equivalentes `HASONEVALUE`/`VALUES`.
- `ALLSELECTED` foi trocado por `ALL`, o que dá o mesmo resultado numa consulta sem filtros externos.

No projeto, as fórmulas ficam como no guia. A conferência definitiva continua sendo o passo 5 acima, no Power BI.

## Decisões registradas

- **Projeto em formato PBIP gerado por script.** Não havia Power BI Desktop no ambiente. Por isso, o modelo (`model.bim`) e o relatório (PBIR) são escritos por `scripts/gerar_pbip.py`, a partir de definições únicas em `scripts/modelo.py` e `scripts/relatorio.py`. O `.pbix` é obtido com **Salvar como** (passo 6).
- **Mapa: dispersão latitude × longitude** (“mapa esquemático”), a alternativa offline da Seção 6.2 do guia. Ela funciona sem internet e sem a permissão de Azure Maps, que costuma estar bloqueada em contas escolares. As coordenadas são das capitais (`05-sql/csv/ref_uf_coordenadas.csv`); as linhas BR, EX e ND ficam fora do mapa.
- **Ranking com `ISINSCOPE` + `ALLSELECTED` + `DENSE`**, como no guia: empates ficam na mesma posição. A Etapa III usava `ALL` e pulava posições, e a C1 desempata pelo código. Não há empates no top 10, por isso C1, V-C1 e V-TOP10 coincidem. O ranking deve ser usado com `dim_tecnologia[tecnologia]` no eixo, sem o código.
- **Top 10 pela medida `[% Vagas que Pedem (Top 10)]`** (vazia fora do top 10), em vez do filtro “N superior”. A regra fica escrita no DAX e é conferida por V-TOP10. Um empate no 10º lugar mostraria 11 itens.
- **Fator externo SIMULADO.** As vagas globais (Remotive) são as 24 simuladas da Etapa IV. A faixa de aviso da página Remoto & Global é a medida `[Status Dados Globais]`, que lê `fonte_api`: se um dia entrarem dados reais, o aviso muda sozinho, sem editar o painel (a etapa de APIs foi descontinuada). As vagas globais não respondem às segmentações de mês, área e fonte, porque são uma fotografia da API.
- **Gaps (`Gap Remoto`, `Gap Global`) ficam vazios quando falta um dos lados.** Exemplo: áreas sem respondentes na pesquisa. Assim um vazio não vira “−x p.p.”. No total da rede, o valor é o da Etapa III (+28,9 p.p.).
- **Mapa de calor área × mês** usa `[% da Média Mensal]` com `+ 0`: meses sem anúncio aparecem como 0%, e não somem. A cor vem de `[Cor % da Média Mensal]`: vermelho abaixo de 50% da média (a exceção da C5), amarelo abaixo da média e verde acima.
- **Cores com significado:**
  - Azul = demanda no Brasil; âmbar = vagas globais; verde-azulado = profissionais (pesquisa).
  - As áreas são coloridas pela família (`[Cor Família]`), a mesma cor em todas as páginas.
- **Segmentações:**
  - Mês é sincronizado e visível nas três páginas.
  - Fonte é sincronizado nas três páginas, mas visível só na Visão Executiva.
  - Família está na página Tecnologias & Mix; Área está na página Remoto & Global.

## Pendências

- **Com o Power BI Desktop:** salvar o `.pbix`, exportar o PDF, capturar as telas e preencher a coluna “Power BI” do batimento (passos 4–7).
- **Dados provisórios.** A etapa de APIs foi descontinuada no projeto. Por isso, as vagas globais continuam sendo as 24 **simuladas** da Etapa IV, e a faixa de aviso da página Remoto & Global deixa isso claro. Os feriados continuam sendo a lista fixa da Etapa 3. Se um dia houver dados reais, basta recarregar o banco e atualizar o painel: nada muda no `.pbip`.
