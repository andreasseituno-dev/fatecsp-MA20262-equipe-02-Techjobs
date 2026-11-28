# Resultado das consultas de validação DAX (Etapa V)

Executado por `scripts/conferir_dax.py` em 28/11/2026 02:41.

**Onde rodou:** motor DAX do **Power Pivot (Excel)**, o mesmo VertiPaq do Power BI. As 13 views foram carregadas de `techjobs.db`, e os 19 relacionamentos e as medidas foram lidos do `model.bim` do projeto. As consultas são as de `dax/validacao.dax`, sem alteração.

Motor: 13.0.1700.1121 (Analysis Services 13.0 = Excel 2016/2019). Esse motor não tem SELECTEDVALUE nem ISINSCOPE, que o Power BI tem. Só neste teste, as medidas abaixo foram executadas com os equivalentes HASONEVALUE/VALUES; no modelo do painel elas ficam como no guia: Ranking Tecnologia, Título Dica Área, Título Detalhe Área, Cor Família, Título Executiva, Ranking Tecnologia.

Este teste não substitui a rodada no Power BI Desktop. Depois de abrir o `.pbip` e clicar em **Atualizar**, cole `dax/validacao.dax` na exibição [DAX] e confira com `validacao_esperada.md`.

## Resumo

| Consulta | SQL | Linhas DAX | Linhas SQL | Células diferentes |
|---|---|---|---|---|
| V-K4 | K4 | 10 | 10 | 0 |
| V-K5 | K5 | 1 | 1 | 0 |
| V-C1 | C1 | 10 | 10 | 0 |
| V-TOP10 | C1 | 10 | 10 | 0 |
| V-C2 | C2 | 37 | 37 | 0 |
| V-C3 | C3 | 8 | 8 | 0 |
| V-C4 | C4 | 15 | 15 | 0 |
| V-C5 | C5 | 15 | 15 | 0 |
| V-C6 | C6 | 18 | 18 | 0 |
| V-CONF | K1/K3 | 1 | 1 | 0 |

**APROVADO**: 0 célula(s) diferente(s), 0 falha(s) de execução.

## V-K4 (= K4) Batimento com a Etapa 3 por fonte (aba Gabarito, quadro 1 / TD_Validacao)

Resultado DAX:

| cod_fonte | fonte | anuncios | vagas_distintas | empresas | anuncios_com_skills | mencoes |
|---|---|---|---|---|---|---|
| FT01 | LinkedIn | 6109 | 5145 | 2607 | 5756 | 42092 |
| FT02 | Gupy | 750 | 711 | 387 | 744 | 6174 |
| FT03 | Sólides | 869 | 826 | 525 | 827 | 5303 |
| FT04 | InfoJobs | 987 | 922 | 473 | 901 | 5119 |
| FT05 | Jobbol | 306 | 304 | 206 | 265 | 1588 |
| FT06 | Vagas.com | 198 | 194 | 92 | 190 | 1145 |
| FT07 | Recrutei | 178 | 165 | 56 | 154 | 852 |
| FT08 | Abler | 156 | 149 | 88 | 134 | 435 |
| FT09 | GeekHunter | 3 | 3 | 2 | 3 | 31 |
| FT10 | Trampos | 8 | 8 | 7 | 7 | 57 |

## V-K5 (= K5) KPIs: devem ser iguais as medidas DAX da Etapa 3 (aba Gabarito, quadro 11)

Resultado DAX:

| anuncios | vagas_distintas | empresas_anunciantes | pct_repostagem | anuncios_remotos | anuncios_com_modalidade | pct_remoto_vagas | pct_modalidade_informada | anuncios_com_skills | mencoes_de_tecnologia | skills_por_vaga | pct_vagas_pedem_python | pct_vagas_pedem_sql | n_respondentes | salario_medio | salario_mediano | salario_junior | variacao_salarial | pct_remoto_profissionais | gap_remoto | pct_usa_python | pct_usa_sql |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 9564 | 8278 | 4171 | 0.129862 | 834 | 5807 | 0.14362 | 0.607173 | 8981 | 62796 | 6.992094 | 0.134283 | 0.196637 | 8087 | 12503.83 | 10000 | 4163.24 | 0.099477 | 0.432917 | 0.289297 | 0.855685 | 0.86378 |

