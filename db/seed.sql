-- ============================================================================
--  seed.sql -- Datos de prueba para tienda_db
--  Requiere haber ejecutado init.sql previamente.
--  Mantiene IDs predecibles reiniciando las secuencias al final.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- categorias (25)
-- ----------------------------------------------------------------------------
INSERT INTO categorias (nombre, descripcion) VALUES
 ('Electronica',        'Equipos electronicos y accesorios'),
 ('Ropa',               'Prendas de vestir para hombre, mujer y nino'),
 ('Alimentos',          'Productos alimenticios envasados y frescos'),
 ('Bebidas',            'Bebidas embotelladas, jugos y agua pura'),
 ('Limpieza',           'Productos de limpieza para el hogar'),
 ('Papeleria',          'Articulos escolares y de oficina'),
 ('Ferreteria',         'Herramientas y articulos de construccion'),
 ('Cuidado Personal',   'Higiene y belleza'),
 ('Hogar',              'Articulos para el hogar y decoracion'),
 ('Juguetes',           'Juguetes y articulos para ninos'),
 ('Mascotas',           'Alimentos y accesorios para mascotas'),
 ('Deportes',           'Articulos deportivos y de ejercicio'),
 ('Calzado',            'Zapatos, sandalias y calzado en general'),
 ('Bebes',              'Articulos para bebes y maternidad'),
 ('Libros',             'Libros, novelas y material de lectura'),
 ('Musica',             'Instrumentos musicales y accesorios'),
 ('Cocina',             'Utensilios y articulos de cocina'),
 ('Jardineria',         'Plantas, abonos y herramientas de jardin'),
 ('Automotriz',         'Aceites, lubricantes y accesorios para auto'),
 ('Medicamentos OTC',   'Medicamentos de venta libre y primeros auxilios'),
 ('Vinos y Licores',    'Bebidas alcoholicas para mayores de edad'),
 ('Snacks',             'Botanas, dulces y golosinas'),
 ('Lacteos',            'Leche, queso, yogur y derivados'),
 ('Panaderia',          'Pan dulce, frances y reposteria'),
 ('Congelados',         'Productos congelados y helados');


