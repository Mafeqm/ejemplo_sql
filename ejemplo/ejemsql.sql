-- =========================================================================
-- 1. ADMINISTRACIÓN DE LA BASE DE DATOS
-- =========================================================================

-- Borra la base de datos si ya existe para evitar errores al recrearla
DROP DATABASE IF EXISTS examen_db;

-- Crea la base de datos
CREATE DATABASE examen_db;

-- Indica a MySQL que trabaje sobre esta base de datos
USE examen_db;


-- =========================================================================
-- 2. CREACIÓN DE TABLAS (DDL) Y RESTRICCIONES
-- =========================================================================

-- Tabla Principal (Padre): Roles de usuarios
CREATE TABLE roles (
    id_rol INT AUTO_INCREMENT,          -- Llave primaria autoincremental
    nombre_rol VARCHAR(50) NOT NULL,    -- Texto de hasta 50 chars, obligatorio
    PRIMARY KEY (id_rol)                -- Definición de la Llave Primaria
);

-- Tabla Secundaria (Hijo): Usuarios
CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY, -- Otra forma válida de definir PK
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,                 -- No permite correos duplicados
    fecha_registro DATE DEFAULT (CURRENT_DATE),-- Si no se pasa fecha, usa la actual
    sueldo DECIMAL(10, 2) NOT NULL,            -- 10 dígitos en total, 2 decimales
    id_rol INT,                                -- Columna para la Llave Foránea
    
    -- Definición de la Llave Foránea (Relación)
    -- Si se borra un rol, se pone en NULL el id_rol de los usuarios asociados
    FOREIGN KEY (id_rol) REFERENCES roles(id_rol) ON DELETE SET NULL
);


-- =========================================================================
-- 3. INSERCIÓN DE DATOS (DML)
-- =========================================================================

-- Insertar múltiples registros en la tabla de roles
INSERT INTO roles (nombre_rol) VALUES 
('Administrador'),
('Desarrollador'),
('Soporte');

-- Insertar registros en usuarios asociando el id_rol correspondiente
INSERT INTO usuarios (nombre, email, sueldo, id_rol) VALUES 
('Carlos Mendoza', 'carlos@mail.com', 2500.50, 1),
('Ana Gómez', 'ana@mail.com', 3200.00, 2),
('Luis Torres', 'luis@mail.com', 1800.00, 3),
('Laura Beltrán', 'laura@mail.com', 4000.00, 2),
('Andrés Castro', 'andres@mail.com', 1500.00, NULL); -- Usuario sin rol asignado


-- =========================================================================
-- 4. CONSULTAS ESENCIALES (SELECT, FILTROS Y ORDEN)
-- =========================================================================

-- Filtrar con condiciones complejas (AND, OR, BETWEEN, IN, LIKE)
SELECT nombre, sueldo 
FROM usuarios 
WHERE (sueldo >= 2000 AND id_rol IS NOT NULL)
   OR email LIKE '%@mail.com'; -- El '%' es un comodín para "cualquier texto"

-- Ordenar resultados y limitar filas
SELECT * FROM usuarios 
ORDER BY sueldo DESC -- De mayor a menor (ASC para menor a mayor)
LIMIT 3;             -- Muestra solo los 3 primeros resultados


-- =========================================================================
-- 5. UNIÓN DE TABLAS (JOINS) - ¡Fijo entra en el examen!
-- =========================================================================

-- INNER JOIN: Trae SOLO los usuarios que TIEENEN un rol asignado
SELECT u.nombre, r.nombre_rol 
FROM usuarios u
INNER JOIN roles r ON u.id_rol = r.id_rol;

-- LEFT JOIN: Trae TODOS los usuarios, tengan o no un rol (si no tienen, muestra NULL)
SELECT u.nombre, r.nombre_rol 
FROM usuarios u
LEFT JOIN roles r ON u.id_rol = r.id_rol;


-- =========================================================================
-- 6. FUNCIONES DE AGREGACIÓN Y AGRUPAMIENTO (GROUP BY / HAVING)
-- =========================================================================

-- Obtener estadísticas del sueldo por cada Rol
-- Cuando usas COUNT, SUM, AVG, MAX o MIN junto a columnas normales, DEBES usar GROUP BY
SELECT 
    r.nombre_rol,
    COUNT(u.id_usuario) AS total_empleados,  -- Cuenta cuántos hay
    AVG(u.sueldo) AS sueldo_promedio,        -- Saca el promedio
    SUM(u.sueldo) AS gasto_total_sueldos     -- Suma todo
FROM roles r
INNER JOIN usuarios u ON r.id_rol = u.id_rol
GROUP BY r.nombre_rol
HAVING sueldo_promedio > 2000; -- HAVING filtra los grupos creados (WHERE no sirve aquí)


-- =========================================================================
-- 7. ACTUALIZACIÓN Y ELIMINACIÓN (¡Cuidado con el WHERE!)
-- =========================================================================

-- Actualizar un dato específico
UPDATE usuarios 
SET sueldo = 3500.00 
WHERE id_usuario = 2; -- SIEMPRE usa WHERE o borrarás/actualizarás todo

-- Eliminar un registro específico
DELETE FROM usuarios 
WHERE id_usuario = 5;


/*
DROP DATABASE IF EXISTS: Te salva la vida si estás probando el script una y otra vez para que no te diga "la base de datos ya existe".

ON DELETE SET NULL / ON DELETE CASCADE: Define qué pasa con el hijo si borras al padre. SET NULL lo deja vacío, CASCADE borra al hijo en cadena.

LIKE '%texto%': Busca coincidencias. % al inicio significa "cualquier cosa antes", y al final "cualquier cosa después".

WHERE vs HAVING: WHERE filtra filas individuales antes de agrupar. HAVING filtra los resultados agrupados después del GROUP BY.
*/