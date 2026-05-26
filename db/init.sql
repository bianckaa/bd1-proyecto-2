/*
================================================================================
  Proyecto 2 - Bases de Datos 1 (cc3088) - UVG
  Aplicacion web de gestion de inventario y ventas
  Motor: PostgreSQL 15
  Credenciales: usuario=proy2, password=secret, database=tienda_db
================================================================================

=== DIAGRAMA ENTIDAD-RELACION (ASCII) ===

                                      +-----------------+
                                      |   proveedores   |
                                      +-----------------+
                                      | id PK           |
                                      | nombre          |
                                      | contacto        |
                                      | telefono        |
                                      | email           |
                                      | direccion       |
                                      +--------+--------+
                                               |
                                              N:1
                                               |
   +---------------+                  +--------+--------+
   |  categorias   |--- 1:N --------->|    productos    |
   +---------------+                  +-----------------+
   | id PK         |                  | id PK           |
   | nombre        |                  | nombre          |
   | descripcion   |                  | descripcion     |
   +---------------+                  | precio          |
                                      | stock           |
                                      | categoria_id FK |
                                      | proveedor_id FK |
                                      +--------+--------+
                                               |
                                              1:N
                                               |
                                      +--------v--------+
                                      |  detalle_venta  |
                                      +-----------------+
                                      | id PK           |
                                      | venta_id    FK  |
                                      | producto_id FK  |
                                      | cantidad        |
                                      | precio_unitario |
                                      | subtotal        |
                                      +--------+--------+
                                               |
                                              N:1
                                               |
   +---------------+                  +--------v--------+                  +---------------+
   |   clientes    |<--- 1:N ---------|     ventas      |--- N:1 --------->|  empleados    |
   +---------------+                  +-----------------+                  +---------------+
   | id PK         |                  | id PK           |                  | id PK         |
   | nombre        |                  | cliente_id  FK  |                  | nombre        |
   | email UNIQUE  |                  | empleado_id FK  |                  | cargo         |
   | telefono      |                  | fecha_venta     |                  | email UNIQUE  |
   | direccion     |                  | total           |                  | telefono      |
   | fecha_registro|                  | estado          |                  | fecha_contrat |
   +---------------+                  +-----------------+                  +-------+-------+
                                                                                   |
                                                                                  1:1 (opcional)
                                                                                   |
                                                                           +-------v-------+
                                                                           |   usuarios    |
                                                                           +---------------+
                                                                           | id PK         |
                                                                           | email UNIQUE  |
                                                                           | password_hash |
                                                                           | empleado_id FK|
                                                                           | rol           |
                                                                           +---------------+

   Cardinalidades:
     categorias   1 ----< N productos
     proveedores  1 ----< N productos
     clientes     1 ----< N ventas
     empleados    1 ----< N ventas
     ventas       1 ----< N detalle_venta
     productos    1 ----< N detalle_venta
     empleados    1 ----- 1 usuarios   (un empleado puede tener una cuenta de usuario)

   Relacion N:M derivada:
     ventas <----> productos  se modela mediante la tabla puente detalle_venta
     que ademas almacena atributos propios de la relacion (cantidad,
     precio_unitario, subtotal).
================================================================================
*/

-- =============================================================================
-- LIMPIEZA (idempotente: permite reejecutar el script sin errores)
-- =============================================================================
DROP VIEW  IF EXISTS vista_ventas_detallada CASCADE;
DROP VIEW  IF EXISTS vista_inventario       CASCADE;

DROP TABLE IF EXISTS usuarios       CASCADE;
DROP TABLE IF EXISTS detalle_venta  CASCADE;
DROP TABLE IF EXISTS ventas         CASCADE;
DROP TABLE IF EXISTS empleados      CASCADE;
DROP TABLE IF EXISTS clientes       CASCADE;
DROP TABLE IF EXISTS productos      CASCADE;
DROP TABLE IF EXISTS proveedores    CASCADE;
DROP TABLE IF EXISTS categorias     CASCADE;


-- =============================================================================
-- DDL: orden respetando dependencias (primero las tablas sin FK)
-- =============================================================================

