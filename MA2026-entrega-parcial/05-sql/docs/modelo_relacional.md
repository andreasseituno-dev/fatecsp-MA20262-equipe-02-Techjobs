# Modelo relacional — banco `techjobs.db` (Etapa 4)

![Diagrama ER](diagrama_er.png)

O diagrama é gerado a partir do próprio banco (`scripts/gerar_diagrama_er.py`), por isso não fica desatualizado em relação ao DDL. O dicionário completo de colunas, tipos, chaves e índices está em [`../evidencias/estrutura.md`](../evidencias/estrutura.md).

## 1. De onde vem cada tabela

| Tabela do banco | Origem na Etapa 2 (Power Query) | Grão (1 linha =) | Linhas |
|---|---|---|---|
| `fonte` | dFonte | portal de vagas | 10 |
| `empresa` | dEmpresa (sem `Chave_Empresa`) | empresa anunciante | 4.652 |
| `area` | dArea | área de atuação em TI | 18 |
| `senioridade` | dSenioridade | nível de senioridade | 8 |
| `modalidade` | dModalidade | Presencial / Híbrido / Remoto / Não informado | 4 |
| `uf` | dUF + `csv/ref_uf_coordenadas.csv` | UF (mais BR, EX e ND) | 30 |
| `tecnologia` | dTecnologia | tecnologia ou competência | 328 |
| `calendario` | gerada em SQL (mesmas colunas de dCalendario da Etapa 3) | dia de 01/07 a 31/10/2026 | 123 |
| `vaga` | fVagas (sem `Qtd_Skills` e `Repostagem`) | anúncio de vaga | 9.564 |
| `vaga_tecnologia` | fVagaTecnologia (só as duas chaves) | tecnologia pedida em um anúncio | 62.796 |
| `faixa_salarial` | valores distintos de fPesquisa[Faixa_Salarial] | faixa da pesquisa | 13 |
| `cargo_pesquisa` | valores distintos de fPesquisa[Cargo_Pesquisa] | cargo da pesquisa | 20 |
| `pesquisa_resposta` | fPesquisa | profissional que respondeu | 8.087 |
| `vaga_global` | API Remotive (**SIMULADO** por enquanto) | vaga remota internacional | 24 |
| `vaga_global_tecnologia` | idem | tecnologia pedida em uma vaga global | 118 |

## 2. Normalização: o que mudou em relação às tabelas da Etapa 2

As tabelas da Etapa 2 foram feitas para análise e repetem informação de propósito. No banco, cada fato fica guardado em um único lugar, e as colunas que podem ser calculadas são recalculadas nas views.

| Coluna da Etapa 2 | Problema | Solução no banco | Conferido em |
|---|---|---|---|
| fVagas[Qtd_Skills] | É derivada: igual ao número de linhas da vaga em fVagaTecnologia (D6 = 0). | Não é armazenada. A view `fato_vagas` faz a contagem a partir de `vaga_tecnologia`. | K1 (soma 62.796) |
| fVagas[Repostagem] | É derivada: "Sim" quando existe anúncio anterior com a mesma `Chave_Vaga`. | Não é armazenada. A view `fato_vagas` usa `EXISTS` sobre `vaga`. | K1 (1.242 "Sim") e K5 (% Repostagem) |
| fVagaTecnologia[Data_Publicacao, Cod_Fonte, Cod_Area, Senioridade, Modalidade, UF] | Repetem o cabeçalho da vaga em cada item (não está na 2FN: dependem só de `ID_Vaga`, que é parte da chave). | `vaga_tecnologia` guarda só `(id_vaga, cod_tecnologia)`. A view `fato_vaga_tecnologia` traz o cabeçalho de volta por junção. | K3 (0 divergências entre staging e vaga) |
| fPesquisa[Salario_Estimado] | Dependência transitiva: resposta → faixa → salário (não está na 3FN). | Tabela `faixa_salarial` (faixa, salário, ordem). | D6 = 0 e K1 (soma dos salários) |
| fPesquisa[Cod_Area] | Dependência transitiva: resposta → cargo → área. | Tabela `cargo_pesquisa` (cargo, cod_area). | D6 = 0 |
| dEmpresa[Chave_Empresa] | Derivada: é o nome em maiúsculas. | Não é armazenada. A unicidade do nome passa a ser a restrição `uq_empresa_nome`. | T7 |
| fVagas/fPesquisa[Arquivo_Origem, Linha_Origem] | Rastreio da importação, sem uso analítico. | Ficam só na staging, onde servem para auditoria. | D1 |

