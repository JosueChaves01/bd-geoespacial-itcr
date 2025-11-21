
CREATE TABLE aulas (
    id_aula SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    capacidad INTEGER,
    edificio VARCHAR(100),
    tipo VARCHAR(50),
    geom geometry(POLYGON, 4326) NOT NULL
);

CREATE TABLE profesores (
    id_profesor SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    departamento VARCHAR(100)
);

CREATE TABLE estudiantes (
    id_estudiante SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    carrera VARCHAR(100)
);

CREATE TABLE cursos (
    id_curso SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    codigo VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE horarios (
    id_horario SERIAL PRIMARY KEY,
    id_curso INTEGER NOT NULL,
    id_profesor INTEGER NOT NULL,
    id_aula INTEGER NOT NULL,
    dia VARCHAR(15) NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,

    CONSTRAINT fk_horario_curso
        FOREIGN KEY (id_curso)
        REFERENCES cursos (id_curso)
        ON DELETE CASCADE,

    CONSTRAINT fk_horario_profesor
        FOREIGN KEY (id_profesor)
        REFERENCES profesores (id_profesor)
        ON DELETE CASCADE,

    CONSTRAINT fk_horario_aula
        FOREIGN KEY (id_aula)
        REFERENCES aulas (id_aula)
        ON DELETE CASCADE
);

CREATE TABLE matricula (
    id_estudiante INTEGER NOT NULL,
    id_curso INTEGER NOT NULL,

    PRIMARY KEY (id_estudiante, id_curso),

    CONSTRAINT fk_matricula_estudiante
        FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes (id_estudiante)
        ON DELETE CASCADE,

    CONSTRAINT fk_matricula_curso
        FOREIGN KEY (id_curso)
        REFERENCES cursos (id_curso)
        ON DELETE CASCADE
);

