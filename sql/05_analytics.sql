-- =====================================================================
--  Hotel Reservations DB  |  05_analytics.sql
--  Motor: MySQL 8.0 / MariaDB 10.5+
--  Consultas analíticas y de calidad de datos sobre la base "hotel".
--  Usa CTEs, funciones de ventana, agregaciones y una vista reutilizable.
-- =====================================================================
USE hotel;

-- ---------------------------------------------------------------------
-- Vista base: una fila por estancia con noches e ingreso de hospedaje
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_estancias AS
SELECT
    r.Reservacion,
    r.Cliente_Persona_Cedula                          AS Cedula,
    CONCAT(p.Nombre, ' ', p.Apellido1)                AS Cliente,
    h.Habitacion,
    th.Descripcion_Habitacion                         AS Tipo_Habitacion,
    r.Fecha_Entrada,
    r.Fecha_Salida,
    DATEDIFF(r.Fecha_Salida, r.Fecha_Entrada)         AS Noches,
    th.Precio_Habitacion                              AS Tarifa_Noche,
    DATEDIFF(r.Fecha_Salida, r.Fecha_Entrada) * th.Precio_Habitacion AS Ingreso_Hospedaje
FROM Reservacion r
JOIN Persona                  p  ON p.Cedula = r.Cliente_Persona_Cedula
JOIN Habitacion               h  ON h.Habitacion = r.Habitacion_Habitacion
JOIN Catalogo_Tipo_Habitacion th ON th.Catalogo_Tipo_Habitacion = h.Catalogo_Tipo_Habitacion
WHERE r.Activo = 1;


-- ---------------------------------------------------------------------
-- Q1 · Ingresos de hospedaje por tipo de habitación y su peso en el total
-- ---------------------------------------------------------------------
SELECT
    Tipo_Habitacion,
    COUNT(*)                     AS Reservas,
    SUM(Noches)                  AS Noches_Vendidas,
    SUM(Ingreso_Hospedaje)       AS Ingreso,
    ROUND(100 * SUM(Ingreso_Hospedaje) / SUM(SUM(Ingreso_Hospedaje)) OVER (), 1) AS Pct_Total
FROM vw_estancias
GROUP BY Tipo_Habitacion
ORDER BY Ingreso DESC;


-- ---------------------------------------------------------------------
-- Q2 · Ocupación mensual: noches vendidas vs. noches disponibles
--      (habitaciones activas × días del mes), por mes de entrada
-- ---------------------------------------------------------------------
WITH mensual AS (
    SELECT DATE_FORMAT(Fecha_Entrada, '%Y-%m') AS Mes,
           MAX(DAY(LAST_DAY(Fecha_Entrada)))   AS Dias_Mes,
           SUM(Noches)                         AS Noches_Vendidas,
           SUM(Ingreso_Hospedaje)              AS Ingreso
    FROM vw_estancias
    GROUP BY DATE_FORMAT(Fecha_Entrada, '%Y-%m')
)
SELECT
    m.Mes,
    m.Noches_Vendidas,
    m.Dias_Mes * (SELECT COUNT(*) FROM Habitacion WHERE Activo = 1)        AS Noches_Disponibles,
    ROUND(100 * m.Noches_Vendidas
          / (m.Dias_Mes * (SELECT COUNT(*) FROM Habitacion WHERE Activo = 1)), 1) AS Pct_Ocupacion,
    m.Ingreso,
    -- RevPAR: ingreso por habitación disponible (métrica estándar hotelera)
    ROUND(m.Ingreso / (m.Dias_Mes * (SELECT COUNT(*) FROM Habitacion WHERE Activo = 1)), 2) AS RevPAR
FROM mensual m
ORDER BY m.Mes;


-- ---------------------------------------------------------------------
-- Q3 · Ventas y margen bruto por categoría de producto
--      Margen = (precio de venta − costo) × cantidad
-- ---------------------------------------------------------------------
SELECT
    cp.Descripcion_Producto                                   AS Categoria,
    SUM(d.Cantidad)                                           AS Unidades,
    SUM(d.Sub_Total)                                          AS Ventas,
    SUM((d.Precio_Unitario - pr.Costo) * d.Cantidad)          AS Margen_Bruto,
    ROUND(100 * SUM((d.Precio_Unitario - pr.Costo) * d.Cantidad)
              / NULLIF(SUM(d.Sub_Total), 0), 1)               AS Pct_Margen
