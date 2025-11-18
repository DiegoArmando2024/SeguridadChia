# 📊 Modelo Multidimensional - SeguridadChia DW (Data Warehouse)

## 🎯 Descripción General

El modelo multidimensional de SeguridadChia es un Data Warehouse (DW) diseñado para análisis y reportes de vigilancia. Utiliza un esquema **Copo de Nieve (Snowflake)** que normaliza las dimensiones para optimizar almacenamiento y consultas analíticas.

**Propósito:** 
- Análisis histórico de incidentes
- Métricas de desempeño de patrullas
- Monitoreo en tiempo real de cámaras
- Reporting ejecutivo de seguridad

---

## 🏗️ Arquitectura del DW

```
OLTP (Sistema Transaccional)          ETL (Extracción, Transformación, Carga)          OLAP (Data Warehouse Analítico)
     ↓                                           ↓                                              ↓
┌──────────────────┐                 ┌─────────────────────┐                    ┌──────────────────────┐
│  SeguridadChia   │  Extrae datos   │  Proceso ETL        │  Carga datos       │  SeguridadChia_DW    │
│  (Operacional)   │   (diarios)     │  • Limpia           │  procesados        │  (Analítico)         │
│                  │                 │  • Valida           │                    │                      │
│  • Usuarios      │ ─────────────→  │  • Agrega           │ ─────────────→     │ Tablas de Hechos:    │
│  • Patrullas     │                 │  • Calcula métricas │                    │  • hechos_incidentes │
│  • Incidentes    │                 │  • Carga al DW      │                    │  • hechos_eventos    │
│  • Cámaras       │                 │                     │                    │  • hechos_respuesta  │
│  • Eventos       │                 └─────────────────────┘                    │                      │
└──────────────────┘                                                            │ Dimensiones:         │
                                                                                 │  • dim_usuario       │
                                                                                 │  • dim_patrulla      │
                                                                                 │  • dim_camara        │
                                                                                 │  • dim_tiempo        │
                                                                                 │  • dim_ubicacion     │
                                                                                 │  • dim_prioridad     │
                                                                                 └──────────────────────┘
```

---

## 📐 Esquema Copo de Nieve (Snowflake)

```
                                    ┌─────────────────┐
                                    │   DIM_TIEMPO    │
                                    │─────────────────│
                                    │ IdFecha (PK)    │
                                    │ Año             │
                                    │ Mes             │
                                    │ Dia             │
                                    │ Trimestre       │
                                    │ Semana          │
                                    │ DiaNameSemana   │
                                    └────────┬────────┘
                                             │
                ┌────────────────────────────┼────────────────────────────┐
                │                            │                            │
                ▼                            ▼                            ▼
    ┌───────────────────────┐   ┌──────────────────────┐   ┌─────────────────────┐
    │  HECHOS_INCIDENTES    │   │   DIM_USUARIO       │   │   DIM_PATRULLA      │
    │───────────────────────│   │──────────────────────│   │─────────────────────│
    │ IdIncidenteHecho (PK) │   │ IdUsuario (PK)      │   │ IdPatrulla (PK)     │
    │ IdFecha (FK) ─────────┼───┤ IdFecha (FK)        │   │ IdFecha (FK)        │
    │ IdUsuario (FK) ───────┼──→│ NombreCompleto      │   │ Numero              │
    │ IdPatrulla (FK) ──────┼───┤ TipoUsuario         │   │ Zona                │
    │ IdCamara (FK) ────────┼───┤ Email               │   │ Estado              │
    │ IdUbicacion (FK) ─────┼──→│ Estado              │   │ VehiculoMatricula   │
    │ IdPrioridad (FK) ──────┼───┤ FechaRegistro       │   │ FechaRegistro       │
    │ IdStatus (FK)         │   └──────────────────────┘   │ CantidadAgentes     │
    │                       │                              └─────────────────────┘
    │ CantIncidentes        │
    │ CantResueltos         │         ┌──────────────────┐
    │ CantPendientes        │         │  DIM_CAMARA      │
    │ TiempoPromResolucion  │         │──────────────────│
    │ CantPersonasAfectadas │    ┌───→│ IdCamara (PK)    │
    │ SumaAlertas           │    │    │ Numero           │
    │ MinutosPromedio       │    │    │ Ubicacion        │
    └───────────┬───────────┘    │    │ Estado           │
                │                │    │ Resolucion       │
                └────────────────┼───→│ FechaInstalacion │
                                 │    │ TipoAcceso       │
                                 │    └──────────────────┘
                                 │
                                 │    ┌──────────────────┐
                                 │    │  DIM_UBICACION   │
                                 │    │──────────────────│
                                 └───→│ IdUbicacion (PK) │
                                      │ Direccion        │
                                      │ Latitud          │
                                      │ Longitud         │
                                      │ Zona             │
                                      │ Ciudad           │
                                      │ Sector           │
                                      └──────────────────┘
```

