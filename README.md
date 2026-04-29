# Proyecto 2 — Sistema de Inventario y Ventas

**Bases de Datos 1 (cc3088) — Universidad del Valle de Guatemala**

> Estado: **completo** — BD + Backend + Frontend + Docker

---

## Tecnologías

| Capa | Tecnología |
|---|---|
| Base de datos | PostgreSQL 15 |
| Backend | Node.js 20 + Express 4 |
| ORM / cliente | `pg` (raw SQL, sin ORM) |
| Frontend | HTML5 + CSS3 + JavaScript vanilla |
| Servidor web | nginx (Alpine) |
| Contenedores | Docker + Docker Compose |

---

## Cómo levantar el proyecto

### Requisitos previos
- Docker Desktop instalado y corriendo
- Git

### Pasos

```bash
# 1. Clonar el repositorio
git clone <url-del-repo>
cd bd1-proyecto-2

# 2. Crear el archivo de variables de entorno
cp .env.example .env

# 3. Levantar todos los servicios
docker compose up --build

# 4. Abrir en el navegador
open http://localhost
```

El primer `up --build` tarda ~2 minutos mientras se descarga PostgreSQL 15 y
se instalan las dependencias de Node. Los siguientes arranques son mucho más
rápidos gracias al caché de Docker.

### Para detener
```bash
docker compose down          # detiene y elimina contenedores
docker compose down -v       # además borra el volumen de PostgreSQL
```

---

## Credenciales

### Base de datos (fijas para la calificación)
| Parámetro | Valor |
|---|---|
| Host | `db` (dentro de Docker) / `localhost:5432` (local) |
| Usuario | `proy2` |
| Contraseña | `secret` |
| Base de datos | `tienda_db` |

### Aplicación web
| Rol | Email | Contraseña |
|---|---|---|
| Administrador | `admin@tienda.gt` | `admin123` |

> El usuario admin se crea automáticamente al arrancar el backend si no existe.

---

## Estructura del proyecto

```
bd1-proyecto-2/
├── docker-compose.yml          ← orquestación de 3 servicios
├── .env.example                ← plantilla de variables de entorno
├── .gitignore
├── README.md
│
├── db/
│   ├── init.sql                ← DDL + diagrama ER + vistas + índices
│   ├── seed.sql                ← 25+ registros por tabla (datos guatemaltecos)
│   └── queries_referencia.sql  ← queries avanzadas documentadas
│
├── backend/
│   ├── Dockerfile
│   ├── package.json
│   ├── server.js               ← Express + sesiones + arranque
│   ├── db.js                   ← Pool de conexión PostgreSQL
│   ├── middleware/
│   │   └── auth.js             ← requireAuth (protección de rutas)
│   └── routes/
│       ├── auth.js             ← POST /login, POST /logout, GET /me
│       ├── productos.js        ← CRUD + subquery stock-bajo
│       ├── categorias.js       ← CRUD
│       ├── proveedores.js      ← CRUD
│       ├── clientes.js         ← CRUD + subquery EXISTS activos
│       ├── empleados.js        ← CRUD
│       ├── ventas.js           ← GET lista + POST con transacción
│       └── reportes.js         ← GROUP BY, CTE, JOIN múltiple, CSV
│
└── frontend/
    ├── Dockerfile
    ├── nginx.conf              ← proxy /api/ → backend:3000
    ├── index.html              ← login
    ├── dashboard.html          ← métricas y accesos rápidos
    ├── productos.html          ← CRUD de inventario
    ├── clientes.html           ← CRUD + clientes activos (subquery)
    ├── ventas.html             ← formulario de venta + últimas ventas
    ├── reportes.html           ← todos los reportes + exportar CSV
    └── css/
        └── styles.css          ← sistema de diseño TiendaGT
```

---

## Funcionalidades implementadas

