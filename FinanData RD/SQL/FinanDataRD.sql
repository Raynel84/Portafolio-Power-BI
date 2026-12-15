
/* ============================================================
   PROYECTO: FINANDATA RD
   Análisis de clientes y rentabilidad de una entidad financiera
   Motor: Microsoft SQL Server
   Datos: completamente ficticios
   ============================================================ */

IF DB_ID('FinanDataRD') IS NULL
BEGIN
    CREATE DATABASE FinanDataRD;
END;
GO

USE FinanDataRD;
GO

/* ============================================================
   1. TABLA: SUCURSALES
   ============================================================ */

IF OBJECT_ID('dbo.Sucursales', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Sucursales
    (
        IdSucursal INT IDENTITY(1,1) PRIMARY KEY,
        NombreSucursal VARCHAR(100) NOT NULL,
        Provincia VARCHAR(80) NOT NULL,
        FechaApertura DATE NOT NULL,
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN ('Activa', 'Inactiva'))
    );
END;
GO

/* ============================================================
   2. TABLA: CLIENTES
   ============================================================ */

IF OBJECT_ID('dbo.Clientes', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Clientes
    (
        IdCliente INT IDENTITY(1,1) PRIMARY KEY,
        Documento VARCHAR(20) NOT NULL UNIQUE,
        Nombres VARCHAR(100) NOT NULL,
        Apellidos VARCHAR(100) NOT NULL,
        FechaNacimiento DATE NOT NULL,
        Sexo CHAR(1) NOT NULL
            CHECK (Sexo IN ('M', 'F')),
        Provincia VARCHAR(80) NOT NULL,
        FechaRegistro DATE NOT NULL,
        Segmento VARCHAR(30) NOT NULL
            CHECK (Segmento IN
                ('Personal', 'Preferencial', 'Premium')),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN ('Activo', 'Inactivo'))
    );
END;
GO

/* ============================================================
   3. TABLA: EMPLEADOS
   ============================================================ */

IF OBJECT_ID('dbo.Empleados', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Empleados
    (
        IdEmpleado INT IDENTITY(1,1) PRIMARY KEY,
        Nombres VARCHAR(100) NOT NULL,
        Apellidos VARCHAR(100) NOT NULL,
        Cargo VARCHAR(80) NOT NULL,
        IdSucursal INT NOT NULL,
        FechaContratacion DATE NOT NULL,
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN ('Activo', 'Inactivo')),

        CONSTRAINT FK_Empleados_Sucursales
            FOREIGN KEY (IdSucursal)
            REFERENCES dbo.Sucursales(IdSucursal)
    );
END;
GO

/* ============================================================
   4. TABLA: PRODUCTOS FINANCIEROS
   ============================================================ */

IF OBJECT_ID('dbo.Productos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Productos
    (
        IdProducto INT IDENTITY(1,1) PRIMARY KEY,
        NombreProducto VARCHAR(100) NOT NULL,
        TipoProducto VARCHAR(30) NOT NULL
            CHECK (TipoProducto IN
                ('Cuenta', 'Prestamo', 'Tarjeta')),
        TasaInteres DECIMAL(5,2) NOT NULL
            CHECK (TasaInteres >= 0),
        ComisionMensual DECIMAL(12,2) NOT NULL
            DEFAULT 0 CHECK (ComisionMensual >= 0),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN ('Activo', 'Inactivo'))
    );
END;
GO

/* ============================================================
   5. TABLA: CUENTAS
   ============================================================ */

IF OBJECT_ID('dbo.Cuentas', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Cuentas
    (
        IdCuenta INT IDENTITY(1,1) PRIMARY KEY,
        NumeroCuenta VARCHAR(20) NOT NULL UNIQUE,
        IdCliente INT NOT NULL,
        IdProducto INT NOT NULL,
        IdSucursal INT NOT NULL,
        IdEmpleado INT NOT NULL,
        FechaApertura DATE NOT NULL,
        Saldo DECIMAL(15,2) NOT NULL
            DEFAULT 0 CHECK (Saldo >= 0),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN
                ('Activa', 'Inactiva', 'Bloqueada')),

        CONSTRAINT FK_Cuentas_Clientes
            FOREIGN KEY (IdCliente)
            REFERENCES dbo.Clientes(IdCliente),

        CONSTRAINT FK_Cuentas_Productos
            FOREIGN KEY (IdProducto)
            REFERENCES dbo.Productos(IdProducto),

        CONSTRAINT FK_Cuentas_Sucursales
            FOREIGN KEY (IdSucursal)
            REFERENCES dbo.Sucursales(IdSucursal),

        CONSTRAINT FK_Cuentas_Empleados
            FOREIGN KEY (IdEmpleado)
            REFERENCES dbo.Empleados(IdEmpleado)
    );
