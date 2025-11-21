
# Función auxiliar (día actual en español)
CREATE OR REPLACE FUNCTION fn_dia_actual() RETURNS TEXT LANGUAGE sql AS $$
  SELECT CASE EXTRACT(ISODOW FROM now())::int
    WHEN 1 THEN 'Lunes'
    WHEN 2 THEN 'Martes'
    WHEN 3 THEN 'Miércoles'
    WHEN 4 THEN 'Jueves'
    WHEN 5 THEN 'Viernes'
    WHEN 6 THEN 'Sábado'
    WHEN 7 THEN 'Domingo'
  END;
$$;

# Consulta 1: Localización de profesor según horario actual

CREATE OR REPLACE FUNCTION fn_profesor_ubicacion_actual(p_id_profesor INT)
RETURNS TABLE (
  id_profesor INT,
  nombre_profesor TEXT,
  id_horario INT,
  id_curso INT,
  curso_nombre TEXT,
  id_aula INT,
  aula_nombre TEXT,
  aula_geom geometry,
  aula_centroid geometry,
  dia TEXT,
  hora_inicio TIME,
  hora_fin TIME
) LANGUAGE sql AS $$
  SELECT p.id_profesor,
         p.nombre,
         h.id_horario,
         h.id_curso,
         c.nombre,
         a.id_aula,
         a.nombre,
         a.geometry,
         ST_Centroid(a.geometry) AS aula_centroid,
         h.dia,
         h.hora_inicio,
         h.hora_fin
  FROM profesores p
  JOIN horarios h ON p.id_profesor = h.id_profesor
  JOIN cursos c ON h.id_curso = c.id_curso
  JOIN aulas a ON h.id_aula = a.id_aula
  WHERE p.id_profesor = p_id_profesor
    AND h.dia = fn_dia_actual()
    AND now()::time BETWEEN h.hora_inicio AND h.hora_fin;
$$;

# Ejecución de la consulta 1

SELECT * FROM fn_profesor_ubicacion_actual(1);

# Consulta 2: Localización de un estudiante según el curso que tenga en ese momento
CREATE OR REPLACE FUNCTION fn_estudiante_ubicacion_actual(p_id_estudiante INT)
RETURNS TABLE (
  id_estudiante INT,
  nombre_estudiante TEXT,
  id_curso INT,
  curso_nombre TEXT,
  id_horario INT,
  id_aula INT,
  aula_nombre TEXT,
  aula_geom geometry,
  aula_centroid geometry,
  dia TEXT,
  hora_inicio TIME,
  hora_fin TIME
) LANGUAGE sql AS $$
  SELECT e.id_estudiante,
         e.nombre,
         c.id_curso,
         c.nombre,
         h.id_horario,
         a.id_aula,
         a.nombre,
         a.geometry,
         ST_Centroid(a.geometry) AS aula_centroid,
         h.dia,
         h.hora_inicio,
         h.hora_fin
  FROM estudiantes e
  JOIN matricula m ON e.id_estudiante = m.id_estudiante
  JOIN cursos c ON m.id_curso = c.id_curso
  JOIN horarios h ON c.id_curso = h.id_curso
  JOIN aulas a ON h.id_aula = a.id_aula
  WHERE e.id_estudiante = p_id_estudiante
    AND h.dia = fn_dia_actual()
    AND now()::time BETWEEN h.hora_inicio AND h.hora_fin;
$$;

# Ejecución de la consulta 2

SELECT * FROM fn_estudiante_ubicacion_actual(1);

