
USE banco_proyecto;

-- =========================================================
-- ======================= VISTAS ==========================
-- =========================================================

DROP VIEW IF EXISTS vista_prestamos_vigentes;
CREATE VIEW vista_prestamos_vigentes AS
SELECT
    p.id_prestamo,
    p.fecha_otorgamiento,
    p.monto_original,
    p.tasa_interes,
    p.plazo_meses,
    c.nombre_completo,
    c.segmento_cliente,
    s.nombre_sucursal,
    ep.descripcion AS estado_prestamo
FROM prestamo p
JOIN cliente c ON c.id_cliente = p.id_cliente
JOIN sucursal s ON s.id_sucursal = p.id_sucursal
JOIN estado_prestamo ep ON ep.id_estado_prestamo = p.id_estado_prestamo
WHERE ep.descripcion = 'Vigente';


DROP VIEW IF EXISTS vista_prestamos_por_empleado;
CREATE VIEW vista_prestamos_por_empleado AS
SELECT
    e.id_empleado,
    e.nombre,
    e.apellido,
    COUNT(p.id_prestamo) AS cantidad_prestamos,
    COALESCE(SUM(p.monto_original),0) AS total_otorgado
FROM empleado e
LEFT JOIN prestamo p ON p.id_empleado = e.id_empleado
GROUP BY e.id_empleado, e.nombre, e.apellido;


DROP VIEW IF EXISTS vista_cuotas_pendientes;
CREATE VIEW vista_cuotas_pendientes AS
SELECT
    cp.id_cuota,
    cp.numero_cuota,
    cp.fecha_vencimiento,
    cp.importe_total,
    c.nombre_completo,
    p.id_prestamo
FROM cuota_prestamo cp
JOIN prestamo p ON p.id_prestamo = cp.id_prestamo
JOIN cliente c ON c.id_cliente = p.id_cliente
WHERE cp.estado_cuota = 'PENDIENTE';


DROP VIEW IF EXISTS vista_riesgo_crediticio;
CREATE VIEW vista_riesgo_crediticio AS
SELECT
    p.id_prestamo,
    c.nombre_completo,
    ec.score,
    ec.ratio_endeudamiento,
    ec.resultado,
    COUNT(g.id_garantia) AS cantidad_garantias
FROM prestamo p
JOIN cliente c ON c.id_cliente = p.id_cliente
LEFT JOIN evaluacion_crediticia ec ON ec.id_prestamo = p.id_prestamo
LEFT JOIN garantia g ON g.id_prestamo = p.id_prestamo
GROUP BY p.id_prestamo, c.nombre_completo, ec.score, ec.ratio_endeudamiento, ec.resultado;


-- Vista extra 1: mora
DROP VIEW IF EXISTS vista_mora_prestamos;
CREATE VIEW vista_mora_prestamos AS
SELECT 
    p.id_prestamo,
    c.nombre_completo,
    COUNT(cp.id_cuota) AS cuotas_vencidas,
    COALESCE(SUM(cp.importe_total),0) AS monto_vencido
FROM prestamo p
JOIN cliente c ON c.id_cliente = p.id_cliente
JOIN cuota_prestamo cp ON cp.id_prestamo = p.id_prestamo
WHERE cp.estado_cuota = 'VENCIDA'
GROUP BY p.id_prestamo, c.nombre_completo;


-- Vista extra 2: antigüedad del último préstamo por cliente
DROP VIEW IF EXISTS vista_antiguedad_ultimo_prestamo_cliente;
CREATE VIEW vista_antiguedad_ultimo_prestamo_cliente AS
SELECT
    c.id_cliente,
    c.nombre_completo,
    c.segmento_cliente,
    up.fecha_ultimo_prestamo,
    CASE
        WHEN up.fecha_ultimo_prestamo IS NULL THEN NULL
        ELSE TIMESTAMPDIFF(DAY, up.fecha_ultimo_prestamo, CURDATE())
    END AS dias_desde_ultimo_prestamo,
    p.id_prestamo AS id_ultimo_prestamo,
    p.monto_original AS monto_ultimo_prestamo,
    ep.descripcion AS estado_ultimo_prestamo
FROM cliente c
LEFT JOIN (
    SELECT id_cliente, MAX(fecha_otorgamiento) AS fecha_ultimo_prestamo
    FROM prestamo
    GROUP BY id_cliente
) up
    ON up.id_cliente = c.id_cliente
LEFT JOIN prestamo p
    ON p.id_cliente = c.id_cliente
   AND p.fecha_otorgamiento = up.fecha_ultimo_prestamo
LEFT JOIN estado_prestamo ep
    ON ep.id_estado_prestamo = p.id_estado_prestamo;

-- =========================================================
-- ======================= FUNCIONES =======================
-- =========================================================

DROP FUNCTION IF EXISTS fn_estado_general_prestamo;
DELIMITER $$
CREATE FUNCTION fn_estado_general_prestamo(p_id INT)
RETURNS VARCHAR(60)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_estado VARCHAR(60);

    SELECT ep.descripcion
    INTO v_estado
    FROM prestamo p
    JOIN estado_prestamo ep ON ep.id_estado_prestamo = p.id_estado_prestamo
    WHERE p.id_prestamo = p_id;

    RETURN v_estado;
END$$
DELIMITER ;


