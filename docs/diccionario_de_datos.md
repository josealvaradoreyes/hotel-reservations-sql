# Diccionario de datos

Base de datos `hotel` · 26 tablas · MySQL 8.0

Leyenda: **PK** llave primaria · **FK** llave foránea

## Catálogos

### Catalogo_Genero

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Genero` | `INT(11)` | No | PK | Identificador único del género. |
| `Descripcion_Genero` | `VARCHAR(45)` | No |  | Descripción textual del género. |

### Catalogo_Oferta

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Oferta` | `INT(11)` | No | PK | Identificador de categoría de oferta. |
| `Descripcion_Oferta` | `VARCHAR(45)` | No |  | Descripción textual. |
| `Activo` | `BIT(1)` | No |  | Activo/Inactivo |

### Catalogo_Producto

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Producto` | `INT(11)` | No | PK | Identificador de la categoría de producto. |
| `Descripcion_Producto` | `VARCHAR(45)` | No |  | Nombre de la categoría (Bebidas, Alimentos, etc.). |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |

### Catalogo_Telefono

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Telefono` | `INT(11)` | No | PK | Identificador de tipo de teléfono. |
| `Descripcion` | `VARCHAR(45)` | No |  | Descripción textual. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |

### Catalogo_Tipo_Amenidad

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Tipo_Amenidad` | `INT(11)` | No | PK | Identificador único de amenidad. |
| `Descripcion_Amenidad` | `VARCHAR(45)` | No |  | Descripción textual. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |

### Catalogo_Tipo_Correo

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Tipo_Correo` | `INT(11)` | No | PK | Identificador único. |
| `Descripcion_Correo` | `VARCHAR(45)` | No |  | Estado activo/inactivo. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |

### Catalogo_Tipo_Direccion

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Tipo_Direccion` | `INT(11)` | No | PK | Identificador del tipo de dirección. |
| `Descripcion_Tipo_Direccion` | `VARCHAR(45)` | No |  | Descripción textual. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |

### Catalogo_Tipo_Habitacion

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Catalogo_Tipo_Habitacion` | `INT(11)` | No | PK | Identificador único del tipo de habitación. |
| `Descripcion_Habitacion` | `VARCHAR(255)` | No |  | Descripción textual del tipo de habitación. |
| `Precio_Habitacion` | `DECIMAL(12,2)` | No |  | Precio por noche. |

### Metodo_De_Pago

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Metodo_De_Pago` | `INT(11)` | No | PK | Identificador del método. |
| `Descripcion_Metodo_Pago` | `VARCHAR(45)` | No |  | Descripción del método de pago. |

## Ubicación

### Provincia

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Provincia` | `INT(11)` | No | PK | Identificador de provincia. |
| `Descripcion_Provincia` | `VARCHAR(45)` | No |  | Nombre de la provincia. |
| `Activo` | `BIT(1)` | No |  | Activo/Inactivo |

### Canton

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Canton` | `INT(11)` | No | PK | Identificador de cantón |
| `Descripcion_Canton` | `VARCHAR(45)` | No |  | Nombre del cantón. |
| `Provincia_Provincia` | `INT(11)` | No | PK FK | FK a Provincia. |
| `Activo` | `BIT(1)` | No |  | Activo/Inactivo |

### Distrito

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Distrito` | `INT(11)` | No | PK | Identificador de distrito. |
| `Descripcion_Distrito` | `VARCHAR(45)` | No |  | Nombre del distrito. |
| `Codigo_Postal` | `CHAR(5)` | No |  | Código postal de Costa Rica (5 dígitos). |
| `Canton_Canton` | `INT(11)` | No | PK FK | FK a Canton. |
| `Canton_Provincia_Provincia` | `INT(11)` | No | PK FK | FK a Canton. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |

## Personas y clientes

### Persona

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Cedula` | `INT(11)` | No | PK | Identificador único de la persona. |
| `Nombre` | `VARCHAR(45)` | No |  | Nombre de la persona. |
| `Apellido1` | `VARCHAR(45)` | No |  | Primer apellido de la persona. |
| `Apellido2` | `VARCHAR(45)` | No |  | Segundo apellido de la persona. |
| `Fecha_Nacimiento` | `DATE` | No |  | Fecha de nacimiento. |
| `Catalogo_Genero` | `INT(11)` | No | FK | FK a Catalogo_Genero. |

### Cliente

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Persona_Cedula` | `INT(11)` | No | PK FK | FK a Persona. |
| `ID_Cliente` | `SMALLINT(5) UNSIGNED` | No |  | Código interno del cliente (único). |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo del cliente. |

### Correo

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Correo` | `VARCHAR(255)` | No | PK | Dirección de correo |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |
| `Cliente_Persona_Cedula` | `INT(11)` | No | FK | FK a Cliente. |
| `Catalogo_Tipo_Correo` | `INT(11)` | No | FK | FK a Catalogo_Tipo_Correo. |

### Telefono

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Telefono` | `VARCHAR(15)` | No | PK | Número telefónico, guardado como texto. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |
| `Cliente_Persona_Cedula` | `INT(11)` | No | PK FK | FK a Cliente. |
| `Catalogo_Telefono` | `INT(11)` | No | FK | FK a Catalogo_Telefono. |

