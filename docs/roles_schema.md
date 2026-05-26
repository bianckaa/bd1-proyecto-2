# Esquema de Roles y Permisos — Proyecto 3

**Bases de Datos 1 (cc3088) — Universidad del Valle de Guatemala**

Este documento describe los 5 roles definidos a nivel del DBMS (PostgreSQL) y los permisos granulares asignados a cada uno. La definicion canonica vive en [`db/roles_and_permissions.sql`](../db/roles_and_permissions.sql).

---

## 1. Resumen de roles

| Rol DBMS         | Usuario de prueba (DB) | Usuario aplicacion | Password app  | Proposito                           |
| ---------------- | ---------------------- | ------------------ | ------------- | ----------------------------------- |
| `rol_admin`      | `admin_user`           | `admin`            | `Admin123!`   | Administracion total del sistema    |
| `rol_gerente`    | `gerente_user`         | `gerente`          | `Gerente123!` | Operacion completa sin DELETE       |
| `rol_vendedor`   | `vendedor_user`        | `vendedor`         | `Vend123!`    | Punto de venta y consulta inventario|
| `rol_bodeguero`  | `bodeguero_user`       | `bodeguero`        | `Bod123!`     | Gestion de inventario sin ventas    |
| `rol_auditor`    | `auditor_user`         | `auditor`          | `Audit123!`   | Reportes — solo lectura             |

Contrasenas a nivel DBMS: `pass_admin`, `pass_gerente`, `pass_vendedor`, `pass_bodeguero`, `pass_auditor`.

---

## 2. Matriz de permisos (DBMS — `GRANT`)

| Tabla / Vista              | `rol_admin` | `rol_gerente`   | `rol_vendedor`       | `rol_bodeguero` | `rol_auditor` |
| -------------------------- | ----------- | --------------- | -------------------- | --------------- | ------------- |
| `productos`                | ALL         | S / I / U       | S / U(stock)         | S / U           | S             |
| `categorias`               | ALL         | S / I / U       | S                    | S               | S             |
| `proveedores`              | ALL         | S / I / U       | —                    | S               | S             |
| `clientes`                 | ALL         | S / I / U       | S                    | —               | S             |
| `empleados`                | ALL         | S / I / U       | —                    | —               | S             |
| `ventas`                   | ALL         | S / I / U       | S / I                | —               | S             |
| `detalle_venta`            | ALL         | S / I / U       | S / I                | —               | S             |
| `usuarios`                 | ALL         | S               | —                    | —               | S             |
| `vista_inventario`         | ALL         | S               | S                    | S               | S             |
| `vista_ventas_detallada`   | ALL         | S               | —                    | —               | S             |
| Operaciones DDL (DROP/ALTER/TRUNCATE) | Si | No   | No                   | No              | No            |

Leyenda: `S` = SELECT, `I` = INSERT, `U` = UPDATE, `U(col)` = UPDATE column-level, `ALL` = ALL PRIVILEGES.

`rol_vendedor` tiene `UPDATE` restringido a **una sola columna** (`productos.stock`) mediante `GRANT UPDATE (stock) ON productos`. Cualquier intento de actualizar otra columna sera rechazado por PostgreSQL con error 42501.

---

## 3. Matriz de permisos (aplicacion — middleware `requireRole`)

El middleware del backend ([`backend/middleware/auth.js`](../backend/middleware/auth.js)) aplica una segunda capa de control basada en la sesion. La matriz que sigue corresponde a las rutas HTTP, no al DBMS.

| Ruta              | `rol_admin` | `rol_gerente` | `rol_vendedor` | `rol_bodeguero` | `rol_auditor` |
| ----------------- | ----------- | ------------- | -------------- | --------------- | ------------- |
| `/dashboard`      | Si          | Si            | Si             | Si              | Si            |
| `/productos/*`    | Si          | Si            | Si             | Si              | No            |
| `/categorias/*`   | Si          | Si            | No             | Si              | No            |
| `/proveedores/*`  | Si          | Si            | No             | Si              | No            |
| `/clientes/*`     | Si          | Si            | Si             | No              | No            |
| `/empleados/*`    | Si          | Si            | No             | No              | No            |
| `/ventas/*`       | Si          | Si            | Si             | No              | No            |
| `/reportes/*`     | Si          | Si            | No             | No              | Si            |
| `/usuarios/*`     | Si          | No            | No             | No              | No            |
| `/stock/*`        | Si          | No            | No             | Si              | No            |

Si una sesion intenta acceder a una ruta no permitida, el backend responde **HTTP 403** y el frontend muestra la pagina `/acceso-denegado.html`.

---

## 4. Como probar los usuarios

### Login en la aplicacion web (puerto 80)
```text
Usuario: admin       Password: Admin123!
Usuario: gerente     Password: Gerente123!
Usuario: vendedor    Password: Vend123!
Usuario: bodeguero   Password: Bod123!
Usuario: auditor     Password: Audit123!
```

### Conexion directa al DBMS (puerto 5432)
```bash
docker exec -it tienda_db psql -U gerente_user -d tienda_db
# password: pass_gerente

# Probar permisos:
SELECT * FROM productos LIMIT 3;                   -- OK
DELETE FROM productos WHERE id = 1;                -- ERROR: permission denied
UPDATE productos SET stock = 100 WHERE id = 1;     -- OK
DROP TABLE clientes;                               -- ERROR: must be owner
```

---

## 5. Notas de diseno

- **Doble capa de seguridad**: la aplicacion conecta a la DB con `proy3` (superusuario), pero ademas valida el rol del usuario logueado en cada request. Esto permite mantener un solo pool de conexiones a la vez que se enforza el control de acceso.
- **Roles DBMS estan disponibles** para casos avanzados: scripts de mantenimiento, exportes manuales o dashboards externos que se conecten con un usuario fisico distinto al de la aplicacion.
- **`proy3` recibe `rol_admin`** explicitamente, aunque como `POSTGRES_USER` ya es superusuario; esta linea documenta la intencion y cubre escenarios donde se rebaje el privilegio en produccion.
