-- ============================================================================
--  seed_users.sql
--  Proyecto 3 - Bases de Datos 1 (cc3088) - UVG
--
--  Crea 5 usuarios de prueba (uno por cada rol) para la autenticacion de
--  la aplicacion web. Las contrasenas estan hasheadas con bcrypt (cost=10).
--
--  CREDENCIALES EN TEXTO PLANO (solo para pruebas):
--    | username   | password      | rol             |
--    |------------|---------------|-----------------|
--    | admin      | Admin123!     | rol_admin       |
--    | gerente    | Gerente123!   | rol_gerente     |
--    | vendedor   | Vend123!      | rol_vendedor    |
--    | bodeguero  | Bod123!       | rol_bodeguero   |
--    | auditor    | Audit123!     | rol_auditor     |
--
--  Los hashes fueron generados con:
--    node -e "require('bcrypt').hash('PASSWORD', 10).then(console.log)"
-- ============================================================================

INSERT INTO usuarios (username, email, password_hash, nombre_completo, rol) VALUES
    ('admin',
     'admin@tienda.gt',
     '$2b$10$KTNe/oLzAgWLaC9kwYe.Cu0DivF6/UOhxYWK7H689T4RYrRZWJTS.',
     'Administrador del Sistema',
     'rol_admin'),

    ('gerente',
     'gerente@tienda.gt',
     '$2b$10$FINBv9hN2sK3bJD2MdsEj.RgZQ2x89aDBPi.mM22aO29b381EyEue',
     'Gerente General',
     'rol_gerente'),

    ('vendedor',
     'vendedor@tienda.gt',
     '$2b$10$fCn1xQQ1eY1NTq.qM0aDH.NAWH/Q.C4l80KM8.E6haG5x750BjShC',
     'Vendedor de Mostrador',
     'rol_vendedor'),

    ('bodeguero',
     'bodeguero@tienda.gt',
     '$2b$10$zH0yhyTRIVTj02EMaqENnOinS9NxSU5y1DESU411fqcTOCh3DALtu',
     'Encargado de Bodega',
     'rol_bodeguero'),

    ('auditor',
     'auditor@tienda.gt',
     '$2b$10$pU7/XJnATBbwCvVIhiPt/e/j.D2KqfJvPdiDUQ5AZBBgAhqdKX.va',
     'Auditor Interno',
     'rol_auditor')
ON CONFLICT (username) DO UPDATE SET
    password_hash   = EXCLUDED.password_hash,
    nombre_completo = EXCLUDED.nombre_completo,
    rol             = EXCLUDED.rol;
