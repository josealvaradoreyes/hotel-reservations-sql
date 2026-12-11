-- =====================================================================
--  Hotel Reservations DB  |  04_reports_mysql.sql
--  Motor: MySQL 8.0 / MariaDB 10.5+
--  Versión MySQL del reporte JSON (REQ09), para poder ejecutarlo sobre
--  la misma base sin migrar a SQL Server.
-- =====================================================================
USE hotel;

-- GROUP_CONCAT con ORDER BY garantiza el orden del ranking
-- (JSON_ARRAYAGG no admite ORDER BY en MySQL 8).
SET SESSION group_concat_max_len = 1000000;

SELECT CONCAT('{"TopClientes":[',
              GROUP_CONCAT(cliente ORDER BY Total_Facturado DESC SEPARATOR ','),
              ']}') AS reporte_json
FROM (
    SELECT JSON_OBJECT(
             'Cedula',          p.Cedula,
             'Nombre',          p.Nombre,
             'Apellido1',       p.Apellido1,
             'Apellido2',       p.Apellido2,
             'Total_Facturado', t.Total_Facturado,
             'Reservas', (
                 SELECT JSON_ARRAYAGG(JSON_OBJECT(
                          'Reservacion',     r.Reservacion,
                          'Fecha_Entrada',   r.Fecha_Entrada,
                          'Fecha_Salida',    r.Fecha_Salida,
                          'Noches',          DATEDIFF(r.Fecha_Salida, r.Fecha_Entrada),
                          'Habitacion_Id',   h.Habitacion,
                          'Tipo_Habitacion', th.Descripcion_Habitacion,
                          'Tarifa_Base',     th.Precio_Habitacion))
                 FROM Reservacion r
                 JOIN Habitacion               h  ON h.Habitacion = r.Habitacion_Habitacion
                 JOIN Catalogo_Tipo_Habitacion th ON th.Catalogo_Tipo_Habitacion = h.Catalogo_Tipo_Habitacion
                 WHERE r.Cliente_Persona_Cedula = p.Cedula)
           ) AS cliente,
           t.Total_Facturado
    FROM (
        SELECT Orden_Servicio_Cliente AS Cedula, SUM(Monto) AS Total_Facturado
        FROM Factura
        WHERE Anulado = 0
        GROUP BY Orden_Servicio_Cliente
    ) t
    JOIN Persona p ON p.Cedula = t.Cedula
) ranking;