# Consulta 3: Aulas ocupadas en un día y hora dados (parámetros) 
# Devuelve todas las aulas ocupadas para p_dia y p_hora (hora en formato 'HH24:MI' o TIME).
CREATE OR REPLACE FUNCTION fn_aulas_ocupadas_en(p_dia TEXT, p_hora TIME)
RETURNS TABLE (
  id_aula INT,
  aula_nombre TEXT,
  aula_geom geometry,
  id_horario INT,
  id_curso INT,
  curso_nombre TEXT,
  id_profesor INT,
  profesor_nombre TEXT,
  hora_inicio TIME,
  hora_fin TIME
) LANGUAGE sql AS $$
  SELECT a.id_aula,
         a.nombre,
         a.geometry,
         h.id_horario,
         h.id_curso,
         c.nombre,
         h.id_profesor,
         p.nombre,
         h.hora_inicio,
         h.hora_fin
  FROM aulas a
  JOIN horarios h ON a.id_aula = h.id_aula
  JOIN cursos c ON h.id_curso = c.id_curso
  JOIN profesores p ON h.id_profesor = p.id_profesor
  WHERE lower(h.dia) = lower(p_dia)
    AND p_hora BETWEEN h.hora_inicio AND h.hora_fin;
$$;

# Ejecución de la consulta 3

SELECT * FROM fn_aulas_ocupadas_en(fn_dia_actual(), now()::time);

# Consulta 4: Aulas disponibles en un día y hora dados (parámetros)
# Devuelve aulas que no están en la lista de ocupadas.
CREATE OR REPLACE FUNCTION fn_aulas_disponibles_en(p_dia TEXT, p_hora TIME) 
RETURNS TABLE (
  id_aula INT,
  aula_nombre TEXT,
  aula_geom geometry
) LANGUAGE sql AS $$
  SELECT a.id_aula, a.nombre, a.geometry
  FROM aulas a
  WHERE a.id_aula NOT IN (
    SELECT id_aula
    FROM horarios
    WHERE lower(dia) = lower(p_dia)
      AND p_hora BETWEEN hora_inicio AND hora_fin
  );
$$;
 
# Ejecución de la consulta 4

SELECT * FROM fn_aulas_disponibles_en('Martes', '10:00');

# Consulta 5: Horario de un aula consultada por punto geográfico (lon, lat)
# Recibe lon, lat; busca el aula cuyo polígono contiene el punto y devuelve su horario.

CREATE OR REPLACE FUNCTION fn_horario_aula_por_punto(p_lon DOUBLE PRECISION, p_lat DOUBLE PRECISION)
RETURNS TABLE (
  id_aula INT,
  aula_nombre TEXT,
  aula_geom geometry,
  id_horario INT,
  id_curso INT,
  curso_nombre TEXT,
  id_profesor INT,
  profesor_nombre TEXT,
  dia TEXT,
  hora_inicio TIME,
  hora_fin TIME
) LANGUAGE sql AS $$
  SELECT a.id_aula,
         a.nombre,
         a.geometry,
         h.id_horario,
         h.id_curso,
         c.nombre,
         h.id_profesor,
         p.nombre,
         h.dia,
         h.hora_inicio,
         h.hora_fin
  FROM aulas a
  JOIN horarios h ON a.id_aula = h.id_aula
  JOIN cursos c ON h.id_curso = c.id_curso
  JOIN profesores p ON h.id_profesor = p.id_profesor
  WHERE ST_Contains(a.geometry, ST_SetSRID(ST_Point(p_lon, p_lat), 4326));
$$;

# Ejecución de la consulta 5

SELECT * FROM fn_horario_aula_por_punto(-84.51, 10.34);

# Vista materializada de horarios y aulas
CREATE MATERIALIZED VIEW mv_horarios_aulas AS
SELECT
  h.id_horario,
  h.id_curso,
  c.nombre AS curso_nombre,
  h.id_profesor,
  p.nombre AS profesor_nombre,
  h.id_aula,
  a.nombre AS aula_nombre,
  a.geometry AS aula_geom,
  ST_Centroid(a.geometry) AS aula_centroid,
  h.dia,
  h.hora_inicio,
  h.hora_fin
FROM horarios h
JOIN cursos c ON h.id_curso = c.id_curso
JOIN profesores p ON h.id_profesor = p.id_profesor
JOIN aulas a ON h.id_aula = a.id_aula;

CREATE INDEX mv_horarios_aulas_idx_dia ON mv_horarios_aulas (lower(dia));
CREATE INDEX mv_horarios_aulas_idx_hora ON mv_horarios_aulas (hora_inicio, hora_fin);
CREATE INDEX mv_horarios_aulas_idx_geom ON mv_horarios_aulas USING GIST (aula_geom);
