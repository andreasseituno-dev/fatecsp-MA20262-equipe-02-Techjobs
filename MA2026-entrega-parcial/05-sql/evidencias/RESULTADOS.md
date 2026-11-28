# Evidencias da Etapa 4 -- Banco de Dados & SQL

Banco `techjobs.db` montado por `scripts/montar_banco.py` em 28/11/2026 02:41 (SQLite 3.50.4).

## Importacao dos CSVs (staging)

| tabela | arquivo | linhas |
|---|---|---|
| stg_vagas | csv/fVagas.csv | 9564 |
| stg_vaga_tecnologia | csv/fVagaTecnologia.csv | 62796 |
| stg_pesquisa | csv/fPesquisa.csv | 8087 |
| stg_fonte | csv/dFonte.csv | 10 |
| stg_empresa | csv/dEmpresa.csv | 4652 |
| stg_area | csv/dArea.csv | 18 |
| stg_senioridade | csv/dSenioridade.csv | 8 |
| stg_modalidade | csv/dModalidade.csv | 4 |
| stg_uf | csv/dUF.csv | 30 |
| stg_tecnologia | csv/dTecnologia.csv | 328 |
| stg_uf_coord | csv/ref_uf_coordenadas.csv | 27 |

## Diagnostico da staging (antes da carga)

Script: `techjobs_diagnostico.sql`

### D1) Linhas importadas por tabela de staging (comparar com a aba Conferencia da Etapa 2)

| tabela | linhas |
|---|---|
| stg_vagas | 9564 |
| stg_vaga_tecnologia | 62796 |
| stg_pesquisa | 8087 |
| stg_fonte | 10 |
| stg_empresa | 4652 |
| stg_area | 18 |
| stg_senioridade | 8 |
| stg_modalidade | 4 |
| stg_uf | 30 |
| stg_tecnologia | 328 |
| stg_uf_coord | 27 |

### D2) Chaves duplicadas (viraram PK no banco)

| teste | ocorrencias |
|---|---|
| ID_Vaga repetido | 0 |
| Par vaga x tecnologia repetido | 0 |
| ID_Resposta repetido | 0 |
| Cod_Empresa repetido | 0 |
| Nome de empresa repetido | 0 |
| Cod_Tecnologia repetido | 0 |
| Nome de tecnologia repetido | 0 |

### D3) Campos obrigatorios vazios

| teste | ocorrencias |
|---|---|
| Vaga sem data/fonte/empresa/area/titulo | 0 |
| Resposta sem cargo/faixa/salario | 0 |

### D4) Datas fora do padrao dd/mm/aaaa ou fora do recorte 01/07 a 31/10/2026

| teste | ocorrencias |
|---|---|
| Data de publicacao invalida | 0 |
| Publicacao fora do recorte | 0 |
| Data de resposta invalida | 0 |

### D5) Codigos que nao existem nos cadastros (viraram FK no banco)

| teste | ocorrencias |
|---|---|
| Vaga com fonte inexistente | 0 |
| Vaga com empresa inexistente | 0 |
| Vaga com area inexistente | 0 |
| Vaga com senioridade inexistente | 0 |
| Vaga com modalidade inexistente | 0 |
| Vaga com UF inexistente | 0 |
| Ligacao com vaga inexistente | 0 |
| Ligacao com tecnologia inexistente | 0 |
| Resposta com area inexistente | 0 |
| Resposta com UF inexistente | 0 |
| Resposta com senioridade inexistente | 0 |
| Resposta com modalidade inexistente | 0 |
| Coordenada de UF inexistente | 0 |

### D6) Dependencias transitivas que o banco normaliza: devem ser funcoes (1 valor)

| teste | ocorrencias |
|---|---|
| Faixa com mais de um salario | 0 |
| Salario em mais de uma faixa | 0 |
| Cargo com mais de uma area | 0 |
| Qtd_Skills diferente das ligacoes da vaga | 0 |
| Chave_Empresa diferente do nome em maiusculas | 0 |

## Consultas de analise

Script: `techjobs_consultas.sql`

### C1) Ranking das 10 tecnologias mais pedidas (KPI Ranking de Tecnologias)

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

### C2) Anuncios por fonte e mes, com a participacao de cada fonte no mes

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

### C3) Salario medio da pesquisa por senioridade e edicao, ao lado da oferta

