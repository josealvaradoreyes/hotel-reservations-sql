-- =====================================================================
--  Hotel Reservations DB  |  01_schema.sql
--  Motor: MySQL 8.0 (probado también en MariaDB 10.11)
--  Crea la base de datos "hotel" con 26 tablas en 3FN.
-- =====================================================================

DROP DATABASE IF EXISTS hotel;
CREATE DATABASE hotel CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hotel;

-- ---------------------------------------------------------------------
-- 1) Catálogos
-- ---------------------------------------------------------------------
CREATE TABLE Catalogo_Genero (
  Catalogo_Genero     INT          NOT NULL,
  Descripcion_Genero  VARCHAR(45)  NOT NULL,
  PRIMARY KEY (Catalogo_Genero)
);

CREATE TABLE Catalogo_Tipo_Habitacion (
  Catalogo_Tipo_Habitacion  INT            NOT NULL,
  Descripcion_Habitacion    VARCHAR(255)   NOT NULL,
  Precio_Habitacion         DECIMAL(12,2)  NOT NULL,
  PRIMARY KEY (Catalogo_Tipo_Habitacion),
  CONSTRAINT chk_precio_habitacion CHECK (Precio_Habitacion > 0)
);

CREATE TABLE Catalogo_Tipo_Amenidad (
  Catalogo_Tipo_Amenidad  INT          NOT NULL,
  Descripcion_Amenidad    VARCHAR(45)  NOT NULL,
  Activo                  BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Catalogo_Tipo_Amenidad)
);

CREATE TABLE Catalogo_Producto (
  Catalogo_Producto     INT          NOT NULL,
  Descripcion_Producto  VARCHAR(45)  NOT NULL,
  Activo                BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Catalogo_Producto)
);

CREATE TABLE Catalogo_Tipo_Correo (
  Catalogo_Tipo_Correo  INT          NOT NULL,
  Descripcion_Correo    VARCHAR(45)  NOT NULL,
  Activo                BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Catalogo_Tipo_Correo)
);

CREATE TABLE Catalogo_Telefono (
  Catalogo_Telefono  INT          NOT NULL,
  Descripcion        VARCHAR(45)  NOT NULL,
  Activo             BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Catalogo_Telefono)
);

CREATE TABLE Catalogo_Tipo_Direccion (
  Catalogo_Tipo_Direccion     INT          NOT NULL,
  Descripcion_Tipo_Direccion  VARCHAR(45)  NOT NULL,
  Activo                      BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Catalogo_Tipo_Direccion)
);

CREATE TABLE Catalogo_Oferta (
  Catalogo_Oferta     INT          NOT NULL,
  Descripcion_Oferta  VARCHAR(45)  NOT NULL,
  Activo              BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Catalogo_Oferta)
);

CREATE TABLE Metodo_De_Pago (
  Metodo_De_Pago           INT          NOT NULL,
  Descripcion_Metodo_Pago  VARCHAR(45)  NOT NULL,
  PRIMARY KEY (Metodo_De_Pago)
);

-- ---------------------------------------------------------------------
-- 2) Ubicación geográfica de Costa Rica (Provincia > Cantón > Distrito)
-- ---------------------------------------------------------------------
CREATE TABLE Provincia (
  Provincia              INT          NOT NULL,
  Descripcion_Provincia  VARCHAR(45)  NOT NULL,
  Activo                 BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Provincia)
);

CREATE TABLE Canton (
  Canton               INT          NOT NULL,
  Descripcion_Canton   VARCHAR(45)  NOT NULL,
  Provincia_Provincia  INT          NOT NULL,
  Activo               BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Canton, Provincia_Provincia),
  CONSTRAINT fk_Canton_Provincia
    FOREIGN KEY (Provincia_Provincia) REFERENCES Provincia (Provincia)
);

CREATE TABLE Distrito (
  Distrito                    INT          NOT NULL,
  Descripcion_Distrito        VARCHAR(45)  NOT NULL,
  Codigo_Postal               CHAR(5)      NOT NULL,
  Canton_Canton               INT          NOT NULL,
  Canton_Provincia_Provincia  INT          NOT NULL,
  Activo                      BIT(1)       NOT NULL DEFAULT 1,
  PRIMARY KEY (Distrito, Canton_Canton, Canton_Provincia_Provincia),
  CONSTRAINT fk_Distrito_Canton
    FOREIGN KEY (Canton_Canton, Canton_Provincia_Provincia)
    REFERENCES Canton (Canton, Provincia_Provincia)
);

