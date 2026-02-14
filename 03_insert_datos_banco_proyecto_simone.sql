
USE banco_proyecto;

-- =========================================================
-- 0) Limpieza
-- =========================================================
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE pago_cuota;
TRUNCATE TABLE cuota_prestamo;
TRUNCATE TABLE garantia;
TRUNCATE TABLE evaluacion_crediticia;
TRUNCATE TABLE prestamo;
TRUNCATE TABLE empleado;
TRUNCATE TABLE cliente;
TRUNCATE TABLE sucursal;
TRUNCATE TABLE tipo_prestamo;
TRUNCATE TABLE estado_prestamo;

SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================
-- 1) Catálogos
-- =========================================================
INSERT INTO tipo_prestamo (descripcion) VALUES
('Personal'),
('Hipotecario'),
('Prendario'),
('Comercial'),
('Capital de Trabajo');

INSERT INTO estado_prestamo (descripcion) VALUES
('Vigente'),
('En Mora'),
('Cancelado'),
('Refinanciado');

SET @tp_personal   = (SELECT id_tipo_prestamo FROM tipo_prestamo WHERE descripcion='Personal' LIMIT 1);
SET @tp_hipo       = (SELECT id_tipo_prestamo FROM tipo_prestamo WHERE descripcion='Hipotecario' LIMIT 1);
SET @tp_prend      = (SELECT id_tipo_prestamo FROM tipo_prestamo WHERE descripcion='Prendario' LIMIT 1);
SET @tp_comercial  = (SELECT id_tipo_prestamo FROM tipo_prestamo WHERE descripcion='Comercial' LIMIT 1);
SET @tp_cap_trab   = (SELECT id_tipo_prestamo FROM tipo_prestamo WHERE descripcion='Capital de Trabajo' LIMIT 1);

SET @ep_vigente    = (SELECT id_estado_prestamo FROM estado_prestamo WHERE descripcion='Vigente' LIMIT 1);
SET @ep_mora       = (SELECT id_estado_prestamo FROM estado_prestamo WHERE descripcion='En Mora' LIMIT 1);
SET @ep_cancelado  = (SELECT id_estado_prestamo FROM estado_prestamo WHERE descripcion='Cancelado' LIMIT 1);
SET @ep_refi       = (SELECT id_estado_prestamo FROM estado_prestamo WHERE descripcion='Refinanciado' LIMIT 1);

-- =========================================================
-- 2) Sucursales
-- =========================================================
INSERT INTO sucursal (nombre_sucursal, direccion, ciudad, provincia, telefono) VALUES
('Sucursal Centro','San Martin 100','Villa María','Córdoba','353-4000001'),
('Sucursal Norte','Belgrano 200','Córdoba','Córdoba','351-4000002'),
('Sucursal Sur','Bv. España 350','Río Cuarto','Córdoba','358-4000003'),
('Sucursal Este','Av. Sabattini 900','San Francisco','Córdoba','3564-4000004');

SET @suc_centro = (SELECT id_sucursal FROM sucursal WHERE nombre_sucursal='Sucursal Centro' LIMIT 1);
SET @suc_norte  = (SELECT id_sucursal FROM sucursal WHERE nombre_sucursal='Sucursal Norte'  LIMIT 1);
SET @suc_sur    = (SELECT id_sucursal FROM sucursal WHERE nombre_sucursal='Sucursal Sur'    LIMIT 1);
SET @suc_este   = (SELECT id_sucursal FROM sucursal WHERE nombre_sucursal='Sucursal Este'   LIMIT 1);