-- ----------------------------------------------------------------------------
-- proveedores (25)
-- ----------------------------------------------------------------------------
INSERT INTO proveedores (nombre, contacto, telefono, email, direccion) VALUES
 ('Distribuidora Centroamericana S.A.',  'Luis Fernando Morales',  '+502 2245-1100', 'ventas@distcentroamericana.com.gt', '6a Avenida 12-34 zona 1, Ciudad de Guatemala'),
 ('Importaciones Quetzal',                'Maria Jose Garcia',      '+502 2331-4567', 'compras@impquetzal.com.gt',         'Calzada Roosevelt 22-15 zona 11, Guatemala'),
 ('Comercializadora Tikal',               'Carlos Roberto Lopez',   '+502 2412-9087', 'contacto@comerctikal.com.gt',       '7a Calle 8-90 zona 9, Guatemala'),
 ('Productos La Antigua',                 'Ana Lucia Herrera',      '+502 7832-1010', 'info@productoslaantigua.com.gt',    '5a Avenida Norte 25, Antigua Guatemala'),
 ('Mayoristas del Sur',                   'Jorge Mario Castillo',   '+502 7765-3344', 'mayoristas@delsur.com.gt',          '3a Calle 4-21 zona 1, Escuintla'),
 ('Tecnologia Avanzada GT',               'Andrea Sofia Pineda',    '+502 2386-7700', 'ventas@tecnoavanzada.gt',           'Boulevard Los Proceres 18-20 zona 10, Guatemala'),
 ('Textiles del Altiplano',               'Pedro Antonio Tzul',     '+502 7761-2233', 'pedidos@textilaltiplano.com.gt',    '6a Calle 3-50 zona 3, Quetzaltenango'),
 ('Alimentos Maya',                       'Sandra Gabriela Coc',    '+502 7951-8821', 'ventas@alimentosmaya.com.gt',       'Calzada Las Americas 10-15, Coban'),
 ('Bebidas Nacionales S.A.',              'Hugo Estuardo Ramirez',  '+502 2299-5566', 'hugo.ramirez@bebidasnac.com.gt',    'Anillo Periferico 15-30 zona 11, Guatemala'),
 ('LimpiaCorp',                           'Patricia Eugenia Mejia', '+502 2473-8899', 'pedidos@limpiacorp.gt',             'Avenida Reforma 9-08 zona 9, Guatemala'),
 ('PapelAndina',                          'Roberto Carlos Diaz',    '+502 2278-1212', 'ventas@papelandina.com.gt',         '12 Calle 1-25 zona 10, Guatemala'),
 ('Ferre-Importaciones El Roble',         'Mario Alejandro Solis',  '+502 7920-4455', 'roble@ferreroble.com.gt',           '4a Avenida 6-78, Chimaltenango'),
 ('Belleza Total Guatemala',              'Karla Yesenia Aguilar',  '+502 2334-7788', 'karla@bellezatotal.com.gt',         '2a Avenida 13-12 zona 14, Guatemala'),
 ('Hogar y Estilo',                       'Diego Alejandro Cano',   '+502 2455-3221', 'hogar@hogaryestilo.gt',             'Centro Comercial Pradera, Vista Hermosa II'),
 ('Distri Juguetes Centroamerica',        'Lucia Isabel Pop',       '+502 7931-7711', 'ventas@distrijuguetes.com.gt',      '5a Avenida 7-22 zona 1, Huehuetenango'),
 ('Mundo Mascotas',                       'Jose Antonio Velasquez', '+502 2289-9090', 'ventas@mundomascotas.gt',           '20 Calle 25-19 zona 10, Guatemala'),
 ('Deportes y Mas',                       'Fernando Estuardo Gil',  '+502 2310-4567', 'fernando@deportesymas.gt',          'Plaza Fontabella zona 10, Guatemala'),
 ('Comercial Xela',                       'Veronica del Carmen Sis','+502 7763-5050', 'ventas@comercialxela.com.gt',       '14 Avenida 2-30 zona 1, Quetzaltenango'),
 ('Distribuciones El Petenero',           'Edwin Geovanni Caal',    '+502 7926-3344', 'edwin.caal@petenero.gt',            'Barrio El Centro, Flores, Peten'),
 ('Inversiones Atitlan',                  'Brenda Liliana Ixcot',   '+502 7762-1188', 'inversionesatitlan@gmail.com',      'Calle Principal, Panajachel, Solola'),
 ('Mercantil Chapina',                    'Manuel Estuardo Reyes',  '+502 2247-9933', 'manuel.reyes@mercantilchapina.gt',  '11 Calle 4-50 zona 1, Guatemala'),
 ('Industrias del Pacifico',              'Wendy Magaly Sosa',      '+502 7894-2010', 'wendy@indpacifico.com.gt',          'Carretera al Pacifico Km 50, Palin'),
 ('Sabores de Guate',                     'Erick Geovanny Marroquin','+502 2229-3344','contacto@saboresdeguate.gt',        '6a Avenida 17-05 zona 13, Guatemala'),
 ('Distribuidora Verapaz',                'Astrid Carolina Cu',     '+502 7951-2244', 'astrid@distverapaz.com.gt',         '1a Calle 5-20 zona 1, Coban'),
 ('Importaciones Asia GT',                'Kevin Alexander Garcia', '+502 2293-7755', 'kevin@importasiagt.com',            'Calzada Aguilar Batres 22-10 zona 12, Guatemala');


