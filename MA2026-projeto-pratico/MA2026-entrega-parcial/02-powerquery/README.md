# Etapa 2 -- Power Query (TechJobs Insight)

Consolida as bases brutas de vagas (10 portais) e da pesquisa salarial State of Data Brazil 2024 e 2025-2026,
aplica as regras de limpeza e entrega as tabelas tratadas que alimentam as Etapas 3, 4 e 5.
**Regra de ouro:** toda linha lida termina ou nas tabelas aceitas ou em `Rejeitados`, com o motivo.

## Conteúdo da pasta

| Item | O que é |
|---|---|
| `TechJobs_02_PowerQuery.xlsx` | Pasta de trabalho com as 49 consultas e as tabelas carregadas. |
| `scripts_m/*.pq` | Código M de cada consulta (um arquivo por consulta; a primeira linha é `// <Nome>`). |
| `dados_limpos/*.csv` | Cópia das tabelas tratadas em CSV UTF-8 (`;`, vírgula decimal, datas dd/mm/aaaa -- o formato do Excel pt-BR). |
| `evidencias/conferencia.md` | Valores da aba Conferencia: reconciliação, motivos de rejeição e colunas ausentes. |

## Como abrir e atualizar

1. Coloque os arquivos brutos em `MA2026-projeto-pratico/dados_brutos/` (ver o `LEIA-ME.md` de lá):
   `vagas/vagas_ti_2026.csv` e `pesquisa_salarial/state_of_data_2024.csv` e `state_of_data_2025_2026.csv`.
2. Abra o arquivo e confira os parâmetros (Dados → Obter Dados → Iniciar Editor do Power Query → grupo de parâmetros).
   Eles apontam para dentro do repositório; se o seu clone estiver em outra pasta, troque só o início do caminho.
3. Dados → **Atualizar Tudo**. Confira a aba Conferencia: as duas diferenças (V4 e P4) devem ser 0.

## Parâmetros

| Parâmetro | Valor |
|---|---|
| `pPastaVagas` | `"C:\Users\andre\Documents\fatecsp-MA20262-equipe-02-Techjobs\MA2026-projeto-pratico\dados_brutos\vagas\"` |
| `pPastaPesquisa` | `"C:\Users\andre\Documents\fatecsp-MA20262-equipe-02-Techjobs\MA2026-projeto-pratico\dados_brutos\pesquisa_salarial\"` |
| `pArquivoEtapa1` | `"C:\Users\andre\Documents\fatecsp-MA20262-equipe-02-Techjobs\MA2026-projeto-pratico\MA2026-entrega-parcial\01-excel\TechJobs_01_Excel.xlsx"` |
| `pDataInicio` | `#date(2026, 7, 1)` |
| `pDataFim` | `#date(2026, 10, 31)` |

## Consultas

