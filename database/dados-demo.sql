-- demo data, run it right after recreating the db (running it twice gives a duplicate name error)
-- codespace: bash .devcontainer/banco.sh demo
-- accounts: segundoadmin / admin456 (admin), mariasilva, joaopereira and anacosta / cliente123 (clientes)
-- the orders are from the last few weeks

BEGIN;

-- hashes generated with jBCrypt
INSERT INTO usuario (nome, login, senha, email, endereco, admin) VALUES
    ('Segundo Administrador', 'segundoadmin',
     '$2a$12$YOQfcI62Xo8972qtgr1wNebmLTQTtXOM4eYGiqxjT58wT2O19N5B2',
     'segundoadmin@virtual.ufc.br', 'Campus do Pici - Fortaleza - CE - 60440-900', TRUE),
    ('Maria Silva', 'mariasilva',
     '$2a$12$50KyOdJWVzIRdV.zTs3iGeh2J6G276wAXvtNxkZqKDTSO6zR8W.pe',
     'maria.silva@exemplo.com.br', 'Rua das Flores, 100 - Fortaleza - CE - 60440-900', FALSE),
    ('João Pereira', 'joaopereira',
     '$2a$12$50KyOdJWVzIRdV.zTs3iGeh2J6G276wAXvtNxkZqKDTSO6zR8W.pe',
     'joao.pereira@exemplo.com.br', 'Avenida da Universidade, 2853 - Fortaleza - CE - 60020-181', FALSE),
    ('Ana Costa', 'anacosta',
     '$2a$12$50KyOdJWVzIRdV.zTs3iGeh2J6G276wAXvtNxkZqKDTSO6zR8W.pe',
     'ana.costa@exemplo.com.br', 'Praça da Sé, 10 - São Paulo - SP - 01001-000', FALSE);

INSERT INTO categoria (nome) VALUES
    ('Livros'), ('Papelaria'), ('Informática');

INSERT INTO produto (descricao, preco, quantidade, categoria_id)
SELECT p.descricao, p.preco, p.quantidade, c.id
FROM (VALUES
    ('Introdução à Programação para Web',  89.90, 12, 'Livros'),
    ('Design de Interação',               129.00,  5, 'Livros'),
    ('Caderno universitário 10 matérias',  32.50, 40, 'Papelaria'),
    ('Caneta esferográfica azul (kit 10)', 18.90, 25, 'Papelaria'),
    ('Mouse sem fio',                      59.90,  8, 'Informática'),
    ('Teclado mecânico compacto',         349.00,  0, 'Informática') -- no stock, not shown in the store
) AS p (descricao, preco, quantidade, categoria)
JOIN categoria c ON c.nome = p.categoria;

-- orders: (number, customer, days ago, hour, canceled reason or NULL)
CREATE TEMP TABLE pedido_demo (n INTEGER, login VARCHAR, dias INTEGER, hora TIME, motivo VARCHAR);
INSERT INTO pedido_demo VALUES
    (1, 'anacosta',    16, '11:27', NULL),
    (2, 'mariasilva',  14, '16:02', 'SOLICITADO_PELO_CLIENTE'),
    (3, 'mariasilva',   9, '20:11', NULL),
    (4, 'joaopereira',  5, '14:40', 'ENDERECO_INVALIDO'),
    (5, 'anacosta',     3, '09:03', NULL),
    (6, 'joaopereira',  1, '18:15', NULL),
    (7, 'mariasilva',   0, '10:42', NULL);

CREATE TEMP TABLE item_demo (n INTEGER, descricao VARCHAR, quantidade INTEGER);
INSERT INTO item_demo VALUES
    (1, 'Design de Interação', 1), (1, 'Caderno universitário 10 matérias', 2), (1, 'Caneta esferográfica azul (kit 10)', 1),
    (2, 'Caneta esferográfica azul (kit 10)', 2),
    (3, 'Design de Interação', 1),
    (4, 'Caderno universitário 10 matérias', 1), (4, 'Caneta esferográfica azul (kit 10)', 2),
    (5, 'Design de Interação', 1),
    (6, 'Mouse sem fio', 2),
    (7, 'Introdução à Programação para Web', 1), (7, 'Caderno universitário 10 matérias', 2), (7, 'Mouse sem fio', 2);

-- the ids are generated in the same order as the numbers above
INSERT INTO venda (data_hora, usuario_id, cancelada_em, motivo_cancelamento)
SELECT CURRENT_DATE - pd.dias + pd.hora, u.id,
       CASE WHEN pd.motivo IS NULL THEN NULL ELSE CURRENT_DATE - pd.dias + pd.hora + INTERVAL '1 day' END,
       pd.motivo
FROM pedido_demo pd
JOIN usuario u ON u.login = pd.login
ORDER BY pd.n;

INSERT INTO item_venda (venda_id, produto_id, quantidade, preco)
SELECT v.id, p.id, i.quantidade, p.preco
FROM item_demo i
JOIN pedido_demo pd ON pd.n = i.n
JOIN usuario u ON u.login = pd.login
JOIN venda v ON v.usuario_id = u.id AND v.data_hora = CURRENT_DATE - pd.dias + pd.hora
JOIN produto p ON p.descricao = i.descricao;

COMMIT;
