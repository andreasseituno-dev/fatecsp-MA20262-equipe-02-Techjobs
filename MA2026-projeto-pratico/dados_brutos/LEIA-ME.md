# dados_brutos — arquivos de entrada da Etapa 2 (Power Query)

O Power Query da Etapa 2 (`MA2026-entrega-parcial/02-powerquery/TechJobs_02_PowerQuery.xlsx`) lê os arquivos desta pasta. Os parâmetros `pPastaVagas` e `pPastaPesquisa` apontam para as subpastas abaixo.

| Subpasta | Arquivos esperados | Formato |
|---|---|---|
| `vagas/` | `vagas_ti_2026.csv`: coleta dos 10 portais (LinkedIn, Gupy, Sólides, InfoJobs, Jobbol, Vagas.com, Recrutei, Abler, GeekHunter, Trampos) | CSV UTF-8, separado por vírgula |
| `pesquisa_salarial/` | `state_of_data_2024.csv` e `state_of_data_2025_2026.csv` (State of Data Brazil) | CSV UTF-8, separado por vírgula |

Regras:

- **Só leitura.** O Power Query só lê; nenhum arquivo daqui é alterado. Marque-os como Somente leitura.
- **Sem intrusos.** As consultas leem todos os `.csv` de cada subpasta. Não deixe cópias, rascunhos ou versões antigas aqui. Os arquivos `LEIA-ME.md` são ignorados, porque não são `.csv`.
- Se o clone do repositório estiver em outra pasta, ajuste só o início do caminho nos parâmetros da Etapa 2, como explica o `README.md` dela.
