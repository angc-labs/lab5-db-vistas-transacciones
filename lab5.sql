-- ============================================================
-- Laboratorio 5: vistas y transacciones
-- Angel Gabriel Chavez Otzoy - 24248
-- ============================================================

-- ============================================================
-- 1. Vista: 
-- titulo de cada libro con el nombre y apellido de su autor
-- ============================================================
CREATE VIEW lab5_01_libros_autores AS
SELECT
    l.id_libro,
    l.titulo,
    a.nombre AS nombre_autor,
    a.apellido AS apellido_autor
FROM libro l
JOIN autor a ON a.id_autor = l.id_autor;

SELECT *
FROM lab5_01_libros_autores
ORDER BY titulo;

-- ============================================================
-- 2. Vista
-- lectores con su carnet y carrera
-- ============================================================
CREATE VIEW lab5_02_lectores_carnet_carrera AS
SELECT
    id_lector,
    nombre,
    apellido,
    carnet,
    carrera
FROM lector;

SELECT *
FROM lab5_02_lectores_carnet_carrera
ORDER BY apellido, nombre;

-- ============================================================
-- 3. Vista
-- prestamos activos con el titulo del libro
-- ============================================================
CREATE VIEW lab5_03_prestamos_activos AS
SELECT
    p.id_prestamo,
    p.id_libro,
    l.titulo,
    p.id_lector,
    p.fecha_prestamo,
    p.fecha_devolucion_esperada,
    p.estado
FROM prestamo p
JOIN libro l ON l.id_libro = p.id_libro
WHERE p.estado = 'activo';

SELECT *
FROM lab5_03_prestamos_activos
ORDER BY fecha_devolucion_esperada, id_prestamo;

-- ============================================================
-- 4. Vista
-- libros que tienen al menos una copia disponible
-- ============================================================
CREATE VIEW lab5_04_libros_con_copias AS
SELECT
    id_libro,
    titulo,
    isbn,
    id_autor,
    anio,
    genero,
    copias_disponibles,
    copias_totales
FROM libro
WHERE copias_disponibles >= 1;

SELECT *
FROM lab5_04_libros_con_copias
ORDER BY copias_disponibles DESC, titulo;

-- ============================================================
-- 5. Vista
-- autores con su nacionalidad
-- ============================================================
CREATE VIEW lab5_05_autores_nacionalidad AS
SELECT
    id_autor,
    nombre,
    apellido,
    nacionalidad
FROM autor;

SELECT *
FROM lab5_05_autores_nacionalidad
ORDER BY apellido, nombre;

-- ============================================================
-- 6. Vista
-- multas con el nombre y apellido del lector que las genero
-- ============================================================
CREATE VIEW lab5_06_multas_con_lector AS
SELECT
    m.id_multa,
    m.id_prestamo,
    m.monto,
    m.pagado,
    l.id_lector,
    l.nombre,
    l.apellido,
    l.carnet
FROM multa m
JOIN prestamo p ON p.id_prestamo = m.id_prestamo
JOIN lector l ON l.id_lector = p.id_lector;

SELECT *
FROM lab5_06_multas_con_lector
ORDER BY id_multa;

-- ============================================================
-- 7. Vista
-- cuantas veces ha prestado cada lector
-- ============================================================
CREATE VIEW lab5_07_prestamos_por_lector AS
SELECT
    l.id_lector,
    l.nombre,
    l.apellido,
    l.carnet,
    l.carrera,
    COUNT(p.id_prestamo) AS total_prestamos
FROM lector l
LEFT JOIN prestamo p ON p.id_lector = l.id_lector
GROUP BY l.id_lector, l.nombre, l.apellido, l.carnet, l.carrera;

SELECT *
FROM lab5_07_prestamos_por_lector
ORDER BY total_prestamos DESC, apellido, nombre;

-- ============================================================
-- 8. Vista
-- cada libro junto con todas sus categorias
-- ============================================================
CREATE VIEW lab5_08_libros_con_categorias AS
SELECT
    l.id_libro,
    l.titulo,
    COALESCE(STRING_AGG(c.nombre, ', ' ORDER BY c.nombre), 'Sin categoria') AS categorias
FROM libro l
LEFT JOIN libro_categoria lc ON lc.id_libro = l.id_libro
LEFT JOIN categoria c ON c.id_categoria = lc.id_categoria
GROUP BY l.id_libro, l.titulo;

SELECT *
FROM lab5_08_libros_con_categorias
ORDER BY titulo;

-- ============================================================
-- 9. Vista
-- total de multas pendientes por lector
-- ============================================================
CREATE VIEW lab5_09_multas_pendientes_por_lector AS
SELECT
    l.id_lector,
    l.nombre,
    l.apellido,
    l.carnet,
    l.carrera,
    COALESCE(SUM(m.monto) 
    FILTER (
        WHERE m.pagado IS FALSE
    ), 0
    ) AS total_multas_pendientes
FROM lector l
LEFT JOIN prestamo p ON p.id_lector = l.id_lector
LEFT JOIN multa m ON m.id_prestamo = p.id_prestamo
GROUP BY l.id_lector, l.nombre, l.apellido, l.carnet, l.carrera;

SELECT *
FROM lab5_09_multas_pendientes_por_lector
ORDER BY total_multas_pendientes DESC, apellido, nombre;

