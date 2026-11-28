# Modelo do Power BI -- TechJobs Insight (Etapa V)

> Gerado por `scripts/gerar_pbip.py` a partir de `scripts/modelo.py` e `scripts/relatorio.py` -- as mesmas definições que geram o `.pbip`. Não edite à mão: altere os scripts e gere de novo.

![Diagrama do modelo](diagrama_modelo.png)

## 1. Tabelas (uma consulta M por view da Etapa IV)

| Tabela no Power BI | View da Etapa IV | Etapa III | Grupo | Linhas | Colunas visíveis | Colunas ocultas |
|---|---|---|---|---:|---|---|
| dim_fonte | dim_fonte | dFonte | 02_Dimensoes | 10 | fonte, tipo, dominio | cod_fonte |
| dim_empresa | dim_empresa | dEmpresa | 02_Dimensoes | 4.652 | empresa | cod_empresa, anuncios_coletados |
| dim_area | dim_area | dArea | 02_Dimensoes | 18 | area, familia | cod_area |
| dim_senioridade | dim_senioridade | dSenioridade | 02_Dimensoes | 8 | senioridade, grupo | ordem |
| dim_modalidade | dim_modalidade | dModalidade | 02_Dimensoes | 4 | modalidade, descricao | -- |
| dim_uf | dim_uf | dUF | 02_Dimensoes | 30 | uf, estado, regiao, latitude, longitude | -- |
| dim_tecnologia | dim_tecnologia | dTecnologia | 02_Dimensoes | 328 | tecnologia, tipo | cod_tecnologia |
| dim_tempo | dim_tempo | dCalendario | 02_Dimensoes | 123 | data, ano, nome_mes, mes_abrev, ano_mes, trimestre, semana_ano, nome_dia, fim_de_semana, feriado | mes, mes_inicio, dia_semana |
| fato_vagas | fato_vagas | fVagas | 03_Fatos | 9.564 | cidade, titulo, repostagem | id_vaga, data, cod_fonte, cod_empresa, cod_area, senioridade, modalidade, uf, qtd_skills, chave_vaga |
| fato_vaga_tecnologia | fato_vaga_tecnologia | fVagaTecnologia | 03_Fatos | 62.796 | -- | id_vaga, cod_tecnologia, data, cod_fonte, cod_area, senioridade, modalidade, uf |
| fato_pesquisa | fato_pesquisa | fPesquisa | 03_Fatos | 8.087 | ano_pesquisa, cargo_pesquisa, faixa_salarial | id_resposta, data_resposta, uf, cod_area, senioridade, modalidade, salario_estimado, ordem_faixa, usa_sql, usa_python, usa_r |
| fato_vaga_global | fato_vaga_global | (novo: fator externo) | 03_Fatos | 24 | fonte_api, data, titulo, empresa, categoria, tipo_contrato, local_candidato | id_vaga_global, data_coleta, qtd_skills |
| fato_vaga_global_tecnologia | fato_vaga_global_tecnologia | (novo: fator externo) | 03_Fatos | 118 | -- | id_vaga_global, cod_tecnologia, fonte_api, data, categoria |
| _Medidas | -- (tabela vazia) | (medidas da Etapa III) | -- | 0 | -- | Coluna1 |

Todas as consultas usam `Odbc.Query(pConexaoODBC, "SELECT ...")` com as colunas listadas e `Table.TransformColumnTypes(..., "en-US")` (ponto decimal e data ISO do SQLite). `pConexaoODBC` (= `"dsn=techjobs"`) e `tst_Conexao` não são carregadas no modelo.

## 2. Relacionamentos (todos muitos-para-um, filtro em direção única, ativos)

