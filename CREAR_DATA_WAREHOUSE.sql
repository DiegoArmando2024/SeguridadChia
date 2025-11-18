-- =====================================================
-- Base de Datos: SeguridadChia_DW
-- Data Warehouse para Análisis y Reporting
-- Esquema: Copo de Nieve (Snowflake)
-- =====================================================

-- Crear base de datos DW
CREATE DATABASE SeguridadChia_DW;
GO

USE SeguridadChia_DW;
GO

-- =====================================================
-- TABLA 1: DIM_TIEMPO (Dimensión Temporal)
-- =====================================================
CREATE TABLE DIM_TIEMPO (
    IdFecha INT PRIMARY KEY,
    Fecha DATE NOT NULL UNIQUE,
    Año INT NOT NULL,
    Trimestre INT NOT NULL CHECK (Trimestre BETWEEN 1 AND 4),
    Mes INT NOT NULL CHECK (Mes BETWEEN 1 AND 12),
    NombreMes NVARCHAR(20) NOT NULL,
    Semana INT NOT NULL CHECK (Semana BETWEEN 1 AND 53),
    Dia INT NOT NULL CHECK (Dia BETWEEN 1 AND 31),
    NombreDia NVARCHAR(20) NOT NULL,
    DiaSemana INT NOT NULL CHECK (DiaSemana BETWEEN 1 AND 7),
    EsFestivo BIT DEFAULT 0,
    EsFinSemana BIT DEFAULT 0,
    EsÚltimoMes BIT DEFAULT 0
);
GO

-- Índices para DIM_TIEMPO
CREATE INDEX IX_DIM_TIEMPO_Fecha ON DIM_TIEMPO(Fecha);
CREATE INDEX IX_DIM_TIEMPO_AñoMes ON DIM_TIEMPO(Año, Mes);
GO

-- =====================================================
-- TABLA 2: DIM_PRIORIDAD (Dimensión Junk)
-- =====================================================
CREATE TABLE DIM_PRIORIDAD (
    IdPrioridad INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(50) NOT NULL UNIQUE,
    Descripcion NVARCHAR(200),
    NivelNumerico TINYINT NOT NULL,
    Color NVARCHAR(10)
);
GO

INSERT INTO DIM_PRIORIDAD VALUES 
    ('Crítico', 'Incidente de alto riesgo inmediato', 3, '#FF0000'),
    ('Moderado', 'Incidente que requiere atención pronta', 2, '#FFA500'),
    ('Bajo', 'Incidente menor', 1, '#00FF00');
GO

-- =====================================================
-- TABLA 3: DIM_STATUS_INCIDENTE (Dimensión Junk)
-- =====================================================
CREATE TABLE DIM_STATUS_INCIDENTE (
    IdStatus INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(50) NOT NULL UNIQUE,
    Descripcion NVARCHAR(200),
    Orden TINYINT NOT NULL
);
GO

INSERT INTO DIM_STATUS_INCIDENTE VALUES 
    ('Abierto', 'Incidente reportado, sin atender', 1),
    ('En Proceso', 'Patrulla asignada, en atención', 2),
    ('Resuelto', 'Incidente resuelto', 3),
    ('Cerrado', 'Incidente cerrado definitivamente', 4);
GO

-- =====================================================
-- TABLA 4: DIM_UBICACION (Dimensión Normalizada)
-- =====================================================
CREATE TABLE DIM_UBICACION (
    IdUbicacion INT PRIMARY KEY IDENTITY(1,1),
    Direccion NVARCHAR(200) NOT NULL,
    Latitud DECIMAL(9,6),
    Longitud DECIMAL(9,6),
    Zona NVARCHAR(100),
    Sector NVARCHAR(100),
    Ciudad NVARCHAR(100) DEFAULT 'Bogotá',
    Departamento NVARCHAR(100) DEFAULT 'Cundinamarca',
    Pais NVARCHAR(100) DEFAULT 'Colombia',
    CodigoPostal NVARCHAR(20),
    FechaInicioVigencia DATE DEFAULT CAST(GETDATE() AS DATE),
    FechaFinVigencia DATE,
    EsActual BIT DEFAULT 1
);
GO

CREATE INDEX IX_DIM_UBICACION_Zona ON DIM_UBICACION(Zona);
CREATE INDEX IX_DIM_UBICACION_GPS ON DIM_UBICACION(Latitud, Longitud);
GO

-- =====================================================
-- TABLA 5: DIM_USUARIO (Dimensión - SCD Type 2)
-- =====================================================
CREATE TABLE DIM_USUARIO (
    IdUsuario INT NOT NULL,
    IdFecha INT NOT NULL,
    NombreCompleto NVARCHAR(200) NOT NULL,
    TipoUsuario NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100),
    Teléfono NVARCHAR(20),
    Estado BIT NOT NULL,
    FechaRegistro DATE,
    FechaInicioVigencia DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FechaFinVigencia DATE,
    EsActual BIT NOT NULL DEFAULT 1,
    PRIMARY KEY (IdUsuario, FechaInicioVigencia),
    FOREIGN KEY (IdFecha) REFERENCES DIM_TIEMPO(IdFecha)
);
GO

CREATE INDEX IX_DIM_USUARIO_Email ON DIM_USUARIO(Email);
CREATE INDEX IX_DIM_USUARIO_EsActual ON DIM_USUARIO(EsActual);
GO

-- =====================================================
-- TABLA 6: DIM_PATRULLA (Dimensión - SCD Type 2)
-- =====================================================
CREATE TABLE DIM_PATRULLA (
    IdPatrulla INT NOT NULL,
    Numero NVARCHAR(50) NOT NULL,
    IdLiderUsuario INT,
    Zona NVARCHAR(100),
    VehiculoMatricula NVARCHAR(20),
    FechaRegistro DATE,
    FechaInicioVigencia DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FechaFinVigencia DATE,
    EsActual BIT NOT NULL DEFAULT 1,
    PRIMARY KEY (IdPatrulla, FechaInicioVigencia)
);
GO

CREATE INDEX IX_DIM_PATRULLA_Zona ON DIM_PATRULLA(Zona);
CREATE INDEX IX_DIM_PATRULLA_EsActual ON DIM_PATRULLA(EsActual);
GO

-- =====================================================
-- TABLA 7: DIM_CAMARA (Dimensión - SCD Type 2)
-- =====================================================
CREATE TABLE DIM_CAMARA (
    IdCamara INT NOT NULL,
    Numero NVARCHAR(50) NOT NULL,
    Ubicacion NVARCHAR(200),
    Resolucion NVARCHAR(50),
    Estado NVARCHAR(50),
    IP VARCHAR(45),
    Puerto INT,
    TipoAcceso NVARCHAR(50),
    FechaInstalacion DATE,
    Latitud DECIMAL(9,6),
    Longitud DECIMAL(9,6),
    FechaInicioVigencia DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FechaFinVigencia DATE,
    EsActual BIT NOT NULL DEFAULT 1,
    PRIMARY KEY (IdCamara, FechaInicioVigencia)
);
GO

CREATE INDEX IX_DIM_CAMARA_Estado ON DIM_CAMARA(Estado);
CREATE INDEX IX_DIM_CAMARA_IP ON DIM_CAMARA(IP);
CREATE INDEX IX_DIM_CAMARA_EsActual ON DIM_CAMARA(EsActual);
GO

-- =====================================================
-- TABLA 8: HECHOS_INCIDENTES (Tabla de Hechos Principal)
-- =====================================================
CREATE TABLE HECHOS_INCIDENTES (
    IdIncidenteHecho INT PRIMARY KEY IDENTITY(1,1),
    IdFecha INT NOT NULL FOREIGN KEY REFERENCES DIM_TIEMPO(IdFecha),
    IdUsuario INT NOT NULL FOREIGN KEY REFERENCES DIM_USUARIO(IdUsuario),
    IdPatrulla INT FOREIGN KEY REFERENCES DIM_PATRULLA(IdPatrulla),
    IdCamara INT FOREIGN KEY REFERENCES DIM_CAMARA(IdCamara),
    IdUbicacion INT FOREIGN KEY REFERENCES DIM_UBICACION(IdUbicacion),
    IdPrioridad INT FOREIGN KEY REFERENCES DIM_PRIORIDAD(IdPrioridad),
    IdStatus INT FOREIGN KEY REFERENCES DIM_STATUS_INCIDENTE(IdStatus),
    
    -- Medidas
    CantIncidentes INT DEFAULT 1,
    CantResueltos INT DEFAULT 0,
    CantPendientes INT DEFAULT 0,
    CantCriticos INT DEFAULT 0,
    TiempoPromResolucion DECIMAL(10,2),
    CantPersonasAfectadas INT DEFAULT 0,
    CantAgentesMovilizados INT DEFAULT 0,
    SumaTiempoRespuesta INT DEFAULT 0,
    
    FechaRegistroDW DATETIME DEFAULT GETDATE()
);
GO

-- Índices para HECHOS_INCIDENTES
CREATE INDEX IX_HECHOS_INCIDENTES_Fecha ON HECHOS_INCIDENTES(IdFecha);
CREATE INDEX IX_HECHOS_INCIDENTES_Usuario ON HECHOS_INCIDENTES(IdUsuario);
CREATE INDEX IX_HECHOS_INCIDENTES_Patrulla ON HECHOS_INCIDENTES(IdPatrulla);
CREATE INDEX IX_HECHOS_INCIDENTES_Camara ON HECHOS_INCIDENTES(IdCamara);
CREATE INDEX IX_HECHOS_INCIDENTES_Estado ON HECHOS_INCIDENTES(IdStatus);
CREATE INDEX IX_HECHOS_INCIDENTES_Prioridad ON HECHOS_INCIDENTES(IdPrioridad);
GO

-- =====================================================
-- TABLA 9: HECHOS_EVENTOS (Tabla de Hechos - Eventos)
-- =====================================================
CREATE TABLE HECHOS_EVENTOS (
    IdEventoHecho INT PRIMARY KEY IDENTITY(1,1),
    IdFecha INT NOT NULL FOREIGN KEY REFERENCES DIM_TIEMPO(IdFecha),
    IdCamara INT NOT NULL FOREIGN KEY REFERENCES DIM_CAMARA(IdCamara),
    IdUbicacion INT FOREIGN KEY REFERENCES DIM_UBICACION(IdUbicacion),
    TipoEvento NVARCHAR(50),
    Severidad NVARCHAR(50),
    
    -- Medidas
    CantEventos INT DEFAULT 1,
    CantMovimientos INT DEFAULT 0,
    CantAnomalias INT DEFAULT 0,
    CantAlertas INT DEFAULT 0,
    URLUltimaGrabacion NVARCHAR(500),
    
    FechaRegistroDW DATETIME DEFAULT GETDATE()
);
GO

CREATE INDEX IX_HECHOS_EVENTOS_Fecha ON HECHOS_EVENTOS(IdFecha);
CREATE INDEX IX_HECHOS_EVENTOS_Camara ON HECHOS_EVENTOS(IdCamara);
CREATE INDEX IX_HECHOS_EVENTOS_Tipo ON HECHOS_EVENTOS(TipoEvento);
GO

-- =====================================================
-- TABLA 10: HECHOS_RESPUESTA (Tabla de Hechos - Respuestas)
-- =====================================================
CREATE TABLE HECHOS_RESPUESTA (
    IdRespuestaHecho INT PRIMARY KEY IDENTITY(1,1),
    IdFecha INT NOT NULL FOREIGN KEY REFERENCES DIM_TIEMPO(IdFecha),
    IdUsuario INT NOT NULL FOREIGN KEY REFERENCES DIM_USUARIO(IdUsuario),
    IdPatrulla INT FOREIGN KEY REFERENCES DIM_PATRULLA(IdPatrulla),
    IdIncidenteOrigen INT,
    
    -- Medidas
    CantRespuestas INT DEFAULT 1,
    TiempoPromRespuesta DECIMAL(10,2),
    CantExitosas INT DEFAULT 0,
    CantFallidas INT DEFAULT 0,
    TiempoTotal INT DEFAULT 0,
    
    FechaRegistroDW DATETIME DEFAULT GETDATE()
);
GO

CREATE INDEX IX_HECHOS_RESPUESTA_Fecha ON HECHOS_RESPUESTA(IdFecha);
CREATE INDEX IX_HECHOS_RESPUESTA_Usuario ON HECHOS_RESPUESTA(IdUsuario);
CREATE INDEX IX_HECHOS_RESPUESTA_Patrulla ON HECHOS_RESPUESTA(IdPatrulla);
GO

-- =====================================================
-- VISTAS ANALÍTICAS
-- =====================================================

-- Vista: Resumen Diario de Incidentes
CREATE VIEW vw_ResumenDiarioIncidentes AS
SELECT 
    t.Fecha,
    t.NombreDia,
    t.Año,
    t.Mes,
    COALESCE(SUM(hi.CantIncidentes), 0) AS TotalIncidentes,
    COALESCE(SUM(hi.CantResueltos), 0) AS Resueltos,
    COALESCE(SUM(hi.CantPendientes), 0) AS Pendientes,
    COALESCE(SUM(hi.CantCriticos), 0) AS Críticos,
    COALESCE(ROUND(AVG(hi.TiempoPromResolucion), 2), 0) AS TiempoPromedio
FROM DIM_TIEMPO t
LEFT JOIN HECHOS_INCIDENTES hi ON t.IdFecha = hi.IdFecha
GROUP BY t.Fecha, t.NombreDia, t.Año, t.Mes;
GO

-- Vista: Desempeño por Patrulla
CREATE VIEW vw_DesempenoPatrullasDW AS
SELECT 
    p.Numero AS Patrulla,
    p.Zona,
    SUM(hi.CantIncidentes) AS IncidentesAtendidos,
    ROUND(AVG(hi.TiempoPromResolucion), 2) AS TiempoPromResolucion,
    SUM(hi.CantResueltos) AS Resueltos,
    SUM(hi.CantPendientes) AS Pendientes,
    CAST(ROUND(SUM(hi.CantResueltos) * 100.0 / NULLIF(SUM(hi.CantIncidentes), 0), 2) AS DECIMAL(5,2)) AS TasaResolucion
FROM HECHOS_INCIDENTES hi
JOIN DIM_PATRULLA p ON hi.IdPatrulla = p.IdPatrulla AND p.EsActual = 1
GROUP BY p.Numero, p.Zona;
GO

-- Vista: Estado de Cámaras
CREATE VIEW vw_EstadoCamarasDW AS
SELECT 
    c.Numero,
    c.Ubicacion,
    c.Estado,
    COALESCE(SUM(he.CantEventos), 0) AS EventosHoy,
    COALESCE(SUM(he.CantAlertas), 0) AS AlertasHoy,
    c.Latitud,
    c.Longitud
FROM DIM_CAMARA c
LEFT JOIN HECHOS_EVENTOS he ON c.IdCamara = he.IdCamara 
    AND he.IdFecha = CAST(FORMAT(GETDATE(), 'yyyyMMdd') AS INT)
WHERE c.EsActual = 1
GROUP BY c.Numero, c.Ubicacion, c.Estado, c.Latitud, c.Longitud;
GO

-- Vista: Análisis por Zona
CREATE VIEW vw_AnalisisZonas AS
SELECT 
    u.Zona,
    COUNT(DISTINCT hi.IdIncidenteHecho) AS Incidentes,
    ROUND(AVG(hi.TiempoPromResolucion), 2) AS TiempoPromedio,
    SUM(hi.CantPersonasAfectadas) AS PersonasAfectadas,
    SUM(hi.CantCriticos) AS IncidentesCriticos,
    CAST(ROUND(AVG(u.Latitud), 4) AS NVARCHAR(20)) + ',' + 
    CAST(ROUND(AVG(u.Longitud), 4) AS NVARCHAR(20)) AS CoordGPS
FROM HECHOS_INCIDENTES hi
JOIN DIM_UBICACION u ON hi.IdUbicacion = u.IdUbicacion
GROUP BY u.Zona;
GO

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS PARA ETL
-- =====================================================

