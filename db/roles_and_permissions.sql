-- ============================================================================
--  roles_and_permissions.sql
--  Proyecto 3 - Bases de Datos 1 (cc3088) - UVG
--  Define 5 roles a nivel de DBMS (PostgreSQL) con permisos granulares
--  y crea un usuario fisico por cada rol para pruebas.
--
--  Se ejecuta automaticamente al inicializar el volumen de PostgreSQL
--  (montado en /docker-entrypoint-initdb.d/ desde docker-compose.yml).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- LIMPIEZA IDEMPOTENTE
--   DROP OWNED no soporta IF EXISTS; lo envolvemos en DO blocks para no
--   romper la primera ejecucion (cuando los roles aun no existen).
-- ----------------------------------------------------------------------------
DO $$
DECLARE
    r TEXT;
BEGIN
    FOREACH r IN ARRAY ARRAY['rol_admin','rol_gerente','rol_vendedor','rol_bodeguero','rol_auditor']
    LOOP
        IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
            EXECUTE format('DROP OWNED BY %I CASCADE', r);
        END IF;
    END LOOP;
END $$;

DROP ROLE IF EXISTS admin_user;
DROP ROLE IF EXISTS gerente_user;
DROP ROLE IF EXISTS vendedor_user;
DROP ROLE IF EXISTS bodeguero_user;
DROP ROLE IF EXISTS auditor_user;
DROP ROLE IF EXISTS rol_admin;
DROP ROLE IF EXISTS rol_gerente;
DROP ROLE IF EXISTS rol_vendedor;
DROP ROLE IF EXISTS rol_bodeguero;
DROP ROLE IF EXISTS rol_auditor;


-- ============================================================================
-- ROL 1: rol_admin
--   Acceso total (ALL PRIVILEGES) sobre todas las tablas del esquema.
-- ============================================================================
CREATE ROLE rol_admin NOLOGIN;

GRANT USAGE ON SCHEMA public TO rol_admin;
GRANT ALL PRIVILEGES ON ALL TABLES    IN SCHEMA public TO rol_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO rol_admin;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO rol_admin;

-- Privilegios sobre futuros objetos creados por proy3
ALTER DEFAULT PRIVILEGES FOR ROLE proy3 IN SCHEMA public
    GRANT ALL PRIVILEGES ON TABLES TO rol_admin;
ALTER DEFAULT PRIVILEGES FOR ROLE proy3 IN SCHEMA public
    GRANT ALL PRIVILEGES ON SEQUENCES TO rol_admin;


-- ============================================================================
-- ROL 2: rol_gerente
--   SELECT/INSERT/UPDATE en todas las tablas operativas.
--   SELECT en usuarios. NO DELETE. NO DROP/ALTER/TRUNCATE.
-- ============================================================================
CREATE ROLE rol_gerente NOLOGIN;

GRANT USAGE ON SCHEMA public TO rol_gerente;

GRANT SELECT, INSERT, UPDATE ON
    productos, categorias, proveedores, clientes,
    empleados, ventas, detalle_venta
TO rol_gerente;

GRANT SELECT ON usuarios TO rol_gerente;

GRANT SELECT ON vista_inventario, vista_ventas_detallada TO rol_gerente;

-- Para INSERTs necesita USAGE sobre las secuencias (autoincrement)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO rol_gerente;


-- ============================================================================
-- ROL 3: rol_vendedor
--   SELECT: productos, categorias, clientes, ventas, detalle_venta
--   INSERT: ventas, detalle_venta
--   UPDATE: solo columna stock de productos
--   Sin acceso a: proveedores, empleados, usuarios
-- ============================================================================
CREATE ROLE rol_vendedor NOLOGIN;

GRANT USAGE ON SCHEMA public TO rol_vendedor;

GRANT SELECT ON productos, categorias, clientes, ventas, detalle_venta
    TO rol_vendedor;

GRANT INSERT ON ventas, detalle_venta TO rol_vendedor;

-- Permiso column-level: solo puede actualizar productos.stock
GRANT UPDATE (stock) ON productos TO rol_vendedor;

GRANT SELECT ON vista_inventario TO rol_vendedor;

GRANT USAGE, SELECT ON SEQUENCE ventas_id_seq, detalle_venta_id_seq
    TO rol_vendedor;


-- ============================================================================
-- ROL 4: rol_bodeguero
--   SELECT, UPDATE en productos (toda la fila)
--   SELECT en categorias, proveedores
--   Sin acceso a: ventas, detalle_venta, clientes, empleados, usuarios
-- ============================================================================
CREATE ROLE rol_bodeguero NOLOGIN;

GRANT USAGE ON SCHEMA public TO rol_bodeguero;

GRANT SELECT, UPDATE ON productos TO rol_bodeguero;
GRANT SELECT ON categorias, proveedores TO rol_bodeguero;

GRANT SELECT ON vista_inventario TO rol_bodeguero;


-- ============================================================================
-- ROL 5: rol_auditor
--   SELECT en todas las tablas, sin escritura.
-- ============================================================================
CREATE ROLE rol_auditor NOLOGIN;

GRANT USAGE ON SCHEMA public TO rol_auditor;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO rol_auditor;

-- Privilegios sobre futuros objetos creados por proy3 (solo lectura)
ALTER DEFAULT PRIVILEGES FOR ROLE proy3 IN SCHEMA public
    GRANT SELECT ON TABLES TO rol_auditor;


-- ============================================================================
-- USUARIOS FISICOS (LOGIN) ASIGNADOS A CADA ROL
-- ============================================================================
CREATE ROLE admin_user     LOGIN PASSWORD 'pass_admin'     IN ROLE rol_admin;
CREATE ROLE gerente_user   LOGIN PASSWORD 'pass_gerente'   IN ROLE rol_gerente;
CREATE ROLE vendedor_user  LOGIN PASSWORD 'pass_vendedor'  IN ROLE rol_vendedor;
CREATE ROLE bodeguero_user LOGIN PASSWORD 'pass_bodeguero' IN ROLE rol_bodeguero;
CREATE ROLE auditor_user   LOGIN PASSWORD 'pass_auditor'   IN ROLE rol_auditor;


-- ============================================================================
-- USUARIO PRINCIPAL DE LA APLICACION (proy3)
--   POSTGRES_USER ya lo crea como superusuario, pero ademas le otorgamos
--   explicitamente rol_admin para dejar la intencion documentada y para
--   cubrir el caso en que la aplicacion deje de operar como superusuario.
-- ============================================================================
GRANT rol_admin TO proy3;


-- ============================================================================
-- VERIFICACION (informativo - aparece en los logs de docker)
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE 'Roles creados: rol_admin, rol_gerente, rol_vendedor, rol_bodeguero, rol_auditor';
    RAISE NOTICE 'Usuarios fisicos: admin_user, gerente_user, vendedor_user, bodeguero_user, auditor_user';
END $$;
