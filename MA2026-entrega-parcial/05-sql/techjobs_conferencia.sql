-- =============================================================
-- techjobs_conferencia.sql -- o banco reproduz a Etapa 2 e a Etapa 3? (Etapa 4)
-- Regra de ouro: o banco nao cria nem perde anuncio, resposta ou salario.
-- Cada linha mostra: indicador | referencia | banco | diferenca.
-- A coluna "diferenca" tem de ser 0 em todas as linhas; K2 nao devolve linhas.
-- Execute UMA consulta por vez (selecione o bloco e Ctrl+Enter no DB4S).
-- =============================================================

-- K1) Batimento de linhas e de valores: staging (CSV da Etapa 2) x banco
SELECT 'Anúncios de vagas'               AS indicador,
       (SELECT COUNT(*) FROM stg_vagas)   AS staging,
       (SELECT COUNT(*) FROM vaga)        AS banco,
       (SELECT COUNT(*) FROM vaga) - (SELECT COUNT(*) FROM stg_vagas) AS diferenca
UNION ALL
SELECT 'Vagas distintas (Chave_Vaga)',
       (SELECT COUNT(DISTINCT TRIM(Chave_Vaga)) FROM stg_vagas),
       (SELECT COUNT(DISTINCT chave_vaga) FROM vaga),
       (SELECT COUNT(DISTINCT chave_vaga) FROM vaga)
         - (SELECT COUNT(DISTINCT TRIM(Chave_Vaga)) FROM stg_vagas)
UNION ALL
SELECT 'Repostagens (recalculadas na view)',
       (SELECT COUNT(*) FROM stg_vagas WHERE TRIM(Repostagem) = 'Sim'),
       (SELECT COUNT(*) FROM fato_vagas WHERE repostagem = 'Sim'),
       (SELECT COUNT(*) FROM fato_vagas WHERE repostagem = 'Sim')
         - (SELECT COUNT(*) FROM stg_vagas WHERE TRIM(Repostagem) = 'Sim')
UNION ALL
SELECT 'Ligações vaga x tecnologia',
       (SELECT COUNT(*) FROM stg_vaga_tecnologia),
       (SELECT COUNT(*) FROM vaga_tecnologia),
       (SELECT COUNT(*) FROM vaga_tecnologia) - (SELECT COUNT(*) FROM stg_vaga_tecnologia)
UNION ALL
SELECT 'Soma de Qtd_Skills (recalculada na view)',
       (SELECT SUM(CAST(TRIM(Qtd_Skills) AS INT)) FROM stg_vagas),
       (SELECT SUM(qtd_skills) FROM fato_vagas),
       (SELECT SUM(qtd_skills) FROM fato_vagas)
         - (SELECT SUM(CAST(TRIM(Qtd_Skills) AS INT)) FROM stg_vagas)
UNION ALL
SELECT 'Anúncios com pelo menos uma tecnologia',
       (SELECT COUNT(DISTINCT TRIM(ID_Vaga)) FROM stg_vaga_tecnologia),
       (SELECT COUNT(DISTINCT id_vaga) FROM vaga_tecnologia),
       (SELECT COUNT(DISTINCT id_vaga) FROM vaga_tecnologia)
         - (SELECT COUNT(DISTINCT TRIM(ID_Vaga)) FROM stg_vaga_tecnologia)
UNION ALL
SELECT 'Respostas da pesquisa',
       (SELECT COUNT(*) FROM stg_pesquisa),
       (SELECT COUNT(*) FROM pesquisa_resposta),
       (SELECT COUNT(*) FROM pesquisa_resposta) - (SELECT COUNT(*) FROM stg_pesquisa)