| Id | De (lado N) | Para (lado 1) | Etapa III |
|---|---|---|---|
| R1 | fato_vagas[cod_fonte] | dim_fonte[cod_fonte] | fVagas-dFonte |
| R2 | fato_vagas[cod_empresa] | dim_empresa[cod_empresa] | fVagas-dEmpresa |
| R3 | fato_vagas[cod_area] | dim_area[cod_area] | fVagas-dArea |
| R4 | fato_vagas[senioridade] | dim_senioridade[senioridade] | fVagas-dSenioridade |
| R5 | fato_vagas[modalidade] | dim_modalidade[modalidade] | fVagas-dModalidade |
| R6 | fato_vagas[uf] | dim_uf[uf] | fVagas-dUF |
| R7 | fato_vagas[data] | dim_tempo[data] | fVagas-dCalendario |
| R8 | fato_vaga_tecnologia[cod_tecnologia] | dim_tecnologia[cod_tecnologia] | fVagaTecnologia-dTecnologia |
| R9 | fato_vaga_tecnologia[cod_fonte] | dim_fonte[cod_fonte] | fVagaTecnologia-dFonte |
| R10 | fato_vaga_tecnologia[cod_area] | dim_area[cod_area] | fVagaTecnologia-dArea |
| R11 | fato_vaga_tecnologia[senioridade] | dim_senioridade[senioridade] | fVagaTecnologia-dSenioridade |
| R12 | fato_vaga_tecnologia[modalidade] | dim_modalidade[modalidade] | fVagaTecnologia-dModalidade |
| R13 | fato_vaga_tecnologia[uf] | dim_uf[uf] | fVagaTecnologia-dUF |
| R14 | fato_vaga_tecnologia[data] | dim_tempo[data] | fVagaTecnologia-dCalendario |
| R15 | fato_pesquisa[cod_area] | dim_area[cod_area] | fPesquisa-dArea |
| R16 | fato_pesquisa[senioridade] | dim_senioridade[senioridade] | fPesquisa-dSenioridade |
| R17 | fato_pesquisa[modalidade] | dim_modalidade[modalidade] | fPesquisa-dModalidade |
| R18 | fato_pesquisa[uf] | dim_uf[uf] | fPesquisa-dUF |
| R19 | fato_vaga_global_tecnologia[cod_tecnologia] | dim_tecnologia[cod_tecnologia] | (novo) |

- R1–R18 são os 18 relacionamentos do modelo da Etapa III, com os nomes do banco. R19 é novo: liga a ponte das vagas globais (API Remotive) a `dim_tecnologia`, o que permite comparar a demanda local com a global por tecnologia.
- `fato_vaga_global` não se liga a nenhuma dimensão. Ela é uma fotografia das vagas remotas internacionais: não responde a mês, área ou fonte, e as medidas da pasta 06 avisam isso na descrição.
- Duas fatos nunca se ligam diretamente. `fato_pesquisa[data_resposta]` (2024–2025) não se liga a `dim_tempo` (jul–out/2026), pela mesma razão da Etapa IV.

## 3. Tabela de datas, ordenação e categorias

- `dim_tempo` marcada como tabela de datas (coluna `data`). Data/hora automática desligada (`__PBI_TimeIntelligenceEnabled = 0`).
- Hierarquia **Calendário**: ano → trimestre → nome_mes → data.
- Classificar por coluna: `dim_senioridade[senioridade]` por `ordem`; `dim_tempo[nome_mes]` por `mes`; `dim_tempo[mes_abrev]` por `mes`; `dim_tempo[nome_dia]` por `dia_semana`; `fato_pesquisa[faixa_salarial]` por `ordem_faixa`.
- Categorias de dados: `dim_uf[uf]` = StateOrProvince; `dim_uf[latitude]` = Latitude; `dim_uf[longitude]` = Longitude; `dim_tempo[ano]` = Years; `dim_tempo[mes]` = MonthOfYear; `dim_tempo[nome_mes]` = Months; `dim_tempo[trimestre]` = Quarters; `dim_tempo[nome_dia]` = DayOfWeek.
- Todas as colunas numéricas têm Resumo = Não resumir: todo número do painel vem de uma medida explícita.

## 4. Medidas (`_Medidas`, por pasta de exibição)

As fórmulas completas estão em [`../dax/medidas_finais.dax`](../dax/medidas_finais.dax).