-- ---------------------------------------------------------------------
-- 3) Personas y clientes
-- ---------------------------------------------------------------------
CREATE TABLE Persona (
  Cedula            INT          NOT NULL,
  Nombre            VARCHAR(45)  NOT NULL,
  Apellido1         VARCHAR(45)  NOT NULL,
  Apellido2         VARCHAR(45)  NOT NULL,
  Fecha_Nacimiento  DATE         NOT NULL,
  Catalogo_Genero   INT          NOT NULL,
  PRIMARY KEY (Cedula),
  CONSTRAINT fk_Persona_Genero
    FOREIGN KEY (Catalogo_Genero) REFERENCES Catalogo_Genero (Catalogo_Genero)
);

-- Cliente es una especialización de Persona (relación 1:1 por cédula)
CREATE TABLE Cliente (
  Persona_Cedula  INT                NOT NULL,
  ID_Cliente      SMALLINT UNSIGNED  NOT NULL,
  Activo          BIT(1)             NOT NULL DEFAULT 1,
  PRIMARY KEY (Persona_Cedula),
  UNIQUE KEY uq_Cliente_ID (ID_Cliente),
  CONSTRAINT fk_Cliente_Persona
    FOREIGN KEY (Persona_Cedula) REFERENCES Persona (Cedula)
);

CREATE TABLE Correo (
  Correo                  VARCHAR(255)  NOT NULL,
  Activo                  BIT(1)        NOT NULL DEFAULT 1,
  Cliente_Persona_Cedula  INT           NOT NULL,
  Catalogo_Tipo_Correo    INT           NOT NULL,
  PRIMARY KEY (Correo),
  CONSTRAINT fk_Correo_Cliente
    FOREIGN KEY (Cliente_Persona_Cedula) REFERENCES Cliente (Persona_Cedula),
  CONSTRAINT fk_Correo_Tipo
    FOREIGN KEY (Catalogo_Tipo_Correo) REFERENCES Catalogo_Tipo_Correo (Catalogo_Tipo_Correo)
);

-- El teléfono se guarda como texto: no se opera aritméticamente y puede
-- llevar ceros iniciales o prefijo internacional.
CREATE TABLE Telefono (
  Telefono                VARCHAR(15)  NOT NULL,
  Activo                  BIT(1)       NOT NULL DEFAULT 1,
  Cliente_Persona_Cedula  INT          NOT NULL,
  Catalogo_Telefono       INT          NOT NULL,
  PRIMARY KEY (Telefono, Cliente_Persona_Cedula),
  CONSTRAINT fk_Telefono_Cliente
    FOREIGN KEY (Cliente_Persona_Cedula) REFERENCES Cliente (Persona_Cedula),
  CONSTRAINT fk_Telefono_Tipo
    FOREIGN KEY (Catalogo_Telefono) REFERENCES Catalogo_Telefono (Catalogo_Telefono)
);

CREATE TABLE Direccion (
  Id_Direccion                         INT           NOT NULL AUTO_INCREMENT,
  Direccion                            VARCHAR(100)  NOT NULL,
  Otras_Senas                          VARCHAR(100)  NOT NULL,
  Activo                               BIT(1)        NOT NULL DEFAULT 1,
  Distrito_Distrito                    INT           NOT NULL,
  Distrito_Canton_Canton               INT           NOT NULL,
  Distrito_Canton_Provincia_Provincia  INT           NOT NULL,
  Catalogo_Tipo_Direccion              INT           NOT NULL,
  Cliente_Persona_Cedula               INT           NOT NULL,
  PRIMARY KEY (Id_Direccion),
  CONSTRAINT fk_Direccion_Distrito
    FOREIGN KEY (Distrito_Distrito, Distrito_Canton_Canton, Distrito_Canton_Provincia_Provincia)
    REFERENCES Distrito (Distrito, Canton_Canton, Canton_Provincia_Provincia),
  CONSTRAINT fk_Direccion_Tipo
    FOREIGN KEY (Catalogo_Tipo_Direccion) REFERENCES Catalogo_Tipo_Direccion (Catalogo_Tipo_Direccion),
  CONSTRAINT fk_Direccion_Cliente
    FOREIGN KEY (Cliente_Persona_Cedula) REFERENCES Cliente (Persona_Cedula)
);