---

## 📋 Definición de Tablas Multidimensionales

### 🎯 TABLAS DE HECHOS

#### **1. HECHOS_INCIDENTES** (Tabla Principal)

Almacena métricas y medidas de incidentes.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdIncidenteHecho` | INT (PK) | Clave surrogate |
| `IdFecha` | INT (FK) | Referencia a DIM_TIEMPO |
| `IdUsuario` | INT (FK) | Usuario que reportó |
| `IdPatrulla` | INT (FK) | Patrulla asignada |
| `IdCamara` | INT (FK) | Cámara que capturó |
| `IdUbicacion` | INT (FK) | Ubicación del incidente |
| `IdPrioridad` | INT (FK) | Nivel de prioridad |
| `IdStatus` | INT (FK) | Estado actual |
| **Medidas:** | | |
| `CantIncidentes` | INT | Contador de incidentes |
| `CantResueltos` | INT | Incidentes resueltos |
| `CantPendientes` | INT | Incidentes pendientes |
| `CantCriticos` | INT | Incidentes críticos |
| `TiempoPromResolucion` | DECIMAL | Minutos promedio |
| `CantPersonasAfectadas` | INT | Total de personas |
| `CantAgentesMovilizados` | INT | Agentes asignados |
| `SumaTiempoRespuesta` | INT | Minutos acumulados |

**Granularidad:** Diaria por usuario, patrulla y ubicación

---

#### **2. HECHOS_EVENTOS** (Eventos de Vigilancia)

Log de eventos capturados por cámaras.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdEventoHecho` | INT (PK) | Clave surrogate |
| `IdFecha` | INT (FK) | Fecha del evento |
| `IdCamara` | INT (FK) | Cámara que capturó |
| `IdUbicacion` | INT (FK) | Ubicación |
| `IdTipoEvento` | INT (FK) | Tipo: Movimiento, Sonido, etc. |
| `IdSeveridad` | INT (FK) | Nivel de severidad |
| **Medidas:** | | |
| `CantEventos` | INT | Contador de eventos |
| `CantMovimientos` | INT | Eventos de movimiento |
| `CantAnomalias` | INT | Eventos anómalos |
| `CantAlertas` | INT | Alertas generadas |
| `URLUltimaGrabacion` | NVARCHAR(500) | Último video capturado |

**Granularidad:** Diaria por cámara y tipo de evento

---

#### **3. HECHOS_RESPUESTA** (Seguimiento de Respuesta)

Métricas de respuesta a incidentes.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdRespuestaHecho` | INT (PK) | Clave surrogate |
| `IdFecha` | INT (FK) | Fecha de respuesta |
| `IdUsuario` | INT (FK) | Agente que responde |
| `IdPatrulla` | INT (FK) | Patrulla que responde |
| `IdIncidenteOrigen` | INT | Incidente original |
| **Medidas:** | | |
| `CantRespuestas` | INT | Contador |
| `TiempoPromRespuesta` | DECIMAL | Minutos |
| `CantExitosas` | INT | Respuestas exitosas |
| `CantFallidas` | INT | Respuestas fallidas |
| `TiempoTotal` | INT | Minutos acumulados |

**Granularidad:** Diaria por usuario/patrulla

---

### 📊 TABLAS DE DIMENSIONES

#### **1. DIM_USUARIO** (Dimensión de Usuarios)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdUsuario` | INT (PK) | Clave natural del origen |
| `IdFecha` | INT (FK) | Fecha de registro |
| `NombreCompleto` | NVARCHAR(200) | Nombre |
| `TipoUsuario` | NVARCHAR(50) | Admin, Agente, Patrullero |
| `Email` | NVARCHAR(100) | Correo |
| `Estado` | BIT | Activo/Inactivo |
| `FechaRegistro` | DATE | Cuando se registró |
| `FechaInicioVigencia` | DATE | Fecha de inicio en DW |
| `FechaFinVigencia` | DATE | Fecha de fin (SCD Type 2) |
| `EsActual` | BIT | 1=Actual, 0=Histórico |

**Tipo:** Slowly Changing Dimension (SCD Type 2)

---

#### **2. DIM_PATRULLA** (Dimensión de Patrullas)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdPatrulla` | INT (PK) | Clave natural |
| `Numero` | NVARCHAR(50) | Código (P-001) |
| `IdLiderUsuario` | INT (FK) | Usuario líder |
| `Zona` | NVARCHAR(100) | Zona asignada |
| `VehiculoMatricula` | NVARCHAR(20) | Vehículo |
| `FechaRegistro` | DATE | Cuando se creó |
| `FechaInicioVigencia` | DATE | Vigencia en DW |
| `FechaFinVigencia` | DATE | Fin de vigencia |
| `EsActual` | BIT | Registro actual |

---

#### **3. DIM_CAMARA** (Dimensión de Cámaras)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdCamara` | INT (PK) | Clave natural |
| `Numero` | NVARCHAR(50) | Código (CAM-001) |
| `Ubicacion` | NVARCHAR(200) | Ubicación física |
| `Resolucion` | NVARCHAR(50) | 720p, 1080p, 4K |
| `Estado` | NVARCHAR(50) | Activa, Inactiva |
| `IP` | VARCHAR(45) | Dirección IP |
| `TipoAcceso` | NVARCHAR(50) | RTSP, HTTP |
| `FechaInstalacion` | DATE | Fecha de instalación |
| `Latitud` | DECIMAL(9,6) | GPS |
| `Longitud` | DECIMAL(9,6) | GPS |
| `FechaInicioVigencia` | DATE | Vigencia en DW |
| `FechaFinVigencia` | DATE | Fin |
| `EsActual` | BIT | Actual/Histórico |

---

#### **4. DIM_TIEMPO** (Dimensión Temporal)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdFecha` | INT (PK) | Clave: YYYYMMDD |
| `Fecha` | DATE | Fecha completa |
| `Año` | INT | 2024, 2025 |
| `Trimestre` | INT | 1-4 |
| `Mes` | INT | 1-12 |
| `NombreMes` | NVARCHAR(20) | Enero, Febrero |
| `Semana` | INT | 1-53 |
| `Dia` | INT | 1-31 |
| `NombreDia` | NVARCHAR(20) | Lunes, Martes |
| `DiaSemana` | INT | 1-7 |
| `EsFestivo` | BIT | Es día festivo |
| `EsFinSemana` | BIT | Es fin de semana |
| `EsÚltimoMes` | BIT | Es último mes del año |

**Rango:** 2020-2030 (10 años, ~3650 registros)

---

#### **5. DIM_UBICACION** (Dimensión Geográfica)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdUbicacion` | INT (PK) | Clave surrogate |
| `Direccion` | NVARCHAR(200) | Dirección completa |
| `Latitud` | DECIMAL(9,6) | Coordenada GPS |
| `Longitud` | DECIMAL(9,6) | Coordenada GPS |
| `Zona` | NVARCHAR(100) | Zona (Norte, Sur) |
| `Sector` | NVARCHAR(100) | Sector administrativo |
| `Ciudad` | NVARCHAR(100) | Bogotá |
| `Departamento` | NVARCHAR(100) | Cundinamarca |
| `Pais` | NVARCHAR(100) | Colombia |
| `CodigoPostal` | NVARCHAR(20) | CP |

---

#### **6. DIM_PRIORIDAD** (Dimensión de Prioridad)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdPrioridad` | INT (PK) | 1, 2, 3 |
| `Nombre` | NVARCHAR(50) | Crítico, Moderado, Bajo |
| `Descripcion` | NVARCHAR(200) | Explicación |
| `NivelNumerico` | TINYINT | 3, 2, 1 |
| `Color` | NVARCHAR(10) | #FF0000, #FFA500, #00FF00 |

---

#### **7. DIM_STATUS_INCIDENTE** (Dimensión de Estados)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdStatus` | INT (PK) | Clave |
| `Nombre` | NVARCHAR(50) | Abierto, En Proceso |
| `Descripcion` | NVARCHAR(200) | Explicación |
| `Orden` | TINYINT | Orden de flujo (1-4) |

---

## 🔄 Flujo ETL (Extracción, Transformación, Carga)

### Proceso ETL Diario (Nocturno)

```
1. EXTRACCIÓN
   ├─ Leer transacciones desde SeguridadChia
   ├─ Identificar registros nuevos/modificados
   └─ Cargar en tablas temporales

2. VALIDACIÓN
   ├─ Verificar integridad referencial
   ├─ Validar rangos de datos
   └─ Detectar anomalías

3. TRANSFORMACIÓN
   ├─ Cálculo de medidas (agregaciones)
   ├─ Asignación de dimensiones
   ├─ Aplicar reglas de negocio
   └─ Generar claves subrogadas

4. CARGA
   ├─ Insertar en tablas de hechos
   ├─ Actualizar dimensiones (SCD)
   ├─ Actualizar históricos
   └─ Refreshear vistas materializadas

5. VERIFICACIÓN
   ├─ Reconciliación de conteos
   ├─ Validar métricas
   └─ Generar reporte de carga
```

### Scripts ETL Ejemplo

```sql
-- EXTRACCIÓN Y TRANSFORMACIÓN
INSERT INTO HECHOS_INCIDENTES (
    IdFecha, IdUsuario, IdPatrulla, IdCamara, IdUbicacion, 
    IdPrioridad, IdStatus,
    CantIncidentes, CantResueltos, CantPendientes, 
    TiempoPromResolucion
)
SELECT 
    CAST(FORMAT(i.FechaReporte, 'yyyyMMdd') AS INT) AS IdFecha,
    i.IdReportero,
    i.IdPatrullaAsignada,
    i.IdCamara,
    u.IdUbicacion,
    p.IdPrioridad,
    s.IdStatus,
    COUNT(*) AS CantIncidentes,
    SUM(CASE WHEN i.Estado = 'Resuelto' THEN 1 ELSE 0 END) AS CantResueltos,
    SUM(CASE WHEN i.Estado IN ('Abierto', 'En Proceso') THEN 1 ELSE 0 END) AS CantPendientes,
    AVG(DATEDIFF(MINUTE, i.FechaReporte, i.FechaResolucion)) AS TiempoPromResolucion
FROM SeguridadChia.dbo.Incidentes i
LEFT JOIN DIM_USUARIO u ON i.IdReportero = u.IdUsuario
LEFT JOIN DIM_PRIORIDAD p ON i.Prioridad = p.Nombre
LEFT JOIN DIM_STATUS_INCIDENTE s ON i.Estado = s.Nombre
WHERE CAST(i.FechaReporte AS DATE) = CAST(GETDATE() AS DATE)
GROUP BY 
    CAST(FORMAT(i.FechaReporte, 'yyyyMMdd') AS INT),
    i.IdReportero, i.IdPatrullaAsignada, i.IdCamara,
    u.IdUbicacion, p.IdPrioridad, s.IdStatus;

-- ACTUALIZAR DIMENSIÓN (SCD Type 2)
UPDATE DIM_USUARIO
SET EsActual = 0, FechaFinVigencia = GETDATE()
WHERE IdUsuario IN (SELECT IdUsuario FROM Usuarios WHERE Estado = 0)
  AND EsActual = 1;

INSERT INTO DIM_USUARIO (IdUsuario, NombreCompleto, TipoUsuario, Email, Estado, 
                         FechaInicioVigencia, EsActual)
SELECT IdUsuario, NombreCompleto, TipoUsuario, Email, Estado,
       GETDATE(), 1
FROM SeguridadChia.dbo.Usuarios
WHERE CAST(FechaRegistro AS DATE) = CAST(GETDATE() AS DATE);
```

---

## 📈 Vistas Analíticas (Cubes/Star Views)

### Vista: Resumen Diario de Incidentes

```sql
CREATE VIEW vw_ResumenDiarioIncidentes AS
SELECT 
    t.Fecha,
    t.NombreDia,
    COALESCE(hi.CantIncidentes, 0) AS TotalIncidentes,
    COALESCE(hi.CantResueltos, 0) AS Resueltos,
    COALESCE(hi.CantPendientes, 0) AS Pendientes,
    COALESCE(hi.CantCriticos, 0) AS Críticos,
    COALESCE(ROUND(hi.TiempoPromResolucion, 2), 0) AS TiempoPromedio
FROM DIM_TIEMPO t
LEFT JOIN HECHOS_INCIDENTES hi ON t.IdFecha = hi.IdFecha
WHERE t.Fecha >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))
ORDER BY t.Fecha DESC;
```

### Vista: Desempeño por Patrulla

```sql
CREATE VIEW vw_DesempenoPatrullasDW AS
SELECT 
    p.Numero AS Patrulla,
    p.Zona,
    SUM(hi.CantIncidentes) AS IncidentesAtendidos,
    ROUND(AVG(hi.TiempoPromResolucion), 2) AS TiempoPromResolucion,
    SUM(hi.CantResueltos) AS Resueltos,
    SUM(hi.CantPendientes) AS Pendientes
FROM HECHOS_INCIDENTES hi
JOIN DIM_PATRULLA p ON hi.IdPatrulla = p.IdPatrulla
WHERE p.EsActual = 1
GROUP BY p.Numero, p.Zona
ORDER BY IncidentesAtendidos DESC;
```