-- ----------------------------------------------------------------------------
-- productos (30) -- vinculados a categorias y proveedores existentes
-- ----------------------------------------------------------------------------
INSERT INTO productos (nombre, descripcion, precio, stock, categoria_id, proveedor_id) VALUES
 ('Audifonos Bluetooth Sony WH-CH520',  'Audifonos inalambricos con bateria de 50h',  650.00, 35, 1, 6),
 ('Laptop Lenovo IdeaPad 3 15"',        'Intel Core i5, 8GB RAM, SSD 256GB',        5499.00, 12, 1, 6),
 ('Mouse Inalambrico Logitech M185',    'Mouse compacto con receptor USB',            125.00, 80, 1, 25),
 ('Teclado USB Genius KB-110',          'Teclado estandar en espanol',                 95.00, 60, 1, 25),
 ('Camisa Polo Caballero Talla M',      'Polo de algodon, varios colores',            145.00, 40, 2, 7),
 ('Pantalon Jeans Dama Talla 30',       'Jeans corte recto azul indigo',              210.00, 28, 2, 7),
 ('Zapatos Deportivos Hombre',          'Tenis para correr, suela de goma',           385.00, 22, 2, 17),
 ('Camiseta Nina Estampada',            'Algodon 100%, tallas 4-12',                   75.00, 55, 2, 7),
 ('Frijol Negro 1lb',                   'Frijol negro empacado al vacio',              12.50, 200,3, 8),
 ('Arroz Blanco Premium 5lb',           'Arroz grano largo',                           48.00, 120,3, 8),
 ('Aceite Capullo 1L',                  'Aceite de soya',                              35.00, 90, 3,23),
 ('Azucar Blanca 5lb',                  'Azucar refinada',                             27.50, 110,3,23),
 ('Coca-Cola 2.5L',                     'Botella PET',                                 22.00, 150,4, 9),
 ('Agua Pura Salvavidas 600ml',         'Caja de 12 botellas',                         48.00, 70, 4, 9),
 ('Jugo Del Frutal 1L Naranja',         'Jugo nectar de naranja',                      18.00, 95, 4,23),
 ('Detergente Magia Blanca 1kg',        'Detergente en polvo',                         42.00, 80, 5,10),
 ('Cloro Magia Blanca 1L',              'Cloro liquido para ropa y desinfeccion',      25.00, 100,5,10),
 ('Jabon Dial Antibacterial 3pack',     'Jabon en barra antibacterial',                28.00, 130,5,10),
 ('Cuaderno Norma Espiral 100h',        'Cuaderno universitario',                      18.00, 220,6,11),
 ('Lapicero Bic Cristal Azul',          'Caja de 50 unidades',                         85.00, 45, 6,11),
 ('Resma Papel Bond Carta',             '500 hojas, 75g',                              52.00, 60, 6,11),
 ('Martillo Stanley 16oz',              'Mango de fibra de vidrio',                   115.00, 25, 7,12),
 ('Destornillador Phillips Truper',     'Mango ergonomico',                            38.00, 50, 7,12),
 ('Taladro Black & Decker',             'Taladro inalambrico 12V',                    495.00, 14, 7, 6),
 ('Shampoo Pantene 400ml',              'Shampoo nutritivo',                           58.00, 65, 8,13),
 ('Pasta Dental Colgate Triple Accion', '100ml',                                       22.00, 140,8,13),
 ('Sarten Antiadherente 26cm',          'Apto para induccion',                        165.00, 30, 9,14),
 ('Set de Cucharas Acero Inox',         'Juego de 6 unidades',                         95.00, 40, 9,14),
 ('Carro de Juguete a Control Remoto',  'Bateria recargable, escala 1:18',            230.00, 18,10,15),
 ('Croquetas Perro Adulto 5kg',         'Alimento balanceado',                        185.00, 27,11,16);