-- =========================================================
-- 3) Clientes
-- =========================================================
INSERT INTO cliente (nombre_completo,cuit,telefono,email,direccion,ciudad,provincia,segmento_cliente) VALUES
('ACME S.A.','30-11111111-1','351-5000001','contacto@acme.com','Av. Siempre Viva 742','Córdoba','Córdoba','Gran Empresa'),
('PyME Servicios SRL','30-22222222-2','353-5000002','info@pymeservicios.com','Mitre 120','Villa María','Córdoba','PyME'),
('Comercial del Centro','30-33333333-3','353-5000003','ventas@cdc.com','Buenos Aires 55','Villa María','Córdoba','PyME'),
('Industrias del Norte SA','30-44444444-4','351-5000004','admin@indnorte.com','Rivadavia 1234','Córdoba','Córdoba','Gran Empresa'),
('Agro Córdoba SAS','30-55555555-5','358-5000005','contacto@agrocba.com','Ruta 8 Km 610','Río Cuarto','Córdoba','Gran Empresa'),
('Textil VM SRL','30-66666666-6','353-5000006','rrhh@textilvm.com','San Juan 780','Villa María','Córdoba','PyME'),
('Servicios IT SF','30-77777777-7','3564-5000007','hola@itsf.com','9 de Julio 15','San Francisco','Córdoba','PyME'),
('Constructora Sur SA','30-88888888-8','358-5000008','info@consursur.com','Bv. Roca 410','Río Cuarto','Córdoba','Gran Empresa');

SET @c_acme   = (SELECT id_cliente FROM cliente WHERE cuit='30-11111111-1' LIMIT 1);
SET @c_pyme   = (SELECT id_cliente FROM cliente WHERE cuit='30-22222222-2' LIMIT 1);
SET @c_cdc    = (SELECT id_cliente FROM cliente WHERE cuit='30-33333333-3' LIMIT 1);
SET @c_ind    = (SELECT id_cliente FROM cliente WHERE cuit='30-44444444-4' LIMIT 1);
SET @c_agro   = (SELECT id_cliente FROM cliente WHERE cuit='30-55555555-5' LIMIT 1);
SET @c_textil = (SELECT id_cliente FROM cliente WHERE cuit='30-66666666-6' LIMIT 1);
SET @c_it     = (SELECT id_cliente FROM cliente WHERE cuit='30-77777777-7' LIMIT 1);
SET @c_const  = (SELECT id_cliente FROM cliente WHERE cuit='30-88888888-8' LIMIT 1);

-- =========================================================
-- 4) Empleados
-- =========================================================
INSERT INTO empleado (id_sucursal,nombre,apellido,dni,cargo,fecha_ingreso,salario) VALUES
(@suc_centro,'María','Gómez','30111222','Oficial de Cuenta','2021-03-01',1800000.00),
(@suc_centro,'Pablo','Suárez','28999888','Analista Créditos','2020-08-15',2100000.00),
(@suc_centro,'Laura','Martínez','31555111','Caja','2022-05-20',1400000.00),
(@suc_norte,'Javier','Romero','27555444','Gerente','2019-01-10',3200000.00),
(@suc_norte,'Sofía','López','32666777','Oficial de Cuenta','2022-02-11',1750000.00),
(@suc_sur,'Carlos','Paz','29888777','Analista Riesgo','2020-11-04',2300000.00),
(@suc_sur,'Valentina','Ríos','33444555','Caja','2023-07-01',1450000.00),
(@suc_este,'Nicolás','Ferreyra','31111999','Oficial de Cuenta','2021-09-14',1850000.00),
(@suc_este,'Ana','Santos','29999111','Analista Créditos','2019-12-02',2200000.00),
(@suc_este,'Bruno','Alvarez','35555777','Gerente','2018-06-18',3600000.00);

SET @e_gomez   = (SELECT id_empleado FROM empleado WHERE dni='30111222' LIMIT 1);
SET @e_suarez  = (SELECT id_empleado FROM empleado WHERE dni='28999888' LIMIT 1);
SET @e_mart    = (SELECT id_empleado FROM empleado WHERE dni='31555111' LIMIT 1);
SET @e_romero  = (SELECT id_empleado FROM empleado WHERE dni='27555444' LIMIT 1);
SET @e_lopez   = (SELECT id_empleado FROM empleado WHERE dni='32666777' LIMIT 1);
SET @e_paz     = (SELECT id_empleado FROM empleado WHERE dni='29888777' LIMIT 1);
SET @e_rios    = (SELECT id_empleado FROM empleado WHERE dni='33444555' LIMIT 1);
SET @e_fer     = (SELECT id_empleado FROM empleado WHERE dni='31111999' LIMIT 1);
SET @e_santos  = (SELECT id_empleado FROM empleado WHERE dni='29999111' LIMIT 1);
SET @e_alv     = (SELECT id_empleado FROM empleado WHERE dni='35555777' LIMIT 1);

