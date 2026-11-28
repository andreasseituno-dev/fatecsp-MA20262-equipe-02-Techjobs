# Etapa 3 -- Power Pivot & DAX (TechJobs Insight)

Modelo estrela no Modelo de Dados do Excel, a partir das tabelas tratadas da Etapa 2, com as medidas DAX
dos KPIs do projeto (volume de vagas, salário por senioridade, proporção remoto e ranking de tecnologias).

## Conteúdo da pasta

| Item | O que é |
|---|---|
| `TechJobs_03_PowerPivot.xlsx` | Modelo de Dados (13 tabelas, 18 relacionamentos, 45 medidas) e as abas Validacao, Conferencia, Gabarito e LEIA-ME. |
| `dax/medidas_preliminares.dax` | Todas as medidas no formato `Nome := fórmula`, com a pergunta que cada uma responde. |
| `docs/modelo_relacional.md` | Tabelas, grão, chaves, relacionamentos e cardinalidades. |
| `scripts_m/*.pq` | Código M das 16 consultas deste arquivo. |
| `evidencias/conferencia.md` | Valores da aba Conferencia (todas as diferenças 0). |

## Como abrir

1. Confira que `../02-powerquery/TechJobs_02_PowerQuery.xlsx` está salvo e **fechado**.
2. Abra o arquivo, Dados → Consultas e Conexões → `pArquivoEtapa2`: o caminho aponta para a Etapa 2 dentro do
   repositório. Se o seu clone estiver em outra pasta, troque só o início do caminho.
3. Dados → **Atualizar Tudo**. Na aba Conferencia, todas as diferenças devem ser 0; compare a aba Validacao com a aba Gabarito.

## Tabelas e relacionamentos

Ver [`docs/modelo_relacional.md`](docs/modelo_relacional.md).

## Medidas (pergunta que cada uma responde)

