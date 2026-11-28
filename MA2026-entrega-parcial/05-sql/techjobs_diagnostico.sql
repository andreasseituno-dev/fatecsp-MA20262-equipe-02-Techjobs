-- =============================================================
-- techjobs_diagnostico.sql -- diagnostico da staging ANTES da carga (Etapa 4)
-- Roda depois de importar os CSVs nas tabelas stg_* e antes de techjobs_carga.sql.
-- Tudo aqui deve dar 0 (ou nenhuma linha): se algo aparecer, a carga vai
-- falhar numa restricao. Nesse caso a correcao e feita na Etapa 2.
-- Execute UMA consulta por vez (selecione o bloco e Ctrl+Enter no DB4S).
-- =============================================================

-- D1) Linhas importadas por tabela de staging (comparar com a aba Conferencia da Etapa 2)
SELECT 'stg_vagas' AS tabela, COUNT(*) AS linhas FROM stg_vagas
UNION ALL SELECT 'stg_vaga_tecnologia', COUNT(*) FROM stg_vaga_tecnologia
UNION ALL SELECT 'stg_pesquisa',        COUNT(*) FROM stg_pesquisa
UNION ALL SELECT 'stg_fonte',           COUNT(*) FROM stg_fonte
UNION ALL SELECT 'stg_empresa',         COUNT(*) FROM stg_empresa
UNION ALL SELECT 'stg_area',            COUNT(*) FROM stg_area
UNION ALL SELECT 'stg_senioridade',     COUNT(*) FROM stg_senioridade
UNION ALL SELECT 'stg_modalidade',      COUNT(*) FROM stg_modalidade
UNION ALL SELECT 'stg_uf',              COUNT(*) FROM stg_uf
UNION ALL SELECT 'stg_tecnologia',      COUNT(*) FROM stg_tecnologia
UNION ALL SELECT 'stg_uf_coord',        COUNT(*) FROM stg_uf_coord;

-- D2) Chaves duplicadas (viraram PK no banco)
SELECT 'ID_Vaga repetido' AS teste, COUNT(*) - COUNT(DISTINCT TRIM(ID_Vaga)) AS ocorrencias
FROM stg_vagas
UNION ALL
SELECT 'Par vaga x tecnologia repetido',
       COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT TRIM(ID_Vaga), TRIM(Cod_Tecnologia)
                                         FROM stg_vaga_tecnologia) x)
FROM stg_vaga_tecnologia
UNION ALL
SELECT 'ID_Resposta repetido', COUNT(*) - COUNT(DISTINCT TRIM(ID_Resposta)) FROM stg_pesquisa
UNION ALL
SELECT 'Cod_Empresa repetido', COUNT(*) - COUNT(DISTINCT TRIM(Cod_Empresa)) FROM stg_empresa
UNION ALL
SELECT 'Nome de empresa repetido', COUNT(*) - COUNT(DISTINCT TRIM(Empresa)) FROM stg_empresa
UNION ALL
SELECT 'Cod_Tecnologia repetido', COUNT(*) - COUNT(DISTINCT TRIM(Cod_Tecnologia)) FROM stg_tecnologia
UNION ALL
SELECT 'Nome de tecnologia repetido', COUNT(*) - COUNT(DISTINCT TRIM(Tecnologia)) FROM stg_tecnologia;

-- D3) Campos obrigatorios vazios
SELECT 'Vaga sem data/fonte/empresa/area/titulo' AS teste, COUNT(*) AS ocorrencias
FROM stg_vagas
WHERE COALESCE(TRIM(Data_Publicacao), '') = '' OR COALESCE(TRIM(Cod_Fonte), '') = ''
   OR COALESCE(TRIM(Cod_Empresa), '') = ''     OR COALESCE(TRIM(Cod_Area), '') = ''
   OR COALESCE(TRIM(Titulo), '') = ''          OR COALESCE(TRIM(Chave_Vaga), '') = ''
UNION ALL
SELECT 'Resposta sem cargo/faixa/salario', COUNT(*)
FROM stg_pesquisa
WHERE COALESCE(TRIM(Cargo_Pesquisa), '') = '' OR COALESCE(TRIM(Faixa_Salarial), '') = ''
   OR COALESCE(TRIM(Salario_Estimado), '') = '';

-- D4) Datas fora do padrao dd/mm/aaaa ou fora do recorte 01/07 a 31/10/2026
SELECT 'Data de publicacao invalida' AS teste, COUNT(*) AS ocorrencias
FROM stg_vagas
WHERE TRIM(Data_Publicacao) NOT GLOB '[0-3][0-9]/[01][0-9]/[12][0-9][0-9][0-9]'
UNION ALL
SELECT 'Publicacao fora do recorte', COUNT(*)
FROM stg_vagas
WHERE SUBSTR(TRIM(Data_Publicacao), 7, 4) || '-' || SUBSTR(TRIM(Data_Publicacao), 4, 2)
        || '-' || SUBSTR(TRIM(Data_Publicacao), 1, 2) NOT BETWEEN '2026-07-01' AND '2026-10-31'
UNION ALL
SELECT 'Data de resposta invalida', COUNT(*)
FROM stg_pesquisa
WHERE TRIM(Data_Resposta) NOT GLOB '[0-3][0-9]/[01][0-9]/[12][0-9][0-9][0-9]';