-- =========================================================
-- 5) Préstamos (12 préstamos)
-- =========================================================
INSERT INTO prestamo
(id_cliente,id_empleado,id_sucursal,id_tipo_prestamo,id_estado_prestamo,fecha_otorgamiento,monto_original,tasa_interes,plazo_meses)
VALUES
(@c_pyme,  @e_suarez, @suc_centro, @tp_cap_trab,  @ep_vigente,   '2025-01-10', 12000000.00, 85.00, 12),
(@c_acme,  @e_romero, @suc_norte,  @tp_hipo,      @ep_vigente,   '2025-02-05', 80000000.00, 60.00, 24),
(@c_cdc,   @e_gomez,  @suc_centro, @tp_personal,  @ep_vigente,   '2025-03-01',  6000000.00, 95.00,  6),
(@c_ind,   @e_lopez,  @suc_norte,  @tp_comercial, @ep_vigente,   '2025-03-15', 25000000.00, 72.00, 18),
(@c_agro,  @e_paz,    @suc_sur,    @tp_prend,     @ep_vigente,   '2025-04-02', 15000000.00, 78.00, 12),
(@c_textil,@e_gomez,  @suc_centro, @tp_cap_trab,  @ep_vigente,   '2025-04-18',  9000000.00, 88.00, 10),
(@c_it,    @e_fer,    @suc_este,   @tp_personal,  @ep_vigente,   '2025-05-06',  3500000.00, 92.00,  8),
(@c_const, @e_alv,    @suc_este,   @tp_comercial, @ep_vigente,   '2025-05-20', 40000000.00, 70.00, 24),
(@c_pyme,  @e_santos, @suc_este,   @tp_personal,  @ep_vigente,   '2025-06-03',  2500000.00, 98.00,  6),
(@c_cdc,   @e_suarez, @suc_centro, @tp_personal,  @ep_vigente,   '2025-06-21',  1800000.00, 99.00,  4),
(@c_textil,@e_paz,    @suc_sur,    @tp_cap_trab,  @ep_vigente,   '2025-07-10',  6500000.00, 90.00, 12),
(@c_it,    @e_fer,    @suc_este,   @tp_personal,  @ep_vigente,   '2025-08-01',  2200000.00, 96.00,  6);

-- Guardamos IDs de algunos préstamos (por cliente + fecha)
SET @p1 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_pyme  AND fecha_otorgamiento='2025-01-10' LIMIT 1);
SET @p2 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_acme  AND fecha_otorgamiento='2025-02-05' LIMIT 1);
SET @p3 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_cdc   AND fecha_otorgamiento='2025-03-01' LIMIT 1);
SET @p4 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_ind   AND fecha_otorgamiento='2025-03-15' LIMIT 1);
SET @p5 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_agro  AND fecha_otorgamiento='2025-04-02' LIMIT 1);
SET @p6 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_textil AND fecha_otorgamiento='2025-04-18' LIMIT 1);
SET @p7 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_it    AND fecha_otorgamiento='2025-05-06' LIMIT 1);
SET @p8 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_const AND fecha_otorgamiento='2025-05-20' LIMIT 1);
SET @p9 = (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_pyme  AND fecha_otorgamiento='2025-06-03' LIMIT 1);
SET @p10= (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_cdc   AND fecha_otorgamiento='2025-06-21' LIMIT 1);
SET @p11= (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_textil AND fecha_otorgamiento='2025-07-10' LIMIT 1);
SET @p12= (SELECT id_prestamo FROM prestamo WHERE id_cliente=@c_it    AND fecha_otorgamiento='2025-08-01' LIMIT 1);

