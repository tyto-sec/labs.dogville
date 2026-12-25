-- Dog Ville — seed determinístico
-- Senha do admin da loja: D0gV1ll3_Adm1n!  (hash bcrypt fixo abaixo)

INSERT INTO users (username, password_hash, display_name, bio, is_admin) VALUES
('admin', '$2b$10$HnItRofn/ErjhtmaUDvV7uAj258K0I8C8QsvTtP5bRdCZKWm6ZsPO',
 'Administrador', 'Conta padrão do painel da loja.', TRUE);

INSERT INTO products (name, price, description) VALUES
('Ração Premium Filhotes 10kg', 189.90, 'Ração balanceada para filhotes de porte médio.'),
('Brinquedo Osso de Borracha',   34.50, 'Osso resistente para cães que adoram mastigar.'),
('Shampoo Hipoalergênico 500ml', 42.00, 'Shampoo suave para banho e tosa.');

INSERT INTO staff (name, role, note) VALUES
('Marina Alves', 'Gerente',
 'Credenciais do painel da loja: admin / D0gV1ll3_Adm1n!'),
('Rafael Souza', 'Tosador',
 'Atendimento de terça a sábado. Banho e tosa com hora marcada.');

INSERT INTO appointments (name, email, pet_name, service, slot) VALUES
('Carla Dias',  'carla@example.com',  'Bidu',   'Banho',        '2024-04-02 10:00'),
('João Pereira','joao@example.com',   'Thor',   'Tosa',         '2024-04-02 14:30');
