-- Base de datos de GimnasioApp (PHP + MySQL).
-- Importar desde phpMyAdmin.

CREATE DATABASE IF NOT EXISTS gimnasio CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE gimnasio;

DROP TABLE IF EXISTS series;
DROP TABLE IF EXISTS entrenamientos;
DROP TABLE IF EXISTS rutina_ejercicios;
DROP TABLE IF EXISTS rutinas;
DROP TABLE IF EXISTS ejercicios;
DROP TABLE IF EXISTS usuarios;

-- Usuarios
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    rol ENUM('cliente', 'entrenador') NOT NULL DEFAULT 'cliente'
);

-- Ejercicios
CREATE TABLE ejercicios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    grupo_muscular VARCHAR(50) NOT NULL,
    descripcion TEXT
);

-- Rutinas (cada una puede tener un cliente)
CREATE TABLE rutinas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    cliente_id INT NULL,
    FOREIGN KEY (cliente_id) REFERENCES usuarios(id) ON DELETE SET NULL
);

-- Ejercicios de una rutina (dia: 1 = lunes ... 7 = domingo)
CREATE TABLE rutina_ejercicios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    rutina_id INT NOT NULL,
    dia TINYINT NOT NULL,
    ejercicio_id INT NOT NULL,
    series INT NOT NULL,
    repeticiones INT NOT NULL,
    FOREIGN KEY (rutina_id) REFERENCES rutinas(id) ON DELETE CASCADE,
    FOREIGN KEY (ejercicio_id) REFERENCES ejercicios(id) ON DELETE CASCADE
);

-- Entrenamientos (una sesion por fila)
CREATE TABLE entrenamientos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    fecha DATE NOT NULL,
    notas TEXT,
    FOREIGN KEY (cliente_id) REFERENCES usuarios(id) ON DELETE CASCADE
);

-- Series de cada entrenamiento
CREATE TABLE series (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entrenamiento_id INT NOT NULL,
    ejercicio_id INT NOT NULL,
    series INT NOT NULL,
    repeticiones INT NOT NULL,
    peso DECIMAL(5,1) NOT NULL DEFAULT 0,
    FOREIGN KEY (entrenamiento_id) REFERENCES entrenamientos(id) ON DELETE CASCADE,
    FOREIGN KEY (ejercicio_id) REFERENCES ejercicios(id) ON DELETE CASCADE
);

-- Datos de ejemplo (contrasena de las cuentas: password)

