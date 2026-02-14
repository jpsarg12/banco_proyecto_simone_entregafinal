
-- 1) Base de datos
DROP DATABASE IF EXISTS banco_proyecto;
CREATE DATABASE banco_proyecto CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE banco_proyecto;

-- 2) Tablas 

CREATE TABLE cliente (
  id_cliente INT NOT NULL AUTO_INCREMENT,
  nombre_completo VARCHAR(100) NOT NULL,
  cuit VARCHAR(20) NOT NULL,
  telefono VARCHAR(30) DEFAULT NULL,
  email VARCHAR(100) DEFAULT NULL,
  direccion VARCHAR(100) DEFAULT NULL,
  ciudad VARCHAR(50) DEFAULT NULL,
  provincia VARCHAR(50) DEFAULT NULL,
  segmento_cliente ENUM('PyME','Gran Empresa') NOT NULL,
  PRIMARY KEY (id_cliente),
  UNIQUE KEY uk_cliente_cuit (cuit)
) ENGINE=InnoDB;

CREATE TABLE sucursal (
  id_sucursal INT NOT NULL AUTO_INCREMENT,
  nombre_sucursal VARCHAR(100) NOT NULL,
  direccion VARCHAR(100) DEFAULT NULL,
  ciudad VARCHAR(50) DEFAULT NULL,
  provincia VARCHAR(50) DEFAULT NULL,
  telefono VARCHAR(30) DEFAULT NULL,
  PRIMARY KEY (id_sucursal)
) ENGINE=InnoDB;

CREATE TABLE tipo_prestamo (
  id_tipo_prestamo INT NOT NULL AUTO_INCREMENT,
  descripcion VARCHAR(60) NOT NULL,
  PRIMARY KEY (id_tipo_prestamo),
  UNIQUE KEY uk_tipo_prestamo_descripcion (descripcion)
) ENGINE=InnoDB;

CREATE TABLE estado_prestamo (
  id_estado_prestamo INT NOT NULL AUTO_INCREMENT,
  descripcion VARCHAR(60) NOT NULL,
  PRIMARY KEY (id_estado_prestamo),
  UNIQUE KEY uk_estado_prestamo_descripcion (descripcion)
) ENGINE=InnoDB;

-- 3) Tablas con dependencias (FK)

CREATE TABLE empleado (
  id_empleado INT NOT NULL AUTO_INCREMENT,
  id_sucursal INT NOT NULL,
  nombre VARCHAR(80) NOT NULL,
  apellido VARCHAR(80) NOT NULL,
  dni VARCHAR(20) NOT NULL,
  cargo VARCHAR(60) DEFAULT NULL,
  fecha_ingreso DATE DEFAULT NULL,
  salario DECIMAL(15,2) DEFAULT NULL,
  PRIMARY KEY (id_empleado),
  UNIQUE KEY uk_empleado_dni (dni),
  KEY ix_empleado_sucursal (id_sucursal),
  CONSTRAINT fk_empleado_sucursal
    FOREIGN KEY (id_sucursal) REFERENCES sucursal (id_sucursal)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE prestamo (
  id_prestamo INT NOT NULL AUTO_INCREMENT,
  id_cliente INT NOT NULL,
  id_empleado INT NOT NULL,
  id_sucursal INT NOT NULL,
  id_tipo_prestamo INT NOT NULL,
  id_estado_prestamo INT NOT NULL,
  fecha_otorgamiento DATE NOT NULL,
  monto_original DECIMAL(15,2) NOT NULL,
  tasa_interes DECIMAL(5,2) NOT NULL,
  plazo_meses INT NOT NULL,
  PRIMARY KEY (id_prestamo),
  KEY ix_prestamo_cliente (id_cliente),
  KEY ix_prestamo_empleado (id_empleado),
  KEY ix_prestamo_sucursal (id_sucursal),
  KEY ix_prestamo_tipo (id_tipo_prestamo),
  KEY ix_prestamo_estado (id_estado_prestamo),
  CONSTRAINT fk_prestamo_cliente
    FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_prestamo_empleado
    FOREIGN KEY (id_empleado) REFERENCES empleado (id_empleado)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_prestamo_sucursal
    FOREIGN KEY (id_sucursal) REFERENCES sucursal (id_sucursal)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_prestamo_tipo
    FOREIGN KEY (id_tipo_prestamo) REFERENCES tipo_prestamo (id_tipo_prestamo)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_prestamo_estado
    FOREIGN KEY (id_estado_prestamo) REFERENCES estado_prestamo (id_estado_prestamo)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Opción A (1 evaluación por préstamo): FK UNIQUE
CREATE TABLE evaluacion_crediticia (
  id_evaluacion INT NOT NULL AUTO_INCREMENT,
  id_prestamo INT NOT NULL,
  fecha_evaluacion DATE NOT NULL,
  score INT NOT NULL,
  ingreso_declarado DECIMAL(15,2) DEFAULT NULL,
  ratio_endeudamiento DECIMAL(6,3) DEFAULT NULL,
  resultado ENUM('APROBADO','RECHAZADO','CONDICIONADO') NOT NULL,
  observaciones VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id_evaluacion),
  UNIQUE KEY uk_evaluacion_prestamo (id_prestamo),
  CONSTRAINT fk_evaluacion_prestamo
    FOREIGN KEY (id_prestamo) REFERENCES prestamo (id_prestamo)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE garantia (
  id_garantia INT NOT NULL AUTO_INCREMENT,
  id_prestamo INT NOT NULL,
  tipo_garantia ENUM('HIPOTECA','PRENDA','FIANZA','CESION_HABERES','OTRA') NOT NULL,
  descripcion VARCHAR(200) DEFAULT NULL,
  valor_estimado DECIMAL(15,2) DEFAULT NULL,
  PRIMARY KEY (id_garantia),
  KEY ix_garantia_prestamo (id_prestamo),
  CONSTRAINT fk_garantia_prestamo
    FOREIGN KEY (id_prestamo) REFERENCES prestamo (id_prestamo)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE cuota_prestamo (
  id_cuota INT NOT NULL AUTO_INCREMENT,
  id_prestamo INT NOT NULL,
  numero_cuota INT NOT NULL,
  fecha_vencimiento DATE NOT NULL,
  importe_total DECIMAL(15,2) NOT NULL,
  capital DECIMAL(15,2) NOT NULL,
  interes DECIMAL(15,2) NOT NULL,
  estado_cuota ENUM('PENDIENTE','PAGADA','VENCIDA') NOT NULL DEFAULT 'PENDIENTE',
  PRIMARY KEY (id_cuota),
  UNIQUE KEY uk_cuota_prestamo (id_prestamo, numero_cuota),
  KEY ix_cuota_prestamo (id_prestamo),
  CONSTRAINT fk_cuota_prestamo
    FOREIGN KEY (id_prestamo) REFERENCES prestamo (id_prestamo)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE pago_cuota (
  id_pago INT NOT NULL AUTO_INCREMENT,
  id_cuota INT NOT NULL,
  fecha_pago DATE NOT NULL,
  importe_pagado DECIMAL(15,2) NOT NULL,
  interes_mora DECIMAL(15,2) DEFAULT 0.00,
  medio_pago ENUM('CAJA','TRANSFERENCIA','DEBITO','HOME_BANKING') NOT NULL,
  PRIMARY KEY (id_pago),
  KEY ix_pago_cuota (id_cuota),
  CONSTRAINT fk_pago_cuota
    FOREIGN KEY (id_cuota) REFERENCES cuota_prestamo (id_cuota)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB;