-- =====================================================
-- Base de Datos: SeguridadChia
-- Sistema de Vigilancia Inteligente (IoT)
-- =====================================================

-- Crear base de datos
CREATE DATABASE SeguridadChia;
GO

USE SeguridadChia;
GO

-- =====================================================
-- TABLA 1: USUARIOS
-- =====================================================
CREATE TABLE Usuarios (
    IdUsuario INT PRIMARY KEY IDENTITY(1,1),
    NombreCompleto NVARCHAR(200) NOT NULL,
    TipoUsuario NVARCHAR(50) NOT NULL CHECK (TipoUsuario IN ('Admin', 'Agente', 'Patrullero', 'Supervisor')),
    TipoDocumento NVARCHAR(50) NOT NULL,
    Documento NVARCHAR(20) NOT NULL UNIQUE,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    Teléfono NVARCHAR(20),
    Estado BIT NOT NULL DEFAULT 1,
    FechaRegistro DATETIME NOT NULL DEFAULT GETDATE(),
    Contraseña NVARCHAR(255)
);
GO

-- Índices para USUARIOS
CREATE INDEX IX_Usuarios_Email ON Usuarios(Email);
CREATE INDEX IX_Usuarios_Documento ON Usuarios(Documento);
CREATE INDEX IX_Usuarios_TipoUsuario ON Usuarios(TipoUsuario);
GO