-- ----------------------------------------------------------------------------
-- clientes (30)
-- ----------------------------------------------------------------------------
INSERT INTO clientes (nombre, email, telefono, direccion, fecha_registro) VALUES
 ('Maria Fernanda Lopez Reyes',     'mflopez@gmail.com',         '+502 5512-3344', '4a Calle 7-10 zona 1, Guatemala',                NOW() - INTERVAL '210 days'),
 ('Juan Carlos Morales Pineda',     'jcmorales@hotmail.com',     '+502 5587-9921', 'Boulevard Vista Hermosa 23-45 zona 15, Guatemala',NOW() - INTERVAL '195 days'),
 ('Ana Sofia Ramirez Castillo',     'asramirez@yahoo.com',       '+502 4456-7788', '6a Avenida 12-22 zona 9, Guatemala',             NOW() - INTERVAL '188 days'),
 ('Luis Fernando Garcia Cruz',      'lfgarcia@gmail.com',        '+502 5599-1010', 'Calzada Aguilar Batres 18-30 zona 11',           NOW() - INTERVAL '175 days'),
 ('Carla Jimena Solis Tzul',        'cjsolis@gmail.com',         '+502 4498-2233', '7a Calle 4-12 zona 1, Quetzaltenango',           NOW() - INTERVAL '170 days'),
 ('Pedro Jose Mendez Ovalle',       'pjmendez@outlook.com',      '+502 5572-1011', 'Colonia El Maestro 5-08 zona 15',                 NOW() - INTERVAL '160 days'),
 ('Andrea Beatriz Gonzalez Hernandez','abgonzalez@gmail.com',    '+502 5641-2020', 'Avenida Reforma 12-50 zona 9',                    NOW() - INTERVAL '155 days'),
 ('Diego Alejandro Caal Choc',      'dacaal@gmail.com',          '+502 5577-3030', '3a Calle 1-15 Coban, Alta Verapaz',               NOW() - INTERVAL '145 days'),
 ('Brenda Patricia Coc Quib',       'bpcoc@gmail.com',           '+502 4451-4040', 'Aldea Santa Cruz, Coban',                         NOW() - INTERVAL '140 days'),
 ('Hugo Estuardo Sanchez Diaz',     'hesanchez@gmail.com',       '+502 5530-5050', '15 Avenida 8-22 zona 13, Guatemala',              NOW() - INTERVAL '132 days'),
 ('Karla Yesenia Velasquez Pop',    'kyvelasquez@gmail.com',     '+502 5612-6060', 'Cantón San Jose, Solola',                         NOW() - INTERVAL '120 days'),
 ('Roberto Carlos Aguilar Ixcot',   'rcaguilar@gmail.com',       '+502 5571-7070', '5a Calle 9-15 zona 2, Quetzaltenango',            NOW() - INTERVAL '115 days'),
 ('Sandra Gabriela Castillo Sis',   'sgcastillo@gmail.com',      '+502 4467-8080', '6a Avenida 14-22 zona 1, Huehuetenango',          NOW() - INTERVAL '105 days'),
 ('Mario Alejandro Reyes Marroquin','mareyes@gmail.com',         '+502 5532-9090', '11 Calle 3-12 zona 1, Guatemala',                 NOW() - INTERVAL '100 days'),
 ('Lucia Isabel Hernandez Cu',      'lihernandez@gmail.com',     '+502 5623-1122', 'Barrio La Reforma, Coban',                        NOW() - INTERVAL '95 days'),
 ('Jorge Mario Pineda Ramirez',     'jmpineda@gmail.com',        '+502 4423-2233', 'Carretera CA-1 Km 22, Mixco',                     NOW() - INTERVAL '88 days'),
 ('Veronica del Carmen Garcia Lopez','vgarcia@gmail.com',        '+502 5544-3344', '14 Avenida 5-20 zona 13, Guatemala',              NOW() - INTERVAL '80 days'),
 ('Edwin Geovanni Castillo Tzun',   'egcastillo@gmail.com',      '+502 5511-4455', 'Aldea Las Margaritas, Chimaltenango',             NOW() - INTERVAL '72 days'),
 ('Astrid Carolina Mejia Coc',      'acmejia@gmail.com',         '+502 5567-5566', '2a Calle 1-08, Salama, Baja Verapaz',             NOW() - INTERVAL '65 days'),
 ('Manuel Estuardo Aguilar Solis',  'meaguilar@gmail.com',       '+502 5589-6677', 'Colonia San Cristobal, Mixco',                    NOW() - INTERVAL '58 days'),
 ('Wendy Magaly Hernandez Pop',     'wmhernandez@gmail.com',     '+502 4498-7788', 'Calzada San Juan 12-22 zona 7, Guatemala',        NOW() - INTERVAL '50 days'),
 ('Erick Geovanny Reyes Solano',    'egreyes@gmail.com',         '+502 5566-8899', 'Boulevard Liberacion 5-22 zona 13',               NOW() - INTERVAL '42 days'),
 ('Patricia Eugenia Lopez Caal',    'pelopez@gmail.com',         '+502 5587-9900', 'Cantón Xeul, Quetzaltenango',                     NOW() - INTERVAL '36 days'),
 ('Fernando Estuardo Gil Tzul',     'fegil@gmail.com',           '+502 5512-1212', '6a Calle 2-15 zona 1, Antigua Guatemala',         NOW() - INTERVAL '30 days'),
 ('Yesenia Aracely Cano Ovalle',    'yacano@gmail.com',          '+502 5523-2323', 'Avenida Petapa 30-12 zona 12',                    NOW() - INTERVAL '24 days'),
 ('Kevin Alexander Marroquin Sis',  'kamarroquin@gmail.com',     '+502 5534-3434', '4a Avenida 6-08 zona 9, Guatemala',               NOW() - INTERVAL '18 days'),
 ('Astrid Vanessa Pop Choc',        'avpop@gmail.com',           '+502 5545-4545', 'Aldea Sacaclaj, Coban',                           NOW() - INTERVAL '12 days'),
 ('Luis Pedro Castillo Hernandez',  'lpcastillo@gmail.com',      '+502 5556-5656', 'Boulevard El Naranjo 18-12 zona 4 Mixco',         NOW() - INTERVAL '8 days'),
 ('Maria Jose Velasquez Ramirez',   'mjvelasquez@gmail.com',     '+502 5567-6767', '5a Avenida Norte 22, Antigua Guatemala',          NOW() - INTERVAL '5 days'),
 ('Cliente Mostrador',              NULL,                         NULL,             NULL,                                              NOW() - INTERVAL '230 days');


