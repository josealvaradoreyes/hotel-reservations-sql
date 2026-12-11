-- =====================================================================
--  Hotel Reservations DB  |  02_seed.sql
--  Datos de prueba: al menos 5 registros por entidad (REQ07).
--  Todos los nombres, cédulas, correos y teléfonos son ficticios.
-- =====================================================================
USE hotel;

-- ---------------------------------------------------------------------
-- 1) Catálogos
-- ---------------------------------------------------------------------
INSERT INTO Catalogo_Genero (Catalogo_Genero, Descripcion_Genero) VALUES
(1,'Masculino'),(2,'Femenino'),(3,'No Binario'),(4,'Prefiere no decir'),(5,'Otro');

INSERT INTO Catalogo_Tipo_Habitacion (Catalogo_Tipo_Habitacion, Descripcion_Habitacion, Precio_Habitacion) VALUES
(1,'Habitación Sencilla', 35000.00),
(2,'Habitación Doble',    50000.00),
(3,'Suite Junior',        80000.00),
(4,'Suite Presidencial', 150000.00),
(5,'Habitación Familiar', 95000.00);

INSERT INTO Catalogo_Tipo_Amenidad (Catalogo_Tipo_Amenidad, Descripcion_Amenidad, Activo) VALUES
(1,'Aire Acondicionado',1),(2,'Cama King',1),(3,'Baño Privado',1),(4,'Refrigerador',1),(5,'Vista al mar',1);

INSERT INTO Catalogo_Producto (Catalogo_Producto, Descripcion_Producto, Activo) VALUES
(1,'Bebidas',1),(2,'Alimentos',1),(3,'Snacks',1),(4,'Postres',1),(5,'Servicios Especiales',1);

INSERT INTO Catalogo_Tipo_Correo (Catalogo_Tipo_Correo, Descripcion_Correo, Activo) VALUES
(1,'Personal',1),(2,'Trabajo',1),(3,'Facturación',1),(4,'Reservas',1),(5,'Otro',1);

INSERT INTO Catalogo_Telefono (Catalogo_Telefono, Descripcion, Activo) VALUES
(1,'Celular',1),(2,'Casa',1),(3,'Trabajo',1),(4,'WhatsApp',1),(5,'Fax',1);

INSERT INTO Catalogo_Tipo_Direccion (Catalogo_Tipo_Direccion, Descripcion_Tipo_Direccion, Activo) VALUES
(1,'Residencia',1),(2,'Trabajo',1),(3,'Facturación',1),(4,'Temporal',1),(5,'Otro',1);

INSERT INTO Catalogo_Oferta (Catalogo_Oferta, Descripcion_Oferta, Activo) VALUES
(1,'Descuento Temporada Baja',1),
(2,'Promoción Fin de Semana',1),
(3,'Oferta Especial Navidad',1),
(4,'Paquete Luna de Miel',1),
(5,'Cliente Frecuente',1);

INSERT INTO Metodo_De_Pago (Metodo_De_Pago, Descripcion_Metodo_Pago) VALUES
(1,'Efectivo'),(2,'Tarjeta de Crédito'),(3,'Tarjeta de Débito'),(4,'Transferencia Bancaria'),(5,'Pago en Línea');

-- ---------------------------------------------------------------------
-- 2) Ubicaciones
-- ---------------------------------------------------------------------
INSERT INTO Provincia (Provincia, Descripcion_Provincia, Activo) VALUES
(1,'San José',1),(2,'Alajuela',1),(3,'Cartago',1),(4,'Heredia',1),(5,'Puntarenas',1);

INSERT INTO Canton (Canton, Descripcion_Canton, Provincia_Provincia, Activo) VALUES
(1,'San José',1,1),(2,'Escazú',1,1),(3,'Alajuela',2,1),(4,'Cartago',3,1),(5,'Heredia',4,1);

INSERT INTO Distrito (Distrito, Descripcion_Distrito, Codigo_Postal, Canton_Canton, Canton_Provincia_Provincia, Activo) VALUES
(1,'Carmen',         '10101',1,1,1),
(2,'San Rafael',     '10203',2,1,1),
(3,'Alajuela',       '20101',3,2,1),
(4,'Oriental',       '30101',4,3,1),
(5,'Heredia',        '40101',5,4,1);

-- ---------------------------------------------------------------------
-- 3) Personas, clientes, contacto y dirección
-- ---------------------------------------------------------------------
INSERT INTO Persona (Cedula, Nombre, Apellido1, Apellido2, Fecha_Nacimiento, Catalogo_Genero) VALUES
(101010101,'Carlos','Fernández','Rojas',  '1985-04-15',1),
(102020202,'María', 'González', 'López',  '1990-09-20',2),
(103030303,'José',  'Ramírez',  'Vargas', '1978-02-05',1),
(104040404,'Ana',   'Soto',     'Mora',   '1995-12-10',2),
(105050505,'Luis',  'Pérez',    'Jiménez','1988-07-25',1);

INSERT INTO Cliente (Persona_Cedula, ID_Cliente, Activo) VALUES
(101010101,1,1),(102020202,2,1),(103030303,3,1),(104040404,4,1),(105050505,5,1);

INSERT INTO Correo (Correo, Activo, Cliente_Persona_Cedula, Catalogo_Tipo_Correo) VALUES
('carlosf@example.com',       1,101010101,1),
('maria.gonzalez@example.com',1,102020202,2),
('jose.rv@example.com',       1,103030303,1),
('ana_soto@example.com',      1,104040404,1),
('luisperez@example.com',     1,105050505,1);

INSERT INTO Telefono (Telefono, Activo, Cliente_Persona_Cedula, Catalogo_Telefono) VALUES
('88887777',1,101010101,1),
('22776655',1,102020202,2),
('87654321',1,103030303,4),
('88889999',1,104040404,1),
('22334455',1,105050505,2);

