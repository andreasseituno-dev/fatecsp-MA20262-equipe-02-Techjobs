-- =============================================================
-- techjobs_remotive_SIMULADO.sql -- PROVISORIO (apagar na etapa de APIs)
-- Vagas remotas internacionais INVENTADAS so para testar a consulta C4
-- (cruzamento demanda local x vagas remotas globais) e a pagina
-- "Remoto & Global" do painel. NAO sao dados reais e nao devem ser
-- usados em nenhuma analise: todas as linhas tem fonte_api = 'SIMULADO'.
-- Na etapa de APIs, vaga_global e vaga_global_tecnologia serao preenchidas
-- pela Remotive Jobs API (fonte_api = 'Remotive'), com as tags mapeadas
-- para o cadastro de tecnologias (mesmos codigos de tecnologia).
-- Executar DEPOIS de techjobs_carga.sql (que esvazia estas tabelas).
-- =============================================================

PRAGMA foreign_keys = ON;

DELETE FROM vaga_global_tecnologia;
DELETE FROM vaga_global;

INSERT INTO vaga_global (id_vaga_global, fonte_api, data_publicacao, data_coleta, titulo,
                         empresa, categoria, tipo_contrato, local_candidato, salario_texto) VALUES
  ('SIM-0001', 'SIMULADO', '2026-07-08', '2026-10-31', 'Backend Engineer (Python)',       'Empresa Global Simulada 01', 'Software Development', 'full_time', 'Worldwide',     '$70k - $90k'),
  ('SIM-0002', 'SIMULADO', '2026-07-15', '2026-10-31', 'Full Stack Developer',            'Empresa Global Simulada 02', 'Software Development', 'full_time', 'Americas',      NULL),
  ('SIM-0003', 'SIMULADO', '2026-07-22', '2026-10-31', 'DevOps Engineer',                 'Empresa Global Simulada 03', 'DevOps / Sysadmin',    'full_time', 'LATAM',         '$60k - $80k'),
  ('SIM-0004', 'SIMULADO', '2026-08-03', '2026-10-31', 'Data Engineer',                   'Empresa Global Simulada 04', 'Data Analysis',        'contract',  'Worldwide',     NULL),
  ('SIM-0005', 'SIMULADO', '2026-08-10', '2026-10-31', 'Frontend Developer',              'Empresa Global Simulada 05', 'Software Development', 'full_time', 'Brazil',        NULL),
  ('SIM-0006', 'SIMULADO', '2026-08-17', '2026-10-31', 'Data Analyst',                    'Empresa Global Simulada 06', 'Data Analysis',        'full_time', 'Americas',      '$40k - $55k'),
  ('SIM-0007', 'SIMULADO', '2026-08-24', '2026-10-31', 'QA Automation Engineer',          'Empresa Global Simulada 07', 'QA',                   'contract',  'LATAM',         NULL),
  ('SIM-0008', 'SIMULADO', '2026-08-31', '2026-10-31', 'Mobile Developer (Flutter)',      'Empresa Global Simulada 08', 'Software Development', 'full_time', 'Worldwide',     NULL),
  ('SIM-0009', 'SIMULADO', '2026-09-02', '2026-10-31', 'Cloud Engineer',                  'Empresa Global Simulada 09', 'DevOps / Sysadmin',    'full_time', 'Europe',        '$65k - $85k'),
  ('SIM-0010', 'SIMULADO', '2026-09-07', '2026-10-31', 'Machine Learning Engineer',       'Empresa Global Simulada 10', 'AI / ML',              'full_time', 'Worldwide',     NULL),
  ('SIM-0011', 'SIMULADO', '2026-09-11', '2026-10-31', 'Java Developer',                  'Empresa Global Simulada 11', 'Software Development', 'contract',  'LATAM',         NULL),
  ('SIM-0012', 'SIMULADO', '2026-09-16', '2026-10-31', 'Go Developer',                    'Empresa Global Simulada 12', 'Software Development', 'full_time', 'Americas',      '$75k - $95k'),
  ('SIM-0013', 'SIMULADO', '2026-09-21', '2026-10-31', 'Product Designer',                'Empresa Global Simulada 13', 'Design',               'full_time', 'Worldwide',     NULL),
  ('SIM-0014', 'SIMULADO', '2026-09-25', '2026-10-31', 'Analytics Engineer',              'Empresa Global Simulada 14', 'Data Analysis',        'full_time', 'Europe',        NULL),
  ('SIM-0015', 'SIMULADO', '2026-09-29', '2026-10-31', 'Site Reliability Engineer',       'Empresa Global Simulada 15', 'DevOps / Sysadmin',    'full_time', 'Worldwide',     '$80k - $100k'),
  ('SIM-0016', 'SIMULADO', '2026-10-02', '2026-10-31', '.NET Developer',                  'Empresa Global Simulada 16', 'Software Development', 'contract',  'Brazil',        NULL),
  ('SIM-0017', 'SIMULADO', '2026-10-06', '2026-10-31', 'PHP Developer (Laravel)',         'Empresa Global Simulada 17', 'Software Development', 'freelance', 'Worldwide',     NULL),
  ('SIM-0018', 'SIMULADO', '2026-10-09', '2026-10-31', 'Ruby on Rails Developer',         'Empresa Global Simulada 18', 'Software Development', 'full_time', 'Americas',      NULL),
  ('SIM-0019', 'SIMULADO', '2026-10-13', '2026-10-31', 'Data Scientist',                  'Empresa Global Simulada 19', 'AI / ML',              'full_time', 'Worldwide',     '$70k - $95k'),
  ('SIM-0020', 'SIMULADO', '2026-10-16', '2026-10-31', 'IT Support Specialist',           'Empresa Global Simulada 20', 'Customer Service',     'full_time', 'LATAM',         NULL),
  ('SIM-0021', 'SIMULADO', '2026-10-20', '2026-10-31', 'Security Engineer',               'Empresa Global Simulada 21', 'DevOps / Sysadmin',    'full_time', 'Europe',        NULL),
  ('SIM-0022', 'SIMULADO', '2026-10-23', '2026-10-31', 'Backend Engineer (Node.js)',      'Empresa Global Simulada 22', 'Software Development', 'full_time', 'Worldwide',     NULL),
  ('SIM-0023', 'SIMULADO', '2026-10-27', '2026-10-31', 'BI Developer',                    'Empresa Global Simulada 23', 'Data Analysis',        'contract',  'Americas',      NULL),
  ('SIM-0024', 'SIMULADO', '2026-10-30', '2026-10-31', 'AI Engineer (LLMs)',              'Empresa Global Simulada 24', 'AI / ML',              'full_time', 'Worldwide',     '$90k - $120k');