| Papel | Consulta | Carga | O que faz |
|---|---|---|---|
| Parâmetro | `pPastaVagas` | só conexão | parâmetro (valor na tabela Parâmetros acima) |
| Parâmetro | `pPastaPesquisa` | só conexão | parâmetro (valor na tabela Parâmetros acima) |
| Parâmetro | `pArquivoEtapa1` | só conexão | parâmetro (valor na tabela Parâmetros acima) |
| Parâmetro | `pDataInicio` | só conexão | parâmetro (valor na tabela Parâmetros acima) |
| Parâmetro | `pDataFim` | só conexão | parâmetro (valor na tabela Parâmetros acima) |
| Função | `fnLerCsv` | só conexão | lê um CSV UTF-8 separado por vírgula (aspas padrão), promove cabeçalhos e troca "" por null |
| Função | `fnLerVagas` | só conexão | lê UM arquivo de coleta de vagas, mantém as colunas do dicionário e numera os registros |
| Função | `fnPadronizarPesquisa` | só conexão | resolve o D10 real: os códigos das perguntas mudam entre as edições 2024 e 2025-2026 |
| Função | `fnLerPesquisa` | só conexão | lê UMA edição da pesquisa State of Data, padroniza e numera as respostas |
| Função | `fnData` | só conexão | aceita data, data/hora, nº de série ou texto d-m-aaaa / aaaa-m-d (com ou sem hora depois de espaço) |
| Função | `fnLimparTexto` | só conexão | equivalente do ARRUMAR: pontas, espaços repetidos e espaço não separável (160) |
| Função | `fnValorOficial` | só conexão | devolve a grafia da lista oficial, ignorando maiúsculas/minúsculas |
| Função | `fnUF` | só conexão | localização -> UF: 1) de-para de grafias especiais; 2) regra "Cidade, UF[ e Região]"; 3) "Não identificada" |
| Função | `fnCidade` | só conexão | cidade da vaga (mesma regra da coluna Cidade da Etapa 1) |
| Função | `fnFaixaSalarial` | só conexão | "de R$ 8.001/mês a R$ 12.000/mês" -> 10000 (ponto médio); regra das faixas abertas: |
| Cadastro/lista de apoio | `cad_Etapa1` | só conexão | tudo o que existe no arquivo da Etapa 1 (abas, tabelas, nomes) |
| Cadastro/lista de apoio | `cad_DeParaFonte` | só conexão | nome da fonte na coleta -> código oficial (chave em MAIÚSCULAS) |
| Cadastro/lista de apoio | `cad_Areas` | só conexão | área da coleta -> código da área |
| Cadastro/lista de apoio | `cad_Tecnologias` | só conexão | skill -> código da tecnologia |
| Cadastro/lista de apoio | `cad_DeParaLocal` | só conexão | grafias de localização que a regra "Cidade, UF" não resolve |
| Cadastro/lista de apoio | `rec_LocalUF` | só conexão | registro {grafia em MAIÚSCULAS = UF} para busca rápida em fnUF |
| Cadastro/lista de apoio | `rec_LocalCidade` | só conexão | registro {grafia em MAIÚSCULAS = Cidade} para busca rápida em fnCidade |
| Cadastro/lista de apoio | `lst_UF` | só conexão | códigos válidos de UF (27 UFs + BR, EX, ND) |
| Cadastro/lista de apoio | `lst_Senioridade` | só conexão | valores oficiais |
| Cadastro/lista de apoio | `lst_Modalidade` | só conexão | valores oficiais |
| Cadastro/lista de apoio | `cad_CargoPesquisa` | só conexão | cargo da pesquisa -> área das vagas (dimensão compartilhada) |
| Cadastro/lista de apoio | `cad_NivelPesquisa` | só conexão | nível da pesquisa -> senioridade oficial |
| Cadastro/lista de apoio | `cad_ModeloPesquisa` | só conexão | modelo de trabalho da pesquisa -> modalidade oficial |
| Cadastro/lista de apoio | `ColunasAlvoVagas` | só conexão | colunas da coleta usadas pelo projeto (descrição, url e campos técnicos da coleta ficam de fora) |
| Cadastro/lista de apoio | `ColunasAlvoPesquisa` | só conexão | formato-alvo comum às duas edições da pesquisa |
| Cadastro/lista de apoio | `DeParaColunasPesquisa` | só conexão | código da pergunta em cada edição -> nome-alvo (D10 real entre 2024 e 2025-2026) |
| Preparação (staging) | `stg_Vagas_Bruto` | só conexão | lê TODOS os CSV da pasta de vagas e anexa |
| Preparação (staging) | `stg_Pesquisa_Bruto` | só conexão | lê as edições da pesquisa (2024 e 2025-2026), padroniza as colunas e anexa |
| Preparação (staging) | `stg_Vagas_Validas` | só conexão | todas as regras de limpeza das vagas (base de fVagas e de fVagaTecnologia) |
| Dimensão | `dFonte` | tabela (10 linhas) | dimensão (Tab_Fontes da Etapa 1) |
| Dimensão | `dArea` | tabela (18 linhas) | dimensão (Tab_Areas da Etapa 1) |
| Dimensão | `dSenioridade` | tabela (8 linhas) | dimensão (Tab_Senioridade da Etapa 1) |
| Dimensão | `dModalidade` | tabela (4 linhas) | dimensão (Tab_Modalidade da Etapa 1) |
| Dimensão | `dUF` | tabela (30 linhas) | dimensão (Tab_UF da Etapa 1) |
| Dimensão | `dTecnologia` | tabela (328 linhas) | dimensão (Tab_Tecnologias da Etapa 1) |
| Dimensão | `dEmpresa` | tabela (4.652 linhas) | dimensão construída a partir dos dados: uma linha por empresa (nome sem diferença de caixa/espaços) |
| Fato | `fVagas` | tabela (9.564 linhas) | tabela fato: um anúncio de vaga por linha (período, códigos oficiais e rastreabilidade) |
| Fato | `fVagaTecnologia` | tabela (62.796 linhas) | ponte vaga x tecnologia (skills separadas por ";" viram uma linha cada) |
| Fato | `fPesquisa` | tabela (8.087 linhas) | uma resposta da pesquisa State of Data por linha, com salário estimado e chaves compartilhadas |
| Rejeitados | `Rejeitados` | tabela (1.485 linhas) | registros de vagas lidos que NÃO chegaram a fVagas, com o motivo |
| Rejeitados | `Rejeitados_Pesquisa` | tabela (625 linhas) | respostas lidas que NÃO chegaram a fPesquisa, com o motivo |
| Conferência | `Conf_Reconciliacao` | tabela (9 linhas) | lidas = aceitas + rejeitadas, para as duas fontes (diferenças devem ser 0) |
| Conferência | `Conf_Motivos` | tabela (6 linhas) | linhas rejeitadas por origem e motivo |
| Conferência | `Conf_Colunas` | tabela (3 linhas) | colunas-alvo AUSENTES em cada arquivo (deve ficar vazio: prova de que o D10 foi resolvido) |