UNION ALL
SELECT 'Soma do salário estimado (R$)',
       (SELECT ROUND(SUM(CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Salario_Estimado),
               'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(12,2))), 2) FROM stg_pesquisa),
       (SELECT ROUND(SUM(salario_estimado), 2) FROM fato_pesquisa),
       ROUND((SELECT SUM(salario_estimado) FROM fato_pesquisa)
         - (SELECT SUM(CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Salario_Estimado),
               'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(12,2))) FROM stg_pesquisa), 2)
UNION ALL
SELECT 'Empresas', (SELECT COUNT(*) FROM stg_empresa), (SELECT COUNT(*) FROM empresa),
       (SELECT COUNT(*) FROM empresa) - (SELECT COUNT(*) FROM stg_empresa)
UNION ALL
SELECT 'Anúncios coletados (soma por empresa)',
       (SELECT SUM(CAST(TRIM(Anuncios_Coletados) AS INT)) FROM stg_empresa),
       (SELECT SUM(anuncios_coletados) FROM empresa),
       (SELECT SUM(anuncios_coletados) FROM empresa)
         - (SELECT SUM(CAST(TRIM(Anuncios_Coletados) AS INT)) FROM stg_empresa)
UNION ALL
SELECT 'Fontes', (SELECT COUNT(*) FROM stg_fonte), (SELECT COUNT(*) FROM fonte),
       (SELECT COUNT(*) FROM fonte) - (SELECT COUNT(*) FROM stg_fonte)
UNION ALL
SELECT 'Áreas', (SELECT COUNT(*) FROM stg_area), (SELECT COUNT(*) FROM area),
       (SELECT COUNT(*) FROM area) - (SELECT COUNT(*) FROM stg_area)
UNION ALL
SELECT 'Senioridades', (SELECT COUNT(*) FROM stg_senioridade), (SELECT COUNT(*) FROM senioridade),
       (SELECT COUNT(*) FROM senioridade) - (SELECT COUNT(*) FROM stg_senioridade)
UNION ALL
SELECT 'Modalidades', (SELECT COUNT(*) FROM stg_modalidade), (SELECT COUNT(*) FROM modalidade),
       (SELECT COUNT(*) FROM modalidade) - (SELECT COUNT(*) FROM stg_modalidade)
UNION ALL
SELECT 'UFs', (SELECT COUNT(*) FROM stg_uf), (SELECT COUNT(*) FROM uf),
       (SELECT COUNT(*) FROM uf) - (SELECT COUNT(*) FROM stg_uf)
UNION ALL
SELECT 'Tecnologias', (SELECT COUNT(*) FROM stg_tecnologia), (SELECT COUNT(*) FROM tecnologia),
       (SELECT COUNT(*) FROM tecnologia) - (SELECT COUNT(*) FROM stg_tecnologia)
UNION ALL
SELECT 'Faixas salariais distintas',
       (SELECT COUNT(DISTINCT TRIM(Faixa_Salarial)) FROM stg_pesquisa),
       (SELECT COUNT(*) FROM faixa_salarial),
       (SELECT COUNT(*) FROM faixa_salarial)
         - (SELECT COUNT(DISTINCT TRIM(Faixa_Salarial)) FROM stg_pesquisa)
UNION ALL
SELECT 'Cargos da pesquisa distintos',
       (SELECT COUNT(DISTINCT TRIM(Cargo_Pesquisa)) FROM stg_pesquisa),
       (SELECT COUNT(*) FROM cargo_pesquisa),
       (SELECT COUNT(*) FROM cargo_pesquisa)
         - (SELECT COUNT(DISTINCT TRIM(Cargo_Pesquisa)) FROM stg_pesquisa)
UNION ALL
SELECT 'Dias no calendário (01/07 a 31/10/2026)', 123, (SELECT COUNT(*) FROM calendario),
       (SELECT COUNT(*) FROM calendario) - 123;

-- K2) Integridade referencial: nao deve devolver NENHUMA linha
PRAGMA foreign_key_check;

-- K3) Orfas e inconsistencias, uma a uma: todas devem ser 0
SELECT 'Vagas sem fonte' AS teste, COUNT(*) AS ocorrencias
FROM vaga v LEFT JOIN fonte f ON f.cod_fonte = v.cod_fonte WHERE f.cod_fonte IS NULL
UNION ALL
SELECT 'Vagas sem empresa', COUNT(*)
FROM vaga v LEFT JOIN empresa e ON e.cod_empresa = v.cod_empresa WHERE e.cod_empresa IS NULL
UNION ALL
SELECT 'Vagas sem área', COUNT(*)
FROM vaga v LEFT JOIN area a ON a.cod_area = v.cod_area WHERE a.cod_area IS NULL
UNION ALL
SELECT 'Vagas sem senioridade', COUNT(*)
FROM vaga v LEFT JOIN senioridade s ON s.senioridade = v.senioridade WHERE s.senioridade IS NULL
UNION ALL
SELECT 'Vagas sem modalidade', COUNT(*)
FROM vaga v LEFT JOIN modalidade m ON m.modalidade = v.modalidade WHERE m.modalidade IS NULL
UNION ALL
SELECT 'Vagas sem UF', COUNT(*)
FROM vaga v LEFT JOIN uf u ON u.uf = v.uf WHERE u.uf IS NULL
UNION ALL
SELECT 'Vagas fora do calendário', COUNT(*)
FROM vaga v LEFT JOIN calendario c ON c.data = v.data_publicacao WHERE c.data IS NULL
UNION ALL
SELECT 'Ligações sem vaga', COUNT(*)
FROM vaga_tecnologia vt LEFT JOIN vaga v ON v.id_vaga = vt.id_vaga WHERE v.id_vaga IS NULL
UNION ALL
SELECT 'Ligações sem tecnologia', COUNT(*)
FROM vaga_tecnologia vt LEFT JOIN tecnologia t ON t.cod_tecnologia = vt.cod_tecnologia
WHERE t.cod_tecnologia IS NULL
UNION ALL
SELECT 'Ligações (staging) com cabeçalho diferente da vaga', COUNT(*)
FROM stg_vaga_tecnologia s
JOIN vaga v ON v.id_vaga = TRIM(s.ID_Vaga)
WHERE SUBSTR(TRIM(s.Data_Publicacao), 7, 4) || '-' || SUBSTR(TRIM(s.Data_Publicacao), 4, 2)
        || '-' || SUBSTR(TRIM(s.Data_Publicacao), 1, 2) <> v.data_publicacao
   OR TRIM(s.Cod_Fonte) <> v.cod_fonte OR TRIM(s.Cod_Area) <> v.cod_area
   OR TRIM(s.Senioridade) <> v.senioridade OR TRIM(s.Modalidade) <> v.modalidade
   OR TRIM(s.UF) <> v.uf
UNION ALL
SELECT 'Respostas sem cargo', COUNT(*)
FROM pesquisa_resposta r LEFT JOIN cargo_pesquisa c ON c.cargo = r.cargo WHERE c.cargo IS NULL
UNION ALL
SELECT 'Respostas sem faixa salarial', COUNT(*)
FROM pesquisa_resposta r LEFT JOIN faixa_salarial f ON f.faixa = r.faixa_salarial
WHERE f.faixa IS NULL
UNION ALL
SELECT 'Respostas sem UF', COUNT(*)
FROM pesquisa_resposta r LEFT JOIN uf u ON u.uf = r.uf WHERE u.uf IS NULL
UNION ALL
SELECT 'Respostas sem senioridade', COUNT(*)
FROM pesquisa_resposta r LEFT JOIN senioridade s ON s.senioridade = r.senioridade
WHERE s.senioridade IS NULL
UNION ALL
SELECT 'Respostas sem modalidade', COUNT(*)
FROM pesquisa_resposta r LEFT JOIN modalidade m ON m.modalidade = r.modalidade
WHERE m.modalidade IS NULL
UNION ALL
SELECT 'Cargos sem área', COUNT(*)
FROM cargo_pesquisa c LEFT JOIN area a ON a.cod_area = c.cod_area WHERE a.cod_area IS NULL
UNION ALL
SELECT 'Vagas globais sem tecnologia', COUNT(*)
FROM vaga_global g LEFT JOIN vaga_global_tecnologia gt ON gt.id_vaga_global = g.id_vaga_global
WHERE gt.id_vaga_global IS NULL
UNION ALL
SELECT 'Ligações globais sem tecnologia', COUNT(*)
FROM vaga_global_tecnologia gt LEFT JOIN tecnologia t ON t.cod_tecnologia = gt.cod_tecnologia
WHERE t.cod_tecnologia IS NULL;

-- K4) Batimento com a Etapa 3 por fonte (aba Gabarito, quadro 1 / TD_Validacao)
WITH ref AS (
  SELECT 'FT01' AS cod_fonte, 6109 AS anuncios_etapa3
  UNION ALL SELECT 'FT02', 750  UNION ALL SELECT 'FT03', 869
  UNION ALL SELECT 'FT04', 987  UNION ALL SELECT 'FT05', 306
  UNION ALL SELECT 'FT06', 198  UNION ALL SELECT 'FT07', 178
  UNION ALL SELECT 'FT08', 156  UNION ALL SELECT 'FT09', 3
  UNION ALL SELECT 'FT10', 8
), por_fonte AS (
  SELECT cod_fonte,
         COUNT(*)                   AS anuncios,
         COUNT(DISTINCT chave_vaga) AS vagas_distintas,
         COUNT(DISTINCT cod_empresa) AS empresas
  FROM fato_vagas
  GROUP BY cod_fonte
), ponte AS (
  SELECT cod_fonte,
         COUNT(DISTINCT id_vaga) AS anuncios_com_skills,
         COUNT(*)                AS mencoes
  FROM fato_vaga_tecnologia
  GROUP BY cod_fonte
)
SELECT f.cod_fonte, f.fonte, p.anuncios, r.anuncios_etapa3,
       p.anuncios - r.anuncios_etapa3 AS diferenca,
       p.vagas_distintas, p.empresas, pt.anuncios_com_skills, pt.mencoes
FROM dim_fonte f
JOIN por_fonte p ON p.cod_fonte = f.cod_fonte
JOIN ref r       ON r.cod_fonte = f.cod_fonte
LEFT JOIN ponte pt ON pt.cod_fonte = f.cod_fonte
UNION ALL
SELECT 'REDE', 'Todas as fontes',
       (SELECT COUNT(*) FROM fato_vagas), 9564,
       (SELECT COUNT(*) FROM fato_vagas) - 9564,
       (SELECT COUNT(DISTINCT chave_vaga) FROM fato_vagas),
       (SELECT COUNT(DISTINCT cod_empresa) FROM fato_vagas),
       (SELECT COUNT(DISTINCT id_vaga) FROM fato_vaga_tecnologia),
       (SELECT COUNT(*) FROM fato_vaga_tecnologia);

-- K5) KPIs: devem ser iguais as medidas DAX da Etapa 3 (aba Gabarito, quadro 11)
--     razoes comparadas com 6 casas; valores em R$ com 2 casas
SELECT indicador, banco, etapa3, ROUND(banco - etapa3, 6) AS diferenca
FROM (
  SELECT 1 AS ordem, 'Anúncios' AS indicador,
         (SELECT COUNT(*) FROM fato_vagas) AS banco, 9564 AS etapa3
  UNION ALL SELECT 2, 'Vagas Distintas',
         (SELECT COUNT(DISTINCT chave_vaga) FROM fato_vagas), 8278
  UNION ALL SELECT 3, 'Empresas Anunciantes',
         (SELECT COUNT(DISTINCT cod_empresa) FROM fato_vagas), 4171
  UNION ALL SELECT 4, '% Repostagem',
         (SELECT ROUND(1.0 * SUM(CASE WHEN repostagem = 'Sim' THEN 1 ELSE 0 END) / COUNT(*), 6)
          FROM fato_vagas), 0.129862
  UNION ALL SELECT 5, 'Anúncios Remotos',
         (SELECT COUNT(*) FROM fato_vagas WHERE modalidade = 'Remoto'), 834
  UNION ALL SELECT 6, 'Anúncios com Modalidade',
         (SELECT COUNT(*) FROM fato_vagas WHERE modalidade <> 'Não informado'), 5807
  UNION ALL SELECT 7, '% Remoto (Vagas)',
         (SELECT ROUND(1.0 * SUM(CASE WHEN modalidade = 'Remoto' THEN 1 ELSE 0 END)
                 / SUM(CASE WHEN modalidade <> 'Não informado' THEN 1 ELSE 0 END), 6)
          FROM fato_vagas), 0.143620
  UNION ALL SELECT 8, '% Modalidade Informada',
         (SELECT ROUND(1.0 * SUM(CASE WHEN modalidade <> 'Não informado' THEN 1 ELSE 0 END)
                 / COUNT(*), 6) FROM fato_vagas), 0.607173
  UNION ALL SELECT 9, 'Anúncios com Skills',
         (SELECT COUNT(DISTINCT id_vaga) FROM fato_vaga_tecnologia), 8981
  UNION ALL SELECT 10, 'Menções de Tecnologia',
         (SELECT COUNT(*) FROM fato_vaga_tecnologia), 62796
  UNION ALL SELECT 11, 'Skills por Vaga',
         (SELECT ROUND(1.0 * COUNT(*) / COUNT(DISTINCT id_vaga), 6) FROM fato_vaga_tecnologia),
         6.992094
  UNION ALL SELECT 12, '% Vagas Pedem Python',
         (SELECT ROUND(1.0 * COUNT(DISTINCT vt.id_vaga)
                 / (SELECT COUNT(DISTINCT id_vaga) FROM fato_vaga_tecnologia), 6)
          FROM fato_vaga_tecnologia vt
          JOIN dim_tecnologia t ON t.cod_tecnologia = vt.cod_tecnologia
          WHERE t.tecnologia = 'Python'), 0.134283
  UNION ALL SELECT 13, '% Vagas Pedem SQL',
         (SELECT ROUND(1.0 * COUNT(DISTINCT vt.id_vaga)
                 / (SELECT COUNT(DISTINCT id_vaga) FROM fato_vaga_tecnologia), 6)
          FROM fato_vaga_tecnologia vt
          JOIN dim_tecnologia t ON t.cod_tecnologia = vt.cod_tecnologia
          WHERE t.tecnologia = 'SQL'), 0.196637
  UNION ALL SELECT 14, 'Respondentes',
         (SELECT COUNT(*) FROM fato_pesquisa), 8087
  UNION ALL SELECT 15, 'Salário Médio (Pesquisa)',
         (SELECT ROUND(AVG(salario_estimado), 2) FROM fato_pesquisa), 12503.83
  UNION ALL SELECT 16, 'Salário Mediano (Pesquisa)',
         (SELECT AVG(salario_estimado)
          FROM (SELECT salario_estimado,
                       ROW_NUMBER() OVER (ORDER BY salario_estimado) AS rn,
                       COUNT(*) OVER () AS n
                FROM fato_pesquisa) x
          WHERE 2 * rn BETWEEN n AND n + 2), 10000
  UNION ALL SELECT 17, 'Salário Júnior (Pesquisa)',
         (SELECT ROUND(AVG(salario_estimado), 2) FROM fato_pesquisa
          WHERE senioridade = 'Júnior'), 4163.24
  UNION ALL SELECT 18, 'Variação Salarial 2024-2025 %',
         (SELECT ROUND((AVG(CASE WHEN ano_pesquisa = 2025 THEN salario_estimado END)
                        - AVG(CASE WHEN ano_pesquisa = 2024 THEN salario_estimado END))
                       / AVG(CASE WHEN ano_pesquisa = 2024 THEN salario_estimado END), 6)
          FROM fato_pesquisa), 0.099477
  UNION ALL SELECT 19, '% Remoto (Profissionais)',
         (SELECT ROUND(1.0 * SUM(CASE WHEN modalidade = 'Remoto' THEN 1 ELSE 0 END)
                 / SUM(CASE WHEN modalidade <> 'Não informado' THEN 1 ELSE 0 END), 6)
          FROM fato_pesquisa), 0.432917
  UNION ALL SELECT 20, 'Gap Remoto (p.p.)',
         (SELECT ROUND(
            (SELECT 1.0 * SUM(CASE WHEN modalidade = 'Remoto' THEN 1 ELSE 0 END)
                    / SUM(CASE WHEN modalidade <> 'Não informado' THEN 1 ELSE 0 END)
             FROM fato_pesquisa)
          - (SELECT 1.0 * SUM(CASE WHEN modalidade = 'Remoto' THEN 1 ELSE 0 END)
                    / SUM(CASE WHEN modalidade <> 'Não informado' THEN 1 ELSE 0 END)
             FROM fato_vagas), 6)), 0.289297
  UNION ALL SELECT 21, '% Usa Python (Profissionais)',
         (SELECT ROUND(1.0 * SUM(CASE WHEN usa_python = 1 THEN 1 ELSE 0 END)
                 / COUNT(usa_python), 6) FROM fato_pesquisa), 0.855685
  UNION ALL SELECT 22, '% Usa SQL (Profissionais)',
         (SELECT ROUND(1.0 * SUM(CASE WHEN usa_sql = 1 THEN 1 ELSE 0 END)
                 / COUNT(usa_sql), 6) FROM fato_pesquisa), 0.863780
) k
ORDER BY ordem;