### Parte I — Diseño de base de datos (40 pts)
- [x] Diagrama ER en ASCII al inicio de `db/init.sql`
- [x] Modelo relacional en README (8 tablas, FKs, constraints)
- [x] Normalización hasta 3FN documentada en README
- [x] DDL completo: `SERIAL`, `FOREIGN KEY`, `NOT NULL`, `CHECK`, tipos correctos
- [x] Seed con 25+ registros por tabla, datos guatemaltecos/centroamericanos
- [x] 6 índices con justificación de uso

### Parte II — SQL avanzado (50 pts)
- [x] **Vista** `vista_inventario` — productos + categoría + proveedor
- [x] **Vista** `vista_ventas_detallada` — reporte completo en una vista
- [x] **JOIN múltiple** — reporte de ventas con 5 tablas
- [x] **Subquery escalar** — productos con stock < promedio (`AVG`)
- [x] **Subquery correlacionado** — clientes activos con `EXISTS`
- [x] **GROUP BY + SUM** — ventas totales por mes con `DATE_TRUNC`
- [x] **GROUP BY + HAVING** — categorías con más de N productos
- [x] **CTE con WITH** — top 10 clientes por gasto total
- [x] **Transacción explícita** — `BEGIN` / `SELECT FOR UPDATE` / `COMMIT` / `ROLLBACK`

### Parte III — CRUD (30 pts)
- [x] CRUD completo de Productos (con vista, búsqueda en cliente)
- [x] CRUD completo de Clientes (con sección de activos subquery)
- [x] CRUD de Categorías, Proveedores y Empleados

### Parte IV — Auth + Funcionalidades avanzadas (20 pts)
- [x] Login/logout con `express-session` y bcrypt
- [x] Middleware `requireAuth` protege todas las mutaciones
- [x] Exportar reporte de ventas a **CSV** (con BOM para Excel)
- [x] Exportar top clientes a CSV (generado en el frontend)
- [x] Error de ROLLBACK visible en la UI con caja roja y mensaje descriptivo

---

## Endpoints de la API

### Auth
| Método | Ruta | Descripción |
|---|---|---|
| POST | `/api/auth/login` | Login con email + password |
| POST | `/api/auth/logout` | Destruir sesión |
| GET | `/api/auth/me` | Datos del usuario actual |

### Productos
| Método | Ruta | Descripción | SQL |
|---|---|---|---|
| GET | `/api/productos` | Lista (vista_inventario) | VIEW |
| GET | `/api/productos/stock-bajo` | Stock < promedio | Subquery |
| GET | `/api/productos/:id` | Detalle | SELECT |
| POST | `/api/productos` | Crear | INSERT |
| PUT | `/api/productos/:id` | Actualizar | UPDATE |
| DELETE | `/api/productos/:id` | Eliminar | DELETE |

### Clientes
| Método | Ruta | Descripción | SQL |
|---|---|---|---|
| GET | `/api/clientes` | Lista | SELECT |
| GET | `/api/clientes/activos` | Con compras completadas | EXISTS |
| POST | `/api/clientes` | Crear | INSERT |
| PUT | `/api/clientes/:id` | Actualizar | UPDATE |
| DELETE | `/api/clientes/:id` | Eliminar | DELETE |

### Ventas
| Método | Ruta | Descripción | SQL |
|---|---|---|---|
| GET | `/api/ventas` | Lista con cliente y empleado | JOIN |
| GET | `/api/ventas/:id` | Detalle + líneas | JOIN |
| POST | `/api/ventas` | Registrar con transacción | BEGIN/COMMIT/ROLLBACK |

### Reportes
| Método | Ruta | Descripción | SQL |
|---|---|---|---|
| GET | `/api/reportes/ventas-por-mes` | Por mes | GROUP BY + SUM |
| GET | `/api/reportes/top-clientes` | Top 10 | CTE WITH |
| GET | `/api/reportes/ventas-detalladas` | Detalle completo | JOIN múltiple |
| GET | `/api/reportes/productos-por-categoria` | Con HAVING | GROUP BY + HAVING |
| GET | `/api/reportes/top-empleados` | Top vendedores | JOIN + GROUP BY |
| GET | `/api/reportes/ventas-detalladas/csv` | Exportar | CSV |

---

## Modelo Relacional

