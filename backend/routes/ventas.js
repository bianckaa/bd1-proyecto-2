const express = require('express');
const { QueryTypes } = require('sequelize');
const {
  sequelize,
  Venta,
  DetalleVenta,
  Cliente,
  Empleado,
  Producto,
} = require('../models');
const { requireAuth } = require('../middleware/auth');
const router = express.Router();

// -----------------------------------------------------------------------------
// GET /api/ventas — ORM: listado de ventas con cliente y empleado
// -----------------------------------------------------------------------------
router.get('/', async (_req, res) => {
  try {
    const ventas = await Venta.findAll({
      include: [
        { model: Cliente,  attributes: ['id', 'nombre'] },
        { model: Empleado, attributes: ['id', 'nombre'] },
      ],
      order: [['fecha_venta', 'DESC']],
      limit: 100,
    });

    const data = ventas.map((v) => ({
      venta_id:    v.id,
      fecha_venta: v.fecha_venta,
      total:       v.total,
      estado:      v.estado,
      cliente_id:  v.cliente_id,
      cliente:     v.cliente  ? v.cliente.nombre  : null,
      empleado_id: v.empleado_id,
      empleado:    v.empleado ? v.empleado.nombre : null,
    }));

    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// -----------------------------------------------------------------------------
// GET /api/ventas/:id — ORM: detalle completo
// -----------------------------------------------------------------------------
router.get('/:id', async (req, res) => {
  try {
    const venta = await Venta.findByPk(req.params.id, {
      include: [
        { model: Cliente,  attributes: ['id', 'nombre'] },
        { model: Empleado, attributes: ['id', 'nombre'] },
        {
          model: DetalleVenta,
          include: [{ model: Producto, attributes: ['id', 'nombre', 'precio'] }],
        },
      ],
    });

    if (!venta) return res.status(404).json({ error: 'Venta no encontrada.' });

    const detalle = (venta.detalle_venta || []).map((dv) => ({
      id:              dv.id,
      venta_id:        dv.venta_id,
      producto_id:     dv.producto_id,
      producto:        dv.producto ? dv.producto.nombre : null,
      precio_lista:    dv.producto ? dv.producto.precio : null,
      cantidad:        dv.cantidad,
      precio_unitario: dv.precio_unitario,
      subtotal:        dv.subtotal,
    }));

    res.json({
      id:          venta.id,
      cliente_id:  venta.cliente_id,
      empleado_id: venta.empleado_id,
      fecha_venta: venta.fecha_venta,
      total:       venta.total,
      estado:      venta.estado,
      cliente:     venta.cliente  ? venta.cliente.nombre  : null,
      empleado:    venta.empleado ? venta.empleado.nombre : null,
      detalle,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// -----------------------------------------------------------------------------
// POST /api/ventas  (alias: /api/ventas/nueva)
//   Invoca sp_registrar_venta() dentro de una transaccion explicita Sequelize.
//   El SP retorna el ID via parametro INOUT y hace RAISE EXCEPTION ante
//   errores (stock insuficiente, producto inexistente, etc.). Sequelize hace
//   ROLLBACK automatico al recibir la excepcion.
// -----------------------------------------------------------------------------
async function registrarVentaHandler(req, res) {
  const { cliente_id, empleado_id, productos } = req.body;

  if (!cliente_id || !empleado_id || !Array.isArray(productos) || productos.length === 0) {
    return res.status(400).json({
      error: 'Datos incompletos: se requiere cliente, empleado y al menos un producto.',
    });
  }

  // Normaliza items: el SP solo necesita producto_id + cantidad (el precio
  // lo lee de la tabla productos para evitar manipulacion desde el cliente).
  const items = productos.map((p) => ({
    producto_id: Number(p.producto_id),
    cantidad:    Number(p.cantidad),
  }));

  const t = await sequelize.transaction();
  try {
    const result = await sequelize.query(
      `CALL sp_registrar_venta(:cliente_id, :empleado_id, CAST(:items AS JSONB), NULL)`,
      {
        replacements: {
          cliente_id,
          empleado_id,
          items: JSON.stringify(items),
        },
        transaction: t,
      }
    );

    // sequelize.query('CALL ...') retorna [[{p_x: val}], metadata]
    const ventaId = (result && result[0] && result[0][0]) ? result[0][0].p_venta_id : null;

    await t.commit();

    return res.json({
      success:  true,
      venta_id: ventaId,
      mensaje:  'Venta registrada correctamente (via sp_registrar_venta).',
    });
  } catch (error) {
    await t.rollback();
    const msg = error.original ? error.original.message : error.message;
    console.error('ROLLBACK en sp_registrar_venta:', msg);
    return res.status(400).json({ error: msg, rollback: true });
  }
}

router.post('/',       requireAuth, registrarVentaHandler);
router.post('/nueva',  requireAuth, registrarVentaHandler);

module.exports = router;