## Regras de rejeição (resultado atual)

| Origem | Motivo | Linhas |
|---|---|---|
| Vagas | Data fora do período | 1.254 |
| Vagas | Duplicada no mesmo dia | 124 |
| Vagas | Data ausente | 107 |
| Pesquisa | Sem faixa salarial (não está trabalhando) | 621 |
| Pesquisa | ID_Resposta repetido | 3 |
| Pesquisa | Faixa salarial inválida | 1 |

Reconciliação: vagas 11.049 lidas = 9.564 aceitas + 1.485 rejeitadas (diferença 0);
pesquisa 8.712 lidas = 8.087 aceitas + 625 rejeitadas (diferença 0).

## Pendências herdadas da Etapa 1 (aba Auditoria)

| Tipo de problema (Etapa 1) | Registros | Situação | Ação necessária |
|---|---|---|---|
| Data fora do período | 83 | Encaminhado à Etapa 2 | Publicado fora do recorte 01/07 a 31/10/2026 (meses com coleta incompleta). Sai na Etapa 2. |
| Local não informado | 52 | Verificado sem alteração | Anúncio sem localização: mantido com UF 'ND' (fora das análises por UF). |
| Possível repostagem | 50 | Verificado sem alteração | Mesma vaga publicada de novo em data posterior: mantida como anúncio; medida 'Vagas Distintas' não a conta duas vezes. |
| Duplicada no mesmo dia | 14 | Encaminhado à Etapa 2 | Mesmo título, empresa e local no mesmo dia: manter a 1ª ocorrência (Etapa 2). |
| Skills não informadas | 9 | Verificado sem alteração | Anúncio sem skills extraídas: mantido, mas não entra no ranking de tecnologias. |
| Vaga no exterior | 3 | Verificado sem alteração | Vaga fora do Brasil anunciada no portal brasileiro: mantida com UF 'EX'. |
| Data ausente | 1 | Encaminhado à Etapa 2 | Anúncio sem data de publicação: sai da base na Etapa 2 (não entra em nenhum mês). |