| senioridade | ordem | anuncios_vagas | respondentes | salario_medio_2024 | salario_medio_2025 | salario_medio |
|---|---|---|---|---|---|---|
| Aprendiz | 1 | 135 | 0 |  |  |  |
| Estágio | 2 | 2593 | 0 |  |  |  |
| Trainee | 3 | 107 | 0 |  |  |  |
| Júnior | 4 | 6729 | 1386 | 4164.75 | 4160.71 | 4163.24 |
| Pleno | 5 | 0 | 2151 | 8049.96 | 8298.71 | 8139.59 |
| Sênior | 6 | 0 | 2430 | 14591.13 | 14469.7 | 14548.25 |
| Especialista | 7 | 0 | 349 |  | 20028.65 | 20028.65 |
| Gestão | 8 | 0 | 1771 | 19935.17 | 20200.41 | 20043.9 |

### C4) Cruzamento com o fator externo: % das vagas locais x % das vagas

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

### C5) Excecoes: areas e meses com oferta abaixo de 50% da media mensal da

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

### C6) Trabalho remoto: oferta (vagas) x realidade dos profissionais (pesquisa)

| cod_area | area | anuncios | pct_remoto_vagas | respondentes | pct_remoto_profissionais | gap_remoto_pp |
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

## Conferencia (o banco reproduz as Etapas 2 e 3?)

Script: `techjobs_conferencia.sql`

### K1) Batimento de linhas e de valores: staging (CSV da Etapa 2) x banco

| indicador | staging | banco | diferenca |
|---|---|---|---|
| Anúncios de vagas | 9564 | 9564 | 0 |
| Vagas distintas (Chave_Vaga) | 8278 | 8278 | 0 |
| Repostagens (recalculadas na view) | 1242 | 1242 | 0 |
| Ligações vaga x tecnologia | 62796 | 62796 | 0 |
| Soma de Qtd_Skills (recalculada na view) | 62796 | 62796 | 0 |
| Anúncios com pelo menos uma tecnologia | 8981 | 8981 | 0 |
| Respostas da pesquisa | 8087 | 8087 | 0 |
| Soma do salário estimado (R$) | 101118500 | 101118500 | 0 |
| Empresas | 4652 | 4652 | 0 |
| Anúncios coletados (soma por empresa) | 11049 | 11049 | 0 |
| Fontes | 10 | 10 | 0 |
| Áreas | 18 | 18 | 0 |
| Senioridades | 8 | 8 | 0 |
| Modalidades | 4 | 4 | 0 |
| UFs | 30 | 30 | 0 |
| Tecnologias | 328 | 328 | 0 |
| Faixas salariais distintas | 13 | 13 | 0 |
| Cargos da pesquisa distintos | 20 | 20 | 0 |
| Dias no calendário (01/07 a 31/10/2026) | 123 | 123 | 0 |

### K2) Integridade referencial: nao deve devolver NENHUMA linha

| table | rowid | parent | fkid |
|---|---|---|---|
| _(nenhuma linha)_ |  |  |  |

### K3) Orfas e inconsistencias, uma a uma: todas devem ser 0

| teste | ocorrencias |
|---|---|
| Vagas sem fonte | 0 |
| Vagas sem empresa | 0 |
| Vagas sem área | 0 |
| Vagas sem senioridade | 0 |
| Vagas sem modalidade | 0 |
| Vagas sem UF | 0 |
| Vagas fora do calendário | 0 |
| Ligações sem vaga | 0 |
| Ligações sem tecnologia | 0 |
| Ligações (staging) com cabeçalho diferente da vaga | 0 |
| Respostas sem cargo | 0 |
| Respostas sem faixa salarial | 0 |
| Respostas sem UF | 0 |
| Respostas sem senioridade | 0 |
| Respostas sem modalidade | 0 |
| Cargos sem área | 0 |
| Vagas globais sem tecnologia | 0 |
| Ligações globais sem tecnologia | 0 |

### K4) Batimento com a Etapa 3 por fonte (aba Gabarito, quadro 1 / TD_Validacao)

| cod_fonte | fonte | anuncios | anuncios_etapa3 | diferenca | vagas_distintas | empresas | anuncios_com_skills | mencoes |
|---|---|---|---|---|---|---|---|---|
| FT01 | LinkedIn | 6109 | 6109 | 0 | 5145 | 2607 | 5756 | 42092 |
| FT02 | Gupy | 750 | 750 | 0 | 711 | 387 | 744 | 6174 |
| FT03 | Sólides | 869 | 869 | 0 | 826 | 525 | 827 | 5303 |
| FT04 | InfoJobs | 987 | 987 | 0 | 922 | 473 | 901 | 5119 |
| FT05 | Jobbol | 306 | 306 | 0 | 304 | 206 | 265 | 1588 |
| FT06 | Vagas.com | 198 | 198 | 0 | 194 | 92 | 190 | 1145 |
| FT07 | Recrutei | 178 | 178 | 0 | 165 | 56 | 154 | 852 |
| FT08 | Abler | 156 | 156 | 0 | 149 | 88 | 134 | 435 |
| FT09 | GeekHunter | 3 | 3 | 0 | 3 | 2 | 3 | 31 |
| FT10 | Trampos | 8 | 8 | 0 | 8 | 7 | 7 | 57 |
| REDE | Todas as fontes | 9564 | 9564 | 0 | 8278 | 4171 | 8981 | 62796 |