-- D5) Codigos que nao existem nos cadastros (viraram FK no banco)
SELECT 'Vaga com fonte inexistente' AS teste, COUNT(*) AS ocorrencias
FROM stg_vagas v WHERE TRIM(v.Cod_Fonte) NOT IN (SELECT TRIM(Cod_Fonte) FROM stg_fonte)
UNION ALL
SELECT 'Vaga com empresa inexistente', COUNT(*)
FROM stg_vagas v WHERE TRIM(v.Cod_Empresa) NOT IN (SELECT TRIM(Cod_Empresa) FROM stg_empresa)
UNION ALL
SELECT 'Vaga com area inexistente', COUNT(*)
FROM stg_vagas v WHERE TRIM(v.Cod_Area) NOT IN (SELECT TRIM(Cod_Area) FROM stg_area)
UNION ALL
SELECT 'Vaga com senioridade inexistente', COUNT(*)
FROM stg_vagas v WHERE TRIM(v.Senioridade) NOT IN (SELECT TRIM(Senioridade) FROM stg_senioridade)
UNION ALL
SELECT 'Vaga com modalidade inexistente', COUNT(*)
FROM stg_vagas v WHERE TRIM(v.Modalidade) NOT IN (SELECT TRIM(Modalidade) FROM stg_modalidade)
UNION ALL
SELECT 'Vaga com UF inexistente', COUNT(*)
FROM stg_vagas v WHERE TRIM(v.UF) NOT IN (SELECT TRIM(UF) FROM stg_uf)
UNION ALL
SELECT 'Ligacao com vaga inexistente', COUNT(*)
FROM stg_vaga_tecnologia s WHERE TRIM(s.ID_Vaga) NOT IN (SELECT TRIM(ID_Vaga) FROM stg_vagas)
UNION ALL
SELECT 'Ligacao com tecnologia inexistente', COUNT(*)
FROM stg_vaga_tecnologia s
WHERE TRIM(s.Cod_Tecnologia) NOT IN (SELECT TRIM(Cod_Tecnologia) FROM stg_tecnologia)
UNION ALL
SELECT 'Resposta com area inexistente', COUNT(*)
FROM stg_pesquisa p WHERE TRIM(p.Cod_Area) NOT IN (SELECT TRIM(Cod_Area) FROM stg_area)
UNION ALL
SELECT 'Resposta com UF inexistente', COUNT(*)
FROM stg_pesquisa p WHERE TRIM(p.UF) NOT IN (SELECT TRIM(UF) FROM stg_uf)
UNION ALL
SELECT 'Resposta com senioridade inexistente', COUNT(*)
FROM stg_pesquisa p WHERE TRIM(p.Senioridade) NOT IN (SELECT TRIM(Senioridade) FROM stg_senioridade)
UNION ALL
SELECT 'Resposta com modalidade inexistente', COUNT(*)
FROM stg_pesquisa p WHERE TRIM(p.Modalidade) NOT IN (SELECT TRIM(Modalidade) FROM stg_modalidade)
UNION ALL
SELECT 'Coordenada de UF inexistente', COUNT(*)
FROM stg_uf_coord c WHERE TRIM(c.UF) NOT IN (SELECT TRIM(UF) FROM stg_uf);

-- D6) Dependencias transitivas que o banco normaliza: devem ser funcoes (1 valor)
--     faixa -> salario (tabela faixa_salarial) e cargo -> area (tabela cargo_pesquisa)
SELECT 'Faixa com mais de um salario' AS teste, COUNT(*) AS ocorrencias
FROM (SELECT TRIM(Faixa_Salarial) FROM stg_pesquisa
      GROUP BY TRIM(Faixa_Salarial)
      HAVING COUNT(DISTINCT TRIM(Salario_Estimado)) > 1) x
UNION ALL
SELECT 'Salario em mais de uma faixa', COUNT(*)
FROM (SELECT TRIM(Salario_Estimado) FROM stg_pesquisa
      GROUP BY TRIM(Salario_Estimado)
      HAVING COUNT(DISTINCT TRIM(Faixa_Salarial)) > 1) x
UNION ALL
SELECT 'Cargo com mais de uma area', COUNT(*)
FROM (SELECT TRIM(Cargo_Pesquisa) FROM stg_pesquisa
      GROUP BY TRIM(Cargo_Pesquisa)
      HAVING COUNT(DISTINCT TRIM(Cod_Area)) > 1) x
UNION ALL
SELECT 'Qtd_Skills diferente das ligacoes da vaga', COUNT(*)
FROM stg_vagas v
LEFT JOIN (SELECT TRIM(ID_Vaga) AS id, COUNT(*) AS qtd
           FROM stg_vaga_tecnologia GROUP BY TRIM(ID_Vaga)) s ON s.id = TRIM(v.ID_Vaga)
WHERE CAST(TRIM(v.Qtd_Skills) AS INT) <> COALESCE(s.qtd, 0)
UNION ALL
SELECT 'Chave_Empresa diferente do nome em maiusculas', COUNT(*)
FROM stg_empresa
WHERE TRIM(Chave_Empresa) <> UPPER(TRIM(Empresa))
  AND TRIM(Empresa) GLOB '*[^ -~]*' = 0;   -- UPPER do SQLite so trata ASCII
