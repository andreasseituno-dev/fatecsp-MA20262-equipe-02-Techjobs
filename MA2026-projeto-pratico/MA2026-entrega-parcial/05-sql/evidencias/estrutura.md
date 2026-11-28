# Estrutura do banco techjobs.db

Gerado por `scripts/montar_banco.py` em 28/11/2026 03:05. SQLite 3.50.4.

## Tabelas

| tabela | linhas | colunas | chave primaria | chaves estrangeiras |
|---|---|---|---|---|
| area | 18 | 3 | cod_area | - |
| calendario | 123 | 13 | data | - |
| cargo_pesquisa | 20 | 2 | cargo | cod_area -> area.cod_area |
| empresa | 4652 | 3 | cod_empresa | - |
| faixa_salarial | 13 | 3 | faixa | - |
| fonte | 10 | 4 | cod_fonte | - |
| modalidade | 4 | 2 | modalidade | - |
| pesquisa_resposta | 8087 | 11 | id_resposta | faixa_salarial -> faixa_salarial.faixa; modalidade -> modalidade.modalidade; senioridade -> senioridade.senioridade; cargo -> cargo_pesquisa.cargo; uf -> uf.uf |
| senioridade | 8 | 3 | senioridade | - |
| tecnologia | 328 | 3 | cod_tecnologia | - |
| uf | 30 | 5 | uf | - |
| vaga | 9564 | 11 | id_vaga | uf -> uf.uf; modalidade -> modalidade.modalidade; senioridade -> senioridade.senioridade; cod_area -> area.cod_area; cod_empresa -> empresa.cod_empresa; cod_fonte -> fonte.cod_fonte; data_publicacao -> calendario.data |
| vaga_global | 24 | 10 | id_vaga_global | - |
| vaga_global_tecnologia | 118 | 2 | id_vaga_global, cod_tecnologia | cod_tecnologia -> tecnologia.cod_tecnologia; id_vaga_global -> vaga_global.id_vaga_global |
| vaga_tecnologia | 62796 | 2 | id_vaga, cod_tecnologia | cod_tecnologia -> tecnologia.cod_tecnologia; id_vaga -> vaga.id_vaga |

## Colunas

### area

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| cod_area | CHAR(3) | sim | sim |
| nome | VARCHAR(40) | sim |  |
| familia | VARCHAR(30) | sim |  |

### calendario

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| data | DATE | sim | sim |
| ano | INT | sim |  |
| mes | INT | sim |  |
| nome_mes | VARCHAR(10) | sim |  |
| mes_abrev | CHAR(3) | sim |  |
| ano_mes | CHAR(7) | sim |  |
| mes_inicio | DATE | sim |  |
| trimestre | CHAR(2) | sim |  |
| semana_ano | INT | sim |  |
| dia_semana | INT | sim |  |
| nome_dia | VARCHAR(15) | sim |  |
| fim_de_semana | CHAR(3) | sim |  |
| feriado | CHAR(3) | sim |  |

### cargo_pesquisa

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| cargo | VARCHAR(80) | sim | sim |
| cod_area | CHAR(3) | sim |  |

### empresa

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| cod_empresa | CHAR(6) | sim | sim |
| nome | VARCHAR(150) | sim |  |
| anuncios_coletados | INT | sim |  |

### faixa_salarial

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| faixa | VARCHAR(40) | sim | sim |
| salario_estimado | DECIMAL(10,2) | sim |  |
| ordem | INT | sim |  |

### fonte

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| cod_fonte | CHAR(4) | sim | sim |
| nome | VARCHAR(40) | sim |  |
| tipo | VARCHAR(40) | sim |  |
| dominio | VARCHAR(60) | nao |  |

### modalidade

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| modalidade | VARCHAR(15) | sim | sim |
| descricao | VARCHAR(60) | sim |  |

### pesquisa_resposta

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| id_resposta | VARCHAR(40) | sim | sim |
| ano_pesquisa | INT | sim |  |
| data_resposta | DATE | sim |  |
| uf | CHAR(2) | sim |  |
| cargo | VARCHAR(80) | sim |  |
| senioridade | VARCHAR(15) | sim |  |
| modalidade | VARCHAR(15) | sim |  |
| faixa_salarial | VARCHAR(40) | sim |  |
| usa_sql | INT | nao |  |
| usa_python | INT | nao |  |
| usa_r | INT | nao |  |

### senioridade

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| senioridade | VARCHAR(15) | sim | sim |
| ordem | INT | sim |  |
| grupo | VARCHAR(12) | sim |  |

