# Lab 5 - Vistas y Transacciones

Este laboratorio se ejecuta en PostgreSQL y utiliza los archivos `ddl.sql`, `data.sql` y `lab5.sql`.


## Crear la base de datos

```sql
CREATE DATABASE lab5;
```

## Cargar el esquema

```bash
psql -d lab5 -f ddl.sql
```

## Cargar los datos de prueba

```bash
psql -d lab5 -f data.sql
```

## Ejecutar las respuestas del laboratorio

```bash
psql -d lab5 -f lab5.sql
```

## Flujo completo

```bash
psql -d lab5 -f ddl.sql
psql -d lab5 -f data.sql
psql -d lab5 -f lab5.sql
```