| Pasta | Medida | Formato | Observação |
|---|---|---|---|
| 01 Vagas | [Anúncios] | `#,0` | Anúncios de vaga aceitos (Etapa III: [Anúncios]). |
| 01 Vagas | [Vagas Distintas] | `#,0` | A mesma vaga publicada em datas/portais diferentes conta uma vez. |
| 01 Vagas | [% Repostagem] | `0.0%` |  |
| 01 Vagas | [Empresas Anunciantes] | `#,0` |  |
| 01 Vagas | [Média Mensal da Área] | `#,0.0` | Anúncios por mês no período inteiro (base da consulta C5). |
| 01 Vagas | [% da Média Mensal] | `0.0%` | Mês com oferta abaixo de 50% da média = exceção da C5 (meses sem anúncio aparecem como 0%). |
| 01 Vagas | [Cor % da Média Mensal] | `texto` | Fundo do mapa de calor: vermelho abaixo de 50% da média (C5), amarelo abaixo da média, verde acima. |
| 02 Tempo | [Anúncios Mês Anterior] | `#,0` |  |
| 02 Tempo | [Cresc. MoM %] | `+0.0%;-0.0%;0.0%` | Use só com mês no eixo ou na dica (atenção da Seção 6.2 do guia). |
| 02 Tempo | [Anúncios Acumulados no Ano] | `#,0` |  |
| 03 Modalidade | [Anúncios Remotos] | `#,0` |  |
| 03 Modalidade | [Anúncios com Modalidade] | `#,0` |  |
| 03 Modalidade | [% Remoto (Vagas)] | `0.0%` | Base: anúncios que informam a modalidade (Etapa III). |
| 03 Modalidade | [% Modalidade Informada] | `0.0%` |  |
| 03 Modalidade | [% do Total de Modalidades] | `0.0%` |  |
| 04 Tecnologias | [Menções de Tecnologia] | `#,0` |  |
| 04 Tecnologias | [Anúncios com Skills] | `#,0` |  |
| 04 Tecnologias | [% Vagas que Pedem] | `0.0%` | Base: anúncios que listam pelo menos uma tecnologia (Etapa III; consulta C1). |
| 04 Tecnologias | [Ranking Tecnologia] | `#,0` | DENSE: empates na mesma posição (a C1 desempata pelo código). Use com dim_tecnologia[tecnologia] no eixo, sem o código: o código no mesmo visual isola cada linha. |
| 04 Tecnologias | [% Vagas que Pedem (Top 10)] | `0.0%` | Mostra só as 10 primeiras do ranking (substitui o filtro N superior; empate no 10º pode trazer 11). |
| 04 Tecnologias | [Skills por Vaga] | `#,0.00` |  |
| 04 Tecnologias | [% Vagas Pedem Python] | `0.0%` |  |
| 04 Tecnologias | [% Vagas Pedem SQL] | `0.0%` |  |
| 04 Tecnologias | [Cor Família] | `texto` | Uma cor fixa por família de área, em todas as páginas. |
| 05 Pesquisa | [Respondentes] | `#,0` |  |
| 05 Pesquisa | [Salário Médio (Pesquisa)] | `"R$" #,0.00` |  |
| 05 Pesquisa | [Salário Mediano (Pesquisa)] | `"R$" #,0.00` |  |
| 05 Pesquisa | [Salário Júnior (Pesquisa)] | `"R$" #,0.00` |  |
| 05 Pesquisa | [Variação Salarial 2024-2025 %] | `+0.0%;-0.0%;0.0%` |  |
| 05 Pesquisa | [% Remoto (Profissionais)] | `0.0%` |  |
| 05 Pesquisa | [Gap Remoto (p.p.)] | `+0.0%;-0.0%;0.0%` | Positivo: os profissionais trabalham mais em remoto do que as vagas oferecem (consulta C6). |
| 05 Pesquisa | [% Usa Python (Profissionais)] | `0.0%` |  |
| 05 Pesquisa | [% Usa SQL (Profissionais)] | `0.0%` |  |
| 06 Global | [Vagas Globais] | `#,0` | Vagas remotas internacionais (API Remotive). Não respondem a filtros de mês/área/fonte. |
| 06 Global | [Vagas Globais com Skills] | `#,0` |  |
| 06 Global | [Menções Globais] | `#,0` |  |
| 06 Global | [% Vagas Globais que Pedem] | `0.0%` | Mesma regra de [% Vagas que Pedem], sobre as vagas globais (consulta C4). |
| 06 Global | [% Vagas que Pedem (com Demanda Global)] | `0.0%` | % local só para as tecnologias que aparecem nas vagas globais (eixo da C4). |
| 06 Global | [Gap Global (p.p.)] | `+0.0%;-0.0%;0.0%` | Positivo: a tecnologia pesa mais nas vagas globais do que na oferta local. |
| 06 Global | [Status Dados Globais] | `texto` | Faixa de aviso da página Remoto & Global (lê fonte_api; some sozinha com dados reais). |
| 07 Mapa | [Latitude UF] | `0.00000` | Latitude da capital da UF (mapa esquemático; BR, EX e ND ficam fora). |
| 07 Mapa | [Longitude UF] | `0.00000` |  |
| 08 Rótulos | [Título Executiva] | `texto` |  |
| 08 Rótulos | [Período Selecionado] | `texto` |  |
| 08 Rótulos | [Título Detalhe Área] | `texto` |  |
| 08 Rótulos | [Título Dica Área] | `texto` |  |
| 99 Conferência | [Conf Linhas fato_vagas] | `#,0` | K1: 9.564. |
| 99 Conferência | [Conf Linhas fato_vaga_tecnologia] | `#,0` | K1: 62.796. |
| 99 Conferência | [Conf Linhas fato_pesquisa] | `#,0` | K1: 8.087. |
| 99 Conferência | [Conf Linhas fato_vaga_global] | `#,0` | 24 com o SIMULADO. |
| 99 Conferência | [Conf Vagas sem Fonte] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Vagas sem Empresa] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Vagas sem Área] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Vagas sem Senioridade] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Vagas sem Modalidade] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Vagas sem UF] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Vagas sem Data] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Ponte sem Tecnologia] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Ponte sem Data] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Pesquisa sem Área] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Pesquisa sem Senioridade] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Pesquisa sem Modalidade] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Pesquisa sem UF] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Global sem Tecnologia] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf PK Duplicada] | `#,0` | Deve ser 0. |
| 99 Conferência | [Conf Dif Skills] | `#,0` | Coluna da view (qtd_skills) x medida (linhas da ponte): deve ser 0. |

