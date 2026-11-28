-- =============================================================
-- techjobs_ddl.sql -- estrutura do banco techjobs (Etapa 4: Banco de Dados & SQL)
-- TechJobs Insight -- Monitoramento e Analise de Vagas em TI
-- ILP590 Microinformatica Aplicada -- Fatec Sao Paulo -- 2026/2
-- SGBD de referencia: SQLite 3 (DB Browser for SQLite).
-- Compativel com MySQL 8 (ver docs/modelo_relacional.md, secao MySQL).
-- Ordem: primeiro as tabelas "pai" (sem FK), depois as "filhas".
-- Reexecutavel: apaga tudo e recria do zero (depois reimporte os CSVs).
-- =============================================================

PRAGMA foreign_keys = ON;   -- SQLite: liga a verificacao de FK nesta conexao

-- Views da camada analitica (recriadas por techjobs_views.sql)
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

-- Recriacao limpa: apaga na ordem inversa das dependencias (filhas antes das maes)
DROP TABLE IF EXISTS vaga_global_tecnologia;
DROP TABLE IF EXISTS vaga_global;
DROP TABLE IF EXISTS vaga_tecnologia;
DROP TABLE IF EXISTS vaga;
DROP TABLE IF EXISTS pesquisa_resposta;
DROP TABLE IF EXISTS cargo_pesquisa;
DROP TABLE IF EXISTS faixa_salarial;
DROP TABLE IF EXISTS empresa;
DROP TABLE IF EXISTS fonte;
DROP TABLE IF EXISTS area;
DROP TABLE IF EXISTS senioridade;
DROP TABLE IF EXISTS modalidade;
DROP TABLE IF EXISTS uf;
DROP TABLE IF EXISTS tecnologia;
DROP TABLE IF EXISTS calendario;
DROP TABLE IF EXISTS stg_vagas;
DROP TABLE IF EXISTS stg_vaga_tecnologia;
DROP TABLE IF EXISTS stg_pesquisa;
DROP TABLE IF EXISTS stg_fonte;
DROP TABLE IF EXISTS stg_empresa;
DROP TABLE IF EXISTS stg_area;
DROP TABLE IF EXISTS stg_senioridade;
DROP TABLE IF EXISTS stg_modalidade;
DROP TABLE IF EXISTS stg_uf;
DROP TABLE IF EXISTS stg_tecnologia;
DROP TABLE IF EXISTS stg_uf_coord;

-- -------------------------------------------------------------
-- 1) Dimensoes / cadastros (vindos da aba Cadastros da Etapa 1, via Etapa 2)
-- -------------------------------------------------------------
CREATE TABLE fonte (
  cod_fonte   CHAR(4)      NOT NULL,
  nome        VARCHAR(40)  NOT NULL,
  tipo        VARCHAR(40)  NOT NULL,
  dominio     VARCHAR(60),
  CONSTRAINT pk_fonte PRIMARY KEY (cod_fonte),
  CONSTRAINT uq_fonte_nome UNIQUE (nome)
);

CREATE TABLE area (
  cod_area    CHAR(3)      NOT NULL,
  nome        VARCHAR(40)  NOT NULL,
  familia     VARCHAR(30)  NOT NULL,
  CONSTRAINT pk_area PRIMARY KEY (cod_area),
  CONSTRAINT uq_area_nome UNIQUE (nome),
  CONSTRAINT ck_area_familia CHECK (familia IN ('Desenvolvimento', 'Dados & IA',
    'Infraestrutura & Cloud', 'Suporte & Hardware', 'Qualidade & Segurança',
    'Sistemas & Negócio', 'Design', 'Outros'))
);

CREATE TABLE senioridade (
  senioridade VARCHAR(15)  NOT NULL,
  ordem       INT          NOT NULL,
  grupo       VARCHAR(12)  NOT NULL,
  CONSTRAINT pk_senioridade PRIMARY KEY (senioridade),
  CONSTRAINT uq_senioridade_ordem UNIQUE (ordem),
  CONSTRAINT ck_senioridade_ordem CHECK (ordem BETWEEN 1 AND 99),
  CONSTRAINT ck_senioridade_grupo CHECK (grupo IN ('Entrada', 'Experiente'))
);

CREATE TABLE modalidade (
  modalidade  VARCHAR(15)  NOT NULL,
  descricao   VARCHAR(60)  NOT NULL,
  CONSTRAINT pk_modalidade PRIMARY KEY (modalidade),
  CONSTRAINT ck_modalidade_lista
    CHECK (modalidade IN ('Presencial', 'Híbrido', 'Remoto', 'Não informado'))
);

