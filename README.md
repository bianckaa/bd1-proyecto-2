# Proyecto 3 — Sistema de Inventario y Ventas (con seguridad, ORM y SPs)

**Bases de Datos 1 (cc3088) — Universidad del Valle de Guatemala**

Continuación del Proyecto 2. Agrega: ORM (Sequelize), 5 roles a nivel DBMS con permisos granulares, autenticación con sesión y control por rol, y 5 stored procedures invocados desde el backend con transacciones explícitas y manejo de excepciones.

---

## 1. Stack

| Capa       | Tecnología                                        |
|------------|--------------------------------------------------|
| DBMS       | PostgreSQL 15 (alpine)                           |
| Backend    | Node.js 20 + Express 4 + **Sequelize 6** + `pg`  |
| Auth       | `express-session` + `bcrypt`                     |
| Frontend   | HTML + CSS + JS estático servido por nginx       |
| Orquestación | Docker Compose                                 |

---

## 2. Cómo levantar el proyecto desde cero

```bash
# 1. Clonar y posicionarse en la rama del Proyecto 3
git clone <url-del-repo>
cd bd1-proyecto-2
git checkout proyecto-3

# 2. Crear el archivo de variables de entorno
cp .env.example .env

# 3. Levantar todos los servicios (primer build ~3 min)
docker compose up --build

# 4. Abrir en el navegador
#    Frontend:  http://localhost
#    Backend:   http://localhost:3000/api/health
```

Para reiniciar **desde cero** (borrar el volumen y volver a ejecutar todos los `*.sql`):

```bash
docker compose down -v
docker compose up --build
```

Los 5 scripts SQL se ejecutan automáticamente al inicializar el volumen, en este orden:
```
01_init.sql                   -- schema (tablas, vistas, índices)
02_seed.sql                   -- datos de prueba (categorias, productos, ventas, etc.)
03_roles_and_permissions.sql  -- 5 roles + 5 usuarios físicos del DBMS
04_seed_users.sql             -- 5 usuarios de la aplicación (bcrypt)
05_stored_procedures.sql      -- tabla log_stock + 5 stored procedures
```

---

## 3. Usuarios de prueba

### Login en la aplicación (http://localhost)

| Usuario     | Password     | Rol             | Qué puede ver                                                                |
|-------------|--------------|-----------------|------------------------------------------------------------------------------|
| `admin`     | `Admin123!`  | `rol_admin`     | Todo: 8 secciones del menú                                                   |
| `gerente`   | `Gerente123!`| `rol_gerente`   | Operativo sin Stock ni Usuarios                                              |
| `vendedor`  | `Vend123!`   | `rol_vendedor`  | Dashboard, Inventario, Ventas, Clientes                                      |
| `bodeguero` | `Bod123!`    | `rol_bodeguero` | Dashboard, Inventario, Stock                                                 |
| `auditor`   | `Audit123!`  | `rol_auditor`   | Dashboard, Reportes (solo lectura)                                           |

### Conexión directa al DBMS (puerto 5432)

| Usuario        | Password         | Rol asignado    |
|----------------|------------------|-----------------|
| `proy3`        | `secret`         | superusuario + `rol_admin` (usa el backend) |
| `admin_user`   | `pass_admin`     | `rol_admin`     |
| `gerente_user` | `pass_gerente`   | `rol_gerente`   |
| `vendedor_user`| `pass_vendedor`  | `rol_vendedor`  |
| `bodeguero_user`| `pass_bodeguero`| `rol_bodeguero` |
| `auditor_user` | `pass_auditor`   | `rol_auditor`   |

Ejemplo:
```bash
docker exec -it -e PGPASSWORD=pass_vendedor tienda_db psql -U vendedor_user -d tienda_db
```

---

## 4. Roles y permisos (DBMS)

Definición canónica: [`db/roles_and_permissions.sql`](db/roles_and_permissions.sql). Documentación completa: [`docs/roles_schema.md`](docs/roles_schema.md).

| Rol             | Productos     | Categorías | Proveedores | Clientes | Empleados | Ventas / Detalle | Usuarios | log_stock |
|-----------------|---------------|------------|-------------|----------|-----------|------------------|----------|-----------|
| `rol_admin`     | ALL           | ALL        | ALL         | ALL      | ALL       | ALL              | ALL      | ALL       |
| `rol_gerente`   | S / I / U     | S / I / U  | S / I / U   | S/I/U    | S / I / U | S / I / U        | S        | S / I     |
| `rol_vendedor`  | S, U(`stock`) | S          | —           | S        | —         | S / I            | —        | —         |
| `rol_bodeguero` | S / U         | S          | S           | —        | —         | —                | —        | S / I     |
| `rol_auditor`   | S             | S          | S           | S        | S         | S                | S        | S         |

