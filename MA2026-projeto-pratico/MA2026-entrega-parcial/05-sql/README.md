# Etapa 4 — Banco de Dados & SQL (TechJobs Insight)

Banco relacional **SQLite** (`techjobs.db`) com os dados tratados na Etapa 2. As consultas respondem à pergunta central do projeto, as views em estrela são a fonte do Power BI (Etapa 5), e a conferência prova que o banco reproduz as Etapas 2 e 3 sem perder nem criar nenhum registro.

## Conteúdo da pasta

| Arquivo | Para que serve |
|---|---|
| `techjobs_ddl.sql` | Estrutura: 15 tabelas com PK, FK, UNIQUE, CHECK e NOT NULL, 10 índices e 11 tabelas de staging (texto). |
| `techjobs_diagnostico.sql` | D1–D6: verifica a staging **antes** da carga (duplicidades, vazios, datas, códigos órfãos, dependências). |
| `techjobs_carga.sql` | Converte o texto pt-BR (datas dd/mm/aaaa, vírgula decimal) e carrega as tabelas finais. Pode ser reexecutado. |
| `techjobs_remotive_SIMULADO.sql` | 24 vagas remotas internacionais **simuladas** (`fonte_api = 'SIMULADO'`) para demonstrar o cruzamento com o fator externo (a etapa de APIs foi descontinuada). |
| `techjobs_views.sql` | 13 views em estrela (`dim_*`, `fato_*`), equivalentes ao modelo da Etapa 3. |
| `techjobs_consultas.sql` | C1–C6: consultas de análise (ver abaixo). |
| `techjobs_conferencia.sql` | K1–K5: batimento com a Etapa 2 (staging) e com o Gabarito da Etapa 3. |
| `techjobs_teste_restricoes.sql` | T1–T12: comandos inválidos que o banco **tem de recusar**. |
| `techjobs.db` | Banco pronto, montado e conferido. |
| `csv/` | CSVs exportados das tabelas da Etapa 2 (`;`, UTF-8, vírgula decimal, dd/mm/aaaa) e `ref_uf_coordenadas.csv` (capitais, para o mapa). |
| `scripts/exportar_csv_etapa2.py` | Gera `csv/` a partir de `../02-powerquery/TechJobs_02_PowerQuery.xlsx`. |
| `scripts/montar_banco.py` | Monta o banco do zero, roda tudo e grava as evidências. Falha se alguma conferência não fechar. |
| `scripts/gerar_diagrama_er.py` | Desenha `docs/diagrama_er.png` lendo o próprio banco. |
| `docs/modelo_relacional.md` | Modelo, normalização, restrições, views e notas para MySQL 8. |
| `evidencias/` | Um CSV por consulta, com os nomes do guia: `c1_ranking.csv` a `c6_remoto_area.csv`, `k1_batimento.csv` a `k5_kpis.csv` e `d1_…` a `d6_…` do diagnóstico. Também: `plano_c5.txt` (EXPLAIN QUERY PLAN da C5 e das outras consultas pesadas), `estrutura.md` (dicionário do banco) e `RESULTADOS.md` (todas as saídas num só arquivo). |

## Como executar

### Opção A — automática (recomendada para conferir)

Requer Python 3.9+. `openpyxl` só é necessário para o passo 1, e `matplotlib` só para o passo 3.

```bash
cd MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql
python scripts/exportar_csv_etapa2.py   # 1. (só se a Etapa 2 mudou) regenera csv/
python scripts/montar_banco.py          # 2. cria techjobs.db + evidencias/  -> "APROVADO"
python scripts/gerar_diagrama_er.py     # 3. (opcional) redesenha docs/diagrama_er.png
```

### Opção B — manual no DB Browser for SQLite (roteiro do guia)

1. **Novo Banco de Dados** → `techjobs.db`. Em **Executar SQL**, abra e rode `techjobs_ddl.sql`, depois clique em **Escrever Alterações**.
2. **Arquivo → Importar → Tabela de arquivo CSV**, uma vez para cada CSV de `csv/`:
   - Nome da tabela: o `stg_*` correspondente (ver tabela abaixo).
   - Marque *Nome das colunas na primeira linha*.
   - Separador: `;`. Aspas: `"`. Codificação: UTF-8.
   - Responda **Sim** quando ele perguntar se deve adicionar a uma tabela que já existe.
3. Rode `techjobs_diagnostico.sql`, uma consulta por vez. Tudo deve dar 0.
4. Rode `techjobs_carga.sql`, depois `techjobs_remotive_SIMULADO.sql`, depois `techjobs_views.sql`, e clique em **Escrever Alterações**.
5. Rode `techjobs_consultas.sql` e `techjobs_conferencia.sql`, uma consulta por vez.
6. (Opcional) Rode `techjobs_teste_restricoes.sql`. Cada comando deve dar erro. Ao final, clique em **Reverter Alterações**.

