CREATE DATABASE IF NOT EXISTS paquexpress;
USE paquexpress;

CREATE TABLE agentes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE paquetes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    direccion VARCHAR(255) NOT NULL,
    estado ENUM('pendiente', 'entregado') DEFAULT 'pendiente',
    agente_id INT,
    FOREIGN KEY (agente_id) REFERENCES agentes(id)
);

CREATE TABLE entregas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    paquete_id INT NOT NULL,
    foto_path VARCHAR(255),
    latitud DECIMAL(10, 8),
    longitud DECIMAL(11, 8),
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (paquete_id) REFERENCES paquetes(id)
);

-- Aquí agregué las 5 tuplas que te pide la tarea para que ya las lleves
INSERT INTO agentes (nombre, email, password_hash) VALUES
('Juan Pérez', 'juan@paquexpress.com', 'hash1'),
('Ana Gómez', 'ana@paquexpress.com', 'hash2'),
('Luis Mora', 'luis@paquexpress.com', 'hash3'),
('Rosa Díaz', 'rosa@paquexpress.com', 'hash4'),
('Pepe Vera', 'pepe@paquexpress.com', 'hash5');

INSERT INTO paquetes (direccion, estado, agente_id) VALUES
('Av. Constituyentes 100, Querétaro', 'pendiente', 1),
('Calle Hidalgo 45, Querétaro', 'pendiente', 1),
('Blvd. Bernardo Quintana 200, Querétaro', 'pendiente', 1),
('Av. 5 de Febrero, Querétaro', 'entregado', 2),
('Juriquilla Santa Fe, Querétaro', 'pendiente', 3);