CREATE TABLE uf (
  uf          CHAR(2)      NOT NULL,
  estado      VARCHAR(40)  NOT NULL,
  regiao      VARCHAR(15)  NOT NULL,
  latitude    DECIMAL(8,5),            -- capital da UF (referencia geografica do mapa)
  longitude   DECIMAL(8,5),            -- nulas para BR, EX e ND
  CONSTRAINT pk_uf PRIMARY KEY (uf),
  CONSTRAINT ck_uf_regiao CHECK (regiao IN ('Norte', 'Nordeste', 'Centro-Oeste',
    'Sudeste', 'Sul', 'Nacional', 'Exterior', 'Não informado')),
  CONSTRAINT ck_uf_coordenadas CHECK (
    (latitude IS NULL AND longitude IS NULL)
    OR (latitude BETWEEN -34 AND 6 AND longitude BETWEEN -75 AND -28))
);

CREATE TABLE tecnologia (
  cod_tecnologia CHAR(4)     NOT NULL,
  nome           VARCHAR(60) NOT NULL,
  tipo           VARCHAR(40) NOT NULL,
  CONSTRAINT pk_tecnologia PRIMARY KEY (cod_tecnologia),
  CONSTRAINT uq_tecnologia_nome UNIQUE (nome)
);

CREATE TABLE empresa (
  cod_empresa        CHAR(6)      NOT NULL,
  nome               VARCHAR(150) NOT NULL,
  anuncios_coletados INT          NOT NULL,   -- anuncios brutos da empresa (aceitos + rejeitados na Etapa 2)
  CONSTRAINT pk_empresa PRIMARY KEY (cod_empresa),
  CONSTRAINT uq_empresa_nome UNIQUE (nome),
  CONSTRAINT ck_empresa_anuncios CHECK (anuncios_coletados >= 0)
);

CREATE TABLE calendario (
  data          DATE         NOT NULL,
  ano           INT          NOT NULL,
  mes           INT          NOT NULL,
  nome_mes      VARCHAR(10)  NOT NULL,
  mes_abrev     CHAR(3)      NOT NULL,
  ano_mes       CHAR(7)      NOT NULL,
  mes_inicio    DATE         NOT NULL,
  trimestre     CHAR(2)      NOT NULL,
  semana_ano    INT          NOT NULL,
  dia_semana    INT          NOT NULL,     -- 1 = segunda ... 7 = domingo
  nome_dia      VARCHAR(15)  NOT NULL,
  fim_de_semana CHAR(3)      NOT NULL,     -- 'Sim' / 'Não'
  feriado       CHAR(3)      NOT NULL,     -- 'Sim' / 'Não'
  CONSTRAINT pk_calendario PRIMARY KEY (data),
  CONSTRAINT ck_calendario_mes CHECK (mes BETWEEN 1 AND 12),
  CONSTRAINT ck_calendario_dia_semana CHECK (dia_semana BETWEEN 1 AND 7),
  CONSTRAINT ck_calendario_fds CHECK (fim_de_semana IN ('Sim', 'Não')),
  CONSTRAINT ck_calendario_feriado CHECK (feriado IN ('Sim', 'Não'))
);

-- Pesquisa salarial (State of Data Brazil): dependencias transitivas da Etapa 2
-- (faixa -> salario estimado; cargo -> area) viram tabelas proprias (3a forma normal)
CREATE TABLE faixa_salarial (
  faixa            VARCHAR(40)   NOT NULL,
  salario_estimado DECIMAL(10,2) NOT NULL,   -- ponto medio da faixa (regra da Etapa 2)
  ordem            INT           NOT NULL,
  CONSTRAINT pk_faixa_salarial PRIMARY KEY (faixa),
  CONSTRAINT uq_faixa_salario UNIQUE (salario_estimado),
  CONSTRAINT uq_faixa_ordem UNIQUE (ordem),
  CONSTRAINT ck_faixa_salario CHECK (salario_estimado > 0)
);

CREATE TABLE cargo_pesquisa (
  cargo     VARCHAR(80) NOT NULL,
  cod_area  CHAR(3)     NOT NULL,
  CONSTRAINT pk_cargo_pesquisa PRIMARY KEY (cargo),
  CONSTRAINT fk_cargo_area FOREIGN KEY (cod_area)
    REFERENCES area (cod_area)
);

