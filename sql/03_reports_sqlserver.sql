-- =====================================================================
--  Hotel Reservations DB  |  03_reports_sqlserver.sql
--  Motor: SQL Server 2016+ (T-SQL)
--  Reportes exportados a XML (REQ08) y JSON (REQ09).
--  Requiere las mismas tablas y datos que 01_schema.sql / 02_seed.sql,
--  migrados a SQL Server.
-- =====================================================================

-- ---------------------------------------------------------------------
-- REQ08 · Reporte de facturación por cliente en XML
--   Para cada factura no anulada muestra los datos del cliente, el total
--   facturado y el detalle de los productos consumidos.
--   Parámetro opcional: @Cedula (NULL = todos los clientes).
-- ---------------------------------------------------------------------
DECLARE @Cedula INT = 101010101;

SELECT
    p.Cedula,
    p.Nombre,
    p.Apellido1,
    p.Apellido2,
    f.Fecha  AS Fecha_Factura,
    f.Monto  AS Total_Facturado,
    (
        SELECT
            cp.Descripcion_Producto AS Producto,
            d.Cantidad,
            d.Precio_Unitario,
            d.Sub_Total
        FROM Detalle_Orden d
        JOIN Producto          pr ON pr.Producto          = d.Producto_Producto
        JOIN Catalogo_Producto cp ON cp.Catalogo_Producto = pr.Catalogo_Producto
        WHERE d.Orden_Servicio         = f.Orden_Servicio_Orden_Servicio
          AND d.Orden_Servicio_Cliente = f.Orden_Servicio_Cliente
        FOR XML PATH('Detalle'), TYPE
    ) AS Detalles_Consumidos
FROM Factura f
JOIN Persona p ON p.Cedula = f.Orden_Servicio_Cliente
WHERE f.Anulado = 0
  AND (@Cedula IS NULL OR p.Cedula = @Cedula)
ORDER BY f.Fecha
FOR XML PATH('Cliente'), ROOT('Reporte');


-- ---------------------------------------------------------------------
-- REQ09 · Top de clientes por monto facturado en JSON
--   Ordena a los clientes por total facturado (facturas no anuladas) e
--   incluye, anidadas, sus reservaciones con noches y tarifa base.
-- ---------------------------------------------------------------------
SELECT
    p.Cedula,
    p.Nombre,
    p.Apellido1,
    p.Apellido2,
    t.Total_Facturado,
    (
        SELECT
            r.Reservacion,
            r.Fecha_Entrada,
            r.Fecha_Salida,
            DATEDIFF(DAY, r.Fecha_Entrada, r.Fecha_Salida) AS Noches,
            h.Habitacion                AS Habitacion_Id,
            th.Descripcion_Habitacion   AS Tipo_Habitacion,
            th.Precio_Habitacion        AS Tarifa_Base
        FROM Reservacion r
        JOIN Habitacion               h  ON h.Habitacion = r.Habitacion_Habitacion
        JOIN Catalogo_Tipo_Habitacion th ON th.Catalogo_Tipo_Habitacion = h.Catalogo_Tipo_Habitacion
        WHERE r.Cliente_Persona_Cedula = p.Cedula
        ORDER BY r.Fecha_Entrada
        FOR JSON PATH
    ) AS Reservas
FROM (
    SELECT Orden_Servicio_Cliente AS Cedula, SUM(Monto) AS Total_Facturado
    FROM Factura
    WHERE Anulado = 0
    GROUP BY Orden_Servicio_Cliente
) t
JOIN Persona p ON p.Cedula = t.Cedula
ORDER BY t.Total_Facturado DESC
FOR JSON PATH, ROOT('TopClientes');