END;
GO

/* ============================================================
   6. TABLA: PRESTAMOS
   ============================================================ */

IF OBJECT_ID('dbo.Prestamos', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Prestamos
    (
        IdPrestamo INT IDENTITY(1,1) PRIMARY KEY,
        NumeroPrestamo VARCHAR(20) NOT NULL UNIQUE,
        IdCliente INT NOT NULL,
        IdProducto INT NOT NULL,
        IdSucursal INT NOT NULL,
        IdEmpleado INT NOT NULL,
        FechaDesembolso DATE NOT NULL,
        MontoOriginal DECIMAL(15,2) NOT NULL
            CHECK (MontoOriginal > 0),
        TasaInteres DECIMAL(5,2) NOT NULL
            CHECK (TasaInteres >= 0),
        PlazoMeses INT NOT NULL
            CHECK (PlazoMeses > 0),
        SaldoPendiente DECIMAL(15,2) NOT NULL
            CHECK (SaldoPendiente >= 0),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN
                ('Activo', 'Pagado', 'Atrasado')),

        CONSTRAINT FK_Prestamos_Clientes
            FOREIGN KEY (IdCliente)
            REFERENCES dbo.Clientes(IdCliente),

        CONSTRAINT FK_Prestamos_Productos
            FOREIGN KEY (IdProducto)
            REFERENCES dbo.Productos(IdProducto),

        CONSTRAINT FK_Prestamos_Sucursales
            FOREIGN KEY (IdSucursal)
            REFERENCES dbo.Sucursales(IdSucursal),

        CONSTRAINT FK_Prestamos_Empleados
            FOREIGN KEY (IdEmpleado)
            REFERENCES dbo.Empleados(IdEmpleado)
    );
END;
GO

/* ============================================================
   7. TABLA: TARJETAS
   ============================================================ */

IF OBJECT_ID('dbo.Tarjetas', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tarjetas
    (
        IdTarjeta INT IDENTITY(1,1) PRIMARY KEY,
        NumeroTarjeta VARCHAR(20) NOT NULL UNIQUE,
        IdCliente INT NOT NULL,
        IdProducto INT NOT NULL,
        FechaEmision DATE NOT NULL,
        FechaVencimiento DATE NOT NULL,
        LimiteCredito DECIMAL(15,2) NOT NULL
            CHECK (LimiteCredito > 0),
        BalanceUtilizado DECIMAL(15,2) NOT NULL
            DEFAULT 0 CHECK (BalanceUtilizado >= 0),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN
                ('Activa', 'Inactiva', 'Bloqueada')),

        CONSTRAINT FK_Tarjetas_Clientes
            FOREIGN KEY (IdCliente)
            REFERENCES dbo.Clientes(IdCliente),

        CONSTRAINT FK_Tarjetas_Productos
            FOREIGN KEY (IdProducto)
            REFERENCES dbo.Productos(IdProducto)
    );
END;
GO

/* ============================================================
   8. TABLA: TRANSACCIONES
   ============================================================ */

IF OBJECT_ID('dbo.Transacciones', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Transacciones
    (
        IdTransaccion INT IDENTITY(1,1) PRIMARY KEY,
        IdCuenta INT NOT NULL,
        FechaTransaccion DATETIME2 NOT NULL,
        TipoTransaccion VARCHAR(25) NOT NULL
            CHECK (TipoTransaccion IN
                ('Deposito', 'Retiro', 'Transferencia',
                 'Pago', 'Interes', 'Comision')),
        Monto DECIMAL(15,2) NOT NULL
            CHECK (Monto > 0),
        IngresoInteres DECIMAL(12,2) NOT NULL
            DEFAULT 0 CHECK (IngresoInteres >= 0),
        IngresoComision DECIMAL(12,2) NOT NULL
            DEFAULT 0 CHECK (IngresoComision >= 0),
        CostoOperacion DECIMAL(12,2) NOT NULL
            DEFAULT 0 CHECK (CostoOperacion >= 0),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN
                ('Completada', 'Pendiente', 'Rechazada')),
        Descripcion VARCHAR(200),

        CONSTRAINT FK_Transacciones_Cuentas
            FOREIGN KEY (IdCuenta)
            REFERENCES dbo.Cuentas(IdCuenta)
    );