## 5. Páginas e visuais

### Visão Executiva

| Visual | Tipo | Título / pergunta | Campos |
|---|---|---|---|
| p1_nav | Navegador de páginas |  |  |
| p1_limpar | Botão |  (ação: ClearAllSlicers) |  |
| p1_seg_mes | Segmentação |  (sincronizada: grupo Mes) | Valores: dim_tempo[nome_mes] |
| p1_seg_fonte | Segmentação |  (sincronizada: grupo Fonte) | Valores: dim_fonte[fonte] |
| p1_v1_kpis | Cartão de várias linhas | fx [Título Executiva] | Valores: [Anúncios], [Vagas Distintas], [Empresas Anunciantes], [% Remoto (Vagas)], [Skills por Vaga] |
| p1_v2_linha | Gráfico de linhas | Como a oferta de vagas evolui mês a mês? | Eixo/Categoria: dim_tempo[nome_mes], dim_tempo[data]; Valores (Y): [Anúncios]; Dicas: [Cresc. MoM %], [Anúncios Mês Anterior] |
| p1_v3_areas | Barras clusterizadas | Quais áreas de TI mais anunciam vagas? -- dica: Dica Área | Eixo/Categoria: dim_area[area]; Valores (Y): [Anúncios]; Dicas: [% Remoto (Vagas)], [Vagas Distintas] |
| p1_v4_mapa | Dispersão | Em que estados estão as vagas (bolhas nas capitais)? | Eixo/Categoria: dim_uf[uf]; Eixo X: [Longitude UF]; Valores (Y): [Latitude UF]; Tamanho: [Anúncios]; Dicas: [% Remoto (Vagas)] |
| p1_v5_calor | Matriz | Em que meses cada área teve oferta abaixo da sua média? -- dica: Dica Área | Linhas: dim_area[area]; Colunas: dim_tempo[nome_mes]; Valores: [% da Média Mensal] |

Interações editadas: p1_v3_areas → p1_v2_linha: DataFilter; p1_v3_areas → p1_v5_calor: DataFilter; p1_v3_areas → p1_v1_kpis: DataFilter; p1_v3_areas → p1_v4_mapa: HighlightFilter; p1_v5_calor → p1_v2_linha: NoFilter.

