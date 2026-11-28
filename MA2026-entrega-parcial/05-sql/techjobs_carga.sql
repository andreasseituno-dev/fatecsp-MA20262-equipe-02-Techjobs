-- =============================================================
-- techjobs_carga.sql -- carga dos dados tratados (Etapa 4)
-- Pre-requisito: techjobs_ddl.sql executado e as 11 tabelas de staging
-- importadas dos CSVs de csv/ (Secao 4.1 do guia; ou scripts/montar_banco.py):
--   stg_vagas, stg_vaga_tecnologia, stg_pesquisa, stg_fonte, stg_empresa,
--   stg_area, stg_senioridade, stg_modalidade, stg_uf, stg_tecnologia,
--   stg_uf_coord                                          (tudo TEXTO)
-- O script pode ser reexecutado: ele esvazia as tabelas antes.
-- Conversoes do texto brasileiro do CSV (Secao 4.2 do guia):
--   data dd/mm/aaaa -> aaaa-mm-dd ; "1.234,50" -> 1234.50 ; vazio -> nulo/0
-- =============================================================

PRAGMA foreign_keys = ON;

-- 0) Limpeza para reexecucao (ordem inversa das FKs).
--    As tabelas da API (vaga_global*) dependem de tecnologia: sao esvaziadas
--    tambem e devem ser recarregadas depois (techjobs_remotive_SIMULADO.sql
--    ou, na etapa de APIs, a carga da Remotive).
DELETE FROM vaga_global_tecnologia;
DELETE FROM vaga_global;
DELETE FROM vaga_tecnologia;
DELETE FROM vaga;
DELETE FROM pesquisa_resposta;
DELETE FROM cargo_pesquisa;
DELETE FROM faixa_salarial;
DELETE FROM empresa;
DELETE FROM fonte;
DELETE FROM area;
DELETE FROM senioridade;
DELETE FROM modalidade;
DELETE FROM uf;
DELETE FROM tecnologia;
DELETE FROM calendario;

-- 1) calendario: um dia por linha, de 01/07 a 31/10/2026 (mesmo recorte da Etapa 2)
INSERT INTO calendario
  (data, ano, mes, nome_mes, mes_abrev, ano_mes, mes_inicio, trimestre,
   semana_ano, dia_semana, nome_dia, fim_de_semana, feriado)
WITH RECURSIVE dias(d) AS (
  SELECT DATE('2026-07-01')
  UNION ALL
  SELECT DATE(d, '+1 day') FROM dias WHERE d < '2026-10-31'
)
SELECT
  d,
  CAST(SUBSTR(d, 1, 4) AS INT),
  CAST(SUBSTR(d, 6, 2) AS INT),
  CASE CAST(SUBSTR(d, 6, 2) AS INT)
    WHEN 1 THEN 'Janeiro'  WHEN 2 THEN 'Fevereiro' WHEN 3 THEN 'Março'
    WHEN 4 THEN 'Abril'    WHEN 5 THEN 'Maio'      WHEN 6 THEN 'Junho'
    WHEN 7 THEN 'Julho'    WHEN 8 THEN 'Agosto'    WHEN 9 THEN 'Setembro'
    WHEN 10 THEN 'Outubro' WHEN 11 THEN 'Novembro' ELSE 'Dezembro' END,
  CASE CAST(SUBSTR(d, 6, 2) AS INT)
    WHEN 1 THEN 'Jan' WHEN 2 THEN 'Fev' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Abr'
    WHEN 5 THEN 'Mai' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Ago'
    WHEN 9 THEN 'Set' WHEN 10 THEN 'Out' WHEN 11 THEN 'Nov' ELSE 'Dez' END,
  SUBSTR(d, 1, 7),
  SUBSTR(d, 1, 7) || '-01',
  'T' || ((CAST(SUBSTR(d, 6, 2) AS INT) + 2) / 3),
  -- semana do ano com inicio na segunda (igual a Date.WeekOfYear(..., Day.Monday) da Etapa 3)
  CAST(STRFTIME('%W', d) AS INT)
    + CASE WHEN STRFTIME('%w', SUBSTR(d, 1, 4) || '-01-01') = '1' THEN 0 ELSE 1 END,
  (CAST(STRFTIME('%w', d) AS INT) + 6) % 7 + 1,
  CASE CAST(STRFTIME('%w', d) AS INT)
    WHEN 0 THEN 'domingo'      WHEN 1 THEN 'segunda-feira'
    WHEN 2 THEN 'terça-feira'  WHEN 3 THEN 'quarta-feira'
    WHEN 4 THEN 'quinta-feira' WHEN 5 THEN 'sexta-feira'
    ELSE 'sábado' END,
  CASE WHEN STRFTIME('%w', d) IN ('0', '6') THEN 'Sim' ELSE 'Não' END,
  -- feriados PROVISORIOS (os mesmos de lst_Feriados da Etapa 3; BrasilAPI na etapa de APIs)
  CASE WHEN d IN ('2026-09-07', '2026-10-12') THEN 'Sim' ELSE 'Não' END
FROM dias;

-- 2) cadastros
INSERT INTO fonte (cod_fonte, nome, tipo, dominio)
SELECT TRIM(Cod_Fonte), TRIM(Fonte), TRIM(Tipo), NULLIF(TRIM(Dominio), '')
FROM stg_fonte;

