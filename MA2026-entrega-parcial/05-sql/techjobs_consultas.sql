-- =============================================================
-- techjobs_consultas.sql -- consultas de analise (Etapa 4)
-- Pergunta central do projeto: quais linguagens e categorias tecnicas sao
-- mais demandadas, e como a distribuicao de vagas remotas (inclusive as
-- internacionais) afeta a oferta de empregos em tecnologia?
-- Execute UMA consulta por vez (selecione o bloco e Ctrl+Enter no DB4S).
-- SQL padrao: roda no SQLite 3.25+ e no MySQL 8 (CTE e funcoes de janela).
-- =============================================================

-- C1) Ranking das 10 tecnologias mais pedidas (KPI Ranking de Tecnologias)
-- Como (id_vaga, cod_tecnologia) e PK, cada linha da ponte e um anuncio
-- diferente: COUNT(*) por tecnologia = anuncios que pedem a tecnologia.
-- Base do %: anuncios que listam pelo menos uma tecnologia (= [% Vagas que Pedem]).
SELECT t.cod_tecnologia,
       t.nome                                     AS tecnologia,
       t.tipo,
       COUNT(*)                                   AS mencoes,
       ROUND(100.0 * COUNT(*)
             / (SELECT COUNT(DISTINCT id_vaga) FROM vaga_tecnologia), 1) AS pct_vagas_que_pedem
FROM vaga_tecnologia vt
JOIN tecnologia t ON t.cod_tecnologia = vt.cod_tecnologia
GROUP BY t.cod_tecnologia, t.nome, t.tipo
ORDER BY mencoes DESC, t.cod_tecnologia
LIMIT 10;

-- C2) Anuncios por fonte e mes, com a participacao de cada fonte no mes
-- (KPI Volume Total de Vagas; e a tabela dinamica TD_Validacao da Etapa 3)
SELECT fo.cod_fonte,
       fo.nome                                    AS fonte,
       cal.ano_mes,
       COUNT(*)                                   AS anuncios,
       ROUND(100.0 * COUNT(*)
             / SUM(COUNT(*)) OVER (PARTITION BY cal.ano_mes), 1) AS pct_do_mes
FROM vaga v
JOIN fonte fo       ON fo.cod_fonte = v.cod_fonte
JOIN calendario cal ON cal.data     = v.data_publicacao
GROUP BY fo.cod_fonte, fo.nome, cal.ano_mes
ORDER BY fo.cod_fonte, cal.ano_mes;

-- C3) Salario medio da pesquisa por senioridade e edicao, ao lado da oferta
-- de vagas da mesma senioridade (KPI Media Salarial por Cargo e Senioridade).
-- As duas fatos se encontram pela dimensao senioridade (nunca entre si).
SELECT s.senioridade,
       s.ordem,
       COALESCE(v.anuncios, 0)                    AS anuncios_vagas,
       COALESCE(p.respondentes, 0)                AS respondentes,
       ROUND(p.salario_2024, 2)                   AS salario_medio_2024,
       ROUND(p.salario_2025, 2)                   AS salario_medio_2025,
       ROUND(p.salario_ambas, 2)                  AS salario_medio
FROM senioridade s
LEFT JOIN (SELECT senioridade, COUNT(*) AS anuncios
           FROM vaga
           GROUP BY senioridade) v ON v.senioridade = s.senioridade
LEFT JOIN (SELECT r.senioridade,
                  COUNT(*) AS respondentes,
                  AVG(CASE WHEN r.ano_pesquisa = 2024 THEN f.salario_estimado END) AS salario_2024,
                  AVG(CASE WHEN r.ano_pesquisa = 2025 THEN f.salario_estimado END) AS salario_2025,
                  AVG(f.salario_estimado) AS salario_ambas
           FROM pesquisa_resposta r
           JOIN faixa_salarial f ON f.faixa = r.faixa_salarial
           GROUP BY r.senioridade) p ON p.senioridade = s.senioridade
ORDER BY s.ordem;

