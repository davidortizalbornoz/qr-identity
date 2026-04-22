-- Script compatible con PostgreSQL 16.6
-- Modelo: ALUMNO, LIBRO, PRESTAMO

BEGIN;

-- Limpieza opcional para poder re-ejecutar el script
DROP TABLE IF EXISTS PRESTAMO;
DROP TABLE IF EXISTS LIBRO;
DROP TABLE IF EXISTS ALUMNO;

CREATE TABLE ALUMNO (
    alumno_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombres VARCHAR(80) NOT NULL,
    apellidos VARCHAR(80) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    fecha_nacimiento DATE,
    carrera VARCHAR(100),
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE LIBRO (
    libro_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo VARCHAR(200) NOT NULL,
    autor VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    editorial VARCHAR(120),
    anio_publicacion SMALLINT,
    genero VARCHAR(80),
    total_ejemplares INTEGER NOT NULL DEFAULT 1 CHECK (total_ejemplares > 0),
    disponibles INTEGER NOT NULL DEFAULT 1 CHECK (disponibles >= 0),
    CONSTRAINT chk_disponibles_no_supera_total
        CHECK (disponibles <= total_ejemplares)
);

CREATE TABLE PRESTAMO (
    prestamo_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    alumno_id INTEGER NOT NULL,
    libro_id INTEGER NOT NULL,
    fecha_prestamo DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_devolucion DATE,
    estado VARCHAR(20) NOT NULL DEFAULT 'ACTIVO',
    observaciones VARCHAR(300),
    CONSTRAINT fk_prestamo_alumno
        FOREIGN KEY (alumno_id) REFERENCES ALUMNO(alumno_id),
    CONSTRAINT fk_prestamo_libro
        FOREIGN KEY (libro_id) REFERENCES LIBRO(libro_id),
    CONSTRAINT chk_estado_prestamo
        CHECK (estado IN ('ACTIVO', 'DEVUELTO', 'ATRASADO')),
    CONSTRAINT chk_fechas_prestamo
        CHECK (fecha_devolucion IS NULL OR fecha_devolucion >= fecha_prestamo)
);

-- Datos de ejemplo: ALUMNO
INSERT INTO ALUMNO (nombres, apellidos, email, telefono, fecha_nacimiento, carrera)
VALUES
    ('Ana', 'Martinez', 'ana.martinez@universidad.edu', '555-0101', '2001-03-15', 'Ingenieria de Sistemas'),
    ('Luis', 'Ramirez', 'luis.ramirez@universidad.edu', '555-0102', '2000-11-08', 'Derecho'),
    ('Carla', 'Mendoza', 'carla.mendoza@universidad.edu', '555-0103', '2002-06-22', 'Arquitectura');

-- Datos de ejemplo: LIBRO
INSERT INTO LIBRO (titulo, autor, isbn, editorial, anio_publicacion, genero, total_ejemplares, disponibles)
VALUES
    ('Cien anos de soledad', 'Gabriel Garcia Marquez', '9780307474728', 'Vintage', 1967, 'Novela', 4, 3),
    ('El nombre del viento', 'Patrick Rothfuss', '9788401352836', 'Plaza & Janes', 2007, 'Fantasia', 3, 2),
    ('Sapiens', 'Yuval Noah Harari', '9780062316097', 'Harper', 2011, 'Historia', 5, 4);

-- Datos de ejemplo: PRESTAMO
INSERT INTO PRESTAMO (alumno_id, libro_id, fecha_prestamo, fecha_devolucion, estado, observaciones)
VALUES
    (1, 1, '2026-04-10', '2026-04-17', 'DEVUELTO', 'Entrega puntual'),
    (2, 2, '2026-04-18', NULL, 'ACTIVO', 'Prestamo vigente'),
    (3, 3, '2026-04-05', '2026-04-20', 'ATRASADO', 'Devolucion con retraso');

COMMIT;