INSERT INTO area (cod_area, nome, familia)
SELECT TRIM(Cod_Area), TRIM(Area), TRIM(Familia)
FROM stg_area;

INSERT INTO senioridade (senioridade, ordem, grupo)
SELECT TRIM(Senioridade), CAST(TRIM(Ordem) AS INT), TRIM(Grupo)
FROM stg_senioridade;

INSERT INTO modalidade (modalidade, descricao)
SELECT TRIM(Modalidade), TRIM(Descricao)
FROM stg_modalidade;

-- coordenadas: referencia geografica (capital da UF), so para o mapa do painel;
-- BR, EX e ND nao tem par em stg_uf_coord e ficam com coordenadas nulas
INSERT INTO uf (uf, estado, regiao, latitude, longitude)
SELECT TRIM(u.UF), TRIM(u.Estado), TRIM(u.Regiao),
       CAST(REPLACE(TRIM(c.Latitude),  ',', '.') AS DECIMAL(8,5)),
       CAST(REPLACE(TRIM(c.Longitude), ',', '.') AS DECIMAL(8,5))
FROM stg_uf u
LEFT JOIN stg_uf_coord c ON TRIM(c.UF) = TRIM(u.UF);

INSERT INTO tecnologia (cod_tecnologia, nome, tipo)
SELECT TRIM(Cod_Tecnologia), TRIM(Tecnologia), TRIM(Tipo)
FROM stg_tecnologia;

-- Chave_Empresa nao e carregada: e o nome em maiusculas (coluna derivada).
-- A unicidade do nome e garantida pela restricao uq_empresa_nome.
INSERT INTO empresa (cod_empresa, nome, anuncios_coletados)
SELECT TRIM(Cod_Empresa), TRIM(Empresa),
       CAST(REPLACE(REPLACE(TRIM(Anuncios_Coletados), '.', ''), ',', '.') AS INT)
FROM stg_empresa;

-- 3) pesquisa salarial: faixa -> salario e cargo -> area (dependencias transitivas)
--    SELECT DISTINCT entrega uma linha por faixa/cargo. Se a mesma faixa viesse com
--    dois salarios (ou o mesmo cargo com duas areas), a PK recusaria a carga:
--    contradicao nos dados, a corrigir na Etapa 2.
INSERT INTO faixa_salarial (faixa, salario_estimado, ordem)
SELECT faixa,
       salario,
       ROW_NUMBER() OVER (ORDER BY salario)
FROM (
  SELECT DISTINCT
         TRIM(Faixa_Salarial) AS faixa,
         CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Salario_Estimado),
              'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(10,2)) AS salario
  FROM stg_pesquisa
) f;

INSERT INTO cargo_pesquisa (cargo, cod_area)
SELECT DISTINCT TRIM(Cargo_Pesquisa), TRIM(Cod_Area)
FROM stg_pesquisa;

-- 4) vaga: o "cabecalho" do anuncio (data dd/mm/aaaa -> aaaa-mm-dd)
--    Qtd_Skills e Repostagem NAO sao armazenadas (colunas derivadas):
--    sao recalculadas na view fato_vagas e conferidas em K1.
INSERT INTO vaga (id_vaga, data_publicacao, cod_fonte, cod_empresa, cod_area,
                  senioridade, modalidade, uf, cidade, titulo, chave_vaga)
SELECT TRIM(ID_Vaga),
       SUBSTR(TRIM(Data_Publicacao), 7, 4) || '-' || SUBSTR(TRIM(Data_Publicacao), 4, 2)
         || '-' || SUBSTR(TRIM(Data_Publicacao), 1, 2),
       TRIM(Cod_Fonte),
       TRIM(Cod_Empresa),
       TRIM(Cod_Area),
       TRIM(Senioridade),
       TRIM(Modalidade),
       TRIM(UF),
       TRIM(Cidade),
       TRIM(Titulo),
       TRIM(Chave_Vaga)
FROM stg_vagas;

-- 5) vaga_tecnologia: os itens de cada anuncio. As colunas repetidas do cabecalho
--    (data, fonte, area, senioridade, modalidade, UF) ficam so em vaga.
INSERT INTO vaga_tecnologia (id_vaga, cod_tecnologia)
SELECT TRIM(ID_Vaga), TRIM(Cod_Tecnologia)
FROM stg_vaga_tecnologia;

-- 6) pesquisa_resposta: uma linha por profissional
INSERT INTO pesquisa_resposta (id_resposta, ano_pesquisa, data_resposta, uf, cargo,
                               senioridade, modalidade, faixa_salarial,
                               usa_sql, usa_python, usa_r)
SELECT TRIM(ID_Resposta),
       CAST(TRIM(Ano_Pesquisa) AS INT),
       SUBSTR(TRIM(Data_Resposta), 7, 4) || '-' || SUBSTR(TRIM(Data_Resposta), 4, 2)
         || '-' || SUBSTR(TRIM(Data_Resposta), 1, 2),
       TRIM(UF),
       TRIM(Cargo_Pesquisa),
       TRIM(Senioridade),
       TRIM(Modalidade),
       TRIM(Faixa_Salarial),
       CAST(NULLIF(TRIM(Usa_SQL), '') AS INT),
       CAST(NULLIF(TRIM(Usa_Python), '') AS INT),
       CAST(NULLIF(TRIM(Usa_R), '') AS INT)
FROM stg_pesquisa;
