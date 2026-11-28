-- =============================================================
-- techjobs_views.sql -- camada analitica em estrela (Etapa 4)
-- Estas VIEWS sao o que o Power BI vai importar na Etapa 5.
-- Elas reproduzem, em SQL, o modelo estrela da Etapa 3 (Power Pivot):
--   dim_fonte (= dFonte)       dim_empresa (= dEmpresa)    dim_area (= dArea)
--   dim_senioridade (= dSenioridade)  dim_modalidade (= dModalidade)
--   dim_uf (= dUF)             dim_tecnologia (= dTecnologia)
--   dim_tempo (= dCalendario)
--   fato_vagas (= fVagas)      fato_vaga_tecnologia (= fVagaTecnologia)
--   fato_pesquisa (= fPesquisa)
--   fato_vaga_global / fato_vaga_global_tecnologia (dado externo: API Remotive)
-- Colunas derivadas (qtd_skills, repostagem, salario_estimado, cod_area da
-- pesquisa e as colunas repetidas da ponte) sao recalculadas aqui, com a
-- regra unica do banco: nunca ficam desatualizadas.
-- =============================================================

DROP VIEW IF EXISTS fato_vaga_global_tecnologia;
DROP VIEW IF EXISTS fato_vaga_global;
DROP VIEW IF EXISTS fato_pesquisa;
DROP VIEW IF EXISTS fato_vaga_tecnologia;
DROP VIEW IF EXISTS fato_vagas;
DROP VIEW IF EXISTS dim_tempo;
DROP VIEW IF EXISTS dim_tecnologia;
DROP VIEW IF EXISTS dim_uf;
DROP VIEW IF EXISTS dim_modalidade;
DROP VIEW IF EXISTS dim_senioridade;
DROP VIEW IF EXISTS dim_area;
DROP VIEW IF EXISTS dim_empresa;
DROP VIEW IF EXISTS dim_fonte;

-- ---------------------------- dimensoes ----------------------------
CREATE VIEW dim_fonte AS
SELECT cod_fonte, nome AS fonte, tipo, dominio
FROM fonte;

CREATE VIEW dim_empresa AS
SELECT cod_empresa, nome AS empresa, anuncios_coletados
FROM empresa;

CREATE VIEW dim_area AS
SELECT cod_area, nome AS area, familia
FROM area;

CREATE VIEW dim_senioridade AS
SELECT senioridade, ordem, grupo
FROM senioridade;

CREATE VIEW dim_modalidade AS
SELECT modalidade, descricao
FROM modalidade;

CREATE VIEW dim_uf AS
SELECT uf, estado, regiao, latitude, longitude
FROM uf;

CREATE VIEW dim_tecnologia AS
SELECT cod_tecnologia, nome AS tecnologia, tipo
FROM tecnologia;

CREATE VIEW dim_tempo AS
SELECT data, ano, mes, nome_mes, mes_abrev, ano_mes, mes_inicio, trimestre,
       semana_ano, dia_semana, nome_dia, fim_de_semana, feriado
FROM calendario;

-- ------------------------------ fatos ------------------------------
-- Grao: um anuncio de vaga (igual a fVagas)
CREATE VIEW fato_vagas AS
SELECT v.id_vaga,
       v.data_publicacao                  AS data,
       v.cod_fonte,
       v.cod_empresa,
       v.cod_area,
       v.senioridade,
       v.modalidade,
       v.uf,
       v.cidade,
       v.titulo,
       COALESCE(s.qtd, 0)                 AS qtd_skills,
       v.chave_vaga,
       CASE WHEN EXISTS (SELECT 1
                         FROM vaga ant
                         WHERE ant.chave_vaga = v.chave_vaga
                           AND ant.data_publicacao < v.data_publicacao)
            THEN 'Sim' ELSE 'Não' END     AS repostagem
FROM vaga v
LEFT JOIN (SELECT id_vaga, COUNT(*) AS qtd
           FROM vaga_tecnologia
           GROUP BY id_vaga) s ON s.id_vaga = v.id_vaga;

-- Grao: uma tecnologia pedida em um anuncio (igual a fVagaTecnologia).
-- As colunas do cabecalho voltam por juncao, para a ponte responder aos
-- mesmos filtros de dimensao que fato_vagas (como na Etapa 3).
CREATE VIEW fato_vaga_tecnologia AS
SELECT vt.id_vaga,
       vt.cod_tecnologia,
       v.data_publicacao AS data,
       v.cod_fonte,
       v.cod_area,
       v.senioridade,
       v.modalidade,
       v.uf
FROM vaga_tecnologia vt
JOIN vaga v ON v.id_vaga = vt.id_vaga;

-- Grao: um profissional que respondeu a pesquisa (igual a fPesquisa)
CREATE VIEW fato_pesquisa AS
SELECT r.id_resposta,
       r.ano_pesquisa,
       r.data_resposta,
       r.uf,
       c.cod_area,
       r.cargo            AS cargo_pesquisa,
       r.senioridade,
       r.modalidade,
       r.faixa_salarial,
       f.salario_estimado,
       f.ordem            AS ordem_faixa,
       r.usa_sql,
       r.usa_python,
       r.usa_r
FROM pesquisa_resposta r
JOIN cargo_pesquisa c ON c.cargo = r.cargo
JOIN faixa_salarial f ON f.faixa = r.faixa_salarial;

-- Grao: uma vaga remota internacional (API Remotive; SIMULADO ate a etapa de APIs)
CREATE VIEW fato_vaga_global AS
SELECT g.id_vaga_global,
       g.fonte_api,
       g.data_publicacao AS data,
       g.data_coleta,
       g.titulo,
       g.empresa,
       g.categoria,
       g.tipo_contrato,
       g.local_candidato,
       COALESCE(s.qtd, 0) AS qtd_skills
FROM vaga_global g
LEFT JOIN (SELECT id_vaga_global, COUNT(*) AS qtd
           FROM vaga_global_tecnologia
           GROUP BY id_vaga_global) s ON s.id_vaga_global = g.id_vaga_global;

-- Grao: uma tecnologia pedida em uma vaga remota internacional
CREATE VIEW fato_vaga_global_tecnologia AS
SELECT gt.id_vaga_global,
       gt.cod_tecnologia,
       g.fonte_api,
       g.data_publicacao AS data,
       g.categoria
FROM vaga_global_tecnologia gt
JOIN vaga_global g ON g.id_vaga_global = gt.id_vaga_global;
