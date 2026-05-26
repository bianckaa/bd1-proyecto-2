const sequelize = require('../sequelize');
const { DataTypes } = require('sequelize');

const Categoria = sequelize.define('categorias', {
  id:          { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  nombre:      { type: DataTypes.STRING(80),  allowNull: false, unique: true },
  descripcion: { type: DataTypes.STRING(255) },
});

const Proveedor = sequelize.define('proveedores', {
  id:        { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  nombre:    { type: DataTypes.STRING(120), allowNull: false },
  contacto:  { type: DataTypes.STRING(120) },
  telefono:  { type: DataTypes.STRING(25) },
  email:     { type: DataTypes.STRING(120) },
  direccion: { type: DataTypes.STRING(255) },
});

const Producto = sequelize.define('productos', {
  id:           { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  nombre:       { type: DataTypes.STRING(150), allowNull: false },
  descripcion:  { type: DataTypes.STRING(500) },
  precio:       { type: DataTypes.DECIMAL(10, 2), allowNull: false },
  stock:        { type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 },
  categoria_id: { type: DataTypes.INTEGER, allowNull: false },
  proveedor_id: { type: DataTypes.INTEGER, allowNull: false },
});

const Cliente = sequelize.define('clientes', {
  id:             { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  nombre:         { type: DataTypes.STRING(120), allowNull: false },
  email:          { type: DataTypes.STRING(120), unique: true },
  telefono:       { type: DataTypes.STRING(25) },
  direccion:      { type: DataTypes.STRING(255) },
  fecha_registro: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
});

const Empleado = sequelize.define('empleados', {
  id:                 { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  nombre:             { type: DataTypes.STRING(120), allowNull: false },
  cargo:              { type: DataTypes.STRING(60),  allowNull: false },
  email:              { type: DataTypes.STRING(120), allowNull: false, unique: true },
  telefono:           { type: DataTypes.STRING(25) },
  fecha_contratacion: { type: DataTypes.DATEONLY, allowNull: false, defaultValue: DataTypes.NOW },
});

const Venta = sequelize.define('ventas', {
  id:          { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  cliente_id:  { type: DataTypes.INTEGER, allowNull: false },
  empleado_id: { type: DataTypes.INTEGER, allowNull: false },
  fecha_venta: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
  total:       { type: DataTypes.DECIMAL(12, 2), allowNull: false, defaultValue: 0 },
  estado:      { type: DataTypes.STRING(20), allowNull: false, defaultValue: 'completada' },
});

const DetalleVenta = sequelize.define('detalle_venta', {
  id:              { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  venta_id:        { type: DataTypes.INTEGER, allowNull: false },
  producto_id:     { type: DataTypes.INTEGER, allowNull: false },
  cantidad:        { type: DataTypes.INTEGER, allowNull: false },
  precio_unitario: { type: DataTypes.DECIMAL(10, 2), allowNull: false },
  subtotal:        { type: DataTypes.DECIMAL(12, 2), allowNull: false },
});

const Usuario = sequelize.define('usuarios', {
  id:              { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
  username:        { type: DataTypes.STRING(60),  allowNull: false, unique: true },
  email:           { type: DataTypes.STRING(120), allowNull: false, unique: true },
  password_hash:   { type: DataTypes.STRING(255), allowNull: false },
  nombre_completo: { type: DataTypes.STRING(150) },
  empleado_id:     { type: DataTypes.INTEGER, unique: true },
  rol:             { type: DataTypes.STRING(30), allowNull: false, defaultValue: 'rol_vendedor' },
});

// Asociaciones
Categoria.hasMany(Producto,   { foreignKey: 'categoria_id' });
Producto.belongsTo(Categoria, { foreignKey: 'categoria_id' });

Proveedor.hasMany(Producto,   { foreignKey: 'proveedor_id' });
Producto.belongsTo(Proveedor, { foreignKey: 'proveedor_id' });

Cliente.hasMany(Venta,    { foreignKey: 'cliente_id' });
Venta.belongsTo(Cliente,  { foreignKey: 'cliente_id' });

Empleado.hasMany(Venta,   { foreignKey: 'empleado_id' });
Venta.belongsTo(Empleado, { foreignKey: 'empleado_id' });

Venta.hasMany(DetalleVenta,    { foreignKey: 'venta_id', onDelete: 'CASCADE' });
DetalleVenta.belongsTo(Venta,  { foreignKey: 'venta_id' });

Producto.hasMany(DetalleVenta,    { foreignKey: 'producto_id' });
DetalleVenta.belongsTo(Producto,  { foreignKey: 'producto_id' });

Empleado.hasOne(Usuario,   { foreignKey: 'empleado_id' });
Usuario.belongsTo(Empleado, { foreignKey: 'empleado_id' });

module.exports = {
  sequelize,
  Categoria,
  Proveedor,
  Producto,
  Cliente,
  Empleado,
  Venta,
  DetalleVenta,
  Usuario,
};
