create database techmarica;
use techmarica;

CREATE TABLE funcionarios (
id INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(120) NOT NULL,
cpf VARCHAR(14) UNIQUE NOT NULL,
cargo VARCHAR(80) NOT NULL,
area_atuacao VARCHAR(80) NOT NULL,
data_admissao DATE NOT NULL,
ativo TINYINT(1) DEFAULT 1,
email VARCHAR(150) NOT NULL UNIQUE,
telefone VARCHAR(20),
criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE maquinas (
id INT AUTO_INCREMENT PRIMARY KEY,
codigo_maquina VARCHAR(30) UNIQUE NOT NULL,
modelo VARCHAR(100) NOT NULL,
localizacao VARCHAR(100),
data_maquina DATE,
status_operacao ENUM('OPERACIONAL','MANUTENCAO','INATIVA') DEFAULT 'OPERACIONAL',
criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE produtos (
id INT AUTO_INCREMENT PRIMARY KEY,
codigo_produto VARCHAR(40) UNIQUE NOT NULL,
nome VARCHAR(150) NOT NULL,
id_funcionario INT,
preco DECIMAL(10,2) NOT NULL,
data_produto DATETIME DEFAULT CURRENT_TIMESTAMP,
descricao TEXT,
ativo TINYINT(1) DEFAULT 1,
criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (id_funcionario) REFERENCES funcionarios(id)
);

CREATE TABLE producao (
id INT AUTO_INCREMENT PRIMARY KEY,
id_produto INT,
id_maquina INT,
id_funcionario INT,
data_inicio DATETIME DEFAULT CURRENT_TIMESTAMP,
data_conclusao DATETIME DEFAULT CURRENT_TIMESTAMP,
status_producao ENUM('EM PRODUCAO','SUSPENSA','FINALIZADA','CANCELADA' ) DEFAULT 'EM PRODUCAO',
quantidade INT,
observacoes TEXT,
criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (id_funcionario) REFERENCES funcionarios(id),
FOREIGN KEY (id_maquina) REFERENCES maquinas(id),
FOREIGN KEY (id_produto) REFERENCES produtos(id)
    );

INSERT INTO funcionarios (nome, cpf, cargo, area_atuacao, data_admissao, ativo, email, telefone)
VALUES
('Ana Paula Ribeiro', '123.456.789-00', 'Engenheira de Produção', 'Qualidade', '2020-03-15', 1, 'ana.ribeiro@techmarica.com', '(21) 99999-1111'),
('Bruno Almeida', '987.654.321-00', 'Técnico em Eletrônica', 'Montagem', '2021-07-10', 1, 'bruno.almeida@techmarica.com', '(21) 98888-2222'),
('Carla Mendes', '321.654.987-00', 'Supervisor de Linha', 'Produção', '2019-11-01', 1, 'carla.mendes@techmarica.com', '(21) 97777-3333'),
('Diego Nascimento', '456.789.123-00', 'Operador de Máquina', 'Usinagem', '2022-02-20', 1, 'diego.nascimento@techmarica.com', '(21) 96666-4444'),
('Eduarda Gomes', '159.753.456-00', 'Auxiliar Administrativo', 'RH', '2023-01-10', 1, 'eduarda.gomes@techmarica.com', '(21) 95555-5555');

INSERT INTO maquinas (codigo_maquina, modelo, localizacao, data_maquina, status_operacao)
VALUES
('MC-001', 'Cortadora Laser X500', 'Galpão 1', '2019-05-10', 'OPERACIONAL'),
('MC-002', 'Impressora 3D ProMax', 'Laboratório 2', '2020-08-14', 'MANUTENCAO'),
('MC-003', 'Fresadora Automática ZT7', 'Galpão 3', '2021-01-20', 'OPERACIONAL'),
('MC-004', 'Montadora Eletrônica E900', 'Linha 2', '2018-03-18', 'INATIVA'),
('MC-005', 'Soldadora Industrial S300', 'Linha 1', '2022-10-11', 'OPERACIONAL');

INSERT INTO produtos (codigo_produto, nome, id_funcionario, preco, descricao, ativo)
VALUES
('PRD-001', 'Sensor de Proximidade X1', 1, 120.50, 'Sensor de alta precisão para automação industrial.', 1),
('PRD-002', 'Placa Controladora Z5', 2, 450.00, 'Placa eletrônica usada em módulos inteligentes.', 1),
('PRD-003', 'Módulo IoT SmartLink', 3, 299.90, 'Módulo de comunicação IoT com Wi-Fi e BLE.', 1),
('PRD-004', 'Unidade de Processamento Rápido M8', 1, 899.00, 'Unidade de controle para máquinas automatizadas.', 1),
('PRD-005', 'Sensor Térmico TH300', 4, 240.00, 'Sensor térmico para ambientes industriais.', 1);

INSERT INTO producao (id_produto, id_maquina, id_funcionario, data_inicio, data_conclusao, status_producao, quantidade, observacoes)
VALUES
(1, 1, 2, '2025-01-10 08:00:00', '2025-01-10 12:30:00', 'FINALIZADA', 150, 'Produção concluída sem ocorrências'),
(2, 3, 3, '2025-01-11 09:00:00', NULL, 'EM PRODUCAO', 80, 'Processo dentro do cronograma'),
(3, 2, 1, '2025-01-09 14:00:00', '2025-01-09 18:00:00', 'FINALIZADA', 60, 'A máquina apresentou aquecimento, mas produção concluída'),
(4, 5, 4, '2025-01-12 07:45:00', NULL, 'SUSPENSA', 30, 'Linha parou devido a manutenção programada'),
(5, 1, 2, '2025-01-08 10:00:00', '2025-01-08 15:00:00', 'FINALIZADA', 200, 'Alta demanda atendida com sucesso');

SELECT 
p.id AS ordem_id,
pr.codigo_produto,
pr.nome AS produto,
m.codigo_maquina,
m.modelo AS maquina,
f.nome AS funcionario_responsavel, p.data_inicio AS data_inicio,
CASE 
WHEN p.data_conclusao IS NULL THEN '---'
ELSE p.data_conclusao 
END AS data_conclusao,
p.status_producao,
p.quantidade,
CASE 
WHEN p.data_conclusao IS NULL THEN NULL
ELSE ROUND(TIMESTAMPDIFF(MINUTE, p.data_inicio, p.data_conclusao) / 60, 2)
END AS duracao_horas,
p.observacoes
FROM producao p
INNER JOIN produtos pr ON p.id_produto = pr.id
INNER JOIN maquinas m ON p.id_maquina = m.id
INNER JOIN funcionarios f ON p.id_funcionario = f.id
ORDER BY p.data_inicio DESC;

SELECT id, nome, cargo, area_atuacao, data_admissao AS admissao, ativo
FROM funcionarios
WHERE ativo = 0
ORDER BY nome;

SELECT
f.id AS id_funcionario,
f.nome AS responsavel_tecnico,
COUNT(pr.id) AS total_produtos
FROM funcionarios f
LEFT JOIN produtos pr ON pr.id_funcionario = f.id
GROUP BY f.id, f.nome
ORDER BY total_produtos DESC;

SELECT id, codigo_produto, nome, preco, ativo
FROM produtos
WHERE nome LIKE 'S%'
ORDER BY nome;

SELECT
id,
nome,
codigo_produto,
data_produto AS data_cadastro,
FLOOR(TIMESTAMPDIFF(DAY, data_produto, NOW()) / 365) AS idade_anos,
ROUND(TIMESTAMPDIFF(DAY, data_produto, NOW()) / 365, 2) AS idade_anos_decimais
FROM produtos
ORDER BY data_produto DESC;

SELECT pr.codigo_produto, pr.nome,
SUM(p.quantidade) AS total_ultimo_mes
FROM producao p
JOIN produtos pr ON p.id_produto = pr.id
WHERE p.data_inicio >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
GROUP BY pr.id, pr.codigo_produto, pr.nome
ORDER BY total_ultimo_mes DESC;

SELECT m.codigo_maquina, m.modelo, 
SUM(CASE WHEN p.status_producao = 'FINALIZADA' THEN 1 ELSE 0 END) AS qtd_finalizadas,
COUNT(p.id) AS total_ordens
FROM maquinas m
LEFT JOIN producao p ON p.id_maquina = m.id
GROUP BY m.id, m.codigo_maquina, m.modelo
ORDER BY qtd_finalizadas DESC;

CREATE VIEW vw_consolidado_producao AS
SELECT
p.id AS ordem_id,
pr.id AS produto_id,
pr.codigo_produto,
pr.nome AS produto,
COALESCE(f.nome, 'N/A') AS funcionario_responsavel,
COALESCE(m.codigo_maquina, 'N/A') AS codigo_maquina,
COALESCE(m.modelo, 'N/A') AS maquina,
p.status_producao,
p.quantidade,
p.data_inicio,
p.data_conclusao,
ROUND(TIMESTAMPDIFF(MINUTE, p.data_inicio, COALESCE(p.data_conclusao, NOW())) / 60, 2) AS horas_decorridas,
(CASE WHEN p.status_producao = 'EM PRODUCAO' AND TIMESTAMPDIFF(HOUR, p.data_inicio, NOW()) > 24 THEN 1 ELSE 0 END) AS alerta_tempo_long
FROM producao p
LEFT JOIN produtos pr ON p.id_produto = pr.id
LEFT JOIN funcionarios f ON p.id_funcionario = f.id
LEFT JOIN maquinas m ON p.id_maquina = m.id;

SELECT ordem_id, codigo_produto, produto, funcionario_responsavel, maquina, status_producao, quantidade, horas_decorridas
FROM vw_consolidado_producao
WHERE status_producao IN ('EM PRODUCAO', 'SUSPENSA')
ORDER BY horas_decorridas DESC;

UPDATE producao
SET quantidade = 120, observacoes = 'Ajuste de quantidade conforme checklist'
WHERE id = 2;

DELETE FROM producao
WHERE status_producao = 'CANCELADA';

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_ordem_producao $$

CREATE PROCEDURE sp_registrar_ordem_producao (
    IN p_produto_id INT,
    IN p_funcionario_id INT,
    IN p_maquina_id INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE nova_ordem_id INT;

    INSERT INTO producao (id_produto, id_maquina, id_funcionario, data_inicio, status_producao, quantidade)
    VALUES (p_produto_id, p_maquina_id, p_funcionario_id, NOW(), 'EM PRODUCAO', p_quantidade);

    SET nova_ordem_id = LAST_INSERT_ID();

    SELECT CONCAT('Ordem de produção registrada com sucesso. id=', nova_ordem_id) AS mensagem,
           nova_ordem_id AS ordem_id;
END $$

DELIMITER ;

CALL sp_registrar_ordem_producao(1, 2, 1, 100);

DELIMITER $$

DROP TRIGGER IF EXISTS trg_auto_finaliza_producao $$
CREATE TRIGGER trg_auto_finaliza_producao
BEFORE UPDATE ON producao
FOR EACH ROW
BEGIN
    -- se a data_conclusao está sendo preenchida agora (antes era NULL)
    IF OLD.data_conclusao IS NULL AND NEW.data_conclusao IS NOT NULL THEN
        SET NEW.status_producao = 'FINALIZADA';
    END IF;
END $$

DELIMITER ;

CALL sp_registrar_ordem_producao(2, 3, 3, 50);

UPDATE producao 
SET data_conclusao = NOW() 
WHERE id = 7;