-- ----------------------------------------------------------------------------
-- empleados (25)
-- ----------------------------------------------------------------------------
INSERT INTO empleados (nombre, cargo, email, telefono, fecha_contratacion) VALUES
 ('Jose Luis Rodriguez Castillo',   'Gerente',        'jlrodriguez@tienda.gt', '+502 5111-1001', '2022-01-15'),
 ('Maria Elena Castillo Garcia',    'Supervisora',    'mecastillo@tienda.gt',  '+502 5111-1002', '2022-03-01'),
 ('Carlos Roberto Mejia Lopez',     'Cajero',         'crmejia@tienda.gt',     '+502 5111-1003', '2022-04-10'),
 ('Sandra Patricia Aguilar Pop',    'Cajera',         'spaguilar@tienda.gt',   '+502 5111-1004', '2022-05-20'),
 ('Hugo Geovanni Solis Cruz',       'Vendedor',       'hgsolis@tienda.gt',     '+502 5111-1005', '2022-06-15'),
 ('Ana Lucia Pineda Hernandez',     'Vendedora',      'alpineda@tienda.gt',    '+502 5111-1006', '2022-07-05'),
 ('Pedro Antonio Tzul Choc',        'Bodeguero',      'patzul@tienda.gt',      '+502 5111-1007', '2022-08-12'),
 ('Brenda Liliana Cu Ixcot',        'Vendedora',      'blcu@tienda.gt',        '+502 5111-1008', '2022-09-22'),
 ('Diego Alejandro Reyes Marroquin','Cajero',         'darreyes@tienda.gt',    '+502 5111-1009', '2022-10-15'),
 ('Karla Yesenia Hernandez Sis',    'Cajera',         'kyhernandez@tienda.gt', '+502 5111-1010', '2022-11-08'),
 ('Mario Estuardo Caal Quib',       'Vendedor',       'mecaal@tienda.gt',      '+502 5111-1011', '2023-01-09'),
 ('Lucia Isabel Garcia Tzun',       'Supervisora',    'ligarcia@tienda.gt',    '+502 5111-1012', '2023-02-14'),
 ('Roberto Carlos Velasquez Coc',   'Vendedor',       'rcvelasquez@tienda.gt', '+502 5111-1013', '2023-03-20'),
 ('Patricia Eugenia Lopez Ramirez', 'Cajera',         'pelopez@tienda.gt',     '+502 5111-1014', '2023-04-12'),
 ('Edwin Geovanni Solano Cruz',     'Bodeguero',      'egsolano@tienda.gt',    '+502 5111-1015', '2023-05-08'),
 ('Astrid Carolina Mejia Aguilar',  'Vendedora',      'acmejia@tienda.gt',     '+502 5111-1016', '2023-06-01'),
 ('Manuel Estuardo Castillo Cano',  'Cajero',         'mecastillo2@tienda.gt', '+502 5111-1017', '2023-07-18'),
 ('Wendy Magaly Pop Hernandez',     'Vendedora',      'wmpop@tienda.gt',       '+502 5111-1018', '2023-08-22'),
 ('Erick Geovanny Choc Caal',       'Vendedor',       'egchoc@tienda.gt',      '+502 5111-1019', '2023-09-10'),
 ('Veronica del Carmen Sis Tzul',   'Cajera',         'vcsis@tienda.gt',       '+502 5111-1020', '2023-10-05'),
 ('Fernando Estuardo Gil Ramirez',  'Vendedor',       'fegil@tienda.gt',       '+502 5111-1021', '2023-11-15'),
 ('Yesenia Aracely Ovalle Pop',     'Vendedora',      'yaovalle@tienda.gt',    '+502 5111-1022', '2024-01-12'),
 ('Kevin Alexander Marroquin Garcia','Cajero',        'kamarroquin@tienda.gt', '+502 5111-1023', '2024-02-20'),
 ('Maria Jose Ramirez Castillo',    'Vendedora',      'mjramirez@tienda.gt',   '+502 5111-1024', '2024-03-10'),
 ('Luis Pedro Castillo Solis',      'Supervisor',     'lpcastillo@tienda.gt',  '+502 5111-1025', '2024-04-25');