```
categorias(
    id              PK,
    nombre          NOT NULL UNIQUE,
    descripcion
)

proveedores(
    id              PK,
    nombre          NOT NULL,
    contacto,
    telefono,
    email,
    direccion
)

productos(
    id              PK,
    nombre          NOT NULL,
    descripcion,
    precio          NOT NULL  CHECK (precio > 0),
    stock           NOT NULL  CHECK (stock  >= 0),
    categoria_id    NOT NULL  FK→categorias(id),
    proveedor_id    NOT NULL  FK→proveedores(id)
)

clientes(
    id              PK,
    nombre          NOT NULL,
    email           UNIQUE,
    telefono,
    direccion,
    fecha_registro  NOT NULL  DEFAULT NOW()
)

empleados(
    id                  PK,
    nombre              NOT NULL,
    cargo               NOT NULL,
    email               NOT NULL UNIQUE,
    telefono,
    fecha_contratacion  NOT NULL  DEFAULT CURRENT_DATE
)

ventas(
    id              PK,
    cliente_id      NOT NULL  FK→clientes(id),
    empleado_id     NOT NULL  FK→empleados(id),
    fecha_venta     NOT NULL  DEFAULT NOW(),
    total           NOT NULL  CHECK (total >= 0),
    estado          NOT NULL  CHECK (estado IN ('pendiente','completada','anulada'))
)

detalle_venta(
    id               PK,
    venta_id         NOT NULL  FK→ventas(id)     ON DELETE CASCADE,
    producto_id      NOT NULL  FK→productos(id),
    cantidad         NOT NULL  CHECK (cantidad > 0),
    precio_unitario  NOT NULL  CHECK (precio_unitario > 0),
    subtotal         NOT NULL  CHECK (subtotal >= 0)
)

usuarios(
    id              PK,
    email           NOT NULL UNIQUE,
    password_hash   NOT NULL,
    empleado_id     UNIQUE FK→empleados(id) ON DELETE SET NULL,
    rol             NOT NULL  CHECK (rol IN ('admin','supervisor','vendedor','cajero'))
)
```

---

## Normalización

Se cumple hasta **Tercera Forma Normal (3FN)** en todas las tablas.
Ver sección completa en el README original o en `db/init.sql` (comentarios del diagrama ER).

### Resumen por tabla

| Tabla | 1FN | 2FN | 3FN | Nota |
|---|---|---|---|---|
| categorias | ✓ | ✓ | ✓ | PK simple, no hay transitivas |
| proveedores | ✓ | ✓ | ✓ | PK simple, atributos independientes |
| productos | ✓ | ✓ | ✓ | FK no almacena datos derivados |
| clientes | ✓ | ✓ | ✓ | PK simple, email UNIQUE como clave candidata |
| empleados | ✓ | ✓ | ✓ | cargo es string estable, no hay transitivas |
| ventas | ✓ | ✓ | ✓* | `total` es desnormalización controlada documentada |
| detalle_venta | ✓ | ✓ | ✓* | `precio_unitario` y `subtotal` son históricos intencionales |
| usuarios | ✓ | ✓ | ✓ | rol controlado por CHECK, no hay transitivas |

> (*) Las desnormalizaciones en `ventas.total` y `detalle_venta.subtotal`/`precio_unitario` son intencionales y documentadas: mejoran el rendimiento y preservan la historia de precios. Se recalculan dentro de la misma transacción que inserta las líneas.

---

## Índices

| Índice | Columna | Justificación |
|---|---|---|
| `idx_productos_nombre` | `productos(nombre)` | Barra de búsqueda del inventario |
| `idx_productos_categoria` | `productos(categoria_id)` | Filtros por categoría |
| `idx_ventas_fecha` | `ventas(fecha_venta)` | Reportes por rango de fechas |
| `idx_detalle_venta_venta_id` | `detalle_venta(venta_id)` | JOIN y CASCADE DELETE |
| `idx_detalle_venta_producto_id` | `detalle_venta(producto_id)` | Reportes de top productos |
| `idx_usuarios_email` | `usuarios(email)` | Login (resolución por email) |