| CSV | Tabela de staging |
|---|---|
| fVagas.csv | stg_vagas |
| fVagaTecnologia.csv | stg_vaga_tecnologia |
| fPesquisa.csv | stg_pesquisa |
| dFonte.csv | stg_fonte |
| dEmpresa.csv | stg_empresa |
| dArea.csv | stg_area |
| dSenioridade.csv | stg_senioridade |
| dModalidade.csv | stg_modalidade |
| dUF.csv | stg_uf |
| dTecnologia.csv | stg_tecnologia |
| ref_uf_coordenadas.csv | stg_uf_coord |

> No DB4S, `PRAGMA foreign_keys = ON` vale só para a conexão atual. Por isso, todo script que grava dados começa com essa linha.

## Consultas de análise

| # | Pergunta | Técnica |
|---|---|---|
| C1 | Quais são as 10 tecnologias mais pedidas, e por qual % dos anúncios? | JOIN, GROUP BY, subconsulta escalar, LIMIT |
| C2 | Quantos anúncios cada fonte publicou por mês, e qual a sua fatia no mês? | Função de janela sobre agregado (`SUM(COUNT(*)) OVER`) |
| C3 | Qual o salário médio por senioridade em 2024 e 2025, ao lado da oferta de vagas? | Duas fatos ligadas pela dimensão (LEFT JOIN de subconsultas) |
| C4 | Que tecnologias pesam mais nas vagas remotas internacionais do que na oferta local? | CTEs, CROSS JOIN, gap em p.p. (**dado externo SIMULADO**) |
| C5 | Que áreas tiveram meses com menos de 50% da sua média mensal? | Área × mês do calendário com LEFT JOIN (meses vazios não somem), HAVING |
| C6 | Em cada área, o % remoto das vagas acompanha o % remoto dos profissionais? | CTEs, CASE, NULLIF, gap em p.p. |

## SGBD e versão

**SQLite 3.50.4**: a versão do módulo `sqlite3` do Python 3.13 que gerou `techjobs.db` (`SELECT sqlite_version();`). No DB Browser for SQLite, a versão embutida pode ser outra; os scripts exigem SQLite 3.25 ou posterior, por causa das funções de janela. Para MySQL 8, veja `docs/modelo_relacional.md`, seção 5.

## Batimento com a Etapa 3 (formato da Seção 7.2 do guia)

| Indicador | Etapa 3 (medida) | Banco (consulta) | Diferença |
|---|---|---|---:|
| Linhas da fato | [Conf Linhas fVagas] = 9.564 | K1 Anúncios de vagas = 9564 | 0 |
| Ligações vaga × tecnologia | [Conf Linhas Ponte] = 62.796 | K1 Ligações = 62796 | 0 |
| Respondentes | [Respondentes] = 8.087 | K1 Respostas da pesquisa = 8087 | 0 |
| Anúncios (rede) | [Anúncios] = 9.564 | K4 REDE anuncios = 9564 | 0 |
| Vagas Distintas | [Vagas Distintas] = 8.278 | K4 REDE vagas_distintas = 8278 | 0 |
| Empresas Anunciantes | [Empresas Anunciantes] = 4.171 | K4 REDE empresas = 4171 | 0 |
| Anúncios com Skills | [Anúncios com Skills] = 8.981 | K4 REDE anuncios_com_skills = 8981 | 0 |
| % Remoto (Vagas) | [% Remoto (Vagas)] = 14,36% | K5 = 0.143620 | 0 |
| Skills por Vaga | [Skills por Vaga] = 6,99 | K5 = 6.992094 | 0 |
| % Vagas Pedem SQL | [% Vagas Pedem SQL] = 19,66% | K5 = 0.196637 | 0 |
| Salário Médio (Pesquisa) | [Salário Médio (Pesquisa)] = R$ 12.503,83 | K5 = 12503.83 | 0 |
| Salário Mediano (Pesquisa) | [Salário Mediano (Pesquisa)] = R$ 10.000,00 | K5 = 10000 | 0 |
| Gap Remoto (p.p.) | [Gap Remoto (p.p.)] = 28,9 p.p. | K5 = 0.289297 | 0 |
| LinkedIn / Set | TD_Validacao = 2.256 | C2 FT01 2026-09 = 2256 | 0 |
| Gupy / Ago | TD_Validacao = 209 | C2 FT02 2026-08 = 209 | 0 |

As 22 medidas do Gabarito estão em `evidencias/k5_kpis.csv`, e os anúncios por fonte em `evidencias/k4_batimento.csv`. Todas têm diferença 0.

