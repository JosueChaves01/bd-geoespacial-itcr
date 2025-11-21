# Proyecto Base de Datos Geoespacial ITCR

Proyecto de base de datos geoespacial para la gestión de aulas, cursos, profesores y estudiantes del ITCR.

## Estructura del Proyecto

```
proyecto/
├── modelado/          # Modelos lógicos y físicos
├── sql/              # Scripts SQL
├── datos/            # Datos y archivos shapefile
├── evidencias/       # Capturas y evidencias
├── qgis/             # Proyectos QGIS
├── pyqgis/           # Scripts PyQGIS
├── informe/         # Informe técnico
├── entrega_final/    # Archivos finales para entrega
└── logs/             # Logs del sistema
```

## Base de Datos

- **Nombre**: `geoespacial_itcr`
- **Sistema**: PostgreSQL con extensión PostGIS

## Entidades Principales

- **Aula**: Información de aulas con geometría espacial
- **Curso**: Cursos académicos
- **Profesor**: Información de profesores
- **Estudiante**: Información de estudiantes
- **Horario**: Horarios de clases
- **Matricula**: Relación estudiantes-cursos

## Requisitos

- PostgreSQL con PostGIS
- QGIS (opcional, para visualización)
- Python 3.x (para scripts PyQGIS)

## Instalación

1. Crear la base de datos:
```bash
createdb geoespacial_itcr
```

2. Activar PostGIS:
```sql
CREATE EXTENSION postgis;
```

3. Ejecutar scripts SQL en orden:
   - `01_create_tables.sql`
   - `02_insert_data.sql`
   - `03_consultas.sql`
   - `04_indices.sql`

## Colaboradores

Este proyecto es colaborativo. Por favor, sigue las buenas prácticas de Git:
- Crea ramas para nuevas funcionalidades
- Haz commits descriptivos
- Revisa los cambios antes de hacer merge

