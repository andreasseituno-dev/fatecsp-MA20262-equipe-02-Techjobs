-- =============================================================
-- techjobs_teste_restricoes.sql -- prova de que as restricoes funcionam (Etapa 4)
-- Cada comando abaixo DEVE FALHAR. A mensagem de erro e a evidencia.
-- Rode um por vez no DB4S (com PRAGMA foreign_keys = ON nesta conexao).
-- Se algum comando for aceito, a restricao correspondente nao existe:
-- desfaca com "Reverter alteracoes" (Write Changes NAO).
-- scripts/montar_banco.py roda tudo em SAVEPOINT e desfaz sempre.
-- =============================================================

PRAGMA foreign_keys = ON;

-- T1) PK: ID de vaga repetido
INSERT INTO vaga (id_vaga, data_publicacao, cod_fonte, cod_empresa, cod_area, senioridade,
                  modalidade, uf, cidade, titulo, chave_vaga)
SELECT id_vaga, data_publicacao, cod_fonte, cod_empresa, cod_area, senioridade,
       modalidade, uf, cidade, titulo, chave_vaga
FROM vaga LIMIT 1;

-- T2) FK: vaga com fonte que nao existe no cadastro
INSERT INTO vaga (id_vaga, data_publicacao, cod_fonte, cod_empresa, cod_area, senioridade,
                  modalidade, uf, cidade, titulo, chave_vaga)
VALUES ('TESTE-0001', '2026-08-10', 'FT99', 'E00001', 'A01', 'Júnior',
        'Remoto', 'SP', 'São Paulo', 'Teste', 'TESTE|TESTE|SP');

-- T3) FK: vaga publicada fora do calendario (01/07 a 31/10/2026)
INSERT INTO vaga (id_vaga, data_publicacao, cod_fonte, cod_empresa, cod_area, senioridade,
                  modalidade, uf, cidade, titulo, chave_vaga)
VALUES ('TESTE-0002', '2026-12-25', 'FT01', 'E00001', 'A01', 'Júnior',
        'Remoto', 'SP', 'São Paulo', 'Teste', 'TESTE|TESTE|SP');

-- T4) CHECK: modalidade fora da lista
INSERT INTO modalidade (modalidade, descricao) VALUES ('Home office', 'Teste');

-- T5) FK: ligacao com tecnologia inexistente
INSERT INTO vaga_tecnologia (id_vaga, cod_tecnologia)
SELECT id_vaga, 'X999' FROM vaga LIMIT 1;

-- T6) PK composta: a mesma tecnologia duas vezes no mesmo anuncio
INSERT INTO vaga_tecnologia (id_vaga, cod_tecnologia)
SELECT id_vaga, cod_tecnologia FROM vaga_tecnologia LIMIT 1;

-- T7) UNIQUE: empresa com nome ja cadastrado
INSERT INTO empresa (cod_empresa, nome, anuncios_coletados)
SELECT 'E99999', nome, 1 FROM empresa LIMIT 1;

-- T8) CHECK: indicador de uso diferente de 0/1
UPDATE pesquisa_resposta SET usa_python = 2
WHERE id_resposta = (SELECT MIN(id_resposta) FROM pesquisa_resposta);

-- T9) FK: apagar uma area que tem vagas (o pai nao pode sumir antes dos filhos)
DELETE FROM area WHERE cod_area = (SELECT cod_area FROM vaga LIMIT 1);

-- T10) CHECK: vaga global com origem nao prevista
INSERT INTO vaga_global (id_vaga_global, fonte_api, data_publicacao, data_coleta, titulo)
VALUES ('TESTE-G1', 'Outra API', '2026-08-01', '2026-10-31', 'Teste');

-- T11) NOT NULL: vaga sem titulo
INSERT INTO vaga (id_vaga, data_publicacao, cod_fonte, cod_empresa, cod_area, senioridade,
                  modalidade, uf, cidade, titulo, chave_vaga)
VALUES ('TESTE-0003', '2026-08-10', 'FT01', 'E00001', 'A01', 'Júnior',
        'Remoto', 'SP', 'São Paulo', NULL, 'TESTE|TESTE|SP');

-- T12) CHECK: faixa salarial com salario zero
INSERT INTO faixa_salarial (faixa, salario_estimado, ordem) VALUES ('Teste', 0, 99);