-- =====================================================
-- TABLA 2: PATRULLAS
-- =====================================================
CREATE TABLE Patrullas (
    IdPatrulla INT PRIMARY KEY IDENTITY(1,1),
    Numero NVARCHAR(50) NOT NULL UNIQUE,
    IdLider INT NOT NULL FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    Zona NVARCHAR(100) NOT NULL,
    Estado NVARCHAR(50) NOT NULL CHECK (Estado IN ('En Servicio', 'Disponible', 'En Patrullaje')),
    Latitud DECIMAL(9,6),
    Longitud DECIMAL(9,6),
    FechaUltimaActualizacion DATETIME DEFAULT GETDATE(),
    VehiculoMatricula NVARCHAR(20),
    FechaRegistro DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- Índices para PATRULLAS
CREATE INDEX IX_Patrullas_Lider ON Patrullas(IdLider);
CREATE INDEX IX_Patrullas_Zona ON Patrullas(Zona);
CREATE INDEX IX_Patrullas_Estado ON Patrullas(Estado);
CREATE INDEX IX_Patrullas_GPS ON Patrullas(Latitud, Longitud);
GO

-- =====================================================
-- TABLA 3: CÁMARAS
-- =====================================================
CREATE TABLE Camaras (
    IdCamara INT PRIMARY KEY IDENTITY(1,1),
    Numero NVARCHAR(50) NOT NULL UNIQUE,
    Ubicacion NVARCHAR(200) NOT NULL,
    Latitud DECIMAL(9,6),
    Longitud DECIMAL(9,6),
    Resolucion NVARCHAR(50) NOT NULL,
    Estado NVARCHAR(50) NOT NULL CHECK (Estado IN ('Activa', 'Inactiva', 'Mantenimiento')),
    IP VARCHAR(45) NOT NULL UNIQUE,
    Puerto INT,
    Usuario NVARCHAR(100),
    Contraseña NVARCHAR(255),
    TipoAcceso NVARCHAR(50),
    FechaInstalacion DATE,
    UltimaActividad DATETIME,
    FechaRegistro DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- Índices para CÁMARAS
CREATE INDEX IX_Camaras_Estado ON Camaras(Estado);
CREATE INDEX IX_Camaras_GPS ON Camaras(Latitud, Longitud);
CREATE INDEX IX_Camaras_IP ON Camaras(IP);
GO

-- =====================================================
-- TABLA 4: INCIDENTES
-- =====================================================
CREATE TABLE Incidentes (
    IdIncidente INT PRIMARY KEY IDENTITY(1,1),
    Titulo NVARCHAR(200) NOT NULL,
    Descripcion NVARCHAR(MAX),
    IdReportero INT NOT NULL FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    IdPatrullaAsignada INT FOREIGN KEY REFERENCES Patrullas(IdPatrulla),
    Ubicacion NVARCHAR(200) NOT NULL,
    Latitud DECIMAL(9,6),
    Longitud DECIMAL(9,6),
    Prioridad NVARCHAR(20) NOT NULL CHECK (Prioridad IN ('Crítico', 'Moderado', 'Bajo')),
    Estado NVARCHAR(50) NOT NULL CHECK (Estado IN ('Abierto', 'En Proceso', 'Resuelto', 'Cerrado')),
    IdCamara INT FOREIGN KEY REFERENCES Camaras(IdCamara),
    FechaReporte DATETIME NOT NULL DEFAULT GETDATE(),
    FechaResolucion DATETIME,
    NumeroBoleta NVARCHAR(50),
    PersonasAfectadas INT,
    Observaciones NVARCHAR(MAX)
);
GO

-- Índices para INCIDENTES
CREATE INDEX IX_Incidentes_Estado ON Incidentes(Estado);
CREATE INDEX IX_Incidentes_Prioridad ON Incidentes(Prioridad);
CREATE INDEX IX_Incidentes_Reportero ON Incidentes(IdReportero);
CREATE INDEX IX_Incidentes_Patrulla ON Incidentes(IdPatrullaAsignada);
CREATE INDEX IX_Incidentes_Camara ON Incidentes(IdCamara);
CREATE INDEX IX_Incidentes_Fecha ON Incidentes(FechaReporte);
CREATE INDEX IX_Incidentes_GPS ON Incidentes(Latitud, Longitud);
GO

-- =====================================================
-- TABLA 5: RESPUESTAS (Seguimiento de respuesta a incidentes)
-- =====================================================
CREATE TABLE Respuestas (
    IdRespuesta INT PRIMARY KEY IDENTITY(1,1),
    IdIncidente INT NOT NULL FOREIGN KEY REFERENCES Incidentes(IdIncidente),
    IdAgente INT NOT NULL FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    TiempoRespuesta INT,  -- en minutos
    Notas NVARCHAR(MAX),
    FechaRespuesta DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- Índices para RESPUESTAS
CREATE INDEX IX_Respuestas_Incidente ON Respuestas(IdIncidente);
CREATE INDEX IX_Respuestas_Agente ON Respuestas(IdAgente);
GO

-- =====================================================
-- TABLA 6: EVENTOS_VIGILANCIA (Log de eventos de cámaras)
-- =====================================================
CREATE TABLE EventosVigilancia (
    IdEvento INT PRIMARY KEY IDENTITY(1,1),
    IdCamara INT NOT NULL FOREIGN KEY REFERENCES Camaras(IdCamara),
    TipoEvento NVARCHAR(50),  -- Movimiento, Sonido, Intruso, etc.
    Descripcion NVARCHAR(MAX),
    Severidad NVARCHAR(20),
    FechaEvento DATETIME NOT NULL DEFAULT GETDATE(),
    URLGrabacion NVARCHAR(500)
);
GO

-- Índices para EVENTOS_VIGILANCIA
CREATE INDEX IX_EventosVigilancia_Camara ON EventosVigilancia(IdCamara);
CREATE INDEX IX_EventosVigilancia_Fecha ON EventosVigilancia(FechaEvento);
CREATE INDEX IX_EventosVigilancia_Tipo ON EventosVigilancia(TipoEvento);
GO

-- =====================================================
-- TABLA 7: ALERTAS_AUTOMATICAS (Definición de reglas de alertas)
-- =====================================================
CREATE TABLE AlertasAutomaticas (
    IdAlerta INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(200) NOT NULL,
    Descripcion NVARCHAR(MAX),
    Condicion NVARCHAR(MAX),  -- JSON o descripción de la regla
    AccionTrigger NVARCHAR(200),
    Estado BIT NOT NULL DEFAULT 1,
    FechaCreacion DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- =====================================================
-- TABLA 8: AUDITORÍA (Log de cambios y acciones de usuarios)
-- =====================================================
CREATE TABLE AuditoriaLog (
    IdAuditoria INT PRIMARY KEY IDENTITY(1,1),
    IdUsuario INT FOREIGN KEY REFERENCES Usuarios(IdUsuario),
    Accion NVARCHAR(100),
    Tabla NVARCHAR(50),
    IdRegistro INT,
    ValoresAnteriores NVARCHAR(MAX),
    ValoresNuevos NVARCHAR(MAX),
    FechaHora DATETIME NOT NULL DEFAULT GETDATE(),
    DireccionIP VARCHAR(45)
);
GO

-- Índices para AUDITORÍA
CREATE INDEX IX_AuditoriaLog_Usuario ON AuditoriaLog(IdUsuario);
CREATE INDEX IX_AuditoriaLog_Fecha ON AuditoriaLog(FechaHora);
CREATE INDEX IX_AuditoriaLog_Tabla ON AuditoriaLog(Tabla);
GO

-- =====================================================
-- TABLA 9: ESTADÍSTICAS_DIARIAS (Resumen de datos para reportes)
-- =====================================================
CREATE TABLE EstadisticasDiarias (
    IdEstadistica INT PRIMARY KEY IDENTITY(1,1),
    Fecha DATE NOT NULL,
    TotalIncidentes INT DEFAULT 0,
    IncidentesCriticos INT DEFAULT 0,
    IncidentesResueltos INT DEFAULT 0,
    TiempoPromedioRespuesta DECIMAL(8,2),  -- en minutos
    CamarasActivas INT DEFAULT 0,
    PatrullasActivas INT DEFAULT 0
);
GO

-- Índices para ESTADÍSTICAS
CREATE INDEX IX_EstadisticasDiarias_Fecha ON EstadisticasDiarias(Fecha);
GO

-- =====================================================
-- VISTAS ÚTILES
-- =====================================================

-- Vista: Incidentes pendientes con información completa
CREATE VIEW vw_IncidentesPendientes AS
SELECT 
    i.IdIncidente,
    i.Titulo,
    i.Prioridad,
    i.Estado,
    u.NombreCompleto AS Reportero,
    p.Numero AS PatrullaAsignada,
    c.Numero AS CamaraOriginaria,
    i.Ubicacion,
    i.FechaReporte,
    DATEDIFF(MINUTE, i.FechaReporte, GETDATE()) AS MinutosTranscurridos
FROM Incidentes i
LEFT JOIN Usuarios u ON i.IdReportero = u.IdUsuario
LEFT JOIN Patrullas p ON i.IdPatrullaAsignada = p.IdPatrulla
LEFT JOIN Camaras c ON i.IdCamara = c.IdCamara
WHERE i.Estado IN ('Abierto', 'En Proceso');
GO

-- Vista: Desempeño de patrullas
CREATE VIEW vw_DesempenoPatrullas AS
SELECT 
    p.IdPatrulla,
    p.Numero,
    u.NombreCompleto AS Lider,
    p.Zona,
    p.Estado,
    COUNT(i.IdIncidente) AS IncidentesAtendidos,
    AVG(DATEDIFF(MINUTE, i.FechaReporte, i.FechaResolucion)) AS TiempoPromedioResolucion
FROM Patrullas p
LEFT JOIN Usuarios u ON p.IdLider = u.IdUsuario
LEFT JOIN Incidentes i ON p.IdPatrulla = i.IdPatrullaAsignada
GROUP BY p.IdPatrulla, p.Numero, u.NombreCompleto, p.Zona, p.Estado;
GO

-- Vista: Estado de cámaras y eventos recientes
CREATE VIEW vw_EstadoCamaras AS
SELECT 
    c.IdCamara,
    c.Numero,
    c.Ubicacion,
    c.Estado,
    c.IP,
    COUNT(ev.IdEvento) AS EventosUltimas24h,
    MAX(ev.FechaEvento) AS UltimoEvento
FROM Camaras c
LEFT JOIN EventosVigilancia ev ON c.IdCamara = ev.IdCamara AND ev.FechaEvento > DATEADD(DAY, -1, GETDATE())
GROUP BY c.IdCamara, c.Numero, c.Ubicacion, c.Estado, c.IP;
GO

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS ÚTILES
-- =====================================================

-- SP: Crear incidente
CREATE PROCEDURE sp_CrearIncidente
    @Titulo NVARCHAR(200),
    @Descripcion NVARCHAR(MAX),
    @IdReportero INT,
    @Ubicacion NVARCHAR(200),
    @Latitud DECIMAL(9,6),
    @Longitud DECIMAL(9,6),
    @Prioridad NVARCHAR(20) = 'Moderado'
AS
BEGIN
    INSERT INTO Incidentes (Titulo, Descripcion, IdReportero, Ubicacion, Latitud, Longitud, Prioridad, Estado)
    VALUES (@Titulo, @Descripcion, @IdReportero, @Ubicacion, @Latitud, @Longitud, @Prioridad, 'Abierto');
    
    SELECT SCOPE_IDENTITY() AS IdIncidente;
END;
GO

-- SP: Asignar patrulla a incidente
CREATE PROCEDURE sp_AsignarPatrulla
    @IdIncidente INT,
    @IdPatrulla INT
AS
BEGIN
    UPDATE Incidentes 
    SET IdPatrullaAsignada = @IdPatrulla, Estado = 'En Proceso'
    WHERE IdIncidente = @IdIncidente;
    
    INSERT INTO AuditoriaLog (IdUsuario, Accion, Tabla, IdRegistro, ValoresNuevos)
    VALUES (NULL, 'ASIGNAR_PATRULLA', 'Incidentes', @IdIncidente, 'IdPatrulla=' + CAST(@IdPatrulla AS NVARCHAR(10)));
END;
GO

-- SP: Resolver incidente
CREATE PROCEDURE sp_ResolverIncidente
    @IdIncidente INT,
    @IdAgente INT,
    @Notas NVARCHAR(MAX)
AS
BEGIN
    UPDATE Incidentes 
    SET Estado = 'Resuelto', FechaResolucion = GETDATE()
    WHERE IdIncidente = @IdIncidente;
    
    INSERT INTO Respuestas (IdIncidente, IdAgente, Notas)
    VALUES (@IdIncidente, @IdAgente, @Notas);
END;
GO

-- =====================================================
-- DATOS DE PRUEBA (OPCIONAL)
-- =====================================================

-- Insertar usuarios de prueba
INSERT INTO Usuarios (NombreCompleto, TipoUsuario, TipoDocumento, Documento, Email, Teléfono, Estado) VALUES
('Juan Administrador', 'Admin', 'CC', '1000000001', 'admin@seguridadchia.com', '3105551234', 1),
('María Supervisora', 'Supervisor', 'CC', '1000000002', 'supervisor@seguridadchia.com', '3105551235', 1),
('Carlos Agente', 'Agente', 'CC', '1000000003', 'agente@seguridadchia.com', '3105551236', 1),
('Patricia Patrullera', 'Patrullero', 'CC', '1000000004', 'patrullero@seguridadchia.com', '3105551237', 1),
('Luis Patrullero2', 'Patrullero', 'CC', '1000000005', 'patrullero2@seguridadchia.com', '3105551238', 1);
GO

-- Insertar patrullas de prueba
INSERT INTO Patrullas (Numero, IdLider, Zona, Estado, Latitud, Longitud, VehiculoMatricula) VALUES
('P-001', 4, 'Centro', 'En Servicio', 4.7110, -74.0721, 'ABC123'),
('P-002', 5, 'Norte', 'Disponible', 4.7500, -74.0500, 'XYZ789');
GO

-- Insertar cámaras de prueba
INSERT INTO Camaras (Numero, Ubicacion, Latitud, Longitud, Resolucion, Estado, IP, Puerto, TipoAcceso, FechaInstalacion) VALUES
('CAM-001', 'Entrada Principal', 4.7110, -74.0721, '1080p', 'Activa', '192.168.1.10', 554, 'RTSP', '2024-01-15'),
('CAM-002', 'Zona Sur', 4.7050, -74.0680, '4K', 'Activa', '192.168.1.11', 554, 'RTSP', '2024-02-20'),
('CAM-003', 'Almacén', 4.7200, -74.0750, '720p', 'Mantenimiento', '192.168.1.12', 554, 'RTSP', '2024-03-10');
GO

-- Insertar incidentes de prueba
INSERT INTO Incidentes (Titulo, Descripcion, IdReportero, IdPatrullaAsignada, Ubicacion, Latitud, Longitud, Prioridad, Estado, IdCamara) VALUES
('Intrusión detectada en zona sur', 'Se detectó movimiento no autorizado en el perímetro sur.', 3, 1, 'Zona Sur', 4.7050, -74.0680, 'Crítico', 'En Proceso', 2),
('Falla en cámara principal', 'La cámara de entrada dejó de transmitir señal.', 3, NULL, 'Entrada Principal', 4.7110, -74.0721, 'Moderado', 'Abierto', 1),
('Alerta de ruido', 'Sonido anormal detectado en almacén.', 2, NULL, 'Almacén', 4.7200, -74.0750, 'Bajo', 'Abierto', 3);
GO

PRINT '✅ Base de datos SeguridadChia creada exitosamente con tablas, índices, vistas y procedimientos almacenados.';
GO