## Batimento com as etapas anteriores (resultado de `montar_banco.py`)

| Indicador | Etapa 2/3 | Banco | Diferença |
|---|---:|---:|---:|
| Anúncios (fVagas) | 9.564 | 9.564 | 0 |
| Vagas distintas | 8.278 | 8.278 | 0 |
| Repostagens (recalculadas) | 1.242 | 1.242 | 0 |
| Ligações vaga × tecnologia | 62.796 | 62.796 | 0 |
| Anúncios com tecnologia | 8.981 | 8.981 | 0 |
| Respostas da pesquisa | 8.087 | 8.087 | 0 |
| Empresas / anúncios coletados | 4.652 / 11.049 | 4.652 / 11.049 | 0 |
| Anúncios por fonte (10 fontes, K4) | Gabarito, quadro 1 | idem | 0 em todas |
| 22 medidas DAX do Gabarito (K5) | % Remoto 14,36%, Salário médio R$ 12.503,83, mediana R$ 10.000 … | idem | 0 em todas |
| Violações de FK (K2) e órfãos (K3) | — | 0 | — |

As saídas completas estão em [`evidencias/RESULTADOS.md`](evidencias/RESULTADOS.md).

## Decisões tomadas

- **SQLite** é o SGBD do guia: o banco é um arquivo único e o Power BI se conecta a ele por ODBC. O SQL é ANSI e portável para MySQL 8 (ver `docs/modelo_relacional.md`, seção 5).
- **Normalização até a 3FN.** As colunas derivadas da Etapa 2 (`Qtd_Skills`, `Repostagem`, `Chave_Empresa`, cabeçalho repetido na ponte, salário da faixa, área do cargo) não são armazenadas. Elas são recalculadas nas views, e K1/K5 provam que os valores são os mesmos.
- **O calendário é gerado em SQL**, com as mesmas colunas e o mesmo recorte da `dCalendario` da Etapa 3. Os feriados são provisórios (07/09 e 12/10), como na Etapa 3.
- **Fator externo:** as tabelas `vaga_global*` já existem com a estrutura definitiva da API Remotive. Até a etapa de APIs, elas recebem dados **SIMULADOS**, marcados em `fonte_api`. A consulta C4 e o painel mostram esse aviso. Para usar dados reais, basta trocar o script SIMULADO pela carga da API, sem mudar nenhuma consulta ou view.
- **Coordenadas das capitais** (`csv/ref_uf_coordenadas.csv`) foram acrescentadas como dado de referência, só para o mapa do painel. BR, EX e ND ficam sem coordenadas.

- **Critério de desempate da C1:** tecnologias com o mesmo número de menções são ordenadas pelo código (`ORDER BY mencoes DESC, cod_tecnologia`). No Power BI, o ranking usa `DENSE` e dá a mesma posição aos empatados. Na base atual não há empate no top 10, então C1 e o painel mostram as mesmas 10 tecnologias na mesma ordem.
- **Repostagem e skills por vaga** são recalculadas nas views (`EXISTS` e `COUNT`), em vez de copiadas da Etapa 2. K1 prova que dão os mesmos 1.242 "Sim" e 62.796 ligações.

## Pendências

**Herdadas das Etapas 1 e 2.** As linhas fora das regras não entram no banco, porque a Etapa 2 já as rejeitou. Elas continuam registradas na aba Auditoria da Etapa 1 e na tabela Rejeitados da Etapa 2:

| Origem | Situação | Quantidade | Efeito no banco |
|---|---|---:|---|
| Vagas com data fora do período (01/07 a 31/10/2026) | rejeitadas na Etapa 2 | 1.254 | não entram em `vaga` |
| Vagas duplicadas no mesmo dia | rejeitadas na Etapa 2 | 124 | não entram em `vaga` |
| Vagas sem data de publicação | rejeitadas na Etapa 2 | 107 | não entram em `vaga` |
| Respostas sem faixa salarial, com ID repetido ou com faixa inválida | rejeitadas na Etapa 2 | 625 | não entram em `pesquisa_resposta` |
| Anúncios sem local informado | mantidos com UF `ND` | 52 (amostra da Etapa 1) | ficam fora do mapa e das análises por UF |
| Possíveis repostagens | mantidas | 1.242 no banco | `Vagas Distintas` não as conta duas vezes |

**Dados que permanecem provisórios.** A etapa de APIs foi descontinuada no projeto, então:

- as tabelas `vaga_global*` continuam com as 24 vagas **SIMULADAS** de `techjobs_remotive_SIMULADO.sql`, marcadas em `fonte_api`. A C4 e o painel deixam isso explícito, e nenhuma conclusão deve ser tirada delas;
- os feriados do calendário continuam sendo a lista fixa da Etapa 3 (07/09 e 12/10).