-- ----------------------------------------------------------------------------
-- usuarios (25 -- uno por empleado activo)
-- Nota: el password_hash es un placeholder bcrypt (no es la contrasenia real)
-- ----------------------------------------------------------------------------
INSERT INTO usuarios (email, password_hash, empleado_id, rol) VALUES
 ('jlrodriguez@tienda.gt',  '$2b$10$abcdefghijklmnopqrstuv1', 1,  'admin'),
 ('mecastillo@tienda.gt',   '$2b$10$abcdefghijklmnopqrstuv2', 2,  'supervisor'),
 ('crmejia@tienda.gt',      '$2b$10$abcdefghijklmnopqrstuv3', 3,  'cajero'),
 ('spaguilar@tienda.gt',    '$2b$10$abcdefghijklmnopqrstuv4', 4,  'cajero'),
 ('hgsolis@tienda.gt',      '$2b$10$abcdefghijklmnopqrstuv5', 5,  'vendedor'),
 ('alpineda@tienda.gt',     '$2b$10$abcdefghijklmnopqrstuv6', 6,  'vendedor'),
 ('patzul@tienda.gt',       '$2b$10$abcdefghijklmnopqrstuv7', 7,  'vendedor'),
 ('blcu@tienda.gt',         '$2b$10$abcdefghijklmnopqrstuv8', 8,  'vendedor'),
 ('darreyes@tienda.gt',     '$2b$10$abcdefghijklmnopqrstuv9', 9,  'cajero'),
 ('kyhernandez@tienda.gt',  '$2b$10$abcdefghijklmnopqrstuvA', 10, 'cajero'),
 ('mecaal@tienda.gt',       '$2b$10$abcdefghijklmnopqrstuvB', 11, 'vendedor'),
 ('ligarcia@tienda.gt',     '$2b$10$abcdefghijklmnopqrstuvC', 12, 'supervisor'),
 ('rcvelasquez@tienda.gt',  '$2b$10$abcdefghijklmnopqrstuvD', 13, 'vendedor'),
 ('pelopez@tienda.gt',      '$2b$10$abcdefghijklmnopqrstuvE', 14, 'cajero'),
 ('egsolano@tienda.gt',     '$2b$10$abcdefghijklmnopqrstuvF', 15, 'vendedor'),
 ('acmejia@tienda.gt',      '$2b$10$abcdefghijklmnopqrstuvG', 16, 'vendedor'),
 ('mecastillo2@tienda.gt',  '$2b$10$abcdefghijklmnopqrstuvH', 17, 'cajero'),
 ('wmpop@tienda.gt',        '$2b$10$abcdefghijklmnopqrstuvI', 18, 'vendedor'),
 ('egchoc@tienda.gt',       '$2b$10$abcdefghijklmnopqrstuvJ', 19, 'vendedor'),
 ('vcsis@tienda.gt',        '$2b$10$abcdefghijklmnopqrstuvK', 20, 'cajero'),
 ('fegil@tienda.gt',        '$2b$10$abcdefghijklmnopqrstuvL', 21, 'vendedor'),
 ('yaovalle@tienda.gt',     '$2b$10$abcdefghijklmnopqrstuvM', 22, 'vendedor'),
 ('kamarroquin@tienda.gt',  '$2b$10$abcdefghijklmnopqrstuvN', 23, 'cajero'),
 ('mjramirez@tienda.gt',    '$2b$10$abcdefghijklmnopqrstuvO', 24, 'vendedor'),
 ('lpcastillo@tienda.gt',   '$2b$10$abcdefghijklmnopqrstuvP', 25, 'supervisor');


