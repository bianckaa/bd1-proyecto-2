const express = require('express');
const { sequelize, Producto, Categoria } = require('../models');
const router = express.Router();

// GET /api/stock — lista productos con stock
router.get('/', async (_req, res) => {
  try {
    const productos = await Producto.findAll({
      attributes: ['id', 'nombre', 'stock', 'precio'],
      include: [{ model: Categoria, attributes: ['nombre'] }],
      order: [['stock', 'ASC']],
    });
    res.json(productos.map((p) => ({
      id:        p.id,
      producto:  p.nombre,
      stock:     p.stock,
      precio:    p.precio,
      categoria: p.categoria ? p.categoria.nombre : null,
    })));
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/stock/log — historial de movimientos
router.get('/log', async (_req, res) => {
  try {
    const [rows] = await sequelize.query(`
      SELECT ls.id, ls.producto_id, p.nombre AS producto,
             ls.operacion, ls.cantidad, ls.fecha, ls.stock_resultante
        FROM log_stock ls
        JOIN productos p ON p.id = ls.producto_id
       ORDER BY ls.fecha DESC
       LIMIT 100
    `);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/stock/movimiento — invoca sp_actualizar_stock
//   Body: { producto_id, cantidad, operacion: 'ENTRADA'|'SALIDA' }
router.post('/movimiento', async (req, res) => {
  const { producto_id, cantidad, operacion } = req.body;
  const t = await sequelize.transaction();
  try {
    const result = await sequelize.query(
      `CALL sp_actualizar_stock(:producto_id, :cantidad, :operacion, NULL)`,
      { replacements: { producto_id, cantidad, operacion }, transaction: t }
    );
    const stockNuevo = (result && result[0] && result[0][0]) ? result[0][0].p_stock_nuevo : null;
    await t.commit();
    res.json({ success: true, stock_nuevo: stockNuevo });
  } catch (error) {
    await t.rollback();
    const msg = error.original ? error.original.message : error.message;
    res.status(400).json({ error: msg });
  }
});

// PUT /api/stock/:id — ajuste rapido (calcula diferencia y llama al SP)
router.put('/:id', async (req, res) => {
  const { stock } = req.body;
  if (stock === undefined || isNaN(Number(stock)) || Number(stock) < 0) {
    return res.status(400).json({ error: 'stock debe ser un numero entero no negativo.' });
  }

  try {
    const producto = await Producto.findByPk(req.params.id);
    if (!producto) return res.status(404).json({ error: 'Producto no encontrado.' });

    const stockObjetivo = Number(stock);
    const stockActual   = producto.stock;
    const diferencia    = stockObjetivo - stockActual;

    if (diferencia === 0) {
      return res.json({ success: true, stock: stockActual, sin_cambios: true });
    }

    const operacion = diferencia > 0 ? 'ENTRADA' : 'SALIDA';
    const cantidad  = Math.abs(diferencia);

    const t = await sequelize.transaction();
    try {
      const result = await sequelize.query(
        `CALL sp_actualizar_stock(:producto_id, :cantidad, :operacion, NULL)`,
        {
          replacements: { producto_id: req.params.id, cantidad, operacion },
          transaction: t,
        }
      );
      const stockNuevo = (result && result[0] && result[0][0]) ? result[0][0].p_stock_nuevo : null;
      await t.commit();
      res.json({ success: true, stock: stockNuevo, operacion, cantidad });
    } catch (error) {
      await t.rollback();
      const msg = error.original ? error.original.message : error.message;
      res.status(400).json({ error: msg });
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