### Tecnologias & Mix

| Visual | Tipo | Título / pergunta | Campos |
|---|---|---|---|
| p2_nav | Navegador de páginas |  |  |
| p2_limpar | Botão |  (ação: ClearAllSlicers) |  |
| p2_seg_mes | Segmentação |  (sincronizada: grupo Mes) | Valores: dim_tempo[nome_mes] |
| p2_seg_familia | Segmentação |  (sincronizada: grupo Familia) | Valores: dim_area[familia] |
| p2_seg_fonte | Segmentação |  (sincronizada: grupo Fonte, oculta nesta página) | Valores: dim_fonte[fonte] |
| p2_v5_kpis | Cartão de várias linhas | Quanto as vagas pedem das linguagens-base do mercado? | Valores: [% Vagas Pedem Python], [% Vagas Pedem SQL], [Skills por Vaga], [Anúncios com Skills] |
| p2_v1_top10 | Barras clusterizadas | Quais são as 10 tecnologias mais pedidas nos anúncios? | Eixo/Categoria: dim_tecnologia[tecnologia]; Valores (Y): [% Vagas que Pedem (Top 10)]; Dicas: [Menções de Tecnologia], [Ranking Tecnologia] |
| p2_v3_treemap | Treemap | Qual o peso de cada categoria técnica nas menções? | Categoria: dim_tecnologia[tipo]; Detalhes: dim_tecnologia[tecnologia]; Valores: [Menções de Tecnologia] |
| p2_v4_dispersao | Dispersão | Áreas que pedem mais tecnologias oferecem mais remoto? -- dica: Dica Área | Eixo/Categoria: dim_area[area]; Legenda: dim_area[familia]; Eixo X: [Skills por Vaga]; Valores (Y): [% Remoto (Vagas)]; Tamanho: [Anúncios] |
| p2_v2_matriz | Matriz | Como a demanda por categoria técnica muda entre as famílias de áreas? | Linhas: dim_tecnologia[tipo], dim_tecnologia[tecnologia]; Colunas: dim_area[familia]; Valores: [% Vagas que Pedem] |

Interações editadas: p2_v1_top10 → p2_v4_dispersao: DataFilter; p2_v3_treemap → p2_v4_dispersao: DataFilter.

### Remoto & Global

| Visual | Tipo | Título / pergunta | Campos |
|---|---|---|---|
| p3_nav | Navegador de páginas |  |  |
| p3_limpar | Botão |  (ação: ClearAllSlicers) |  |
| p3_seg_mes | Segmentação |  (sincronizada: grupo Mes) | Valores: dim_tempo[nome_mes] |
| p3_seg_area | Segmentação |  | Valores: dim_area[area] |
| p3_seg_fonte | Segmentação |  (sincronizada: grupo Fonte, oculta nesta página) | Valores: dim_fonte[fonte] |
| p3_v0_aviso | Cartão |  | Valores: [Status Dados Globais] |
| p3_v4_kpis | Cartão de várias linhas | O trabalho remoto anunciado acompanha a realidade dos profissionais? | Valores: [% Remoto (Vagas)], [% Remoto (Profissionais)], [Gap Remoto (p.p.)], [Vagas Globais] |
| p3_v1_remoto_area | Barras clusterizadas | Em que áreas as vagas oferecem menos remoto do que os profissionais têm? -- dica: Dica Área | Eixo/Categoria: dim_area[area]; Valores (Y): [% Remoto (Vagas)], [% Remoto (Profissionais)]; Dicas: [Gap Remoto (p.p.)], [Anúncios], [Respondentes] |
| p3_v2_global | Barras clusterizadas | Que tecnologias pesam mais nas vagas remotas internacionais do que no Brasil? | Eixo/Categoria: dim_tecnologia[tecnologia]; Valores (Y): [% Vagas que Pedem (com Demanda Global)], [% Vagas Globais que Pedem]; Dicas: [Gap Global (p.p.)] |
| p3_v5_categorias | Barras clusterizadas | Que tipo de vaga remota internacional está aberta? | Eixo/Categoria: fato_vaga_global[categoria]; Valores (Y): [Vagas Globais] |
| p3_v3_modalidade | Matriz | Como os anúncios e os profissionais se dividem por modalidade? | Linhas: dim_modalidade[modalidade]; Valores: [Anúncios], [% do Total de Modalidades], [Respondentes] |