-- C4) Cruzamento com o fator externo: % das vagas locais x % das vagas
-- remotas internacionais (API Remotive) que pedem cada tecnologia.
-- gap_pp > 0: a tecnologia pesa mais nas vagas globais do que na oferta local.
-- ATENCAO: vaga_global contem dados SIMULADOS ate a etapa de APIs (fonte_api).
WITH demanda_local AS (
  SELECT cod_tecnologia, COUNT(*) AS vagas
  FROM vaga_tecnologia
  GROUP BY cod_tecnologia
), demanda_global AS (
  SELECT cod_tecnologia, COUNT(*) AS vagas
  FROM vaga_global_tecnologia
  GROUP BY cod_tecnologia
), bases AS (
  SELECT (SELECT COUNT(DISTINCT id_vaga)        FROM vaga_tecnologia)        AS base_local,
         (SELECT COUNT(DISTINCT id_vaga_global) FROM vaga_global_tecnologia) AS base_global
)
SELECT t.cod_tecnologia,
       t.nome                                                     AS tecnologia,
       t.tipo,
       COALESCE(dl.vagas, 0)                                      AS vagas_locais,
       ROUND(100.0 * COALESCE(dl.vagas, 0) / b.base_local, 1)     AS pct_local,
       COALESCE(dg.vagas, 0)                                      AS vagas_globais,
       ROUND(100.0 * COALESCE(dg.vagas, 0) / NULLIF(b.base_global, 0), 1) AS pct_global,
       ROUND(100.0 * COALESCE(dg.vagas, 0) / NULLIF(b.base_global, 0)
             - 100.0 * COALESCE(dl.vagas, 0) / b.base_local, 1)   AS gap_pp
FROM tecnologia t
CROSS JOIN bases b
LEFT JOIN demanda_local  dl ON dl.cod_tecnologia = t.cod_tecnologia
LEFT JOIN demanda_global dg ON dg.cod_tecnologia = t.cod_tecnologia
WHERE dg.vagas IS NOT NULL
ORDER BY pct_global DESC, vagas_locais DESC, t.cod_tecnologia
LIMIT 15;

-- C5) Excecoes: areas e meses com oferta abaixo de 50% da media mensal da
-- propria area -- inclusive meses sem nenhum anuncio (que sao os piores).
-- A consulta parte de area x meses do calendario (LEFT JOIN): nenhum mes some.
SELECT a.cod_area,
       a.nome                                              AS area,
       m.ano_mes,
       COUNT(v.id_vaga)                                    AS anuncios,
       ROUND(med.media_mensal, 1)                          AS media_mensal_area,
       ROUND(100.0 * COUNT(v.id_vaga) / med.media_mensal, 1) AS pct_da_media
FROM area a
JOIN (SELECT cod_area,
             1.0 * COUNT(*) / (SELECT COUNT(DISTINCT ano_mes) FROM calendario) AS media_mensal
      FROM vaga
      GROUP BY cod_area) med ON med.cod_area = a.cod_area
CROSS JOIN (SELECT DISTINCT ano_mes FROM calendario) m
LEFT JOIN calendario cal ON cal.ano_mes = m.ano_mes
LEFT JOIN vaga v         ON v.cod_area = a.cod_area
                        AND v.data_publicacao = cal.data
GROUP BY a.cod_area, a.nome, m.ano_mes, med.media_mensal
HAVING COUNT(v.id_vaga) < 0.5 * med.media_mensal
ORDER BY a.cod_area, m.ano_mes;

-- C6) Trabalho remoto: oferta (vagas) x realidade dos profissionais (pesquisa)
-- por area (KPI Proporcao Remoto x Presencial/Hibrido; medida [Gap Remoto (p.p.)]).
-- % remoto = anuncios remotos / anuncios que informam a modalidade.
WITH vagas AS (
  SELECT cod_area,
         COUNT(*)                                                    AS anuncios,
         SUM(CASE WHEN modalidade = 'Remoto' THEN 1 ELSE 0 END)        AS remotos,
         SUM(CASE WHEN modalidade <> 'Não informado' THEN 1 ELSE 0 END) AS com_modalidade
  FROM vaga
  GROUP BY cod_area
), profissionais AS (
  SELECT c.cod_area,
         COUNT(*)                                                    AS respondentes,
         SUM(CASE WHEN r.modalidade = 'Remoto' THEN 1 ELSE 0 END)      AS remotos,
         SUM(CASE WHEN r.modalidade <> 'Não informado' THEN 1 ELSE 0 END) AS com_modalidade
  FROM pesquisa_resposta r
  JOIN cargo_pesquisa c ON c.cargo = r.cargo
  GROUP BY c.cod_area
)
SELECT a.cod_area,
       a.nome                                                         AS area,
       v.anuncios,
       ROUND(100.0 * v.remotos / NULLIF(v.com_modalidade, 0), 1)      AS pct_remoto_vagas,
       COALESCE(p.respondentes, 0)                                    AS respondentes,
       ROUND(100.0 * p.remotos / NULLIF(p.com_modalidade, 0), 1)      AS pct_remoto_profissionais,
       ROUND(100.0 * p.remotos / NULLIF(p.com_modalidade, 0)
             - 100.0 * v.remotos / NULLIF(v.com_modalidade, 0), 1)    AS gap_remoto_pp
FROM area a
JOIN vagas v               ON v.cod_area = a.cod_area
LEFT JOIN profissionais p  ON p.cod_area = a.cod_area
ORDER BY v.anuncios DESC, a.cod_area;
