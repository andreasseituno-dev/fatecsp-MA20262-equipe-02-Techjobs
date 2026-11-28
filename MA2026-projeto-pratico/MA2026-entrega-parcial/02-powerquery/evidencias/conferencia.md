# Evidência -- aba Conferencia da Etapa 2

Valores lidos de `TechJobs_02_PowerQuery.xlsx` em 28/11/2026 (sem atualizar a pasta de trabalho).

## Conf_Reconciliacao -- nenhuma linha some sem explicação

| Indicador | Linhas |
|---|---|
| V1. Vagas: registros lidos | 11.049 |
| V2. Vagas: aceitos em fVagas | 9.564 |
| V3. Vagas: registrados em Rejeitados | 1.485 |
| V4. Vagas: diferença (V1 - V2 - V3) = 0 | 0 |
| V5. Skills das vagas aceitas sem código (= 0) | 0 |
| P1. Pesquisa: respostas lidas | 8.712 |
| P2. Pesquisa: aceitas em fPesquisa | 8.087 |
| P3. Pesquisa: registradas em Rejeitados_Pesquisa | 625 |
| P4. Pesquisa: diferença (P1 - P2 - P3) = 0 | 0 |

## Conf_Motivos -- por que cada linha foi rejeitada

| Origem | Motivo | Linhas |
|---|---|---|
| Vagas | Data fora do período | 1.254 |
| Vagas | Duplicada no mesmo dia | 124 |
| Vagas | Data ausente | 107 |
| Pesquisa | Sem faixa salarial (não está trabalhando) | 621 |
| Pesquisa | ID_Resposta repetido | 3 |
| Pesquisa | Faixa salarial inválida | 1 |

## Conf_Colunas -- colunas-alvo ausentes em cada arquivo (D10 resolvido se vazio)

| Arquivo | Colunas ausentes |
|---|---|
| vagas_ti_2026.csv | (nenhuma) |
| state_of_data_2024.csv | (nenhuma) |
| state_of_data_2025_2026.csv | (nenhuma) |

## Tabelas carregadas

| Aba | Tabela | Linhas | Colunas |
|---|---|---|---|
| fVagas | fVagas | 9.564 | 15 |
| fVagaTecnologia | fVagaTecnologia | 62.796 | 8 |
| fPesquisa | fPesquisa | 8.087 | 15 |
| Rejeitados | Rejeitados | 1.485 | 13 |
| Rejeitados_Pesquisa | Rejeitados_Pesquisa | 625 | 8 |
| dFonte | dFonte | 10 | 4 |
| dArea | dArea | 18 | 3 |
| dSenioridade | dSenioridade | 8 | 3 |
| dModalidade | dModalidade | 4 | 2 |
| dUF | dUF | 30 | 3 |
| dTecnologia | dTecnologia | 328 | 3 |
| dEmpresa | dEmpresa | 4.652 | 4 |
| Conferencia | Conf_Reconciliacao | 9 | 2 |
| Conferencia | Conf_Motivos | 6 | 3 |
| Conferencia | Conf_Colunas | 3 | 2 |