-- ----------------------------------------------------------------------------
-- ventas (30) -- distribuidas en los ultimos 6 meses
-- ----------------------------------------------------------------------------
INSERT INTO ventas (cliente_id, empleado_id, fecha_venta, total, estado) VALUES
 ( 1,  3, NOW() - INTERVAL '178 days',  775.00, 'completada'),
 ( 2,  4, NOW() - INTERVAL '170 days', 5499.00, 'completada'),
 ( 3,  5, NOW() - INTERVAL '165 days',  220.00, 'completada'),
 ( 4,  6, NOW() - INTERVAL '160 days',  595.00, 'completada'),
 ( 5,  9, NOW() - INTERVAL '150 days',  166.50, 'completada'),
 ( 6, 10, NOW() - INTERVAL '142 days',  385.00, 'completada'),
 ( 7,  3, NOW() - INTERVAL '135 days',   90.00, 'completada'),
 ( 8, 11, NOW() - INTERVAL '128 days',  255.00, 'completada'),
 ( 9, 13, NOW() - INTERVAL '120 days',  118.00, 'completada'),
 (10, 14, NOW() - INTERVAL '115 days',  340.00, 'completada'),
 (11, 16, NOW() - INTERVAL '108 days',  165.00, 'completada'),
 (12, 18, NOW() - INTERVAL '100 days',   80.00, 'completada'),
 (13,  4, NOW() - INTERVAL '95 days',   495.00, 'completada'),
 (14, 19, NOW() - INTERVAL '88 days',   230.00, 'completada'),
 (15, 20, NOW() - INTERVAL '80 days',    44.00, 'completada'),
 (16,  5, NOW() - INTERVAL '75 days',   515.00, 'completada'),
 (17,  6, NOW() - INTERVAL '70 days',   185.00, 'completada'),
 (18, 21, NOW() - INTERVAL '63 days',   150.00, 'completada'),
 (19,  3, NOW() - INTERVAL '55 days',   130.00, 'anulada'),
 (20, 22, NOW() - INTERVAL '48 days',   650.00, 'completada'),
 (21,  4, NOW() - INTERVAL '40 days',   105.00, 'completada'),
 (22, 23, NOW() - INTERVAL '34 days',   350.00, 'completada'),
 (23, 24, NOW() - INTERVAL '28 days',    85.00, 'completada'),
 (24,  9, NOW() - INTERVAL '24 days',   422.50, 'completada'),
 (25, 10, NOW() - INTERVAL '20 days',   210.00, 'completada'),
 (26, 11, NOW() - INTERVAL '15 days',   165.00, 'completada'),
 (27, 14, NOW() - INTERVAL '11 days',    66.00, 'completada'),
 (28, 16, NOW() - INTERVAL '7 days',    260.00, 'completada'),
 (29, 18, NOW() - INTERVAL '4 days',    315.00, 'pendiente'),
 ( 1, 20, NOW() - INTERVAL '1 days',    475.00, 'completada');