Doble capa: la app conecta como `proy3` (superusuario) pero el middleware del backend valida el rol del usuario logueado contra una matriz idéntica antes de despachar cada request (`loginRequired([roles])` en [`backend/middleware/auth.js`](backend/middleware/auth.js)).

---

## 5. Stored procedures

Archivo: [`db/stored_procedures.sql`](db/stored_procedures.sql).

| # | Nombre                          | Tipo       | Parámetro OUT     | Transacción explícita | Manejo de excepciones | Invocado desde                        |
|---|---------------------------------|------------|-------------------|-----------------------|-----------------------|----------------------------------------|
| 1 | `sp_registrar_venta`            | PROCEDURE  | `p_venta_id`      | **Sí — COMMIT/ROLLBACK explícitos dentro del SP** (bloque anidado) | Sí, EXCEPTION + `RAISE` | `POST /api/ventas`, `POST /api/ventas/nueva` |
| 2 | `sp_actualizar_stock`           | PROCEDURE  | `p_stock_nuevo`   | Sí                    | Sí                    | `POST /api/stock/movimiento`, `POST /api/productos/stock` |
| 3 | `sp_reporte_ventas_periodo`     | FUNCTION   | (RETURNS TABLE)   | N/A (solo lectura)    | N/A                   | `GET /api/reportes/ventas?desde=&hasta=` |
| 4 | `sp_crear_producto`             | PROCEDURE  | `p_producto_id`   | Sí                    | Sí                    | `POST /api/productos`, `POST /api/productos/nuevo` |
| 5 | `sp_dashboard_resumen`          | FUNCTION   | (RETURNS TABLE)   | N/A                   | N/A                   | `GET /api/dashboard/resumen` (dashboard.html) |

Detalle de cada SP:

- **`sp_registrar_venta(cliente, empleado, items JSONB, INOUT venta_id)`**
  Recibe los items como JSONB, hace lock pesimista por producto (`FOR UPDATE`), valida stock, inserta cabecera + detalles, descuenta inventario y actualiza el total. Si cualquier paso falla, `RAISE EXCEPTION` revierte todo el bloque y Sequelize ejecuta `ROLLBACK` en la transacción externa.
- **`sp_actualizar_stock(producto, cantidad, operacion, INOUT stock_nuevo)`**
  Valida `operacion ∈ {ENTRADA, SALIDA}` y stock suficiente para SALIDA. Actualiza el stock y registra el movimiento en `log_stock`.
- **`sp_reporte_ventas_periodo(desde, hasta)`** → tabla `(empleado, total_ventas, monto_total, producto_mas_vendido)` filtrada por rango de fechas, con subquery correlacionada para el producto top de cada empleado.
- **`sp_crear_producto(nombre, descripcion, precio, stock, categoria_id, proveedor_id, INOUT producto_id)`**
  Valida `precio > 0`, `stock >= 0`, FKs existentes. Lanza excepción descriptiva en cada caso.
- **`sp_dashboard_resumen()`** → fila única `(total_productos, productos_bajo_stock, ventas_hoy, ingresos_hoy, clientes_activos)`.

Tabla auxiliar: `log_stock(id, producto_id, operacion, cantidad, fecha, stock_resultante)` con CHECK constraints y FK a `productos`.

---

## 6. Decisiones técnicas

### ORM elegido: **Sequelize 6**
- El proyecto ya era Node.js + Express + PostgreSQL, así que Sequelize era el ORM nativo del ecosistema (a diferencia de TypeORM o Prisma, no requería cambios de tooling ni migraciones a TypeScript).
- Soporta transacciones explícitas con `sequelize.transaction()`, locks pesimistas (`lock: t.LOCK.UPDATE`) y raw queries con `sequelize.query()` — los tres se usan en este proyecto.
- Permite mezclar ORM (operaciones CRUD limpias) con SQL crudo (subqueries complejas como `stock-bajo` y reportes con CTE/GROUP BY) sin fricción. Las 7 rutas refactorizadas con ORM coexisten con las 5 rutas que siguen usando `pg.Pool` directamente para SQL avanzado.