| Medida | Pergunta / descrição | Formato |
|---|---|---|
| [Anúncios] | Quantos anúncios de vaga foram coletados? (KPI Volume Total de Vagas) | Inteiro |
| [Vagas Distintas] | Quantas vagas diferentes, sem contar repostagens e o mesmo anúncio em vários portais? | Inteiro |
| [% Repostagem] | Que parcela dos anúncios é republicação de uma vaga já vista? | Porcentagem |
| [Empresas Anunciantes] | Quantas empresas diferentes anunciaram? | Inteiro |
| [Anúncios Remotos] | Quantos anúncios são 100% remotos? | Inteiro |
| [Anúncios com Modalidade] | Anúncios que informam a modalidade (denominador das proporções) | Inteiro |
| [% Remoto (Vagas)] | Proporção de anúncios remotos entre os que informam a modalidade (KPI Remoto x Presencial/Híbrido) | Porcentagem |
| [% Modalidade Informada] | Que parcela dos anúncios informa a modalidade? | Porcentagem |
| [% do Total de Modalidades] | Participação de cada modalidade no total de anúncios (usar com dModalidade nas linhas) | Porcentagem |
| [Cresc. MoM %] | Variação dos anúncios contra o mês anterior | Porcentagem |
| [Anúncios com Skills] | Anúncios que listam pelo menos uma tecnologia/competência | Inteiro |
| [Menções de Tecnologia] | Quantas vezes as tecnologias aparecem nos anúncios | Inteiro |
| [% Vagas que Pedem] | Em que % dos anúncios (com skills) a tecnologia é pedida? (KPI Ranking de Tecnologias) | Porcentagem |
| [Ranking Tecnologia] | Posição da tecnologia no ranking de demanda (1 = mais pedida) | Inteiro |
| [Skills por Vaga] | Quantas tecnologias/competências cada anúncio pede, em média | Decimal |
| [% Vagas Pedem Python] | Em que % dos anúncios Python é pedido? | Porcentagem |
| [% Vagas Pedem SQL] | Em que % dos anúncios SQL é pedido? | Porcentagem |
| [Respondentes] | Quantos profissionais responderam à pesquisa (com salário)? | Inteiro |
| [Salário Médio (Pesquisa)] | Salário médio estimado (ponto médio da faixa) – KPI Média Salarial por Cargo e Senioridade | Moeda (R$) |
| [Salário Mediano (Pesquisa)] | Salário mediano estimado (menos sensível às faixas extremas) | Moeda (R$) |
| [Salário Júnior (Pesquisa)] | Salário médio de quem está no nível Júnior (referência para as vagas de entrada) | Moeda (R$) |
| [Variação Salarial 2024-2025 %] | Quanto o salário médio mudou da edição 2024 para a 2025-2026? | Porcentagem |
| [% Remoto (Profissionais)] | Proporção de profissionais em modelo 100% remoto (entre os que informam) | Porcentagem |
| [Gap Remoto (p.p.)] | Diferença entre o % de profissionais remotos e o % de vagas remotas (pontos percentuais) | Porcentagem |
| [% Usa Python (Profissionais)] | Que % dos profissionais usa Python no dia a dia? | Porcentagem |
| [% Usa SQL (Profissionais)] | Que % dos profissionais usa SQL no dia a dia? | Porcentagem |
| [Conf Linhas fVagas] | Linhas da fato de vagas (= aceitas na Etapa 2) | Inteiro |
| [Conf Linhas Rejeitados] | Linhas de Rejeitados (vagas) | Inteiro |
| [Conf Linhas Lidas] | Aceitas + rejeitadas (= registros de vagas lidos na Etapa 2) | Inteiro |
| [Conf Linhas fPesquisa] | Linhas da fato da pesquisa | Inteiro |
| [Conf Linhas Rejeitados Pesquisa] | Linhas de Rejeitados_Pesquisa | Inteiro |
| [Conf Linhas Lidas Pesquisa] | Aceitas + rejeitadas (= respostas lidas na Etapa 2) | Inteiro |
| [Conf Linhas Ponte] | Linhas da ponte vaga x tecnologia | Inteiro |
| [Conf Vagas sem Fonte] | FK órfã: deve ser 0 | Inteiro |
| [Conf Vagas sem Empresa] | FK órfã: deve ser 0 | Inteiro |
| [Conf Vagas sem Area] | FK órfã: deve ser 0 | Inteiro |
| [Conf Vagas sem Senioridade] | FK órfã: deve ser 0 | Inteiro |
| [Conf Vagas sem Modalidade] | FK órfã: deve ser 0 | Inteiro |
| [Conf Vagas sem UF] | FK órfã: deve ser 0 | Inteiro |
| [Conf Vagas sem Data] | FK órfã: deve ser 0 | Inteiro |
| [Conf Ponte sem Tecnologia] | FK órfã: deve ser 0 | Inteiro |
| [Conf Pesquisa sem Area] | FK órfã: deve ser 0 | Inteiro |
| [Conf Pesquisa sem Senioridade] | FK órfã: deve ser 0 | Inteiro |
| [Conf Pesquisa sem UF] | FK órfã: deve ser 0 | Inteiro |
| [Conf PK Duplicada] | Chaves primárias repetidas nas dimensões: deve ser 0 | Inteiro |

## Resultado da conferência

Linhas do modelo iguais às da Etapa 2 e medidas de integridade (órfãs, chaves duplicadas) iguais a 0 --
detalhe em [`evidencias/conferencia.md`](evidencias/conferencia.md).

## Pendências herdadas (aba Auditoria da Etapa 1 e Rejeitados da Etapa 2)

| Tipo de problema (Etapa 1) | Registros | Situação | Ação necessária |
|---|---|---|---|
| Data fora do período | 83 | Encaminhado à Etapa 2 | Publicado fora do recorte 01/07 a 31/10/2026 (meses com coleta incompleta). Sai na Etapa 2. |
| Local não informado | 52 | Verificado sem alteração | Anúncio sem localização: mantido com UF 'ND' (fora das análises por UF). |
| Possível repostagem | 50 | Verificado sem alteração | Mesma vaga publicada de novo em data posterior: mantida como anúncio; medida 'Vagas Distintas' não a conta duas vezes. |
| Duplicada no mesmo dia | 14 | Encaminhado à Etapa 2 | Mesmo título, empresa e local no mesmo dia: manter a 1ª ocorrência (Etapa 2). |
| Skills não informadas | 9 | Verificado sem alteração | Anúncio sem skills extraídas: mantido, mas não entra no ranking de tecnologias. |
| Vaga no exterior | 3 | Verificado sem alteração | Vaga fora do Brasil anunciada no portal brasileiro: mantida com UF 'EX'. |
| Data ausente | 1 | Encaminhado à Etapa 2 | Anúncio sem data de publicação: sai da base na Etapa 2 (não entra em nenhum mês). |