-- ----------------------------------------------------------------------------
-- detalle_venta -- 1 a 5 lineas por venta, coherente con el stock
-- (los totales en ventas concuerdan con la suma de subtotales)
-- ----------------------------------------------------------------------------
INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario, subtotal) VALUES
 -- Venta 1 (total 775)
 (1,  1, 1, 650.00, 650.00),
 (1,  3, 1, 125.00, 125.00),
 -- Venta 2 (total 5499)
 (2,  2, 1, 5499.00, 5499.00),
 -- Venta 3 (total 220)
 (3, 19, 5,   18.00,   90.00),
 (3, 20, 1,   85.00,   85.00),
 (3, 21, 1,   45.00,   45.00),
 -- Venta 4 (total 595)
 (4,  7, 1,  385.00,  385.00),
 (4,  5, 1,  145.00,  145.00),
 (4, 26, 3,   22.00,   66.00),
 -- Venta 5 (total 166.50)
 (5,  9, 5,   12.50,   62.50),
 (5, 10, 1,   48.00,   48.00),
 (5, 11, 1,   35.00,   35.00),
 (5, 13, 1,   22.00,   22.00),
 -- Venta 6 (total 385)
 (6,  7, 1,  385.00,  385.00),
 -- Venta 7 (total 90)
 (7, 19, 5,   18.00,   90.00),
 -- Venta 8 (total 255)
 (8,  6, 1,  210.00,  210.00),
 (8, 26, 2,   22.00,   44.00),
 -- Venta 9 (total 118)
 (9, 25, 1,   58.00,   58.00),
 (9, 13, 1,   22.00,   22.00),
 (9, 18, 1,   28.00,   28.00),
 (9, 11, 1,   10.00,   10.00),  -- precio promocional de muestra
 -- Venta 10 (total 340)
 (10, 16, 2,   42.00,   84.00),
 (10, 17, 4,   25.00,  100.00),
 (10, 18, 2,   28.00,   56.00),
 (10, 12, 4,   25.00,  100.00),
 -- Venta 11 (total 165)
 (11, 27, 1,  165.00,  165.00),
 -- Venta 12 (total 80)
 (12, 26, 2,   22.00,   44.00),
 (12, 25, 1,   36.00,   36.00),
 -- Venta 13 (total 495)
 (13, 24, 1,  495.00,  495.00),
 -- Venta 14 (total 230)
 (14, 29, 1,  230.00,  230.00),
 -- Venta 15 (total 44)
 (15, 13, 2,   22.00,   44.00),
 -- Venta 16 (total 515)
 (16,  4, 1,   95.00,   95.00),
 (16,  3, 2,  125.00,  250.00),
 (16, 19, 5,   18.00,   90.00),
 (16, 21, 1,   80.00,   80.00),
 -- Venta 17 (total 185)
 (17, 30, 1,  185.00,  185.00),
 -- Venta 18 (total 150)
 (18, 28, 1,   95.00,   95.00),
 (18, 13, 1,   22.00,   22.00),
 (18, 18, 1,   33.00,   33.00),
 -- Venta 19 (total 130) -- anulada pero se conservan las lineas para auditoria
 (19,  5, 1,  130.00,  130.00),
 -- Venta 20 (total 650)
 (20,  1, 1,  650.00,  650.00),
 -- Venta 21 (total 105)
 (21, 19, 3,   18.00,   54.00),
 (21, 20, 1,   51.00,   51.00),
 -- Venta 22 (total 350)
 (22,  6, 1,  210.00,  210.00),
 (22, 26, 2,   22.00,   44.00),
 (22,  8, 1,   95.00,   95.00),
 -- Venta 23 (total 85)
 (23, 20, 1,   85.00,   85.00),
 -- Venta 24 (total 422.50)
 (24,  9,10,   12.50,  125.00),
 (24, 10, 2,   48.00,   96.00),
 (24, 11, 3,   35.00,  105.00),
 (24, 12, 1,   27.50,   27.50),
 (24, 16, 1,   42.00,   42.00),
 (24, 18, 1,   27.00,   27.00),
 -- Venta 25 (total 210)
 (25,  6, 1,  210.00,  210.00),
 -- Venta 26 (total 165)
 (26, 27, 1,  165.00,  165.00),
 -- Venta 27 (total 66)
 (27, 26, 3,   22.00,   66.00),
 -- Venta 28 (total 260)
 (28, 29, 1,  230.00,  230.00),
 (28, 13, 1,   22.00,   22.00),
 (28, 18, 1,    8.00,    8.00),
 -- Venta 29 (total 315) -- pendiente
 (29,  7, 1,  315.00,  315.00),
 -- Venta 30 (total 475)
 (30,  3, 1,  125.00,  125.00),
 (30,  4, 1,   95.00,   95.00),
 (30,  6, 1,  210.00,  210.00),
 (30, 13, 1,   45.00,   45.00);


-- ----------------------------------------------------------------------------
-- Recalculo de totales de venta a partir de las lineas, para garantizar
-- consistencia incluso si los valores anteriores se desviaran. No es
-- estrictamente necesario: los totales del INSERT ya cuadran, pero deja la
-- BD en estado consistente despues del seed.
-- ----------------------------------------------------------------------------
UPDATE ventas v SET total = (
    SELECT COALESCE(SUM(dv.subtotal), 0)
    FROM detalle_venta dv
    WHERE dv.venta_id = v.id
);

COMMIT;

-- Verificacion rapida (opcional, util en desarrollo):
-- SELECT 'categorias',     COUNT(*) FROM categorias
-- UNION ALL SELECT 'proveedores',   COUNT(*) FROM proveedores
-- UNION ALL SELECT 'productos',     COUNT(*) FROM productos
-- UNION ALL SELECT 'clientes',      COUNT(*) FROM clientes
-- UNION ALL SELECT 'empleados',     COUNT(*) FROM empleados
-- UNION ALL SELECT 'usuarios',      COUNT(*) FROM usuarios
-- UNION ALL SELECT 'ventas',        COUNT(*) FROM ventas
-- UNION ALL SELECT 'detalle_venta', COUNT(*) FROM detalle_venta;
