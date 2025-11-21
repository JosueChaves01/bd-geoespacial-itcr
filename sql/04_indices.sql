CREATE INDEX idx_horarios_curso_tiempo
ON horarios (id_curso, dia, hora_inicio);


CREATE INDEX idx_horarios_horas
ON horarios (hora_inicio, hora_fin);

CREATE INDEX sidx_Aulas_geom
    ON aulas 
    USING gist (geom);