DROP FUNCTION IF EXISTS fn_calcular_total_interes_prestamo;
DELIMITER $$
CREATE FUNCTION fn_calcular_total_interes_prestamo(p_id INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(15,2);

    SELECT COALESCE(SUM(interes),0)
    INTO v_total
    FROM cuota_prestamo
    WHERE id_prestamo = p_id;

    RETURN v_total;
END$$
DELIMITER ;


DROP FUNCTION IF EXISTS fn_obtener_score_promedio_cliente;
DELIMITER $$
CREATE FUNCTION fn_obtener_score_promedio_cliente(p_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_prom DECIMAL(10,2);

    SELECT AVG(ec.score)
    INTO v_prom
    FROM prestamo p
    JOIN evaluacion_crediticia ec ON ec.id_prestamo = p.id_prestamo
    WHERE p.id_cliente = p_id;

    RETURN COALESCE(v_prom,0);
END$$
DELIMITER ;


DROP FUNCTION IF EXISTS fn_total_pagado_prestamo;
DELIMITER $$
CREATE FUNCTION fn_total_pagado_prestamo(p_id INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(15,2);

    SELECT COALESCE(SUM(pc.importe_pagado + pc.interes_mora),0)
    INTO v_total
    FROM pago_cuota pc
    JOIN cuota_prestamo cp ON cp.id_cuota = pc.id_cuota
    WHERE cp.id_prestamo = p_id;

    RETURN v_total;
END$$
DELIMITER ;


DROP FUNCTION IF EXISTS fn_saldo_pendiente_prestamo;
DELIMITER $$
CREATE FUNCTION fn_saldo_pendiente_prestamo(p_id INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_plan DECIMAL(15,2);
    DECLARE v_pagado DECIMAL(15,2);

    SELECT COALESCE(SUM(importe_total),0)
    INTO v_total_plan
    FROM cuota_prestamo
    WHERE id_prestamo = p_id;

    SET v_pagado = fn_total_pagado_prestamo(p_id);

    RETURN v_total_plan - COALESCE(v_pagado,0);
END$$
DELIMITER ;

-- =========================================================
-- ================== STORED PROCEDURES ====================
-- =========================================================

DROP PROCEDURE IF EXISTS sp_generar_cuotas_prestamo;
DELIMITER $$
CREATE PROCEDURE sp_generar_cuotas_prestamo(
    IN p_id INT,
    IN p_cant INT,
    IN p_fecha DATE
)
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_monto DECIMAL(15,2);
    DECLARE v_tasa DECIMAL(5,2);
    DECLARE v_capital DECIMAL(15,2);
    DECLARE v_interes DECIMAL(15,2);
    DECLARE v_total DECIMAL(15,2);
    DECLARE v_fecha DATE;

    SELECT monto_original, tasa_interes
    INTO v_monto, v_tasa
    FROM prestamo
    WHERE id_prestamo = p_id;

    SET v_capital = ROUND(v_monto / p_cant,2);
    SET v_interes = ROUND((v_monto * (v_tasa/100))/12,2);
    SET v_total = v_capital + v_interes;
    SET v_fecha = p_fecha;

    WHILE i <= p_cant DO
        INSERT INTO cuota_prestamo
        (id_prestamo, numero_cuota, fecha_vencimiento, importe_total, capital, interes, estado_cuota)
        VALUES
        (p_id, i, v_fecha, v_total, v_capital, v_interes, 'PENDIENTE');

        SET v_fecha = DATE_ADD(v_fecha, INTERVAL 1 MONTH);
        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;


DROP PROCEDURE IF EXISTS sp_registrar_pago_cuota;
DELIMITER $$
CREATE PROCEDURE sp_registrar_pago_cuota(
    IN p_id INT,
    IN p_fecha DATE,
    IN p_importe DECIMAL(15,2),
    IN p_mora DECIMAL(15,2),
    IN p_medio ENUM('CAJA','TRANSFERENCIA','DEBITO','HOME_BANKING')
)
BEGIN
    INSERT INTO pago_cuota(id_cuota, fecha_pago, importe_pagado, interes_mora, medio_pago)
    VALUES (p_id, p_fecha, p_importe, COALESCE(p_mora,0), p_medio);

    UPDATE cuota_prestamo
    SET estado_cuota='PAGADA'
    WHERE id_cuota=p_id;
END$$
DELIMITER ;

-- =========================================================
-- ======================= TRIGGERS ========================
-- =========================================================

-- Trigger 1: si se paga la última cuota, se cancela el préstamo
DROP TRIGGER IF EXISTS trg_actualiza_estado_prestamo;
DELIMITER $$
CREATE TRIGGER trg_actualiza_estado_prestamo
AFTER UPDATE ON cuota_prestamo
FOR EACH ROW
BEGIN
    DECLARE v_total INT;
    DECLARE v_pagadas INT;

    IF NEW.estado_cuota='PAGADA' THEN
        SELECT COUNT(*) INTO v_total
        FROM cuota_prestamo
        WHERE id_prestamo=NEW.id_prestamo;

        SELECT COUNT(*) INTO v_pagadas
        FROM cuota_prestamo
        WHERE id_prestamo=NEW.id_prestamo AND estado_cuota='PAGADA';

        IF v_total = v_pagadas THEN
            UPDATE prestamo
            SET id_estado_prestamo =
                (SELECT id_estado_prestamo FROM estado_prestamo WHERE descripcion='Cancelado' LIMIT 1)
            WHERE id_prestamo=NEW.id_prestamo;
        END IF;
    END IF;
END$$
DELIMITER ;

-- Trigger 2: marca cuota como VENCIDA si está pendiente y vencida por fecha (regla de mora)
DROP TRIGGER IF EXISTS trg_marcar_cuota_vencida;
DELIMITER $$
CREATE TRIGGER trg_marcar_cuota_vencida
BEFORE UPDATE ON cuota_prestamo
FOR EACH ROW
BEGIN
    IF NEW.estado_cuota = 'PENDIENTE'
       AND NEW.fecha_vencimiento < CURDATE() THEN
        SET NEW.estado_cuota = 'VENCIDA';
    END IF;
END$$
DELIMITER ;