-- Tecnologias pedidas: os codigos vem do cadastro (nenhum codigo digitado).
-- Cada INSERT deve inserir exatamente a quantidade de nomes listados (conferido em K3).
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0001', cod_tecnologia FROM tecnologia
WHERE nome IN ('Python', 'Django', 'PostgreSQL', 'AWS', 'Docker', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0002', cod_tecnologia FROM tecnologia
WHERE nome IN ('JavaScript', 'TypeScript', 'React', 'Node.js', 'PostgreSQL', 'Git');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0003', cod_tecnologia FROM tecnologia
WHERE nome IN ('Kubernetes', 'Docker', 'Terraform', 'AWS', 'Linux', 'CI/CD');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0004', cod_tecnologia FROM tecnologia
WHERE nome IN ('Python', 'SQL', 'Spark', 'Airflow', 'AWS', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0005', cod_tecnologia FROM tecnologia
WHERE nome IN ('JavaScript', 'TypeScript', 'React', 'Next.js', 'Git');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0006', cod_tecnologia FROM tecnologia
WHERE nome IN ('SQL', 'Python', 'Tableau', 'Excel', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0007', cod_tecnologia FROM tecnologia
WHERE nome IN ('Selenium', 'Cypress', 'JavaScript', 'Testes Automatizados', 'Git');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0008', cod_tecnologia FROM tecnologia
WHERE nome IN ('Flutter', 'Android', 'iOS', 'Git', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0009', cod_tecnologia FROM tecnologia
WHERE nome IN ('Azure', 'Terraform', 'Kubernetes', 'Linux', 'CI/CD');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0010', cod_tecnologia FROM tecnologia
WHERE nome IN ('Python', 'Machine Learning', 'Pandas', 'SQL', 'Docker', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0011', cod_tecnologia FROM tecnologia
WHERE nome IN ('Java', 'Spring', 'PostgreSQL', 'Docker', 'Kubernetes');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0012', cod_tecnologia FROM tecnologia
WHERE nome IN ('Go', 'Kubernetes', 'Docker', 'PostgreSQL', 'GCP');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0013', cod_tecnologia FROM tecnologia
WHERE nome IN ('Figma', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0014', cod_tecnologia FROM tecnologia
WHERE nome IN ('SQL', 'dbt', 'Snowflake', 'Python', 'Git');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0015', cod_tecnologia FROM tecnologia
WHERE nome IN ('Linux', 'Kubernetes', 'AWS', 'Python', 'Terraform');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0016', cod_tecnologia FROM tecnologia
WHERE nome IN ('C#', '.NET', 'Azure', 'SQL', 'Git');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0017', cod_tecnologia FROM tecnologia
WHERE nome IN ('PHP', 'Laravel', 'JavaScript', 'Vue.js', 'Banco de Dados');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0018', cod_tecnologia FROM tecnologia
WHERE nome IN ('Ruby', 'Ruby on Rails', 'PostgreSQL', 'Redis');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0019', cod_tecnologia FROM tecnologia
WHERE nome IN ('Python', 'SQL', 'Machine Learning', 'Pandas', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0020', cod_tecnologia FROM tecnologia
WHERE nome IN ('Windows', 'Gestão de Chamados', 'Redes de Computadores', 'Inglês');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0021', cod_tecnologia FROM tecnologia
WHERE nome IN ('Segurança da Informação', 'AWS', 'Linux', 'Python');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0022', cod_tecnologia FROM tecnologia
WHERE nome IN ('Node.js', 'TypeScript', 'MongoDB', 'AWS', 'GraphQL');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0023', cod_tecnologia FROM tecnologia
WHERE nome IN ('Power BI', 'SQL', 'Excel', 'Python');
INSERT INTO vaga_global_tecnologia (id_vaga_global, cod_tecnologia)
SELECT 'SIM-0024', cod_tecnologia FROM tecnologia
WHERE nome IN ('Python', 'LLMs & IA Generativa', 'Inteligência Artificial', 'Docker', 'API REST');