### Patrón de invocación de SPs y transacciones
- **`sp_registrar_venta`** gestiona su **propia transacción**: tiene `COMMIT` y `ROLLBACK` literales dentro del cuerpo del procedure. Para evitar la restricción de PostgreSQL *"COMMIT/ROLLBACK no pueden ejecutarse dentro de un bloque con cláusula EXCEPTION"*, se usa un **bloque anidado**: el bloque interno (con `EXCEPTION`) ejecuta la lógica y captura el error en una variable; el bloque externo (sin `EXCEPTION`) hace `ROLLBACK` si hubo error o `COMMIT` si todo salió bien. El backend lo invoca **sin** `sequelize.transaction()`, porque el SP es el dueño de la transacción.
- **`sp_actualizar_stock`** y **`sp_crear_producto`** usan `EXCEPTION WHEN OTHERS THEN RAISE`; el backend los envuelve en `sequelize.transaction()` y ejecuta el `ROLLBACK` desde Node. Patrón válido y más simple cuando el SP no necesita controlar su propia transacción.

### Sesión persistida en memoria
`express-session` con `MemoryStore` por defecto. Suficiente para el alcance académico; en producción se usaría `connect-pg-simple` para persistir sesiones en PostgreSQL.

### UI sin template engine
El frontend es HTML estático servido por nginx; el gating de menú por rol se hace en cliente con [`frontend/js/auth.js`](frontend/js/auth.js), que consume `/api/auth/me` y oculta los `<a>` del sidebar que tengan un `data-permiso` no autorizado para el rol activo. La protección real (autoritativa) está en el middleware del backend, que retorna `401`/`403`.

---

## 7. Estructura del repositorio

```
bd1-proyecto-2/
├── backend/
│   ├── models/index.js          ← Modelos Sequelize y asociaciones
│   ├── routes/                  ← auth, productos, ventas, stock, usuarios, ...
│   ├── middleware/auth.js       ← requireAuth + loginRequired([roles])
│   ├── sequelize.js             ← Config del ORM
│   ├── db.js                    ← Pool pg crudo (para SQL avanzado)
│   ├── server.js
│   └── package.json
├── db/
│   ├── init.sql                 ← schema + vistas + índices
│   ├── seed.sql                 ← datos demo
│   ├── roles_and_permissions.sql← 5 roles DBMS + 5 usuarios físicos
│   ├── seed_users.sql           ← 5 usuarios de la app (bcrypt)
│   └── stored_procedures.sql    ← tabla log_stock + 5 SPs
├── docs/
│   └── roles_schema.md          ← Matrices de permisos
├── frontend/
│   ├── *.html                   ← dashboard, productos, ventas, stock, usuarios, ...
│   ├── js/auth.js               ← Auth.bootstrap() para cada página
│   ├── acceso-denegado.html
│   ├── css/styles.css
│   └── nginx.conf
├── docker-compose.yml
├── .env.example
└── README.md
```

---

## 8. Endpoints HTTP relevantes

| Método | Ruta                             | Roles permitidos                                | Implementación |
|--------|----------------------------------|--------------------------------------------------|----------------|
| POST   | `/api/auth/login`                | público                                          | bcrypt + sesión |
| GET    | `/api/auth/me`                   | autenticado                                      | sesión |
| POST   | `/api/auth/logout`               | autenticado                                      | destruir sesión |
| GET    | `/api/dashboard/resumen`         | autenticado                                      | **SP 5** |
| GET    | `/api/productos`                 | admin, gerente, vendedor, bodeguero              | ORM (Sequelize) |
| POST   | `/api/productos`                 | admin, gerente, vendedor, bodeguero              | **SP 4** |
| POST   | `/api/productos/stock`           | admin, gerente, vendedor, bodeguero              | **SP 2** |
| POST   | `/api/stock/movimiento`          | admin, bodeguero                                 | **SP 2** |
| GET    | `/api/stock/log`                 | admin, bodeguero                                 | SQL crudo (`log_stock`) |
| GET    | `/api/ventas`                    | admin, gerente, vendedor                         | ORM |
| POST   | `/api/ventas`                    | admin, gerente, vendedor                         | **SP 1** |
| GET    | `/api/reportes/ventas`           | admin, gerente, auditor                          | **SP 3** |
| GET    | `/api/usuarios`                  | admin                                            | ORM |

---

## 9. Modelo relacional

(Sin cambios desde el Proyecto 2, salvo agregados a `usuarios` y nueva tabla `log_stock`.)

- `usuarios`: ahora con `username UNIQUE`, `nombre_completo`, y CHECK `rol IN ('rol_admin','rol_gerente','rol_vendedor','rol_bodeguero','rol_auditor')`.
- `log_stock`: tabla de auditoría que registra cada invocación de `sp_actualizar_stock`.

Diagrama ER completo en el encabezado de [`db/init.sql`](db/init.sql).