### tecnologia

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| cod_tecnologia | CHAR(4) | sim | sim |
| nome | VARCHAR(60) | sim |  |
| tipo | VARCHAR(40) | sim |  |

### uf

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| uf | CHAR(2) | sim | sim |
| estado | VARCHAR(40) | sim |  |
| regiao | VARCHAR(15) | sim |  |
| latitude | DECIMAL(8,5) | nao |  |
| longitude | DECIMAL(8,5) | nao |  |

### vaga

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| id_vaga | VARCHAR(60) | sim | sim |
| data_publicacao | DATE | sim |  |
| cod_fonte | CHAR(4) | sim |  |
| cod_empresa | CHAR(6) | sim |  |
| cod_area | CHAR(3) | sim |  |
| senioridade | VARCHAR(15) | sim |  |
| modalidade | VARCHAR(15) | sim |  |
| uf | CHAR(2) | sim |  |
| cidade | VARCHAR(60) | sim |  |
| titulo | VARCHAR(255) | sim |  |
| chave_vaga | VARCHAR(400) | sim |  |

### vaga_global

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| id_vaga_global | VARCHAR(30) | sim | sim |
| fonte_api | VARCHAR(20) | sim |  |
| data_publicacao | DATE | sim |  |
| data_coleta | DATE | sim |  |
| titulo | VARCHAR(255) | sim |  |
| empresa | VARCHAR(150) | nao |  |
| categoria | VARCHAR(60) | nao |  |
| tipo_contrato | VARCHAR(30) | nao |  |
| local_candidato | VARCHAR(120) | nao |  |
| salario_texto | VARCHAR(120) | nao |  |

### vaga_global_tecnologia

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| id_vaga_global | VARCHAR(30) | sim | sim |
| cod_tecnologia | CHAR(4) | sim | sim |

### vaga_tecnologia

| coluna | tipo | obrigatoria | PK |
|---|---|---|---|
| id_vaga | VARCHAR(60) | sim | sim |
| cod_tecnologia | CHAR(4) | sim | sim |

## Views (camada analitica para o Power BI)

| view | linhas | colunas |
|---|---|---|
| dim_area | 18 | cod_area, area, familia |
| dim_empresa | 4652 | cod_empresa, empresa, anuncios_coletados |
| dim_fonte | 10 | cod_fonte, fonte, tipo, dominio |
| dim_modalidade | 4 | modalidade, descricao |
| dim_senioridade | 8 | senioridade, ordem, grupo |
| dim_tecnologia | 328 | cod_tecnologia, tecnologia, tipo |
| dim_tempo | 123 | data, ano, mes, nome_mes, mes_abrev, ano_mes, mes_inicio, trimestre, semana_ano, dia_semana, nome_dia, fim_de_semana, feriado |
| dim_uf | 30 | uf, estado, regiao, latitude, longitude |
| fato_pesquisa | 8087 | id_resposta, ano_pesquisa, data_resposta, uf, cod_area, cargo_pesquisa, senioridade, modalidade, faixa_salarial, salario_estimado, ordem_faixa, usa_sql, usa_python, usa_r |
| fato_vaga_global | 24 | id_vaga_global, fonte_api, data, data_coleta, titulo, empresa, categoria, tipo_contrato, local_candidato, qtd_skills |
| fato_vaga_global_tecnologia | 118 | id_vaga_global, cod_tecnologia, fonte_api, data, categoria |
| fato_vaga_tecnologia | 62796 | id_vaga, cod_tecnologia, data, cod_fonte, cod_area, senioridade, modalidade, uf |
| fato_vagas | 9564 | id_vaga, data, cod_fonte, cod_empresa, cod_area, senioridade, modalidade, uf, cidade, titulo, qtd_skills, chave_vaga, repostagem |

## Indices

| indice | tabela | colunas |
|---|---|---|
| ix_calendario_mes | calendario | ano_mes |
| ix_cargo_area | cargo_pesquisa | cod_area |
| ix_pesquisa_cargo | pesquisa_resposta | cargo |
| ix_pesquisa_senioridade | pesquisa_resposta | senioridade |
| ix_vaga_area_data | vaga | cod_area, data_publicacao |
| ix_vaga_chave_data | vaga | chave_vaga, data_publicacao |
| ix_vaga_data | vaga | data_publicacao |
| ix_vaga_empresa | vaga | cod_empresa |
| ix_vgt_tecnologia | vaga_global_tecnologia | cod_tecnologia |
| ix_vt_tecnologia | vaga_tecnologia | cod_tecnologia |