### K5) KPIs: devem ser iguais as medidas DAX da Etapa 3 (aba Gabarito, quadro 11)

| indicador | banco | etapa3 | diferenca |
|---|---|---|---|
| Anúncios | 9564 | 9564 | 0 |
| Vagas Distintas | 8278 | 8278 | 0 |
| Empresas Anunciantes | 4171 | 4171 | 0 |
| % Repostagem | 0.129862 | 0.129862 | 0 |
| Anúncios Remotos | 834 | 834 | 0 |
| Anúncios com Modalidade | 5807 | 5807 | 0 |
| % Remoto (Vagas) | 0.14362 | 0.14362 | 0 |
| % Modalidade Informada | 0.607173 | 0.607173 | 0 |
| Anúncios com Skills | 8981 | 8981 | 0 |
| Menções de Tecnologia | 62796 | 62796 | 0 |
| Skills por Vaga | 6.992094 | 6.992094 | 0 |
| % Vagas Pedem Python | 0.134283 | 0.134283 | 0 |
| % Vagas Pedem SQL | 0.196637 | 0.196637 | 0 |
| Respondentes | 8087 | 8087 | 0 |
| Salário Médio (Pesquisa) | 12503.83 | 12503.83 | 0 |
| Salário Mediano (Pesquisa) | 10000 | 10000 | 0 |
| Salário Júnior (Pesquisa) | 4163.24 | 4163.24 | 0 |
| Variação Salarial 2024-2025 % | 0.099477 | 0.099477 | 0 |
| % Remoto (Profissionais) | 0.432917 | 0.432917 | 0 |
| Gap Remoto (p.p.) | 0.289297 | 0.289297 | 0 |
| % Usa Python (Profissionais) | 0.855685 | 0.855685 | 0 |
| % Usa SQL (Profissionais) | 0.86378 | 0.86378 | 0 |

## Teste das restricoes (cada comando deve ser RECUSADO)

Script: `techjobs_teste_restricoes.sql`. Cada comando roda num SAVEPOINT que e sempre desfeito.

| teste | resultado | mensagem do SQLite |
|---|---|---|
| T1 PK: ID de vaga repetido | recusado (ok) | `UNIQUE constraint failed: vaga.id_vaga` |
| T2 FK: vaga com fonte que nao existe no cadastro | recusado (ok) | `FOREIGN KEY constraint failed` |
| T3 FK: vaga publicada fora do calendario (01/07 a 31/10/2026) | recusado (ok) | `FOREIGN KEY constraint failed` |
| T4 CHECK: modalidade fora da lista | recusado (ok) | `CHECK constraint failed: ck_modalidade_lista` |
| T5 FK: ligacao com tecnologia inexistente | recusado (ok) | `FOREIGN KEY constraint failed` |
| T6 PK composta: a mesma tecnologia duas vezes no mesmo anuncio | recusado (ok) | `UNIQUE constraint failed: vaga_tecnologia.id_vaga, vaga_tecnologia.cod_tecnologia` |
| T7 UNIQUE: empresa com nome ja cadastrado | recusado (ok) | `UNIQUE constraint failed: empresa.nome` |
| T8 CHECK: indicador de uso diferente de 0/1 | recusado (ok) | `CHECK constraint failed: ck_pesquisa_usos` |
| T9 FK: apagar uma area que tem vagas (o pai nao pode sumir antes dos filhos) | recusado (ok) | `FOREIGN KEY constraint failed` |
| T10 CHECK: vaga global com origem nao prevista | recusado (ok) | `CHECK constraint failed: ck_vaga_global_fonte` |
| T11 NOT NULL: vaga sem titulo | recusado (ok) | `NOT NULL constraint failed: vaga.titulo` |
| T12 CHECK: faixa salarial com salario zero | recusado (ok) | `CHECK constraint failed: ck_faixa_salario` |

## Resultado

**APROVADO** -- D2..D6 e K3 sem ocorrencias, K1/K4/K5 com diferenca 0, K2 sem violacoes de FK e as 12 restricoes testadas recusaram o dado invalido.