END;
GO

/* ============================================================
   9. TABLA: PAGOS DE PRESTAMOS
   ============================================================ */

IF OBJECT_ID('dbo.PagosPrestamo', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.PagosPrestamo
    (
        IdPago INT IDENTITY(1,1) PRIMARY KEY,
        IdPrestamo INT NOT NULL,
        FechaPago DATE NOT NULL,
        CapitalPagado DECIMAL(15,2) NOT NULL
            CHECK (CapitalPagado >= 0),
        InteresPagado DECIMAL(15,2) NOT NULL
            CHECK (InteresPagado >= 0),
        CargoMora DECIMAL(12,2) NOT NULL
            DEFAULT 0 CHECK (CargoMora >= 0),
        Estado VARCHAR(15) NOT NULL
            CHECK (Estado IN
                ('Pagado', 'Pendiente', 'Atrasado')),

        CONSTRAINT FK_PagosPrestamo_Prestamos
            FOREIGN KEY (IdPrestamo)
            REFERENCES dbo.Prestamos(IdPrestamo)
    );
END;
GO

/* ============================================================
   10. DATOS DE EJEMPLO: SUCURSALES
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Sucursales)
BEGIN
    INSERT INTO dbo.Sucursales
        (NombreSucursal, Provincia, FechaApertura, Estado)
    VALUES
        ('Sucursal Central', 'Distrito Nacional', '2010-01-15', 'Activa'),
        ('Sucursal Santiago', 'Santiago', '2012-05-20', 'Activa'),
        ('Sucursal San Cristobal', 'San Cristobal', '2015-08-10', 'Activa'),
        ('Sucursal La Romana', 'La Romana', '2018-03-12', 'Activa');
END;
GO

SELECT * FROM dbo.Sucursales;
/* ============================================================
   11. DATOS DE EJEMPLO: CLIENTES
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Clientes)
BEGIN
    INSERT INTO dbo.Clientes
        (Documento, Nombres, Apellidos, FechaNacimiento,
         Sexo, Provincia, FechaRegistro, Segmento, Estado)
    VALUES
        ('FDR-0001', 'Ana', 'Martinez', '1985-04-12', 'F',
         'Distrito Nacional', '2021-01-10', 'Premium', 'Activo'),
        ('FDR-0002', 'Carlos', 'Rodriguez', '1990-08-23', 'M',
         'Santiago', '2022-03-15', 'Personal', 'Activo'),
        ('FDR-0003', 'Maria', 'Fernandez', '1978-11-05', 'F',
         'San Cristobal', '2020-06-20', 'Preferencial', 'Activo'),
        ('FDR-0004', 'Jose', 'Ramirez', '1982-02-17', 'M',
         'La Romana', '2023-02-12', 'Personal', 'Activo'),
        ('FDR-0005', 'Laura', 'Perez', '1995-07-30', 'F',
         'Distrito Nacional', '2024-01-05', 'Personal', 'Activo'),
        ('FDR-0006', 'Miguel', 'Sanchez', '1975-09-14', 'M',
         'Santiago', '2019-09-22', 'Premium', 'Activo'),
        ('FDR-0007', 'Rosa', 'Jimenez', '1988-12-02', 'F',
         'San Cristobal', '2021-11-08', 'Preferencial', 'Activo'),
        ('FDR-0008', 'Pedro', 'Diaz', '1992-03-19', 'M',
         'La Romana', '2022-07-18', 'Personal', 'Activo'),
        ('FDR-0009', 'Sofia', 'Morales', '1980-06-25', 'F',
         'Distrito Nacional', '2018-04-03', 'Premium', 'Activo'),
        ('FDR-0010', 'Daniel', 'Castillo', '1987-10-09', 'M',
         'Santiago', '2023-05-14', 'Preferencial', 'Activo');
END;
GO

/* ============================================================
   12. DATOS DE EJEMPLO: EMPLEADOS
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Empleados)
BEGIN
    INSERT INTO dbo.Empleados
        (Nombres, Apellidos, Cargo, IdSucursal,
         FechaContratacion, Estado)
    VALUES
        ('Elena', 'Gomez', 'Gerente', 1, '2016-02-01', 'Activo'),
        ('Roberto', 'Mendez', 'Asesor Financiero', 2, '2018-06-10', 'Activo'),
        ('Patricia', 'Santos', 'Ejecutiva de Cuenta', 3, '2020-09-15', 'Activo'),
        ('Andres', 'Vargas', 'Asesor Financiero', 4, '2021-01-20', 'Activo');
END;
GO

/* ============================================================
   13. DATOS DE EJEMPLO: PRODUCTOS
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Productos)
BEGIN
    INSERT INTO dbo.Productos
        (NombreProducto, TipoProducto, TasaInteres,
         ComisionMensual, Estado)
    VALUES
        ('Cuenta de Ahorro', 'Cuenta', 1.50, 0, 'Activo'),
        ('Cuenta Corriente', 'Cuenta', 0.00, 150, 'Activo'),
        ('Prestamo Personal', 'Prestamo', 18.00, 0, 'Activo'),
        ('Prestamo Hipotecario', 'Prestamo', 10.50, 0, 'Activo'),
        ('Tarjeta de Credito', 'Tarjeta', 36.00, 250, 'Activo');
END;
GO

/* ============================================================
   14. DATOS DE EJEMPLO: CUENTAS
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Cuentas)
BEGIN
    INSERT INTO dbo.Cuentas
        (NumeroCuenta, IdCliente, IdProducto, IdSucursal,
         IdEmpleado, FechaApertura, Saldo, Estado)
    VALUES
        ('CTA-10001', 1, 1, 1, 1, '2021-01-10', 85000, 'Activa'),
        ('CTA-10002', 2, 1, 2, 2, '2022-03-15', 42000, 'Activa'),
        ('CTA-10003', 3, 2, 3, 3, '2020-06-20', 125000, 'Activa'),
        ('CTA-10004', 4, 1, 4, 4, '2023-02-12', 18000, 'Activa'),
        ('CTA-10005', 5, 1, 1, 1, '2024-01-05', 9500, 'Activa'),
        ('CTA-10006', 6, 2, 2, 2, '2019-09-22', 210000, 'Activa'),
        ('CTA-10007', 7, 1, 3, 3, '2021-11-08', 65000, 'Activa'),
        ('CTA-10008', 8, 1, 4, 4, '2022-07-18', 22000, 'Activa'),
        ('CTA-10009', 9, 2, 1, 1, '2018-04-03', 350000, 'Activa'),
        ('CTA-10010', 10, 1, 2, 2, '2023-05-14', 48000, 'Activa');
END;
GO

/* ============================================================
   15. DATOS DE EJEMPLO: PRESTAMOS
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Prestamos)
BEGIN
    INSERT INTO dbo.Prestamos
        (NumeroPrestamo, IdCliente, IdProducto, IdSucursal,
         IdEmpleado, FechaDesembolso, MontoOriginal,
         TasaInteres, PlazoMeses, SaldoPendiente, Estado)
    VALUES
        ('PRE-20001', 1, 3, 1, 1, '2023-01-15',
         500000, 18.00, 60, 350000, 'Activo'),
        ('PRE-20002', 2, 3, 2, 2, '2024-02-10',
         250000, 18.00, 48, 180000, 'Activo'),
        ('PRE-20003', 3, 4, 3, 3, '2021-06-01',
         2500000, 10.50, 240, 2100000, 'Activo'),
        ('PRE-20004', 6, 3, 2, 2, '2022-09-12',
         750000, 16.50, 60, 420000, 'Activo'),
        ('PRE-20005', 9, 4, 1, 1, '2020-03-20',
         3500000, 10.00, 240, 2800000, 'Activo');
END;
GO

/* ============================================================
   16. DATOS DE EJEMPLO: TARJETAS
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Tarjetas)
BEGIN
    INSERT INTO dbo.Tarjetas
        (NumeroTarjeta, IdCliente, IdProducto,
         FechaEmision, FechaVencimiento,
         LimiteCredito, BalanceUtilizado, Estado)
    VALUES
        ('TAR-30001', 1, 5, '2023-01-10', '2028-01-31',
         150000, 45000, 'Activa'),
        ('TAR-30002', 2, 5, '2024-03-15', '2029-03-31',
         80000, 25000, 'Activa'),
        ('TAR-30003', 5, 5, '2024-02-05', '2029-02-28',
         50000, 12000, 'Activa'),
        ('TAR-30004', 6, 5, '2022-09-22', '2027-09-30',
         200000, 65000, 'Activa'),
        ('TAR-30005', 9, 5, '2021-04-03', '2026-04-30',
         250000, 90000, 'Activa');
END;
GO

/* ============================================================
   17. DATOS DE EJEMPLO: TRANSACCIONES
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Transacciones)
BEGIN
    INSERT INTO dbo.Transacciones
        (IdCuenta, FechaTransaccion, TipoTransaccion,
         Monto, IngresoInteres, IngresoComision,
         CostoOperacion, Estado, Descripcion)
    VALUES
        (1, '2025-01-05 09:15:00', 'Deposito',
         15000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (1, '2025-01-15 10:30:00', 'Interes',
         850, 850, 0, 20, 'Completada', 'Interes mensual'),
        (2, '2025-01-08 11:00:00', 'Deposito',
         8000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (2, '2025-01-20 14:00:00', 'Comision',
         150, 0, 150, 10, 'Completada', 'Comision mensual'),
        (3, '2025-02-03 09:30:00', 'Transferencia',
         25000, 0, 0, 25, 'Completada', 'Transferencia recibida'),
        (3, '2025-02-15 10:00:00', 'Interes',
         1200, 1200, 0, 20, 'Completada', 'Interes mensual'),
        (4, '2025-02-10 12:30:00', 'Deposito',
         5000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (4, '2025-02-25 15:00:00', 'Retiro',
         2000, 0, 0, 20, 'Completada', 'Retiro de efectivo'),
        (5, '2025-03-01 08:45:00', 'Deposito',
         3500, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (5, '2025-03-15 10:00:00', 'Interes',
         95, 95, 0, 10, 'Completada', 'Interes mensual'),
        (6, '2025-03-05 09:00:00', 'Deposito',
         30000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (6, '2025-03-20 11:00:00', 'Comision',
         150, 0, 150, 10, 'Completada', 'Comision mensual'),
        (7, '2025-04-02 10:15:00', 'Transferencia',
         12000, 0, 0, 25, 'Completada', 'Transferencia recibida'),
        (7, '2025-04-15 10:00:00', 'Interes',
         650, 650, 0, 20, 'Completada', 'Interes mensual'),
        (8, '2025-04-10 13:30:00', 'Deposito',
         7000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (8, '2025-04-22 14:00:00', 'Retiro',
         1500, 0, 0, 20, 'Completada', 'Retiro de efectivo'),
        (9, '2025-05-05 09:00:00', 'Deposito',
         45000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (9, '2025-05-15 10:00:00', 'Interes',
         2100, 2100, 0, 25, 'Completada', 'Interes mensual'),
        (10, '2025-05-10 12:00:00', 'Deposito',
         9000, 0, 0, 15, 'Completada', 'Deposito en cuenta'),
        (10, '2025-05-20 15:00:00', 'Comision',
         150, 0, 150, 10, 'Completada', 'Comision mensual');
END;
GO

/* ============================================================
   18. DATOS DE EJEMPLO: PAGOS DE PRESTAMOS
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.PagosPrestamo)
BEGIN
    INSERT INTO dbo.PagosPrestamo
        (IdPrestamo, FechaPago, CapitalPagado,
         InteresPagado, CargoMora, Estado)
    VALUES
        (1, '2025-01-15', 8000, 7500, 0, 'Pagado'),
        (1, '2025-02-15', 8200, 7300, 0, 'Pagado'),
        (2, '2025-01-10', 5000, 4000, 0, 'Pagado'),
        (2, '2025-02-10', 5200, 3800, 0, 'Pagado'),
        (3, '2025-01-01', 12000, 22000, 0, 'Pagado'),
        (3, '2025-02-01', 12500, 21500, 0, 'Pagado'),
        (4, '2025-01-12', 9000, 6500, 500, 'Pagado'),
        (5, '2025-01-20', 15000, 28000, 0, 'Pagado');
END;
GO

/* ============================================================
   19. VISTA: RENTABILIDAD POR CLIENTE
   ============================================================ */

CREATE OR ALTER VIEW dbo.vw_RentabilidadCliente
AS
SELECT
    Datos.*,

    (
        Datos.IngresosTransacciones
        + Datos.IngresosPrestamos
        - Datos.CostosTransacciones
    ) AS RentabilidadNetaEstimada

FROM
(
    SELECT
        c.IdCliente,
        c.Documento,
        c.Nombres,
        c.Apellidos,
        c.Segmento,
        c.Provincia,

        ISNULL((
            SELECT SUM(cu.Saldo)
            FROM dbo.Cuentas cu
            WHERE cu.IdCliente = c.IdCliente
              AND cu.Estado = 'Activa'
        ), 0) AS SaldoTotalCuentas,

        ISNULL((
            SELECT SUM(p.SaldoPendiente)
            FROM dbo.Prestamos p
            WHERE p.IdCliente = c.IdCliente
              AND p.Estado IN ('Activo', 'Atrasado')
        ), 0) AS SaldoTotalPrestamos,

        ISNULL((
            SELECT SUM(t.IngresoInteres + t.IngresoComision)
            FROM dbo.Transacciones t
            INNER JOIN dbo.Cuentas cu
                ON t.IdCuenta = cu.IdCuenta
            WHERE cu.IdCliente = c.IdCliente
              AND t.Estado = 'Completada'
        ), 0) AS IngresosTransacciones,

        ISNULL((
            SELECT SUM(t.CostoOperacion)
            FROM dbo.Transacciones t
            INNER JOIN dbo.Cuentas cu
                ON t.IdCuenta = cu.IdCuenta
            WHERE cu.IdCliente = c.IdCliente
              AND t.Estado = 'Completada'
        ), 0) AS CostosTransacciones,

        ISNULL((
            SELECT SUM(pp.InteresPagado + pp.CargoMora)
            FROM dbo.PagosPrestamo pp
            INNER JOIN dbo.Prestamos p
                ON pp.IdPrestamo = p.IdPrestamo
            WHERE p.IdCliente = c.IdCliente
              AND pp.Estado = 'Pagado'
        ), 0) AS IngresosPrestamos

    FROM dbo.Clientes c
) AS Datos;
GO


/* ============================================================
   20. VISTA: RESUMEN DE PRODUCTOS FINANCIEROS
   ============================================================ */

CREATE OR ALTER VIEW dbo.vw_ResumenProductos
AS
SELECT
    p.IdProducto,
    p.NombreProducto,
    p.TipoProducto,
    p.TasaInteres,

    CASE
        WHEN p.TipoProducto = 'Cuenta' THEN
            (SELECT COUNT(*)
             FROM dbo.Cuentas c
             WHERE c.IdProducto = p.IdProducto)

        WHEN p.TipoProducto = 'Prestamo' THEN
            (SELECT COUNT(*)
             FROM dbo.Prestamos pr
             WHERE pr.IdProducto = p.IdProducto)

        WHEN p.TipoProducto = 'Tarjeta' THEN
            (SELECT COUNT(*)
             FROM dbo.Tarjetas t
             WHERE t.IdProducto = p.IdProducto)

        ELSE 0
    END AS CantidadProductos,

    p.Estado

FROM dbo.Productos p;
GO

/* ============================================================
   21. INDICES PARA MEJORAR CONSULTAS
   ============================================================ */

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transacciones_Fecha'
      AND object_id = OBJECT_ID('dbo.Transacciones')
)
BEGIN
    CREATE INDEX IX_Transacciones_Fecha
    ON dbo.Transacciones(FechaTransaccion);
