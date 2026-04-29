# Proyecto 2 — Sistema de Inventario y Ventas

**Bases de Datos 1 — Universidad del Valle de Guatemala**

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

# 4. Abrir en el navegador en http://localhost
```

### Para detener
```bash
docker compose down
```

---

## Credenciales

### Base de datos
| Parámetro | Valor |
|---|---|
| Usuario | `proy2` |
| Contraseña | `secret` |
| Base de datos | `tienda_db` |

### Aplicación web
| Rol | Email | Contraseña |
|---|---|---|
| Administrador | `admin@tienda.gt` | `admin123` |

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
    stock           NOT NULL  CHECK (stock >= 0),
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
    venta_id         NOT NULL  FK→ventas(id)  ON DELETE CASCADE,
    producto_id      NOT NULL  FK→productos(id),
    cantidad         NOT NULL  CHECK (cantidad > 0),
    precio_unitario  NOT NULL  CHECK (precio_unitario > 0),
    subtotal         NOT NULL  CHECK (subtotal >= 0)
)

usuarios(
    id              PK,
    email           NOT NULL UNIQUE,
    password_hash   NOT NULL,
    empleado_id     UNIQUE  FK→empleados(id)  ON DELETE SET NULL,
    rol             NOT NULL  CHECK (rol IN ('admin','supervisor','vendedor','cajero'))
)
```

---

## Normalización

### Tabla: categorias
- **DF:** `id → nombre, descripcion`
- **1FN:** todos los atributos son atómicos.
- **2FN:** la PK es simple (`id`), por lo que no puede haber dependencias parciales. 
- **3FN:** `descripcion` depende únicamente de `id`.

### Tabla: proveedores
- **DF:** `id → nombre, contacto, telefono, email, direccion`
- **1FN:** cada atributo es atómico.
- **2FN:** PK simple, se cumple trivialmente. 
- **3FN:** ningún atributo no-clave determina a otro. `contacto`, `telefono`, `email` y `direccion` son datos independientes del proveedor. 

### Tabla: productos
- **DF:** `id → nombre, descripcion, precio, stock, categoria_id, proveedor_id`
- **1FN:** todos los atributos son atómicos, ya que un producto pertenece a una sola categoría y un solo proveedor. 
- **2FN:** PK simple (`id`), se cumple trivialmente. 
- **3FN:** `categoria_id` y `proveedor_id` son claves foráneas, por lo que no se almacenan atributos de la categoría ni del proveedor en esta tabla.

### Tabla: clientes
- **DF:** `id → nombre, email, telefono, direccion, fecha_registro`, `email → id` (clave candidata alterna)
- **1FN:** todos los atributos son atómicos. 
- **2FN:** PK simple, se cumple trivialmente. 
- **3FN:** ningún atributo no-clave depende de otro atributo no-clave. 

### Tabla: empleados
- **DF:** `id → nombre, cargo, email, telefono, fecha_contratacion`, `email → id` (clave candidata)
- **1FN:** todos los atributos son atómicos. 
- **2FN:** PK simple, se cumple trivialmente. 
- **3FN:** `cargo` es un descriptor directo del empleado, no hay atributos propios del cargo almacenados aquí que generen dependencia transitiva. 

### Tabla: ventas
- **DF:** `id → cliente_id, empleado_id, fecha_venta, total, estado`
- **1FN:** todos los atributos son atómicos, los productos vendidos están en `detalle_venta`, no en listas dentro de esta tabla. 
- **2FN:** PK simple, se cumple trivialmente. 
- **3FN:** `cliente_id` y `empleado_id` son FKs, no almacenan datos del cliente ni del empleado.

### Tabla: detalle_venta
- **DF:** `id → venta_id, producto_id, cantidad, precio_unitario, subtotal`
- **1FN:** todos los atributos son atómicos, ya que cada fila representa una línea de venta. 
- **2FN:** PK simple (`id`).
- **3FN:** `precio_unitario` se copia desde `productos.precio` al momento de la venta y pasa a ser un dato histórico propio de la línea (el precio del producto puede cambiar luego sin alterar ventas pasadas), por lo que no representa una dependencia transitiva. `subtotal = cantidad × precio_unitario` es igualmente un dato histórico calculado dentro de la misma transacción. 

### Tabla: usuarios
- **DF:** `id → email, password_hash, empleado_id, rol`, `email → id`, `empleado_id → id` (UNIQUE, relación 1:1 con empleados)
- **1FN:** todos los atributos son atómicos. 
- **2FN:** PK simple, se cumple trivialmente. 
- **3FN:** `rol` es un valor controlado por CHECK, no hay atributos propios del rol almacenados aquí. `password_hash` depende únicamente de `id`. 

