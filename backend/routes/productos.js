const express = require('express');
const { Op } = require('sequelize');
const pool   = require('../db');
const { sequelize, Producto, Categoria, Proveedor } = require('../models');
const { requireAuth } = require('../middleware/auth');
const router = express.Router();

// -----------------------------------------------------------------------------
// GET /api/productos  — ORM con filtros (Paso 3 del Proyecto 3 Parte 1)
// -----------------------------------------------------------------------------
router.get('/', async (req, res) => {
  try {
    const { q, categoria_id, proveedor_id, precio_min, precio_max, stock_max } = req.query;
    const where = {};

    if (q)            where.nombre       = { [Op.iLike]: `%${q}%` };
    if (categoria_id) where.categoria_id = Number(categoria_id);
    if (proveedor_id) where.proveedor_id = Number(proveedor_id);
    if (stock_max)    where.stock        = { [Op.lte]: Number(stock_max) };

    if (precio_min || precio_max) {
      where.precio = {};
      if (precio_min) where.precio[Op.gte] = Number(precio_min);
      if (precio_max) where.precio[Op.lte] = Number(precio_max);
    }

    const productos = await Producto.findAll({
      where,
      include: [
        { model: Categoria, attributes: ['id', 'nombre'] },
        { model: Proveedor, attributes: ['id', 'nombre', 'telefono'] },
      ],
      order: [['nombre', 'ASC']],
    });

    const data = productos.map((p) => ({
      id:                 p.id,
      producto:           p.nombre,
      nombre:             p.nombre,
      descripcion:        p.descripcion,
      precio:             p.precio,
      stock:              p.stock,
      categoria_id:       p.categoria_id,
      categoria:          p.categoria ? p.categoria.nombre : null,
      proveedor_id:       p.proveedor_id,
      proveedor:          p.proveedor ? p.proveedor.nombre : null,
      proveedor_telefono: p.proveedor ? p.proveedor.telefono : null,
    }));

    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/productos/stock-bajo  — subquery: stock < promedio (SQL crudo)
router.get('/stock-bajo', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        p.id, p.nombre, p.stock,
        ROUND((SELECT AVG(stock) FROM productos), 2) AS stock_promedio,
        c.nombre AS categoria
      FROM productos p
      JOIN categorias c ON c.id = p.categoria_id
      WHERE p.stock < (SELECT AVG(stock) FROM productos)
      ORDER BY p.stock ASC
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/productos/:id  — ORM
router.get('/:id', async (req, res) => {
  try {
    const producto = await Producto.findByPk(req.params.id, {
      include: [
        { model: Categoria, attributes: ['id', 'nombre'] },
        { model: Proveedor, attributes: ['id', 'nombre', 'telefono'] },
      ],
    });
    if (!producto) return res.status(404).json({ error: 'Producto no encontrado.' });

    res.json({
      id:                 producto.id,
      producto:           producto.nombre,
      nombre:             producto.nombre,
      descripcion:        producto.descripcion,
      precio:             producto.precio,
      stock:              producto.stock,
      categoria_id:       producto.categoria_id,
      categoria:          producto.categoria ? producto.categoria.nombre : null,
      proveedor_id:       producto.proveedor_id,
      proveedor:          producto.proveedor ? producto.proveedor.nombre : null,
      proveedor_telefono: producto.proveedor ? producto.proveedor.telefono : null,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// -----------------------------------------------------------------------------
// POST /api/productos  (alias: /api/productos/nuevo)
//   Invoca sp_crear_producto() — valida precio>0, stock>=0, FKs existentes.
// -----------------------------------------------------------------------------
async function crearProductoHandler(req, res) {
  const { nombre, descripcion, precio, stock, categoria_id, proveedor_id } = req.body;

  const t = await sequelize.transaction();
  try {
    const result = await sequelize.query(
      `CALL sp_crear_producto(:nombre, :descripcion, :precio, :stock, :categoria_id, :proveedor_id, NULL)`,
      {
        replacements: {
          nombre:        nombre || null,
          descripcion:   descripcion || null,
          precio:        precio,
          stock:         stock,
          categoria_id:  categoria_id,
          proveedor_id:  proveedor_id,
        },
        transaction: t,
      }
    );

    const productoId = (result && result[0] && result[0][0]) ? result[0][0].p_producto_id : null;
    await t.commit();
    return res.status(201).json({ success: true, id: productoId });
  } catch (error) {
    await t.rollback();
    const msg = error.original ? error.original.message : error.message;
    return res.status(400).json({ error: msg });
  }
}

router.post('/',      requireAuth, crearProductoHandler);
router.post('/nuevo', requireAuth, crearProductoHandler);

// -----------------------------------------------------------------------------
// POST /api/productos/stock  — invoca sp_actualizar_stock
//   Body: { producto_id, cantidad, operacion: 'ENTRADA' | 'SALIDA' }
// -----------------------------------------------------------------------------
router.post('/stock', requireAuth, async (req, res) => {
  const { producto_id, cantidad, operacion } = req.body;

  const t = await sequelize.transaction();
  try {
    const result = await sequelize.query(
      `CALL sp_actualizar_stock(:producto_id, :cantidad, :operacion, NULL)`,
      {
        replacements: { producto_id, cantidad, operacion },
        transaction: t,
      }
    );

    const stockNuevo = (result && result[0] && result[0][0]) ? result[0][0].p_stock_nuevo : null;
    await t.commit();
    return res.json({ success: true, producto_id, operacion, stock_nuevo: stockNuevo });
  } catch (error) {
    await t.rollback();
    const msg = error.original ? error.original.message : error.message;
    return res.status(400).json({ error: msg });
  }
});

// PUT /api/productos/:id  — ORM: editar producto
router.put('/:id', requireAuth, async (req, res) => {
  const { nombre, descripcion, precio, stock, categoria_id, proveedor_id } = req.body;
  try {
    const producto = await Producto.findByPk(req.params.id);
    if (!producto) return res.status(404).json({ error: 'Producto no encontrado.' });

    await producto.update({
      nombre,
      descripcion: descripcion || null,
      precio,
      stock,
      categoria_id,
      proveedor_id,
    });
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE /api/productos/:id  — ORM
router.delete('/:id', requireAuth, async (req, res) => {
  try {
    const eliminados = await Producto.destroy({ where: { id: req.params.id } });
    if (eliminados === 0) return res.status(404).json({ error: 'Producto no encontrado.' });
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