Interações editadas: p3_v3_modalidade → p3_v1_remoto_area: NoFilter; p3_v3_modalidade → p3_v4_kpis: NoFilter; p3_v1_remoto_area → p3_v2_global: DataFilter.

### Detalhe da Área -- detalhamento (drill-through) por `dim_area[area]`

| Visual | Tipo | Título / pergunta | Campos |
|---|---|---|---|
| p4_voltar | Botão |  (ação: Back) |  |
| p4_v1_kpis | Cartão de várias linhas | fx [Título Detalhe Área] | Valores: [Anúncios], [Vagas Distintas], [Empresas Anunciantes], [% Remoto (Vagas)], [Skills por Vaga] |
| p4_v2_top10 | Barras clusterizadas | Quais tecnologias esta área mais pede? | Eixo/Categoria: dim_tecnologia[tecnologia]; Valores (Y): [% Vagas que Pedem (Top 10)] |
| p4_v3_senioridade | Colunas clusterizadas | Para que nível de carreira são as vagas desta área? | Eixo/Categoria: dim_senioridade[senioridade]; Valores (Y): [Anúncios]; Dicas: [Salário Médio (Pesquisa)] |
| p4_v4_modalidade | Matriz | Como as vagas desta área se dividem por modalidade? | Linhas: dim_modalidade[modalidade]; Valores: [Anúncios], [% do Total de Modalidades] |

### Dica Área -- dica de ferramenta (320 × 240) por `dim_area[area]` (oculta)

| Visual | Tipo | Título / pergunta | Campos |
|---|---|---|---|
| p5_v1_dica | Cartão de várias linhas | fx [Título Dica Área] | Valores: [Anúncios], [% Remoto (Vagas)], [Skills por Vaga], [Respondentes], [Salário Médio (Pesquisa)] |

### Conferência (oculta)

| Visual | Tipo | Título / pergunta | Campos |
|---|---|---|---|
| p6_v1_conf | Cartão de várias linhas | Todas as medidas Conf devem ser 0, exceto as contagens de linhas (9.564 / 62.796 / 8.087 / 24). Compare a tabela com K4 de 05-sql/evidencias. | Valores: [Conf Linhas fato_vagas], [Conf Linhas fato_vaga_tecnologia], [Conf Linhas fato_pesquisa], [Conf Linhas fato_vaga_global], [Conf Vagas sem Fonte], [Conf Vagas sem Empresa], [Conf Vagas sem Área], [Conf Vagas sem Senioridade], [Conf Vagas sem Modalidade], [Conf Vagas sem UF], [Conf Vagas sem Data], [Conf Ponte sem Tecnologia], [Conf Ponte sem Data], [Conf Pesquisa sem Área], [Conf Pesquisa sem Senioridade], [Conf Pesquisa sem Modalidade], [Conf Pesquisa sem UF], [Conf Global sem Tecnologia], [Conf PK Duplicada], [Conf Dif Skills] |
| p6_v2_k4 | Tabela | Os anúncios por fonte batem com a K4 da Etapa IV? | Valores: dim_fonte[cod_fonte], dim_fonte[fonte], [Anúncios], [Vagas Distintas], [Empresas Anunciantes], [Anúncios com Skills], [Menções de Tecnologia] |
| p6_v3_k5 | Cartão de várias linhas | Os KPIs batem com a K5 da Etapa IV (Gabarito da Etapa III)? | Valores: [Anúncios], [Vagas Distintas], [% Repostagem], [Empresas Anunciantes], [% Remoto (Vagas)], [% Modalidade Informada], [Anúncios com Skills], [Menções de Tecnologia], [Skills por Vaga], [% Vagas Pedem Python], [% Vagas Pedem SQL], [Respondentes], [Salário Médio (Pesquisa)], [Salário Mediano (Pesquisa)], [Salário Júnior (Pesquisa)], [Variação Salarial 2024-2025 %], [% Remoto (Profissionais)], [Gap Remoto (p.p.)], [% Usa Python (Profissionais)], [% Usa SQL (Profissionais)] |