-- ---------------------------------------------------------------------
-- 4) Habitaciones, reservaciones y amenidades
-- ---------------------------------------------------------------------
CREATE TABLE Habitacion (
  Habitacion                INT     NOT NULL,
  Activo                    BIT(1)  NOT NULL DEFAULT 1,
  Catalogo_Tipo_Habitacion  INT     NOT NULL,
  PRIMARY KEY (Habitacion),
  CONSTRAINT fk_Habitacion_Tipo
    FOREIGN KEY (Catalogo_Tipo_Habitacion) REFERENCES Catalogo_Tipo_Habitacion (Catalogo_Tipo_Habitacion)
);

CREATE TABLE Reservacion (
  Reservacion             INT               NOT NULL,
  Fecha_Entrada           DATETIME          NOT NULL,
  Fecha_Salida            DATETIME          NOT NULL,
  Num_Personas            TINYINT UNSIGNED  NOT NULL,
  Activo                  BIT(1)            NOT NULL DEFAULT 1,
  Cliente_Persona_Cedula  INT               NOT NULL,
  Habitacion_Habitacion   INT               NOT NULL,
  PRIMARY KEY (Reservacion),
  KEY idx_Reservacion_Habitacion_Fechas (Habitacion_Habitacion, Fecha_Entrada, Fecha_Salida),
  CONSTRAINT fk_Reservacion_Cliente
    FOREIGN KEY (Cliente_Persona_Cedula) REFERENCES Cliente (Persona_Cedula),
  CONSTRAINT fk_Reservacion_Habitacion
    FOREIGN KEY (Habitacion_Habitacion) REFERENCES Habitacion (Habitacion),
  CONSTRAINT chk_Reservacion_Fechas   CHECK (Fecha_Salida > Fecha_Entrada),
  CONSTRAINT chk_Reservacion_Personas CHECK (Num_Personas BETWEEN 1 AND 10)
);

-- Tabla puente N:M: una reservación puede incluir varias amenidades
-- y una amenidad puede estar en muchas reservaciones.
CREATE TABLE Reservacion_Amenidad (
  Reservacion_Reservacion  INT  NOT NULL,
  Catalogo_Tipo_Amenidad   INT  NOT NULL,
  PRIMARY KEY (Reservacion_Reservacion, Catalogo_Tipo_Amenidad),
  CONSTRAINT fk_ResAmenidad_Reservacion
    FOREIGN KEY (Reservacion_Reservacion) REFERENCES Reservacion (Reservacion),
  CONSTRAINT fk_ResAmenidad_Amenidad
    FOREIGN KEY (Catalogo_Tipo_Amenidad) REFERENCES Catalogo_Tipo_Amenidad (Catalogo_Tipo_Amenidad)
);

-- ---------------------------------------------------------------------
-- 5) Productos y ofertas
-- ---------------------------------------------------------------------
CREATE TABLE Producto (
  Producto             INT                NOT NULL,
  Costo                DECIMAL(12,2)      NOT NULL,
  Cantidad_Disponible  SMALLINT UNSIGNED  NOT NULL,
  Porcentaje_Ganancia  DECIMAL(5,2)       NOT NULL,
  Catalogo_Producto    INT                NOT NULL,
  PRIMARY KEY (Producto),
  CONSTRAINT fk_Producto_Catalogo
    FOREIGN KEY (Catalogo_Producto) REFERENCES Catalogo_Producto (Catalogo_Producto),
  CONSTRAINT chk_Producto_Costo CHECK (Costo >= 0),
  CONSTRAINT chk_Producto_Ganancia CHECK (Porcentaje_Ganancia BETWEEN 0 AND 100)
);

