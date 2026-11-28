# Modelo relacional -- TechJobs_03_PowerPivot.xlsx

Origem dos dados: `MA2026-entrega-parcial/02-powerquery/TechJobs_02_PowerQuery.xlsx`
(parâmetro `pArquivoEtapa2`). Nenhum dado é digitado nesta etapa.

## Tabelas

| Tabela | Tipo | Grão (1 linha =) | Chave primária | Linhas |
|---|---|---|---|---|
| fVagas | fato | anúncio de vaga | ID_Vaga | 9.564 |
| fVagaTecnologia | fato (ponte) | tecnologia pedida em um anúncio | (ID_Vaga, Cod_Tecnologia) | 62.796 |
| fPesquisa | fato | profissional que respondeu à pesquisa | ID_Resposta | 8.087 |
| dFonte | dimensão | portal de vagas | Cod_Fonte | 10 |
| dEmpresa | dimensão | empresa anunciante | Cod_Empresa | 4.652 |
| dArea | dimensão | área de atuação em TI | Cod_Area | 18 |
| dSenioridade | dimensão | nível de senioridade | Senioridade | 8 |
| dModalidade | dimensão | modalidade de trabalho | Modalidade | 4 |
| dUF | dimensão | UF (mais BR, EX e ND) | UF | 30 |
| dTecnologia | dimensão | tecnologia/competência | Cod_Tecnologia | 328 |
| dCalendario | dimensão | dia (01/07 a 31/10/2026) | Data | 123 |
| Rejeitados | auditoria | registro de vaga descartado | -- | 1.485 |
| Rejeitados_Pesquisa | auditoria | resposta descartada | -- | 625 |

## Relacionamentos (N:1, filtro em direção única)

| # | Lado N (FK) | Lado 1 (PK) | Ativo |
|---|---|---|---|
| R1 | fVagas[Cod_Fonte] | dFonte[Cod_Fonte] | sim |
| R2 | fVagas[Cod_Empresa] | dEmpresa[Cod_Empresa] | sim |
| R3 | fVagas[Cod_Area] | dArea[Cod_Area] | sim |
| R4 | fVagas[Senioridade] | dSenioridade[Senioridade] | sim |
| R5 | fVagas[Modalidade] | dModalidade[Modalidade] | sim |
| R6 | fVagas[UF] | dUF[UF] | sim |
| R7 | fVagas[Data_Publicacao] | dCalendario[Data] | sim |
| R8 | fVagaTecnologia[Cod_Tecnologia] | dTecnologia[Cod_Tecnologia] | sim |
| R9 | fVagaTecnologia[Cod_Fonte] | dFonte[Cod_Fonte] | sim |
| R10 | fVagaTecnologia[Cod_Area] | dArea[Cod_Area] | sim |
| R11 | fVagaTecnologia[Senioridade] | dSenioridade[Senioridade] | sim |
| R12 | fVagaTecnologia[Modalidade] | dModalidade[Modalidade] | sim |
| R13 | fVagaTecnologia[UF] | dUF[UF] | sim |
| R14 | fVagaTecnologia[Data_Publicacao] | dCalendario[Data] | sim |
| R15 | fPesquisa[Cod_Area] | dArea[Cod_Area] | sim |
| R16 | fPesquisa[Senioridade] | dSenioridade[Senioridade] | sim |
| R17 | fPesquisa[Modalidade] | dModalidade[Modalidade] | sim |
| R18 | fPesquisa[UF] | dUF[UF] | sim |

- `dCalendario` é a tabela de datas do modelo (coluna `Data`), ligada às duas fatos de vagas por
  `Data_Publicacao` (passo 3 da aba LEIA-ME: marcar como Tabela de Datas e classificar meses e dias pela ordem).
- `fPesquisa` não se liga a `dCalendario`: as respostas são de 2024-2025, fora do recorte das vagas.
- Duas fatos nunca se ligam diretamente; `fVagas`, `fVagaTecnologia` e `fPesquisa` se encontram pelas
  dimensões compartilhadas (área, senioridade, modalidade, UF).
- `Rejeitados` e `Rejeitados_Pesquisa` ficam fora da estrela (só conferência).
- Previsto: vagas globais (API Remotive) -- implementadas no banco da Etapa 4 como dado simulado.

## Medidas

45 medidas DAX em `fVagas`, documentadas em [`../dax/medidas_preliminares.dax`](../dax/medidas_preliminares.dax).