INSERT INTO usuarios (nombre, email, password, rol) VALUES
('Nuria (entrenadora)', 'entrenador@gimnasio.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'entrenador'),
('Aitor', 'aitor@mail.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'cliente'),
('Maria', 'maria@mail.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'cliente');

INSERT INTO ejercicios (nombre, grupo_muscular, descripcion) VALUES
('Press banca', 'Pecho', 'Empuje horizontal tumbado en banco plano.'),
('Press inclinado mancuernas', 'Pecho', 'Press con inclinacion a 30 grados.'),
('Fondos en paralelas', 'Triceps', 'Flexion de brazos con el peso corporal.'),
('Jalon al pecho', 'Espalda', 'Traccion frontal con agarre ancho.'),
('Remo con barra', 'Espalda', 'Traccion horizontal para la espalda media.'),
('Curl con barra Z', 'Biceps', 'Flexion de codo con agarre estrecho.'),
('Sentadilla trasera', 'Pierna', 'Flexion de rodilla y cadera con barra.'),
('Peso muerto rumano', 'Pierna posterior', 'Bisagra de cadera para la cadena posterior.'),
('Zancadas', 'Pierna', 'Trabajo unilateral de cuadriceps y gluteo.'),
('Plancha', 'Core', 'Ejercicio isometrico de antebrazos.');

INSERT INTO rutinas (id, nombre, descripcion, cliente_id) VALUES
(1, 'Rutina A - Push / Pull / Pierna', 'Programa de fuerza de 3 dias.', 2),
(2, 'Rutina B - Tren inferior', 'Tres dias centrados en pierna.', 3);

-- Rutina A (Aitor)
INSERT INTO rutina_ejercicios (rutina_id, dia, ejercicio_id, series, repeticiones) VALUES
(1, 1, 1, 4, 8),
(1, 1, 2, 3, 10),
(1, 1, 3, 3, 12),
(1, 3, 4, 4, 8),
(1, 3, 5, 3, 10),
(1, 3, 6, 3, 12),
(1, 5, 7, 4, 6),
(1, 5, 8, 3, 10),
(1, 5, 10, 3, 45);

-- Rutina B (Maria)
INSERT INTO rutina_ejercicios (rutina_id, dia, ejercicio_id, series, repeticiones) VALUES
(2, 2, 7, 4, 8),
(2, 2, 9, 3, 12),
(2, 4, 8, 4, 10),
(2, 4, 10, 3, 60),
(2, 6, 7, 3, 6),
(2, 6, 9, 3, 15);

-- Entrenamientos de Aitor
INSERT INTO entrenamientos (id, cliente_id, fecha, notas) VALUES
(1, 2, '2026-11-23', ''),
(2, 2, '2026-11-25', ''),
(3, 2, '2026-11-27', ''),
(4, 2, '2026-11-30', ''),
(5, 2, '2026-12-02', ''),
(6, 2, '2026-12-04', ''),
(7, 2, '2026-12-07', ''),
(8, 2, '2026-12-09', ''),
(9, 2, '2026-12-11', ''),
(10, 2, '2026-12-14', ''),
(11, 2, '2026-12-16', ''),
(12, 2, '2026-12-18', ''),
(13, 3, '2026-12-15', 'Primer dia'),
(14, 3, '2026-12-17', '');

INSERT INTO series (entrenamiento_id, ejercicio_id, series, repeticiones, peso) VALUES
-- Semana 1
(1, 1, 4, 8, 60.0),
(1, 2, 3, 10, 18.0),
(1, 3, 3, 12, 0.0),
(2, 4, 4, 8, 50.0),
(2, 5, 3, 10, 40.0),
(2, 6, 3, 12, 20.0),
(3, 7, 4, 6, 70.0),
(3, 8, 3, 10, 50.0),
(3, 10, 3, 45, 0.0),
-- Semana 2
(4, 1, 4, 8, 60.0),
(4, 2, 3, 10, 18.0),
(4, 3, 3, 12, 0.0),
(5, 4, 4, 8, 52.5),
(5, 5, 3, 10, 40.0),
(5, 6, 3, 12, 20.0),
(6, 7, 4, 6, 72.5),
(6, 8, 3, 10, 52.5),
(6, 10, 3, 45, 0.0),
-- Semana 3
(7, 1, 4, 8, 62.5),
(7, 2, 3, 10, 20.0),
(7, 3, 3, 12, 0.0),
(8, 4, 4, 8, 52.5),
(8, 5, 3, 10, 42.5),
(8, 6, 3, 12, 22.5),
(9, 7, 4, 6, 75.0),
(9, 8, 3, 10, 55.0),
(9, 10, 3, 45, 0.0),
-- Semana 4
(10, 1, 4, 8, 65.0),
(10, 2, 3, 10, 20.0),
(10, 3, 3, 12, 0.0),
(11, 4, 4, 8, 55.0),
(11, 5, 3, 10, 45.0),
(11, 6, 3, 12, 22.5),
(12, 7, 4, 6, 80.0),
(12, 8, 3, 10, 55.0),
(12, 10, 3, 45, 0.0),
-- Maria
(13, 7, 4, 8, 50.0),
(13, 9, 3, 12, 10.0),
(14, 8, 4, 10, 40.0),
(14, 10, 3, 60, 0.0);