-- ---------------------------------------------------------------------------
-- categorias
-- ---------------------------------------------------------------------------
CREATE TABLE categorias (
    id           SERIAL PRIMARY KEY,
    nombre       VARCHAR(80)  NOT NULL UNIQUE,
    descripcion  VARCHAR(255)
);

-- ---------------------------------------------------------------------------
-- proveedores
-- ---------------------------------------------------------------------------
CREATE TABLE proveedores (
    id         SERIAL PRIMARY KEY,
    nombre     VARCHAR(120) NOT NULL,
    contacto   VARCHAR(120),
    telefono   VARCHAR(25),
    email      VARCHAR(120),
    direccion  VARCHAR(255),
    CONSTRAINT chk_proveedor_email
        CHECK (email IS NULL OR email LIKE '%@%.%')
);

-- ---------------------------------------------------------------------------
-- productos
-- ---------------------------------------------------------------------------
CREATE TABLE productos (
    id             SERIAL PRIMARY KEY,
    nombre         VARCHAR(150)   NOT NULL,
    descripcion    VARCHAR(500),
    precio         NUMERIC(10,2)  NOT NULL,
    stock          INTEGER        NOT NULL DEFAULT 0,
    categoria_id   INTEGER        NOT NULL,
    proveedor_id   INTEGER        NOT NULL,
    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (categoria_id) REFERENCES categorias(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_producto_proveedor
        FOREIGN KEY (proveedor_id) REFERENCES proveedores(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_producto_precio CHECK (precio > 0),
    CONSTRAINT chk_producto_stock  CHECK (stock  >= 0)
);

-- ---------------------------------------------------------------------------
-- clientes
-- ---------------------------------------------------------------------------
CREATE TABLE clientes (
    id              SERIAL PRIMARY KEY,
    nombre          VARCHAR(120) NOT NULL,
    email           VARCHAR(120) UNIQUE,
    telefono        VARCHAR(25),
    direccion       VARCHAR(255),
    fecha_registro  TIMESTAMP    NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_cliente_email
        CHECK (email IS NULL OR email LIKE '%@%.%')
);

-- ---------------------------------------------------------------------------
-- empleados
-- ---------------------------------------------------------------------------
CREATE TABLE empleados (
    id                  SERIAL PRIMARY KEY,
    nombre              VARCHAR(120) NOT NULL,
    cargo               VARCHAR(60)  NOT NULL,
    email               VARCHAR(120) NOT NULL UNIQUE,
    telefono            VARCHAR(25),
    fecha_contratacion  DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT chk_empleado_email CHECK (email LIKE '%@%.%')
);

-- ---------------------------------------------------------------------------
-- ventas (cabecera)
-- ---------------------------------------------------------------------------
CREATE TABLE ventas (
    id            SERIAL PRIMARY KEY,
    cliente_id    INTEGER       NOT NULL,
    empleado_id   INTEGER       NOT NULL,
    fecha_venta   TIMESTAMP     NOT NULL DEFAULT NOW(),
    total         NUMERIC(12,2) NOT NULL DEFAULT 0,
    estado        VARCHAR(20)   NOT NULL DEFAULT 'completada',
    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (cliente_id)  REFERENCES clientes(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_venta_empleado
        FOREIGN KEY (empleado_id) REFERENCES empleados(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_venta_total  CHECK (total >= 0),
    CONSTRAINT chk_venta_estado
        CHECK (estado IN ('pendiente','completada','anulada'))
);

-- ---------------------------------------------------------------------------
-- detalle_venta (lineas de cada venta)
-- ---------------------------------------------------------------------------
CREATE TABLE detalle_venta (
    id              SERIAL PRIMARY KEY,
    venta_id        INTEGER       NOT NULL,
    producto_id     INTEGER       NOT NULL,
    cantidad        INTEGER       NOT NULL,
    precio_unitario NUMERIC(10,2) NOT NULL,
    subtotal        NUMERIC(12,2) NOT NULL,
    CONSTRAINT fk_detalle_venta
        FOREIGN KEY (venta_id)    REFERENCES ventas(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_precio   CHECK (precio_unitario > 0),
    CONSTRAINT chk_detalle_subtotal CHECK (subtotal >= 0)
);

-- ---------------------------------------------------------------------------
-- usuarios (autenticacion)
-- ---------------------------------------------------------------------------
CREATE TABLE usuarios (
    id               SERIAL PRIMARY KEY,
    username         VARCHAR(60)  NOT NULL UNIQUE,
    email            VARCHAR(120) NOT NULL UNIQUE,
    password_hash    VARCHAR(255) NOT NULL,
    nombre_completo  VARCHAR(150),
    empleado_id      INTEGER      UNIQUE,
    rol              VARCHAR(30)  NOT NULL DEFAULT 'rol_vendedor',
    CONSTRAINT fk_usuario_empleado
        FOREIGN KEY (empleado_id) REFERENCES empleados(id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_usuario_rol
        CHECK (rol IN ('rol_admin','rol_gerente','rol_vendedor','rol_bodeguero','rol_auditor')),
    CONSTRAINT chk_usuario_email CHECK (email LIKE '%@%.%')
);

CREATE INDEX idx_usuarios_username ON usuarios(username);


-- =============================================================================
-- VISTAS
-- =============================================================================

-- Vista 1: inventario consolidado para la pagina de listado de productos
CREATE VIEW vista_inventario AS
SELECT
    p.id,
    p.nombre        AS producto,
    p.descripcion,
    p.precio,
    p.stock,
    c.id            AS categoria_id,
    c.nombre        AS categoria,
    pr.id           AS proveedor_id,
    pr.nombre       AS proveedor,
    pr.telefono     AS proveedor_telefono
FROM productos p
JOIN categorias  c  ON c.id  = p.categoria_id
JOIN proveedores pr ON pr.id = p.proveedor_id;

-- Vista 2: ventas detalladas (cabecera + cliente + empleado + lineas + producto)
-- usada para reportes y exportes
CREATE VIEW vista_ventas_detallada AS
SELECT
    v.id            AS venta_id,
    v.fecha_venta,
    v.estado,
    v.total         AS total_venta,
    c.id            AS cliente_id,
    c.nombre        AS cliente,
    c.email         AS cliente_email,
    e.id            AS empleado_id,
    e.nombre        AS empleado,
    e.cargo         AS empleado_cargo,
    dv.id           AS detalle_id,
    p.id            AS producto_id,
    p.nombre        AS producto,
    cat.nombre      AS categoria,
    dv.cantidad,
    dv.precio_unitario,
    dv.subtotal
FROM ventas         v
JOIN clientes       c   ON c.id   = v.cliente_id
JOIN empleados      e   ON e.id   = v.empleado_id
JOIN detalle_venta  dv  ON dv.venta_id = v.id
JOIN productos      p   ON p.id   = dv.producto_id
JOIN categorias     cat ON cat.id = p.categoria_id;


-- =============================================================================
-- INDICES (con justificacion)
-- =============================================================================

-- La barra de busqueda del modulo de inventario consulta productos por nombre
-- (LIKE/ILIKE prefijo) -- el indice acelera ese acceso secuencial repetitivo.
CREATE INDEX idx_productos_nombre ON productos(nombre);

-- Los listados de inventario filtran por categoria desde el sidebar; el indice
-- evita full-scan cuando hay muchos productos.
CREATE INDEX idx_productos_categoria ON productos(categoria_id);

-- Los reportes y dashboards filtran ventas por rango de fechas (mes, semana).
-- DATE_TRUNC y BETWEEN se benefician fuertemente de un indice B-tree sobre fecha.
CREATE INDEX idx_ventas_fecha ON ventas(fecha_venta);

-- detalle_venta se une a ventas en casi todas las consultas de reporte.
-- El indice sobre la FK acelera los JOIN y los CASCADE en DELETE.
CREATE INDEX idx_detalle_venta_venta_id ON detalle_venta(venta_id);

-- Reportes de "top productos vendidos" agrupan detalle_venta por producto_id.
CREATE INDEX idx_detalle_venta_producto_id ON detalle_venta(producto_id);

-- El login resuelve usuarios por email en cada autenticacion. UNIQUE ya genera
-- un indice, pero lo declaramos explicito para dejar la intencion documentada.
CREATE INDEX idx_usuarios_email ON usuarios(email);