INSERT INTO Direccion (Direccion, Otras_Senas, Activo,
  Distrito_Distrito, Distrito_Canton_Canton, Distrito_Canton_Provincia_Provincia,
  Catalogo_Tipo_Direccion, Cliente_Persona_Cedula) VALUES
('Av. Central, San José',      'Frente al parque central',    1, 1,1,1, 1,101010101),
('Residencial Los Laureles, Escazú', 'Casa color celeste',          1, 2,2,1, 1,102020202),
('Barrio San José, Alajuela',  'Frente al supermercado',      1, 3,3,2, 1,103030303),
('Centro de Cartago',          'Contiguo a la iglesia',       1, 4,4,3, 1,104040404),
('Heredia Centro',             'Esquina noreste del parque',  1, 5,5,4, 1,105050505);

-- ---------------------------------------------------------------------
-- 4) Habitaciones, reservaciones y amenidades
-- ---------------------------------------------------------------------
INSERT INTO Habitacion (Habitacion, Activo, Catalogo_Tipo_Habitacion) VALUES
(1,1,1),(2,1,2),(3,1,3),(4,1,4),(5,1,5);

INSERT INTO Reservacion (Reservacion, Fecha_Entrada, Fecha_Salida, Num_Personas, Activo,
  Cliente_Persona_Cedula, Habitacion_Habitacion) VALUES
(1,'2025-08-15 14:00:00','2025-08-20 11:00:00',2,1,101010101,1),
(2,'2025-08-18 14:00:00','2025-08-22 11:00:00',2,1,102020202,2),
(3,'2025-09-05 14:00:00','2025-09-10 11:00:00',1,1,103030303,3),
(4,'2025-09-15 14:00:00','2025-09-18 11:00:00',3,1,104040404,4),
(5,'2025-10-01 14:00:00','2025-10-05 11:00:00',2,1,105050505,5);

INSERT INTO Reservacion_Amenidad (Reservacion_Reservacion, Catalogo_Tipo_Amenidad) VALUES
(1,1),(2,3),(3,4),(4,5),(4,2),(5,5),(5,1);

-- ---------------------------------------------------------------------
-- 5) Productos y ofertas
-- ---------------------------------------------------------------------
-- Precio de venta = Costo × (1 + Porcentaje_Ganancia / 100)
INSERT INTO Producto (Producto, Costo, Cantidad_Disponible, Porcentaje_Ganancia, Catalogo_Producto) VALUES
(1, 1500.00, 50,30.00,1),   -- venta  1 950
(2, 4000.00, 30,25.00,2),   -- venta  5 000
(3,  600.00,100,50.00,3),   -- venta    900
(4, 1750.00, 20,40.00,4),   -- venta  2 450
(5,25000.00, 10,20.00,5);   -- venta 30 000

INSERT INTO Oferta (Oferta, Codigo, Fecha_Inicio, Fecha_Caducidad, Usos_Max, Catalogo_Oferta, Cliente_Persona_Cedula) VALUES
(1,'OF001','2025-06-01','2025-06-30',1,1,101010101),
(2,'OF002','2025-07-01','2025-07-15',1,2,102020202),
(3,'OF003','2025-12-20','2025-12-31',1,3,103030303),
(4,'OF004','2025-08-01','2025-08-10',1,4,104040404),
(5,'OF005','2025-09-01','2025-09-30',1,5,105050505);

-- ---------------------------------------------------------------------
-- 6) Órdenes, detalles y facturación
--    Sub_Total = Cantidad * Precio_Unitario; Monto de factura = Total_Orden
-- ---------------------------------------------------------------------
INSERT INTO Orden_Servicio (Orden_Servicio, Estado, Fecha_Orden, Total_Orden, Cliente_Persona_Cedula) VALUES
(1,1,'2025-08-16 15:00:00', 1950.00,101010101),
(2,1,'2025-08-19 11:30:00',10000.00,102020202),
(3,1,'2025-09-06 19:10:00', 2700.00,103030303),
(4,1,'2025-09-16 18:05:00', 4900.00,104040404),
(5,1,'2025-10-02 22:00:00',60000.00,105050505);

INSERT INTO Detalle_Orden (Detalle_Orden, Cantidad, Precio_Unitario, Sub_Total,
  Orden_Servicio, Orden_Servicio_Cliente, Producto_Producto) VALUES
(1,1, 1950.00, 1950.00,1,101010101,1),
(2,2, 5000.00,10000.00,2,102020202,2),
(3,3,  900.00, 2700.00,3,103030303,3),
(4,2, 2450.00, 4900.00,4,104040404,4),
(5,2,30000.00,60000.00,5,105050505,5);

INSERT INTO Factura (Factura, Fecha, Monto, Anulado,
  Orden_Servicio_Orden_Servicio, Orden_Servicio_Cliente, Metodo_De_Pago) VALUES
(1,'2025-08-16 15:10:00', 1950.00,0,1,101010101,2),
(2,'2025-08-19 11:40:00',10000.00,0,2,102020202,1),
(3,'2025-09-06 19:20:00', 2700.00,0,3,103030303,3),
(4,'2025-09-16 18:15:00', 4900.00,0,4,104040404,4),
(5,'2025-10-02 22:10:00',60000.00,0,5,105050505,2);

INSERT INTO Factura_Detalle (Factura_Detalle, Precio, Subtotal, Factura_Factura) VALUES
(1, 1950.00, 1950.00,1),
(2, 5000.00,10000.00,2),
(3,  900.00, 2700.00,3),
(4, 2450.00, 4900.00,4),
(5,30000.00,60000.00,5);
