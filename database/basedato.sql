-- ATENCIÓN: borra la base, el usuario y el rol de práctica para empezar de cero
DROP DATABASE IF EXISTS proyecto_mysql;
DROP USER IF EXISTS 'vendedor'@'localhost';
DROP ROLE IF EXISTS ventas;

CREATE DATABASE IF NOT EXISTS proyecto_mysql;
SHOW DATABASES LIKE 'proyecto_mysql';
USE proyecto_mysql;

-- Desactiva el modo seguro de Workbench mientras se ejecuta el script
SET SQL_SAFE_UPDATES = 0;

SHOW COLLATION LIKE 'utf8mb4%';

-- ===== Tablas =====
CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL);

CREATE TABLE prueba (
    id INT NOT NULL,
    dato VARCHAR(20));
RENAME TABLE prueba TO proveedores;

ALTER TABLE proveedores ADD telefono VARCHAR(10);
ALTER TABLE proveedores CHANGE dato nombre VARCHAR(20);
ALTER TABLE proveedores MODIFY nombre VARCHAR(80);

-- ===== Datos =====
INSERT INTO productos (nombre, precio, stock) VALUES ('Maíz', 18.50, 100);
INSERT INTO productos (nombre, precio, stock) VALUES ('Arroz', 32.00, 80);
INSERT INTO productos (nombre, precio, stock) VALUES ('Cacao', 120.00, 25);

CREATE TABLE respaldo LIKE productos;
INSERT INTO respaldo (nombre, precio, stock) SELECT nombre, precio, stock FROM productos;

-- ===== Consultas =====
SELECT * FROM productos;
SELECT nombre, precio FROM productos WHERE precio > 20;
SELECT * FROM productos WHERE nombre LIKE 'Ca%';
SELECT * FROM productos WHERE precio BETWEEN 10 AND 50;
SELECT * FROM productos WHERE nombre IN ('Maíz', 'Arroz');
SELECT * FROM productos WHERE precio > 20 AND NOT stock < 50;
SELECT * FROM productos WHERE nombre = 'Cacao' OR stock > 90;
SELECT * FROM productos ORDER BY precio DESC;

UPDATE productos SET precio = 19.00, stock = 90 WHERE id = 1;
SELECT * FROM respaldo WHERE nombre = 'Cacao';

-- ===== Fechas =====
ALTER TABLE productos ADD fecha_ingreso DATE;
UPDATE productos SET fecha_ingreso = '20261201';

SELECT DATE_FORMAT(fecha_ingreso, '%d/%m/%Y') FROM productos;
SELECT DATE_ADD(fecha_ingreso, INTERVAL 15 DAY) FROM productos;
SELECT NOW(), CURDATE();
SELECT nombre, DATEDIFF(CURDATE(), fecha_ingreso) FROM productos;
SELECT * FROM productos WHERE fecha_ingreso < CURDATE();

-- ===== Llaves foráneas =====
CREATE TABLE categorias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL);

ALTER TABLE productos ADD categoria_id INT NULL;
ALTER TABLE productos ADD CONSTRAINT fk_prod_cat
    FOREIGN KEY (categoria_id) REFERENCES categorias(id);

ALTER TABLE productos DROP FOREIGN KEY fk_prod_cat;
ALTER TABLE productos ADD CONSTRAINT fk_prod_cat
    FOREIGN KEY (categoria_id) REFERENCES categorias(id);

INSERT INTO categorias (nombre) VALUES ('Granos');
INSERT INTO categorias (nombre) VALUES ('Exportación');
UPDATE productos SET categoria_id = 1 WHERE nombre IN ('Maíz', 'Arroz');
UPDATE productos SET categoria_id = 2 WHERE nombre = 'Cacao';

SELECT p.nombre, c.nombre AS categoria
FROM productos p
INNER JOIN categorias c ON p.categoria_id = c.id;

SELECT CAST('25' AS SIGNED) + 5;
SELECT CONVERT('25', UNSIGNED);

-- Quitar fk_prod_cat y crearla de nuevo
ALTER TABLE productos DROP FOREIGN KEY fk_prod_cat;
ALTER TABLE productos ADD CONSTRAINT fk_prod_cat
    FOREIGN KEY (categoria_id) REFERENCES categorias(id)
    ON DELETE SET NULL ON UPDATE CASCADE;
-- Para repetir con CASCADE o NO ACTION: primero DROP y luego ADD

-- ===== Clientes y pedidos =====
CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50),
    correo VARCHAR(80) UNIQUE);

CREATE TABLE pedidos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    producto_id INT,
    cantidad INT,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    FOREIGN KEY (producto_id) REFERENCES productos(id));

INSERT IGNORE INTO clientes (nombre, correo) VALUES ('Ana', 'ana@correo.com');
REPLACE INTO clientes (nombre, correo) VALUES ('Ana María', 'ana@correo.com');

INSERT INTO clientes (nombre, correo)
SELECT 'Luis', 'luis@correo.com' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM clientes WHERE correo = 'luis@correo.com');

INSERT INTO pedidos (cliente_id, producto_id, cantidad)
SELECT c.id, p.id, 5 FROM clientes c, productos p
WHERE c.correo = 'luis@correo.com' AND p.nombre = 'Cacao';

SELECT c.nombre AS cliente, p.nombre AS producto, pe.cantidad
FROM pedidos pe
INNER JOIN clientes c ON pe.cliente_id = c.id
INNER JOIN productos p ON pe.producto_id = p.id;

-- ===== Usuarios, permisos y roles =====
CREATE USER 'vendedor'@'localhost' IDENTIFIED BY 'Clave_Practica1!';
DROP USER 'vendedor'@'localhost';
CREATE USER 'vendedor'@'localhost' IDENTIFIED BY 'Clave_Practica1!';

GRANT ALL PRIVILEGES ON *.* TO 'vendedor'@'localhost';
REVOKE ALL PRIVILEGES ON *.* FROM 'vendedor'@'localhost';

GRANT SELECT, INSERT ON proyecto_mysql.* TO 'vendedor'@'localhost';
REVOKE INSERT ON proyecto_mysql.* FROM 'vendedor'@'localhost';

CREATE ROLE ventas;
GRANT SELECT, INSERT ON proyecto_mysql.* TO ventas;
GRANT ventas TO 'vendedor'@'localhost';
SET DEFAULT ROLE ventas TO 'vendedor'@'localhost';
GRANT PROCESS ON *.* TO ventas;
REVOKE PROCESS ON *.* FROM ventas;

SHOW GRANTS FOR 'vendedor'@'localhost';
SHOW GRANTS FOR ventas;
CHECK TABLE proyecto_mysql.productos;

GRANT SELECT, UPDATE ON proyecto_mysql.* TO 'vendedor'@'localhost';
REVOKE UPDATE ON proyecto_mysql.* FROM 'vendedor'@'localhost';

GRANT SELECT ON proyecto_mysql.productos TO 'vendedor'@'localhost';
GRANT UPDATE (stock) ON proyecto_mysql.productos TO 'vendedor'@'localhost';

SET SQL_SAFE_UPDATES = 1;