-- -------------------------------------------------------------
-- 2) Fatos
-- -------------------------------------------------------------
-- Cabecalho do anuncio: tudo o que e da vaga, uma unica vez
CREATE TABLE vaga (
  id_vaga          VARCHAR(60)  NOT NULL,
  data_publicacao  DATE         NOT NULL,
  cod_fonte        CHAR(4)      NOT NULL,
  cod_empresa      CHAR(6)      NOT NULL,
  cod_area         CHAR(3)      NOT NULL,
  senioridade      VARCHAR(15)  NOT NULL,
  modalidade       VARCHAR(15)  NOT NULL,
  uf               CHAR(2)      NOT NULL,
  cidade           VARCHAR(60)  NOT NULL,
  titulo           VARCHAR(255) NOT NULL,
  chave_vaga       VARCHAR(400) NOT NULL,   -- titulo|empresa|local: mesma vaga em datas/portais diferentes
  CONSTRAINT pk_vaga PRIMARY KEY (id_vaga),
  CONSTRAINT fk_vaga_calendario FOREIGN KEY (data_publicacao)
    REFERENCES calendario (data),
  CONSTRAINT fk_vaga_fonte FOREIGN KEY (cod_fonte)
    REFERENCES fonte (cod_fonte),
  CONSTRAINT fk_vaga_empresa FOREIGN KEY (cod_empresa)
    REFERENCES empresa (cod_empresa),
  CONSTRAINT fk_vaga_area FOREIGN KEY (cod_area)
    REFERENCES area (cod_area),
  CONSTRAINT fk_vaga_senioridade FOREIGN KEY (senioridade)
    REFERENCES senioridade (senioridade),
  CONSTRAINT fk_vaga_modalidade FOREIGN KEY (modalidade)
    REFERENCES modalidade (modalidade),
  CONSTRAINT fk_vaga_uf FOREIGN KEY (uf)
    REFERENCES uf (uf),
  CONSTRAINT ck_vaga_textos CHECK (cidade <> '' AND titulo <> '' AND chave_vaga <> '')
);

-- Itens do anuncio: cada tecnologia/competencia pedida (ponte N:N vaga x tecnologia)
CREATE TABLE vaga_tecnologia (
  id_vaga         VARCHAR(60) NOT NULL,
  cod_tecnologia  CHAR(4)     NOT NULL,
  CONSTRAINT pk_vaga_tecnologia PRIMARY KEY (id_vaga, cod_tecnologia),
  CONSTRAINT fk_vt_vaga FOREIGN KEY (id_vaga)
    REFERENCES vaga (id_vaga),
  CONSTRAINT fk_vt_tecnologia FOREIGN KEY (cod_tecnologia)
    REFERENCES tecnologia (cod_tecnologia)
);

-- Uma resposta (profissional) da pesquisa salarial
CREATE TABLE pesquisa_resposta (
  id_resposta     VARCHAR(40) NOT NULL,
  ano_pesquisa    INT         NOT NULL,
  data_resposta   DATE        NOT NULL,   -- fora do recorte das vagas: sem FK para calendario
  uf              CHAR(2)     NOT NULL,
  cargo           VARCHAR(80) NOT NULL,
  senioridade     VARCHAR(15) NOT NULL,
  modalidade      VARCHAR(15) NOT NULL,
  faixa_salarial  VARCHAR(40) NOT NULL,
  usa_sql         INT,                    -- 1 = usa; 0 = nao usa; nulo = nao respondeu
  usa_python      INT,
  usa_r           INT,
  CONSTRAINT pk_pesquisa_resposta PRIMARY KEY (id_resposta),
  CONSTRAINT fk_pesquisa_uf FOREIGN KEY (uf)
    REFERENCES uf (uf),
  CONSTRAINT fk_pesquisa_cargo FOREIGN KEY (cargo)
    REFERENCES cargo_pesquisa (cargo),
  CONSTRAINT fk_pesquisa_senioridade FOREIGN KEY (senioridade)
    REFERENCES senioridade (senioridade),
  CONSTRAINT fk_pesquisa_modalidade FOREIGN KEY (modalidade)
    REFERENCES modalidade (modalidade),
  CONSTRAINT fk_pesquisa_faixa FOREIGN KEY (faixa_salarial)
    REFERENCES faixa_salarial (faixa),
  CONSTRAINT ck_pesquisa_ano CHECK (ano_pesquisa BETWEEN 2020 AND 2030),
  CONSTRAINT ck_pesquisa_usos CHECK (usa_sql IN (0, 1) AND usa_python IN (0, 1)
    AND usa_r IN (0, 1))
);

-- -------------------------------------------------------------
-- 3) Dado externo: reservado para a etapa de APIs (Remotive Jobs API)
--    Criado agora; recebe dados reais na etapa de APIs. O script
--    techjobs_remotive_SIMULADO.sql permite testar a consulta C4 ja.
-- -------------------------------------------------------------
CREATE TABLE vaga_global (
  id_vaga_global   VARCHAR(30)  NOT NULL,
  fonte_api        VARCHAR(20)  NOT NULL,   -- 'Remotive' (API) ou 'SIMULADO' (teste)
  data_publicacao  DATE         NOT NULL,
  data_coleta      DATE         NOT NULL,
  titulo           VARCHAR(255) NOT NULL,
  empresa          VARCHAR(150),
  categoria        VARCHAR(60),
  tipo_contrato    VARCHAR(30),
  local_candidato  VARCHAR(120),
  salario_texto    VARCHAR(120),
  CONSTRAINT pk_vaga_global PRIMARY KEY (id_vaga_global),
  CONSTRAINT ck_vaga_global_fonte CHECK (fonte_api IN ('Remotive', 'SIMULADO'))
);