## V-C1 (= C1) Ranking das 10 tecnologias mais pedidas (KPI Ranking de Tecnologias)

Resultado DAX:

| cod_tecnologia | tecnologia | tipo | mencoes | pct_vagas_que_pedem |
|---|---|---|---|---|
| T001 | Hardware | Suporte & hardware | 2437 | 27.1 |
| T002 | Redes de Computadores | Infraestrutura & redes | 1909 | 21.3 |
| T003 | Inglês | Idiomas | 1801 | 20.1 |
| T004 | Banco de Dados | Banco de dados | 1797 | 20 |
| T006 | SQL | Linguagem de programação | 1766 | 19.7 |
| T005 | Windows | Suporte & hardware | 1762 | 19.6 |
| T007 | Pacote Office | Produtividade & office | 1665 | 18.5 |
| T008 | Sistemas Operacionais | Suporte & hardware | 1600 | 17.8 |
| T009 | Gestão de Chamados | Suporte & hardware | 1431 | 15.9 |
| T010 | Git | Cloud & DevOps | 1316 | 14.7 |

## V-TOP10 (= C1) Ranking das 10 tecnologias mais pedidas (KPI Ranking de Tecnologias)

Resultado DAX:

| tecnologia | ranking | pct_vagas_que_pedem |
|---|---|---|
| Hardware | 1 | 27.1 |
| Redes de Computadores | 2 | 21.3 |
| Inglês | 3 | 20.1 |
| Banco de Dados | 4 | 20 |
| SQL | 5 | 19.7 |
| Windows | 6 | 19.6 |
| Pacote Office | 7 | 18.5 |
| Sistemas Operacionais | 8 | 17.8 |
| Gestão de Chamados | 9 | 15.9 |
| Git | 10 | 14.7 |

## V-C2 (= C2) Anuncios por fonte e mes, com a participacao de cada fonte no mes

Resultado DAX:

| cod_fonte | fonte | ano_mes | anuncios | pct_do_mes |
|---|---|---|---|---|
| FT01 | LinkedIn | 2026-07 | 411 | 49.8 |
| FT01 | LinkedIn | 2026-08 | 1261 | 60.9 |
| FT01 | LinkedIn | 2026-09 | 2256 | 66.4 |
| FT01 | LinkedIn | 2026-10 | 2181 | 66.7 |
| FT02 | Gupy | 2026-07 | 130 | 15.8 |
| FT02 | Gupy | 2026-08 | 209 | 10.1 |
| FT02 | Gupy | 2026-09 | 225 | 6.6 |
| FT02 | Gupy | 2026-10 | 186 | 5.7 |
| FT03 | Sólides | 2026-07 | 138 | 16.7 |
| FT03 | Sólides | 2026-08 | 256 | 12.4 |
| FT03 | Sólides | 2026-09 | 264 | 7.8 |
| FT03 | Sólides | 2026-10 | 211 | 6.5 |
| FT04 | InfoJobs | 2026-07 | 89 | 10.8 |
| FT04 | InfoJobs | 2026-08 | 199 | 9.6 |
| FT04 | InfoJobs | 2026-09 | 359 | 10.6 |
| FT04 | InfoJobs | 2026-10 | 340 | 10.4 |
| FT05 | Jobbol | 2026-08 | 23 | 1.1 |
| FT05 | Jobbol | 2026-09 | 81 | 2.4 |
| FT05 | Jobbol | 2026-10 | 202 | 6.2 |
| FT06 | Vagas.com | 2026-07 | 32 | 3.9 |
| FT06 | Vagas.com | 2026-08 | 44 | 2.1 |
| FT06 | Vagas.com | 2026-09 | 74 | 2.2 |
| FT06 | Vagas.com | 2026-10 | 48 | 1.5 |
| FT07 | Recrutei | 2026-08 | 40 | 1.9 |
| FT07 | Recrutei | 2026-09 | 80 | 2.4 |
| FT07 | Recrutei | 2026-10 | 58 | 1.8 |
| FT08 | Abler | 2026-07 | 23 | 2.8 |
| FT08 | Abler | 2026-08 | 33 | 1.6 |
| FT08 | Abler | 2026-09 | 58 | 1.7 |
| FT08 | Abler | 2026-10 | 42 | 1.3 |
| FT09 | GeekHunter | 2026-07 | 1 | 0.1 |
| FT09 | GeekHunter | 2026-08 | 1 | 0 |
| FT09 | GeekHunter | 2026-09 | 1 | 0 |
| FT10 | Trampos | 2026-07 | 1 | 0.1 |
| FT10 | Trampos | 2026-08 | 4 | 0.2 |
| FT10 | Trampos | 2026-09 | 2 | 0.1 |
| FT10 | Trampos | 2026-10 | 1 | 0 |