### Vista: Estado de Cámaras

```sql
CREATE VIEW vw_EstadoCamarasDW AS
SELECT 
    c.Numero,
    c.Ubicacion,
    c.Estado,
    COALESCE(he.CantEventos, 0) AS EventosHoy,
    COALESCE(he.CantAlertas, 0) AS AlertasHoy,
    c.UltimaActividad
FROM DIM_CAMARA c
LEFT JOIN HECHOS_EVENTOS he ON c.IdCamara = he.IdCamara 
    AND he.IdFecha = CAST(FORMAT(GETDATE(), 'yyyyMMdd') AS INT)
WHERE c.EsActual = 1
ORDER BY c.Ubicacion;
```

---

## 📊 Ejemplos de Reportes

### Reporte 1: Top 5 Patrullas por Efectividad

```sql
SELECT TOP 5
    p.Numero,
    COUNT(DISTINCT hi.IdIncidenteHecho) AS IncidentesAtendidos,
    CAST(SUM(CASE WHEN hi.CantResueltos > 0 THEN 1 ELSE 0 END) * 100.0 
         / COUNT(DISTINCT hi.IdIncidenteHecho) AS DECIMAL(5,2)) AS TasaResolucion,
    ROUND(AVG(hi.TiempoPromResolucion), 2) AS TiempoPromMinutos
FROM HECHOS_INCIDENTES hi
JOIN DIM_PATRULLA p ON hi.IdPatrulla = p.IdPatrulla
WHERE hi.IdFecha BETWEEN CAST(FORMAT(DATEADD(MONTH, -1, GETDATE()), 'yyyyMMdd') AS INT) 
                     AND CAST(FORMAT(GETDATE(), 'yyyyMMdd') AS INT)
GROUP BY p.Numero
ORDER BY TasaResolucion DESC;
```

### Reporte 2: Análisis de Incidentes por Hora del Día

```sql
SELECT 
    DATEPART(HOUR, i.FechaReporte) AS HoraDelDia,
    COUNT(*) AS CantIncidentes,
    SUM(CASE WHEN i.Prioridad = 'Crítico' THEN 1 ELSE 0 END) AS Críticos,
    ROUND(AVG(DATEDIFF(MINUTE, i.FechaReporte, i.FechaResolucion)), 2) AS TiempoPromedio
FROM SeguridadChia.dbo.Incidentes i
WHERE CAST(i.FechaReporte AS DATE) = CAST(GETDATE() AS DATE)
GROUP BY DATEPART(HOUR, i.FechaReporte)
ORDER BY HoraDelDia;
```

### Reporte 3: Heatmap de Incidentes por Zona

```sql
SELECT 
    u.Zona,
    COUNT(hi.IdIncidenteHecho) AS Incidentes,
    ROUND(AVG(hi.TiempoPromResolucion), 2) AS TiempoPromedio,
    SUM(hi.CantPersonasAfectadas) AS PersonasAfectadas,
    CAST(ROUND(AVG(u.Latitud), 4) AS NVARCHAR(20)) + ',' + 
    CAST(ROUND(AVG(u.Longitud), 4) AS NVARCHAR(20)) AS CooordGPS
FROM HECHOS_INCIDENTES hi
JOIN DIM_UBICACION u ON hi.IdUbicacion = u.IdUbicacion
GROUP BY u.Zona
ORDER BY Incidentes DESC;
```

---

## 🎯 Características Clave del Modelo

### ✅ Ventajas Snowflake

1. **Normalización de dimensiones** → Menos redundancia
2. **Mejor rendimiento en actualizaciones** → SCD fácil
3. **Fácil de entender** → Estructura jerárquica clara
4. **Escalable** → Soporta muchas dimensiones

### ⚡ Optimizaciones

- **Índices en claves foráneas** para JOIN rápidos
- **Columnas EsActual** para filtrar datos vigentes
- **Vistas materializadas** para consultas frecuentes
- **Particionamiento por fecha** para grandes tablas

---

## 🔐 Seguridad y Cumplimiento

- Acceso restringido a datos de usuario
- Auditoría de consultas analíticas
- Cumplimiento GDPR (derecho al olvido)
- Cifrado de datos en reposo

---

## 📞 Próximos Pasos

1. **Implementar ETL:** Scripts automáticos diarios
2. **Crear cubes OLAP:** Microsoft Analysis Services o similares
3. **Dashboard ejecutivo:** Power BI, Tableau o Looker
4. **Data Mining:** Análisis predictivo de incidentes

---

**Última actualización:** 17/11/2025 | **Versión:** 1.0