-- =========================================================
-- 6) Evaluación crediticia (1:1 por préstamo)
-- =========================================================
INSERT INTO evaluacion_crediticia
(id_prestamo,fecha_evaluacion,score,ingreso_declarado,ratio_endeudamiento,resultado,observaciones)
VALUES
(@p1,'2025-01-08',710, 3500000.00,0.320,'APROBADO','Perfil PyME con historial adecuado.'),
(@p2,'2025-02-01',780,25000000.00,0.210,'APROBADO','Gran empresa con buen comportamiento crediticio.'),
(@p3,'2025-02-27',640, 1800000.00,0.480,'CONDICIONADO','Aprobar con garantía adicional.'),
(@p4,'2025-03-12',720, 8200000.00,0.350,'APROBADO','Riesgo medio, documentación completa.'),
(@p5,'2025-03-30',690, 6200000.00,0.420,'APROBADO','Buen historial, garantía prendaria.'),
(@p6,'2025-04-10',655, 2400000.00,0.510,'CONDICIONADO','Ajustar ratio endeudamiento.'),
(@p7,'2025-04-28',700, 1900000.00,0.360,'APROBADO','Cliente IT con facturación estable.'),
(@p8,'2025-05-10',760,12000000.00,0.290,'APROBADO','Constructora con contratos vigentes.'),
(@p9,'2025-05-28',675, 1600000.00,0.470,'CONDICIONADO','Plazo corto recomendado.'),
(@p10,'2025-06-15',610, 1200000.00,0.580,'RECHAZADO','Endeudamiento elevado.'),
(@p11,'2025-06-28',705, 2800000.00,0.390,'APROBADO','Capital de trabajo estacional.'),
(@p12,'2025-07-20',695, 2000000.00,0.410,'APROBADO','Renovación de préstamo.');

-- =========================================================
-- 7) Garantías (algunos préstamos con garantía)
-- =========================================================
INSERT INTO garantia (id_prestamo,tipo_garantia,descripcion,valor_estimado) VALUES
(@p3,'FIANZA','Fianza solidaria de socio gerente',  8000000.00),
(@p2,'HIPOTECA','Hipoteca sobre inmueble industrial',120000000.00),
(@p5,'PRENDA','Prenda sobre maquinaria agrícola',    22000000.00),
(@p8,'OTRA','Seguro de caución',                     15000000.00),
(@p6,'CESION_HABERES','Cesión de cobranzas',          6500000.00);

-- =========================================================
-- 8) Cuotas: generamos planes con el SP
-- =========================================================
CALL sp_generar_cuotas_prestamo(@p1,  12, '2025-02-10');
CALL sp_generar_cuotas_prestamo(@p2,  24, '2025-03-05');
CALL sp_generar_cuotas_prestamo(@p3,   6, '2025-04-01');
CALL sp_generar_cuotas_prestamo(@p4,  18, '2025-04-15');
CALL sp_generar_cuotas_prestamo(@p5,  12, '2025-05-02');
CALL sp_generar_cuotas_prestamo(@p6,  10, '2025-05-18');
CALL sp_generar_cuotas_prestamo(@p7,   8, '2025-06-06');
CALL sp_generar_cuotas_prestamo(@p8,  24, '2025-06-20');
CALL sp_generar_cuotas_prestamo(@p9,   6, '2025-07-03');
CALL sp_generar_cuotas_prestamo(@p10,  4, '2025-07-21');
CALL sp_generar_cuotas_prestamo(@p11, 12, '2025-08-10');
CALL sp_generar_cuotas_prestamo(@p12,  6, '2025-09-01');

-- =========================================================
-- 9) Pagos: registramos algunos pagos (dispara triggers)
-- =========================================================
-- Pagamos la 1ra cuota de p1 y p3
SET @cuota_p1_1 = (SELECT id_cuota FROM cuota_prestamo WHERE id_prestamo=@p1 AND numero_cuota=1 LIMIT 1);
SET @cuota_p3_1 = (SELECT id_cuota FROM cuota_prestamo WHERE id_prestamo=@p3 AND numero_cuota=1 LIMIT 1);

CALL sp_registrar_pago_cuota(@cuota_p1_1, '2025-02-10', (SELECT importe_total FROM cuota_prestamo WHERE id_cuota=@cuota_p1_1), 0.00, 'TRANSFERENCIA');
CALL sp_registrar_pago_cuota(@cuota_p3_1, '2025-04-01', (SELECT importe_total FROM cuota_prestamo WHERE id_cuota=@cuota_p3_1), 0.00, 'HOME_BANKING');

-- Marcamos una cuota como vencida para test de vista de mora / trigger de mora (si lo tienes)
UPDATE cuota_prestamo
SET estado_cuota = 'VENCIDA'
WHERE id_prestamo=@p9 AND numero_cuota=1;