## V-C3 (= C3) Salario medio da pesquisa por senioridade e edicao, ao lado da oferta

Resultado DAX:

| senioridade | ordem | anuncios_vagas | n_respondentes | salario_medio_2024 | salario_medio_2025 | salario_medio |
|---|---|---|---|---|---|---|
| Aprendiz | 1 | 135 | 0 |  |  |  |
| Estágio | 2 | 2593 | 0 |  |  |  |
| Trainee | 3 | 107 | 0 |  |  |  |
| Júnior | 4 | 6729 | 1386 | 4164.75 | 4160.71 | 4163.24 |
| Pleno | 5 | 0 | 2151 | 8049.96 | 8298.71 | 8139.59 |
| Sênior | 6 | 0 | 2430 | 14591.13 | 14469.7 | 14548.25 |
| Especialista | 7 | 0 | 349 |  | 20028.65 | 20028.65 |
| Gestão | 8 | 0 | 1771 | 19935.17 | 20200.41 | 20043.9 |

## V-C4 (= C4) Cruzamento com o fator externo: % das vagas locais x % das vagas

Resultado DAX:

| cod_tecnologia | tecnologia | tipo | vagas_locais | pct_local | vagas_globais | pct_global | gap_pp |
|---|---|---|---|---|---|---|---|
| T012 | Python | Linguagem de programação | 1206 | 13.4 | 10 | 41.7 | 28.2 |
| T003 | Inglês | Idiomas | 1801 | 20.1 | 8 | 33.3 | 13.3 |
| T006 | SQL | Linguagem de programação | 1766 | 19.7 | 7 | 29.2 | 9.5 |
| T010 | Git | Cloud & DevOps | 1316 | 14.7 | 6 | 25 | 10.3 |
| T039 | AWS | Cloud & DevOps | 505 | 5.6 | 6 | 25 | 19.4 |
| T051 | Docker | Cloud & DevOps | 377 | 4.2 | 6 | 25 | 20.8 |
| T056 | PostgreSQL | Banco de dados | 333 | 3.7 | 5 | 20.8 | 17.1 |
| T101 | Kubernetes | Cloud & DevOps | 155 | 1.7 | 5 | 20.8 | 19.1 |
| T015 | JavaScript | Linguagem de programação | 952 | 10.6 | 4 | 16.7 | 6.1 |
| T016 | Linux | Infraestrutura & redes | 892 | 9.9 | 4 | 16.7 | 6.7 |
| T053 | TypeScript | Linguagem de programação | 357 | 4 | 3 | 12.5 | 8.5 |
| T127 | Terraform | Cloud & DevOps | 82 | 0.9 | 3 | 12.5 | 11.6 |
| T013 | Excel | Produtividade & office | 1216 | 13.5 | 2 | 8.3 | -5.2 |
| T038 | Azure | Cloud & DevOps | 519 | 5.8 | 2 | 8.3 | 2.6 |
| T047 | React | Framework / Biblioteca | 396 | 4.4 | 2 | 8.3 | 3.9 |