END;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Transacciones_Cuenta'
      AND object_id = OBJECT_ID('dbo.Transacciones')
)
BEGIN
    CREATE INDEX IX_Transacciones_Cuenta
    ON dbo.Transacciones(IdCuenta);
END;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Cuentas_Cliente'
      AND object_id = OBJECT_ID('dbo.Cuentas')
)
BEGIN
    CREATE INDEX IX_Cuentas_Cliente
    ON dbo.Cuentas(IdCliente);
END;
GO

/* ============================================================
   22. CONSULTAS DE VERIFICACION
   ============================================================ */

SELECT 'Clientes' AS Tabla, COUNT(*) AS Registros
FROM dbo.Clientes
UNION ALL
SELECT 'Sucursales', COUNT(*) FROM dbo.Sucursales
UNION ALL
SELECT 'Empleados', COUNT(*) FROM dbo.Empleados
UNION ALL
SELECT 'Productos', COUNT(*) FROM dbo.Productos
UNION ALL
SELECT 'Cuentas', COUNT(*) FROM dbo.Cuentas
UNION ALL
SELECT 'Prestamos', COUNT(*) FROM dbo.Prestamos
UNION ALL
SELECT 'Tarjetas', COUNT(*) FROM dbo.Tarjetas
UNION ALL
SELECT 'Transacciones', COUNT(*) FROM dbo.Transacciones
UNION ALL
SELECT 'PagosPrestamo', COUNT(*) FROM dbo.PagosPrestamo;
GO

/* Consultar la vista de rentabilidad */
SELECT *
FROM dbo.vw_RentabilidadCliente;
GO

/* Consultar el resumen de productos */
SELECT *
FROM dbo.vw_ResumenProductos;
GO