-- ============================================================
-- 10. Vista
-- cantidad de libros registrados por autor
-- ============================================================
CREATE VIEW lab5_10_libros_por_autor AS
SELECT
    a.id_autor,
    a.nombre,
    a.apellido,
    a.nacionalidad,
    COUNT(l.id_libro) AS total_libros
FROM autor a
LEFT JOIN libro l ON l.id_autor = a.id_autor
GROUP BY a.id_autor, a.nombre, a.apellido, a.nacionalidad;

SELECT *
FROM lab5_10_libros_por_autor
ORDER BY total_libros DESC, apellido, nombre;

-- ============================================================
-- 11. Vista
-- libros mas prestados con su conteo total de prestamos
-- ============================================================
CREATE VIEW lab5_11_libros_mas_prestados AS
SELECT
    l.id_libro,
    l.titulo,
    l.genero,
    COUNT(p.id_prestamo) AS total_prestamos
FROM libro l
LEFT JOIN prestamo p ON p.id_libro = l.id_libro
GROUP BY l.id_libro, l.titulo, l.genero;

SELECT *
FROM lab5_11_libros_mas_prestados
ORDER BY total_prestamos DESC, titulo;

-- ============================================================
-- 12. Vista:
-- promedio de dias de prestamo por carrera de lector
-- ============================================================
CREATE VIEW lab5_12_promedio_dias_prestamo_por_carrera AS
SELECT
    carrera,
    ROUND(AVG(dias_prestamo)::numeric, 2) AS promedio_dias_prestamo
FROM (
    SELECT
        l.carrera,
        (p.fecha_devolucion_real - p.fecha_prestamo) AS dias_prestamo
    FROM prestamo p
    JOIN lector l ON l.id_lector = p.id_lector
    WHERE p.fecha_devolucion_real IS NOT NULL
) t
GROUP BY carrera;

SELECT *
FROM lab5_12_promedio_dias_prestamo_por_carrera
ORDER BY promedio_dias_prestamo DESC, carrera;

-- ============================================================
-- 13. Vista
-- libros con prestamos vencidos
-- ============================================================
CREATE VIEW lab5_13_prestamos_vencidos AS
SELECT
    p.id_prestamo,
    p.id_libro,
    l.titulo,
    p.id_lector,
    p.fecha_prestamo,
    p.fecha_devolucion_esperada,
    p.estado
FROM prestamo p
JOIN libro l ON l.id_libro = p.id_libro
WHERE p.estado = 'activo'
  AND p.fecha_devolucion_esperada < CURRENT_DATE;

SELECT *
FROM lab5_13_prestamos_vencidos
ORDER BY fecha_devolucion_esperada, id_prestamo;

-- ============================================================
-- 14. Transaccion
-- registrar un nuevo prestamo y descontar una copia
-- ============================================================
BEGIN;

-- Paso 1: localizar un libro que todavia tenga copias 
-- disponibles.
WITH libro_objetivo AS (
    SELECT id_libro
    FROM libro
    WHERE copias_disponibles > 0
    ORDER BY copias_disponibles DESC, id_libro
    LIMIT 1
),
-- Paso 2: seleccionar un lector existente 
-- para asociarlo al prestamo.
lector_objetivo AS (
    SELECT id_lector
    FROM lector
    ORDER BY id_lector
    LIMIT 1
),
-- Paso 3: descontar una copia disponible 
-- del libro elegido.
descuento_libro AS (
    UPDATE libro l
    SET copias_disponibles = l.copias_disponibles - 1
    FROM libro_objetivo lo
    WHERE l.id_libro = lo.id_libro
      AND l.copias_disponibles > 0
    RETURNING l.id_libro
)
-- Paso 4: insertar el prestamo solo si el 
-- descuento de la copia fue exitoso.
INSERT INTO prestamo (
    id_libro,
    id_lector,
    fecha_prestamo,
    fecha_devolucion_esperada,
    fecha_devolucion_real,
    estado
)
SELECT
    d.id_libro,
    lo.id_lector,
    CURRENT_DATE,
    CURRENT_DATE + 15,
    NULL,
    'activo'
FROM descuento_libro d
CROSS JOIN lector_objetivo lo;

-- Paso 5: confirmar los cambios del prestamo 
-- y del inventario.
COMMIT;

-- ============================================================
-- 15. Vista 
-- desnormalizada completa: prestamo, libro, autor y lector
-- ============================================================
CREATE VIEW lab5_15_prestamo_completo AS
SELECT
    p.id_prestamo,
    p.fecha_prestamo,
    p.fecha_devolucion_esperada,
    p.fecha_devolucion_real,
    p.estado,
    l.id_libro,
    l.titulo,
    l.isbn,
    l.anio,
    l.genero,
    a.id_autor,
    a.nombre AS nombre_autor,
    a.apellido AS apellido_autor,
    a.nacionalidad,
    le.id_lector,
    le.nombre AS nombre_lector,
    le.apellido AS apellido_lector,
    le.carnet,
    le.carrera
FROM prestamo p
JOIN libro l ON l.id_libro = p.id_libro
JOIN autor a ON a.id_autor = l.id_autor
JOIN lector le ON le.id_lector = p.id_lector;

SELECT *
FROM lab5_15_prestamo_completo
ORDER BY id_prestamo;