## V-C5 (= C5) Excecoes: areas e meses com oferta abaixo de 50% da media mensal da

Resultado DAX:

| cod_area | area | ano_mes | anuncios | media_mensal_area | pct_da_media |
|---|---|---|---|---|---|
| A01 | Engenharia de Software | 2026-07 | 100 | 329.8 | 30.3 |
| A02 | Backend | 2026-07 | 40 | 123.3 | 32.5 |
| A03 | Frontend | 2026-07 | 8 | 33.3 | 24.1 |
| A04 | Fullstack | 2026-07 | 19 | 58.3 | 32.6 |
| A05 | Mobile | 2026-07 | 6 | 15.3 | 39.3 |
| A06 | Data | 2026-07 | 47 | 156.8 | 30 |
| A08 | DevOps | 2026-07 | 9 | 35.3 | 25.5 |
| A09 | Infraestrutura / Redes | 2026-07 | 84 | 211 | 39.8 |
| A10 | Suporte Técnico | 2026-07 | 265 | 750.5 | 35.3 |
| A11 | Service Desk / Help Desk | 2026-07 | 31 | 162 | 19.1 |
| A13 | Hardware / Eletrônica | 2026-07 | 14 | 57.3 | 24.5 |
| A15 | Segurança | 2026-07 | 27 | 68.8 | 39.3 |
| A16 | Sistemas / ERP | 2026-07 | 21 | 68.3 | 30.8 |
| A17 | Design / UI / UX | 2026-07 | 12 | 29 | 41.4 |
| A18 | Outros/TI Geral | 2026-07 | 44 | 114.5 | 38.4 |

## V-C6 (= C6) Trabalho remoto: oferta (vagas) x realidade dos profissionais (pesquisa)

Resultado DAX:

| cod_area | area | anuncios | pct_remoto_vagas | n_respondentes | pct_remoto_profissionais | gap_remoto_pp |
|---|---|---|---|---|---|---|
| A10 | Suporte Técnico | 3002 | 5.3 | 133 | 24.8 | 19.5 |
| A01 | Engenharia de Software | 1319 | 18.8 | 228 | 47.8 | 29 |
| A09 | Infraestrutura / Redes | 844 | 5 | 0 |  |  |
| A11 | Service Desk / Help Desk | 648 | 8.8 | 0 |  |  |
| A06 | Data | 627 | 16.4 | 6965 | 44.4 | 28 |
| A02 | Backend | 493 | 50.8 | 0 |  |  |
| A18 | Outros/TI Geral | 458 | 13.2 | 552 | 22.3 | 9.1 |
| A12 | Field Service / Hardware | 347 | 0.6 | 0 |  |  |
| A14 | QA | 278 | 26.2 | 0 |  |  |
| A15 | Segurança | 275 | 6.1 | 0 |  |  |
| A16 | Sistemas / ERP | 273 | 22.3 | 0 |  |  |
| A04 | Fullstack | 233 | 29.5 | 0 |  |  |
| A13 | Hardware / Eletrônica | 229 | 1 | 0 |  |  |
| A08 | DevOps | 141 | 18.8 | 0 |  |  |
| A03 | Frontend | 133 | 63.5 | 0 |  |  |
| A17 | Design / UI / UX | 116 | 9.8 | 0 |  |  |
| A07 | Inteligência Artificial | 87 | 23.8 | 209 | 67.9 | 44.1 |
| A05 | Mobile | 61 | 37.5 | 0 |  |  |

## V-CONF (= K1/K3) Contagens de linhas e órfãs

Resultado DAX:

| linhas_vagas | linhas_ponte | linhas_pesquisa | linhas_global | vagas_sem_fonte | vagas_sem_empresa | vagas_sem_area | vagas_sem_senioridade | vagas_sem_modalidade | vagas_sem_uf | vagas_sem_data | ponte_sem_tecnologia | ponte_sem_data | pesquisa_sem_area | pesquisa_sem_senioridade | pesquisa_sem_modalidade | pesquisa_sem_uf | global_sem_tecnologia | pk_duplicada | dif_skills |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 9564 | 62796 | 8087 | 24 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

## Todas as medidas no total do modelo (CUBEVALUE)

Prova de que cada uma das medidas calcula sem erro. As medidas que dependem de contexto, como [Ranking Tecnologia], ficam vazias no total.

| Medida | Valor no total |
|---|---|
| % da Média Mensal | 4 |
| % do Total de Modalidades | 1 |
| % Modalidade Informada | 0.607173 |
| % Remoto (Profissionais) | 0.432917 |
| % Remoto (Vagas) | 0.14362 |
| % Repostagem | 0.129862 |
| % Usa Python (Profissionais) | 0.855685 |
| % Usa SQL (Profissionais) | 0.86378 |
| % Vagas Globais que Pedem | 1 |
| % Vagas Pedem Python | 0.134283 |
| % Vagas Pedem SQL | 0.196637 |
| % Vagas que Pedem | 1 |
| % Vagas que Pedem (com Demanda Global) | 1 |
| % Vagas que Pedem (Top 10) |  |
| Anúncios | 9564 |
| Anúncios Acumulados no Ano | 9564 |
| Anúncios com Modalidade | 5807 |
| Anúncios com Skills | 8981 |
| Anúncios Mês Anterior | 6295 |
| Anúncios Remotos | 834 |
| Conf Dif Skills | 0 |
| Conf Global sem Tecnologia | 0 |
| Conf Linhas fato_pesquisa | 8087 |
| Conf Linhas fato_vaga_global | 24 |
| Conf Linhas fato_vaga_tecnologia | 62796 |
| Conf Linhas fato_vagas | 9564 |
| Conf Pesquisa sem Área | 0 |
| Conf Pesquisa sem Modalidade | 0 |
| Conf Pesquisa sem Senioridade | 0 |
| Conf Pesquisa sem UF | 0 |
| Conf PK Duplicada | 0 |
| Conf Ponte sem Data | 0 |
| Conf Ponte sem Tecnologia | 0 |
| Conf Vagas sem Área | 0 |
| Conf Vagas sem Data | 0 |
| Conf Vagas sem Empresa | 0 |
| Conf Vagas sem Fonte | 0 |
| Conf Vagas sem Modalidade | 0 |
| Conf Vagas sem Senioridade | 0 |
| Conf Vagas sem UF | 0 |
| Cor % da Média Mensal | #A9D6A3 |
| Cor Família | #7F7F7F |
| Cresc. MoM % | 0.519301 |
| Empresas Anunciantes | 4171 |
| Gap Global (p.p.) | 0 |
| Gap Remoto (p.p.) | 0.289297 |
| Latitude UF | -30.0346 |
| Longitude UF | -67.8243 |
| Média Mensal da Área | 2391 |
| Menções de Tecnologia | 62796 |
| Menções Globais | 118 |
| Período Selecionado | Anúncios publicados de 01/07/2026 a 31/10/2026 |
| Ranking Tecnologia |  |
| Respondentes | 8087 |
| Salário Júnior (Pesquisa) | 4163.2395 |
| Salário Mediano (Pesquisa) | 10000 |
| Salário Médio (Pesquisa) | 12503.8333 |
| Skills por Vaga | 6.992094 |
| Status Dados Globais | Vagas globais SIMULADAS -- etapa de APIs pendente (não tire conclusões) |
| Título Detalhe Área | Por que a área selecionada está assim? |
| Título Dica Área | Várias áreas |
| Título Executiva | Como está a oferta de vagas de TI? -- todas as áreas |
| Vagas Distintas | 8278 |
| Vagas Globais | 24 |
| Vagas Globais com Skills | 24 |
| Variação Salarial 2024-2025 % | 0.099477 |