### Direccion

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Id_Direccion` | `INT(11)` | No | PK | Identificador único de la dirección (autoincremental). |
| `Direccion` | `VARCHAR(100)` | No |  | Dirección principal (calle, barrio, residencial). |
| `Otras_Senas` | `VARCHAR(100)` | No |  | Otras señas para ubicar la dirección. |
| `Activo` | `BIT(1)` | No |  | Estado activo/inactivo. |
| `Distrito_Distrito` | `INT(11)` | No | FK | FK a Distrito. |
| `Distrito_Canton_Canton` | `INT(11)` | No | FK | FK a Distrito. |
| `Distrito_Canton_Provincia_Provincia` | `INT(11)` | No | FK | FK a Distrito. |
| `Catalogo_Tipo_Direccion` | `INT(11)` | No | FK | FK a Catalogo_Tipo_Direccion. |
| `Cliente_Persona_Cedula` | `INT(11)` | No | FK | FK a Cliente. |

## Hospedaje

### Habitacion

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Habitacion` | `INT(11)` | No | PK | Número o identificador de la habitación. |
| `Activo` | `BIT(1)` | No |  | Indica si está disponible. |
| `Catalogo_Tipo_Habitacion` | `INT(11)` | No | FK | FK a Catalogo_Tipo_Habitacion. |

### Reservacion

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Reservacion` | `INT(11)` | No | PK | Identificador de la reserva. |
| `Fecha_Entrada` | `DATETIME` | No |  | Fecha de inicio. |
| `Fecha_Salida` | `DATETIME` | No |  | Fecha de salida. |
| `Num_Personas` | `TINYINT(3) UNSIGNED` | No |  | Número de personas. |
| `Activo` | `BIT(1)` | No |  | Estado de la reserva (1 = vigente, 0 = cancelada). |
| `Cliente_Persona_Cedula` | `INT(11)` | No | FK | FK a Cliente. |
| `Habitacion_Habitacion` | `INT(11)` | No | FK | FK a Habitacion. |

### Reservacion_Amenidad

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Reservacion_Reservacion` | `INT(11)` | No | PK FK | FK a Reservacion. |
| `Catalogo_Tipo_Amenidad` | `INT(11)` | No | PK FK | FK a Catalogo_Tipo_Amenidad. |

## Productos y ofertas

### Producto

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Producto` | `INT(11)` | No | PK | Identificador del producto. |
| `Costo` | `DECIMAL(12,2)` | No |  | Costo unitario del producto. |
| `Cantidad_Disponible` | `SMALLINT(5) UNSIGNED` | No |  | Unidades disponibles en inventario. |
| `Porcentaje_Ganancia` | `DECIMAL(5,2)` | No |  | Porcentaje de ganancia aplicado sobre el costo. |
| `Catalogo_Producto` | `INT(11)` | No | FK | FK a Catalogo_Producto. |

### Oferta

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Oferta` | `INT(11)` | No | PK | Identificador de la oferta. |
| `Codigo` | `VARCHAR(20)` | No |  | Código de oferta. |
| `Fecha_Inicio` | `DATE` | No |  | Inicio de vigencia. |
| `Fecha_Caducidad` | `DATE` | No |  | Fin de vigencia. |
| `Usos_Max` | `TINYINT(3) UNSIGNED` | No |  | Cantidad máxima de veces que se puede usar la oferta. |
| `Catalogo_Oferta` | `INT(11)` | No | FK | FK a Catalogo_Oferta. |
| `Cliente_Persona_Cedula` | `INT(11)` | No | PK FK | FK a Cliente. |

## Servicios y facturación

### Orden_Servicio

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Orden_Servicio` | `INT(11)` | No | PK | Identificador de la orden de servicio. |
| `Estado` | `BIT(1)` | No |  | Estado actual de la orden. |
| `Fecha_Orden` | `DATETIME` | No |  | Fecha en que se generó. |
| `Total_Orden` | `DECIMAL(12,2)` | No |  | Monto total. |
| `Cliente_Persona_Cedula` | `INT(11)` | No | PK FK | FK a Cliente. |

### Detalle_Orden

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Detalle_Orden` | `INT(11)` | No | PK | Identificador del detalle de la orden. |
| `Cantidad` | `TINYINT(3) UNSIGNED` | No |  | Cantidad solicitada. |
| `Precio_Unitario` | `DECIMAL(12,2)` | No |  | Precio por unidad. |
| `Sub_Total` | `DECIMAL(12,2)` | No |  | Subtotal calculado. |
| `Orden_Servicio` | `INT(11)` | No | FK | FK a Orden_Servicio. |
| `Orden_Servicio_Cliente` | `INT(11)` | No | FK | FK a Orden_Servicio. |
| `Producto_Producto` | `INT(11)` | No | FK | FK a Producto. |

### Factura

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Factura` | `INT(11)` | No | PK | Identificador único. |
| `Fecha` | `DATETIME` | No |  | Fecha de emisión. |
| `Monto` | `DECIMAL(12,2)` | No |  | Total facturado. |
| `Anulado` | `BIT(1)` | No |  | Indica si la factura fue anulada (1) o es válida (0). |
| `Orden_Servicio_Orden_Servicio` | `INT(11)` | No | FK | FK a Orden_Servicio. |
| `Orden_Servicio_Cliente` | `INT(11)` | No | FK | FK a Orden_Servicio. |
| `Metodo_De_Pago` | `INT(11)` | No | FK | FK a Metodo_De_Pago. |

### Factura_Detalle

| Columna | Tipo | Nulo | Llave | Descripción |
|---|---|---|---|---|
| `Factura_Detalle` | `INT(11)` | No | PK | Factura_Factura |
| `Precio` | `DECIMAL(12,2)` | No |  | Precio unitario. |
| `Subtotal` | `DECIMAL(12,2)` | No |  | Monto parcial. |
| `Factura_Factura` | `INT(11)` | No | PK FK | FK a Factura. |