`empresa.anuncios_coletados` continua armazenada porque **não** é derivável do banco: ela conta anúncios brutos, incluindo os 1.485 rejeitados na Etapa 2 (a soma é 11.049 = linhas lidas na Etapa 2).

## 3. Restrições

| Tipo | Onde | Prova (`techjobs_teste_restricoes.sql`) |
|---|---|---|
| PRIMARY KEY simples | todas as tabelas | T1 |
| PRIMARY KEY composta (ponte N:N) | `vaga_tecnologia`, `vaga_global_tecnologia` | T6 |
| FOREIGN KEY | 17 FKs (diagrama) | T2, T3, T5, T9 |
| UNIQUE | nomes de fonte, área, tecnologia e empresa; ordem da senioridade e da faixa; salário da faixa | T7 |
| CHECK de lista | família da área, grupo da senioridade, modalidade, região da UF, origem da vaga global, Sim/Não do calendário | T4, T10 |
| CHECK de faixa | ordem 1–99, coordenadas dentro do Brasil, ano da pesquisa 2020–2030, usa_* ∈ {0, 1}, salário > 0, anúncios ≥ 0 | T8, T12 |
| NOT NULL | todas as colunas obrigatórias | T11 |

**Decisões:**

- `pesquisa_resposta.data_resposta` **não** tem FK para `calendario`. A pesquisa foi respondida em 2024–2025, fora do recorte das vagas (jul–out/2026).
- `vaga_global.data_publicacao` também não tem FK, porque a API devolve datas fora do recorte.
- Os índices cobrem as FKs mais usadas em junções e os filtros por área + data (C5) e por chave + data (repostagem). O uso dos índices aparece em `evidencias/plano_consultas.txt`.

## 4. Camada analítica (views em estrela)

As views reproduzem as tabelas do modelo estrela da Etapa 3, com os mesmos nomes de colunas em minúsculas. Elas são a única coisa que o Power BI importa na Etapa 5.

| View | Equivale a (Etapa 3) | Observação |
|---|---|---|
| `dim_fonte`, `dim_empresa`, `dim_area`, `dim_senioridade`, `dim_modalidade`, `dim_uf`, `dim_tecnologia` | dFonte … dTecnologia | `dim_uf` ganhou latitude/longitude da capital para o mapa. |
| `dim_tempo` | dCalendario | 123 dias, com nomes de mês e dia em português. |
| `fato_vagas` | fVagas | `qtd_skills` e `repostagem` são recalculadas. |
| `fato_vaga_tecnologia` | fVagaTecnologia | O cabeçalho da vaga volta por junção. |
| `fato_pesquisa` | fPesquisa | `cod_area` vem de `cargo_pesquisa`; `salario_estimado` e `ordem_faixa` vêm de `faixa_salarial`. |
| `fato_vaga_global`, `fato_vaga_global_tecnologia` | (novo: fator externo) | A coluna `fonte_api` diz se o dado é real ou SIMULADO. |

## 5. Portabilidade para MySQL 8

O SQL foi escrito no padrão ANSI e roda no MySQL 8 com estes ajustes:

| SQLite | MySQL 8 |
|---|---|
| `PRAGMA foreign_keys = ON;` | Remover (FKs sempre ativas no InnoDB). |
| `PRAGMA foreign_key_check;` (K2) | Remover. O InnoDB não deixa gravar órfãos, e K3 cobre a verificação. |
| `DROP TABLE IF EXISTS` na ordem atual | Igual, ou `SET FOREIGN_KEY_CHECKS = 0` durante o DROP. |
| `WITH RECURSIVE dias(d) ... DATE(d, '+1 day')` | `WITH RECURSIVE ... DATE_ADD(d, INTERVAL 1 DAY)`. |
| `STRFTIME('%w', d)` / `STRFTIME('%W', d)` | `DAYOFWEEK(d) - 1` / `WEEK(d, 1)` (conferir a regra da semana). |
| `SUBSTR(x, 7, 4) \|\| '-' \|\| ...` | `STR_TO_DATE(x, '%d/%m/%Y')`. |
| Concatenação com `\|\|` | `CONCAT(...)`. |
| `CAST(... AS INT)` | `CAST(... AS SIGNED)`. |
| Importação da staging (DB4S ou `montar_banco.py`) | `LOAD DATA LOCAL INFILE 'fVagas.csv' INTO TABLE stg_vagas CHARACTER SET utf8mb4 FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 LINES;` |

`CHECK` (8.0.16+), CTEs, `ROW_NUMBER()`, `SUM(...) OVER (PARTITION BY ...)`, `NULLIF`, `COALESCE` e `LIMIT` funcionam sem mudança.