-- SP: Cargar DIM_TIEMPO (Una única vez)
CREATE PROCEDURE sp_CargarDimTiempo
    @FechaInicio DATE = '2020-01-01',
    @FechaFin DATE = '2030-12-31'
AS
BEGIN
    DECLARE @Fecha DATE = @FechaInicio;
    
    WHILE @Fecha <= @FechaFin
    BEGIN
        INSERT INTO DIM_TIEMPO VALUES (
            CAST(FORMAT(@Fecha, 'yyyyMMdd') AS INT),
            @Fecha,
            YEAR(@Fecha),
            CEILING(CAST(MONTH(@Fecha) AS FLOAT) / 3),
            MONTH(@Fecha),
            FORMAT(@Fecha, 'MMMM', 'es-ES'),
            DATEPART(WEEK, @Fecha),
            DAY(@Fecha),
            FORMAT(@Fecha, 'dddd', 'es-ES'),
            DATEPART(WEEKDAY, @Fecha),
            CASE WHEN MONTH(@Fecha) IN (1,1) AND DAY(@Fecha) IN (1) THEN 1 ELSE 0 END,
            CASE WHEN DATEPART(WEEKDAY, @Fecha) IN (1,7) THEN 1 ELSE 0 END,
            CASE WHEN MONTH(@Fecha) = 12 THEN 1 ELSE 0 END
        );
        
        SET @Fecha = DATEADD(DAY, 1, @Fecha);
    END;
    
    PRINT 'Tabla DIM_TIEMPO cargada correctamente.';
END;
GO

-- SP: Cargar datos desde OLTP a DW (Incidentes)
CREATE PROCEDURE sp_CargarIncidentesDW
    @FechaProceso DATE = NULL
AS
BEGIN
    IF @FechaProceso IS NULL
        SET @FechaProceso = CAST(GETDATE() AS DATE);
    
    DECLARE @IdFecha INT = CAST(FORMAT(@FechaProceso, 'yyyyMMdd') AS INT);
    
    INSERT INTO HECHOS_INCIDENTES (
        IdFecha, IdUsuario, IdPatrulla, IdCamara, IdUbicacion, 
        IdPrioridad, IdStatus,
        CantIncidentes, CantResueltos, CantPendientes, CantCriticos,
        TiempoPromResolucion, CantPersonasAfectadas
    )
    SELECT TOP 100
        @IdFecha,
        i.IdReportero,
        i.IdPatrullaAsignada,
        i.IdCamara,
        1, -- IdUbicacion default (en prod, hacer JOIN con tabla de ubicaciones)
        p.IdPrioridad,
        s.IdStatus,
        1,
        CASE WHEN i.Estado = 'Resuelto' THEN 1 ELSE 0 END,
        CASE WHEN i.Estado IN ('Abierto', 'En Proceso') THEN 1 ELSE 0 END,
        CASE WHEN i.Prioridad = 'Crítico' THEN 1 ELSE 0 END,
        DATEDIFF(MINUTE, i.FechaReporte, ISNULL(i.FechaResolucion, GETDATE())),
        ISNULL(i.PersonasAfectadas, 0)
    FROM SeguridadChia.dbo.Incidentes i
    LEFT JOIN DIM_PRIORIDAD p ON i.Prioridad = p.Nombre
    LEFT JOIN DIM_STATUS_INCIDENTE s ON i.Estado = s.Nombre
    WHERE CAST(i.FechaReporte AS DATE) = @FechaProceso
    ORDER BY i.IdIncidente;
    
    PRINT 'Incidentes cargados al DW para la fecha: ' + CAST(@FechaProceso AS NVARCHAR(10));
END;
GO

-- =====================================================
-- SCRIPT DE INICIALIZACIÓN
-- =====================================================

-- Ejecutar carga inicial de dimensión temporal
EXEC sp_CargarDimTiempo '2020-01-01', '2030-12-31';

PRINT '✅ Data Warehouse SeguridadChia_DW creado exitosamente.';
PRINT '   - 3 Tablas de Hechos';
PRINT '   - 7 Tablas de Dimensiones';
PRINT '   - 4 Vistas Analíticas';
PRINT '   - 2 Procedimientos ETL';
GO