CREATE TABLE vaga_global_tecnologia (
  id_vaga_global  VARCHAR(30) NOT NULL,
  cod_tecnologia  CHAR(4)     NOT NULL,
  CONSTRAINT pk_vaga_global_tecnologia PRIMARY KEY (id_vaga_global, cod_tecnologia),
  CONSTRAINT fk_vgt_vaga_global FOREIGN KEY (id_vaga_global)
    REFERENCES vaga_global (id_vaga_global),
  CONSTRAINT fk_vgt_tecnologia FOREIGN KEY (cod_tecnologia)
    REFERENCES tecnologia (cod_tecnologia)
);

-- -------------------------------------------------------------
-- 4) Indices nas chaves estrangeiras e colunas de filtro frequente
-- -------------------------------------------------------------
CREATE INDEX ix_vaga_area_data      ON vaga (cod_area, data_publicacao);
CREATE INDEX ix_vaga_data           ON vaga (data_publicacao);
CREATE INDEX ix_vaga_chave_data     ON vaga (chave_vaga, data_publicacao);
CREATE INDEX ix_vaga_empresa        ON vaga (cod_empresa);
CREATE INDEX ix_vt_tecnologia       ON vaga_tecnologia (cod_tecnologia);
CREATE INDEX ix_pesquisa_cargo      ON pesquisa_resposta (cargo);
CREATE INDEX ix_pesquisa_senioridade ON pesquisa_resposta (senioridade);
CREATE INDEX ix_cargo_area          ON cargo_pesquisa (cod_area);
CREATE INDEX ix_vgt_tecnologia      ON vaga_global_tecnologia (cod_tecnologia);
CREATE INDEX ix_calendario_mes      ON calendario (ano_mes);

-- -------------------------------------------------------------
-- 5) Staging: recebem os CSVs exatamente como vieram (so TEXT)
--    Mesma ordem de colunas dos CSVs exportados da Etapa 2.
-- -------------------------------------------------------------
CREATE TABLE stg_vagas (
  ID_Vaga TEXT, Data_Publicacao TEXT, Cod_Fonte TEXT, Cod_Empresa TEXT, Cod_Area TEXT,
  Senioridade TEXT, Modalidade TEXT, UF TEXT, Cidade TEXT, Titulo TEXT, Qtd_Skills TEXT,
  Chave_Vaga TEXT, Repostagem TEXT, Arquivo_Origem TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_vaga_tecnologia (
  ID_Vaga TEXT, Cod_Tecnologia TEXT, Data_Publicacao TEXT, Cod_Fonte TEXT, Cod_Area TEXT,
  Senioridade TEXT, Modalidade TEXT, UF TEXT
);
CREATE TABLE stg_pesquisa (
  ID_Resposta TEXT, Ano_Pesquisa TEXT, Data_Resposta TEXT, UF TEXT, Cod_Area TEXT,
  Cargo_Pesquisa TEXT, Senioridade TEXT, Modalidade TEXT, Faixa_Salarial TEXT,
  Salario_Estimado TEXT, Usa_SQL TEXT, Usa_Python TEXT, Usa_R TEXT,
  Arquivo_Origem TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_fonte (
  Cod_Fonte TEXT, Fonte TEXT, Tipo TEXT, Dominio TEXT
);
CREATE TABLE stg_empresa (
  Cod_Empresa TEXT, Empresa TEXT, Chave_Empresa TEXT, Anuncios_Coletados TEXT
);
CREATE TABLE stg_area (
  Cod_Area TEXT, Area TEXT, Familia TEXT
);
CREATE TABLE stg_senioridade (
  Senioridade TEXT, Ordem TEXT, Grupo TEXT
);
CREATE TABLE stg_modalidade (
  Modalidade TEXT, Descricao TEXT
);
CREATE TABLE stg_uf (
  UF TEXT, Estado TEXT, Regiao TEXT
);
CREATE TABLE stg_tecnologia (
  Cod_Tecnologia TEXT, Tecnologia TEXT, Tipo TEXT
);
CREATE TABLE stg_uf_coord (
  UF TEXT, Capital TEXT, Latitude TEXT, Longitude TEXT
);