CREATE TABLE Oferta (
  Oferta                  INT               NOT NULL,
  Codigo                  VARCHAR(20)       NOT NULL,
  Fecha_Inicio            DATE              NOT NULL,
  Fecha_Caducidad         DATE              NOT NULL,
  Usos_Max                TINYINT UNSIGNED  NOT NULL,
  Catalogo_Oferta         INT               NOT NULL,
  Cliente_Persona_Cedula  INT               NOT NULL,
  PRIMARY KEY (Oferta, Cliente_Persona_Cedula),
  UNIQUE KEY uq_Oferta_Codigo (Codigo),
  CONSTRAINT fk_Oferta_Catalogo
    FOREIGN KEY (Catalogo_Oferta) REFERENCES Catalogo_Oferta (Catalogo_Oferta),
  CONSTRAINT fk_Oferta_Cliente
    FOREIGN KEY (Cliente_Persona_Cedula) REFERENCES Cliente (Persona_Cedula),
  CONSTRAINT chk_Oferta_Fechas CHECK (Fecha_Caducidad >= Fecha_Inicio)
);

-- ---------------------------------------------------------------------
-- 6) Órdenes de servicio y facturación
-- ---------------------------------------------------------------------
CREATE TABLE Orden_Servicio (
  Orden_Servicio          INT            NOT NULL,
  Estado                  BIT(1)         NOT NULL DEFAULT 1,
  Fecha_Orden             DATETIME       NOT NULL,
  Total_Orden             DECIMAL(12,2)  NOT NULL,
  Cliente_Persona_Cedula  INT            NOT NULL,
  PRIMARY KEY (Orden_Servicio, Cliente_Persona_Cedula),
  CONSTRAINT fk_Orden_Cliente
    FOREIGN KEY (Cliente_Persona_Cedula) REFERENCES Cliente (Persona_Cedula)
);

CREATE TABLE Detalle_Orden (
  Detalle_Orden           INT               NOT NULL,
  Cantidad                TINYINT UNSIGNED  NOT NULL,
  Precio_Unitario         DECIMAL(12,2)     NOT NULL,
  Sub_Total               DECIMAL(12,2)     NOT NULL,
  Orden_Servicio          INT               NOT NULL,
  Orden_Servicio_Cliente  INT               NOT NULL,
  Producto_Producto       INT               NOT NULL,
  PRIMARY KEY (Detalle_Orden),
  CONSTRAINT fk_Detalle_Orden
    FOREIGN KEY (Orden_Servicio, Orden_Servicio_Cliente)
    REFERENCES Orden_Servicio (Orden_Servicio, Cliente_Persona_Cedula),
  CONSTRAINT fk_Detalle_Producto
    FOREIGN KEY (Producto_Producto) REFERENCES Producto (Producto),
  CONSTRAINT chk_Detalle_Cantidad CHECK (Cantidad > 0),
  CONSTRAINT chk_Detalle_Subtotal CHECK (Sub_Total = Cantidad * Precio_Unitario)
);

CREATE TABLE Factura (
  Factura                        INT            NOT NULL,
  Fecha                          DATETIME       NOT NULL,
  Monto                          DECIMAL(12,2)  NOT NULL,
  Anulado                        BIT(1)         NOT NULL DEFAULT 0,
  Orden_Servicio_Orden_Servicio  INT            NOT NULL,
  Orden_Servicio_Cliente         INT            NOT NULL,
  Metodo_De_Pago                 INT            NOT NULL,
  PRIMARY KEY (Factura),
  CONSTRAINT fk_Factura_Orden
    FOREIGN KEY (Orden_Servicio_Orden_Servicio, Orden_Servicio_Cliente)
    REFERENCES Orden_Servicio (Orden_Servicio, Cliente_Persona_Cedula),
  CONSTRAINT fk_Factura_Metodo
    FOREIGN KEY (Metodo_De_Pago) REFERENCES Metodo_De_Pago (Metodo_De_Pago)
);

CREATE TABLE Factura_Detalle (
  Factura_Detalle  INT            NOT NULL,
  Precio           DECIMAL(12,2)  NOT NULL,
  Subtotal         DECIMAL(12,2)  NOT NULL,
  Factura_Factura  INT            NOT NULL,
  PRIMARY KEY (Factura_Detalle, Factura_Factura),
  CONSTRAINT fk_FacturaDetalle_Factura
    FOREIGN KEY (Factura_Factura) REFERENCES Factura (Factura)
);
