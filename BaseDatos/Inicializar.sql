-- Esquema y datos de demostración. Ejecutar en MiniCoreComisiones.
-- La inicialización conserva los registros existentes con los mismos identificadores.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.Reglas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Reglas (
        Id int NOT NULL CONSTRAINT PK_Reglas PRIMARY KEY,
        Nombre nvarchar(80) NOT NULL,
        Porcentaje decimal(5,2) NOT NULL,
        CONSTRAINT CK_Reglas_Porcentaje CHECK (Porcentaje >= 0 AND Porcentaje <= 100)
    );
END;

IF OBJECT_ID(N'dbo.Vendedor', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Vendedor (
        Id int NOT NULL CONSTRAINT PK_Vendedor PRIMARY KEY,
        Nombre nvarchar(100) NOT NULL,
        ReglaId int NOT NULL CONSTRAINT FK_Vendedor_Reglas REFERENCES dbo.Reglas(Id)
    );
END;

IF OBJECT_ID(N'dbo.Ventas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Ventas (
        Id int NOT NULL CONSTRAINT PK_Ventas PRIMARY KEY,
        VendedorId int NOT NULL CONSTRAINT FK_Ventas_Vendedor REFERENCES dbo.Vendedor(Id),
        Fecha date NOT NULL,
        Monto decimal(12,2) NOT NULL,
        CONSTRAINT CK_Ventas_Monto CHECK (Monto >= 0)
    );
    CREATE INDEX IX_Ventas_Fecha_Vendedor ON dbo.Ventas(Fecha, VendedorId) INCLUDE (Monto);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Reglas WHERE Id = 1) INSERT INTO dbo.Reglas VALUES (1, N'Base', 10);
IF NOT EXISTS (SELECT 1 FROM dbo.Reglas WHERE Id = 2) INSERT INTO dbo.Reglas VALUES (2, N'Especial', 8);
IF NOT EXISTS (SELECT 1 FROM dbo.Reglas WHERE Id = 3) INSERT INTO dbo.Reglas VALUES (3, N'Preferente', 12);

IF NOT EXISTS (SELECT 1 FROM dbo.Vendedor WHERE Id = 1) INSERT INTO dbo.Vendedor VALUES (1, N'Perico', 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Vendedor WHERE Id = 2) INSERT INTO dbo.Vendedor VALUES (2, N'Lola', 2);
IF NOT EXISTS (SELECT 1 FROM dbo.Vendedor WHERE Id = 3) INSERT INTO dbo.Vendedor VALUES (3, N'Aquiles', 3);
IF NOT EXISTS (SELECT 1 FROM dbo.Vendedor WHERE Id = 4) INSERT INTO dbo.Vendedor VALUES (4, N'Marta', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE Id = 1) INSERT INTO dbo.Ventas VALUES (1, 1, '20260602', 40);
IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE Id = 2) INSERT INTO dbo.Ventas VALUES (2, 1, '20260626', 40);
IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE Id = 3) INSERT INTO dbo.Ventas VALUES (3, 2, '20260529', 120);
IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE Id = 4) INSERT INTO dbo.Ventas VALUES (4, 2, '20260603', 150);
IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE Id = 5) INSERT INTO dbo.Ventas VALUES (5, 3, '20260612', 300);
IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE Id = 6) INSERT INTO dbo.Ventas VALUES (6, 4, '20260530', 100);

COMMIT TRANSACTION;