FROM Detalle_Orden d
JOIN Producto          pr ON pr.Producto          = d.Producto_Producto
JOIN Catalogo_Producto cp ON cp.Catalogo_Producto = pr.Catalogo_Producto
GROUP BY cp.Descripcion_Producto
ORDER BY Ventas DESC;


-- ---------------------------------------------------------------------
-- Q4 · Valor total por cliente (hospedaje + servicios) con ranking
-- ---------------------------------------------------------------------
WITH hospedaje AS (
    SELECT Cedula, SUM(Ingreso_Hospedaje) AS Hospedaje
    FROM vw_estancias GROUP BY Cedula
),
servicios AS (
    SELECT Orden_Servicio_Cliente AS Cedula, SUM(Monto) AS Servicios
    FROM Factura WHERE Anulado = 0 GROUP BY Orden_Servicio_Cliente
)
SELECT
    RANK() OVER (ORDER BY COALESCE(h.Hospedaje,0) + COALESCE(s.Servicios,0) DESC) AS Ranking,
    CONCAT(p.Nombre, ' ', p.Apellido1, ' ', p.Apellido2)  AS Cliente,
    COALESCE(h.Hospedaje, 0)                              AS Hospedaje,
    COALESCE(s.Servicios, 0)                              AS Servicios,
    COALESCE(h.Hospedaje, 0) + COALESCE(s.Servicios, 0)   AS Valor_Total
FROM Cliente c
JOIN Persona p        ON p.Cedula = c.Persona_Cedula
LEFT JOIN hospedaje h ON h.Cedula = c.Persona_Cedula
LEFT JOIN servicios s ON s.Cedula = c.Persona_Cedula
WHERE c.Activo = 1
ORDER BY Ranking;


-- ---------------------------------------------------------------------
-- Q5 · Clientes por provincia (distribución geográfica)
-- ---------------------------------------------------------------------
SELECT
    pv.Descripcion_Provincia      AS Provincia,
    COUNT(DISTINCT d.Cliente_Persona_Cedula) AS Clientes
FROM Direccion d
JOIN Provincia pv ON pv.Provincia = d.Distrito_Canton_Provincia_Provincia
WHERE d.Activo = 1
GROUP BY pv.Descripcion_Provincia
ORDER BY Clientes DESC, Provincia;


-- ---------------------------------------------------------------------
-- Q6 · Calidad de datos: estas consultas deben devolver 0 filas
-- ---------------------------------------------------------------------

-- 6a) Órdenes cuyo total no coincide con la suma de sus detalles
SELECT o.Orden_Servicio, o.Total_Orden, SUM(d.Sub_Total) AS Suma_Detalles
FROM Orden_Servicio o
JOIN Detalle_Orden d
  ON d.Orden_Servicio = o.Orden_Servicio
 AND d.Orden_Servicio_Cliente = o.Cliente_Persona_Cedula
GROUP BY o.Orden_Servicio, o.Cliente_Persona_Cedula, o.Total_Orden
HAVING o.Total_Orden <> SUM(d.Sub_Total);

-- 6b) Facturas cuyo monto difiere del total de la orden
SELECT f.Factura, f.Monto, o.Total_Orden
FROM Factura f
JOIN Orden_Servicio o
  ON o.Orden_Servicio = f.Orden_Servicio_Orden_Servicio
 AND o.Cliente_Persona_Cedula = f.Orden_Servicio_Cliente
WHERE f.Anulado = 0 AND f.Monto <> o.Total_Orden;

-- 6c) Reservaciones que se traslapan en la misma habitación (doble reserva)
SELECT a.Habitacion_Habitacion AS Habitacion,
       a.Reservacion AS Reserva_A, b.Reservacion AS Reserva_B
FROM Reservacion a
JOIN Reservacion b
  ON  a.Habitacion_Habitacion = b.Habitacion_Habitacion
  AND a.Reservacion < b.Reservacion
  AND a.Fecha_Entrada < b.Fecha_Salida
  AND b.Fecha_Entrada < a.Fecha_Salida
WHERE a.Activo = 1 AND b.Activo = 1;

-- 6d) Ventas con precio distinto al definido por costo + % de ganancia
SELECT d.Detalle_Orden, d.Precio_Unitario,
       ROUND(pr.Costo * (1 + pr.Porcentaje_Ganancia / 100), 2) AS Precio_Esperado
FROM Detalle_Orden d
JOIN Producto pr ON pr.Producto = d.Producto_Producto
WHERE d.Precio_Unitario <> ROUND(pr.Costo * (1 + pr.Porcentaje_Ganancia / 100), 2);
