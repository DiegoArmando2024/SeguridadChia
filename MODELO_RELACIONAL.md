# 📊 Modelo Relacional - SeguridadChia

## 🎯 Descripción General

El modelo relacional de SeguridadChia es una base de datos diseñada para gestionar sistemas de vigilancia inteligente, incluyendo:
- Gestión de incidentes de seguridad
- Seguimiento de patrullas y agentes
- Monitoreo de cámaras de vigilancia
- Control de usuarios y permisos

---

## 🏗️ Estructura de Tablas Principales

### **1. USUARIOS (Users)**

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdUsuario` | INT (PK) | Identificador único del usuario |
| `NombreCompleto` | NVARCHAR(200) | Nombre completo del agente/usuario |
| `TipoUsuario` | NVARCHAR(50) | Tipo: Admin, Agente, Patrullero, Supervisor |
| `TipoDocumento` | NVARCHAR(50) | CC, CE, Pasaporte, etc. |
| `Documento` | NVARCHAR(20) | Número de identificación |
| `Email` | NVARCHAR(100) | Correo electrónico |
| `Teléfono` | NVARCHAR(20) | Contacto telefónico |
| `Estado` | BIT | 1=Activo, 0=Inactivo |
| `FechaRegistro` | DATETIME | Fecha de creación del registro |

**Relaciones:**
- 1:N con `Patrullas` (un usuario puede liderar múltiples patrullas)
- 1:N con `Incidentes` (un usuario puede reportar múltiples incidentes)

---

### **2. PATRULLAS (Patrullas)**

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdPatrulla` | INT (PK) | Identificador único |
| `Numero` | NVARCHAR(50) | Código de patrulla (P-001, P-002, etc.) |
| `IdLider` | INT (FK) | Usuario líder de la patrulla |
| `Zona` | NVARCHAR(100) | Zona asignada (Norte, Sur, Centro, etc.) |
| `Estado` | NVARCHAR(50) | En Servicio, Disponible, En Patrullaje |
| `Latitud` | DECIMAL(9,6) | Coordenada GPS actual |
| `Longitud` | DECIMAL(9,6) | Coordenada GPS actual |
| `FechaUltimaActualizacion` | DATETIME | Última actualización de ubicación |
| `VehiculoMatricula` | NVARCHAR(20) | Matrícula del vehículo |

**Relaciones:**
- N:1 con `Usuarios` (IdLider)
- 1:N con `Incidentes` (una patrulla responde a múltiples incidentes)

---

### **3. INCIDENTES (Incidentes)**

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdIncidente` | INT (PK) | Identificador único |
| `Titulo` | NVARCHAR(200) | Descripción breve del incidente |
| `Descripcion` | NVARCHAR(MAX) | Detalles completos |
| `IdReportero` | INT (FK) | Usuario que reportó el incidente |
| `IdPatrullaAsignada` | INT (FK) | Patrulla encargada |
| `Ubicacion` | NVARCHAR(200) | Dirección o descripción de ubicación |
| `Latitud` | DECIMAL(9,6) | Coordenada GPS |
| `Longitud` | DECIMAL(9,6) | Coordenada GPS |
| `Prioridad` | NVARCHAR(20) | Crítico, Moderado, Bajo |
| `Estado` | NVARCHAR(50) | Abierto, En Proceso, Resuelto, Cerrado |
| `FechaReporte` | DATETIME | Fecha y hora del reporte |
| `FechaResolucion` | DATETIME | Fecha y hora de resolución |
| `CamaraId` | INT (FK) | Cámara que capturó el incidente (opcional) |

**Relaciones:**
- N:1 con `Usuarios` (IdReportero)
- N:1 con `Patrullas` (IdPatrullaAsignada)
- N:1 con `Camaras` (CamaraId)

---

### **4. CÁMARAS (Camaras)**

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `IdCamara` | INT (PK) | Identificador único |
| `Numero` | NVARCHAR(50) | Código de cámara (CAM-001, etc.) |
| `Ubicacion` | NVARCHAR(200) | Ubicación física de la cámara |
| `Latitud` | DECIMAL(9,6) | Coordenada GPS |
| `Longitud` | DECIMAL(9,6) | Coordenada GPS |
| `Resolucion` | NVARCHAR(50) | 720p, 1080p, 4K |
| `Estado` | NVARCHAR(50) | Activa, Inactiva, Mantenimiento |
| `IP` | VARCHAR(45) | Dirección IP de la cámara |
| `Puerto` | INT | Puerto RTSP/HTTP |
| `Usuario` | NVARCHAR(100) | Usuario de acceso a la cámara |
| `Contraseña` | NVARCHAR(255) | Contraseña encriptada |
| `TipoAcceso` | NVARCHAR(50) | RTSP, HTTP, ONVIF |
| `FechaInstalacion` | DATE | Fecha de instalación |
| `UltimaActividad` | DATETIME | Último acceso registrado |

**Relaciones:**
- 1:N con `Incidentes` (una cámara puede capturar múltiples incidentes)

---

## 📋 Tablas Catálogos

### **5. ESTADOS_INCIDENTE (Estados predefinidos)**

| Campo | Tipo |
|-------|------|
| `IdEstado` | INT (PK) |
| `Nombre` | NVARCHAR(50) |
| `Descripcion` | NVARCHAR(200) |

**Valores:**
- Abierto
- En Proceso
- Resuelto
- Cerrado

---

### **6. PRIORIDADES (Niveles de severidad)**

| Campo | Tipo |
|-------|------|
| `IdPrioridad` | INT (PK) |
| `Nombre` | NVARCHAR(20) |
| `NivelNumerico` | TINYINT |

**Valores:**
- Crítico (3)
- Moderado (2)
- Bajo (1)

---

## 🔗 Diagrama Entidad-Relación (ER)

```
┌──────────────────────┐
│      USUARIOS        │
├──────────────────────┤
│ PK IdUsuario         │
│    NombreCompleto    │
│    TipoUsuario       │
│    Email             │
│    Estado            │
└──────────────────────┘
         │
         │ 1:N (Líder)
         ↓
┌──────────────────────┐         ┌──────────────────────┐
│     PATRULLAS        │    1:N  │     INCIDENTES       │
├──────────────────────┤◄────────┤──────────────────────┤
│ PK IdPatrulla        │         │ PK IdIncidente       │
│ FK IdLider           │         │ FK IdReportero       │
│    Numero            │         │ FK IdPatrulla        │
│    Zona              │         │ FK IdCamara          │
│    Estado            │         │    Titulo            │
│    Latitud/Longitud  │         │    Prioridad         │
│    VehiculoMatricula │         │    Estado            │
└──────────────────────┘         │    Latitud/Longitud  │
                                 └──────────────────────┘
                                          │
                                    N:1 (Captura)
                                          ↓
                                 ┌──────────────────────┐
                                 │      CÁMARAS         │
                                 ├──────────────────────┤
                                 │ PK IdCamara          │
                                 │    Numero            │
                                 │    Ubicacion         │
                                 │    Resolucion        │
                                 │    Estado            │
                                 │    IP/Puerto         │
                                 │    Latitud/Longitud  │
                                 └──────────────────────┘
```

---

## 📐 Relaciones y Cardinalidades

| Relación | Tipo | Descripción |
|----------|------|-------------|
| Usuario → Patrulla | 1:N | Un usuario puede liderar múltiples patrullas |
| Usuario → Incidente | 1:N | Un usuario puede reportar múltiples incidentes |
| Patrulla → Incidente | 1:N | Una patrulla puede atender múltiples incidentes |
| Cámara → Incidente | 1:N | Una cámara puede capturar múltiples incidentes |

---

## 🔑 Claves Primarias y Foráneas

### **Claves Primarias (PK)**
- `Usuarios.IdUsuario`
- `Patrullas.IdPatrulla`
- `Incidentes.IdIncidente`
- `Camaras.IdCamara`

### **Claves Foráneas (FK)**
- `Patrullas.IdLider` → `Usuarios.IdUsuario`
- `Incidentes.IdReportero` → `Usuarios.IdUsuario`
- `Incidentes.IdPatrullaAsignada` → `Patrullas.IdPatrulla`
- `Incidentes.CamaraId` → `Camaras.IdCamara`

---

## 📊 Índices Recomendados

```sql
-- Búsquedas rápidas por estado
CREATE INDEX IX_Incidentes_Estado ON Incidentes(Estado);

-- Búsquedas por ubicación (GPS)
CREATE INDEX IX_Camaras_GPS ON Camaras(Latitud, Longitud);
CREATE INDEX IX_Patrullas_GPS ON Patrullas(Latitud, Longitud);

-- Búsquedas por fecha
CREATE INDEX IX_Incidentes_Fecha ON Incidentes(FechaReporte);

-- Búsquedas por usuario
CREATE INDEX IX_Incidentes_Reportero ON Incidentes(IdReportero);
CREATE INDEX IX_Patrullas_Lider ON Patrullas(IdLider);
```

---

## 🔒 Restricciones de Integridad

### **NOT NULL**
- Usuarios: NombreCompleto, TipoUsuario, Email, Estado
- Patrullas: Numero, IdLider, Zona, Estado
- Incidentes: Titulo, IdReportero, Ubicacion, Prioridad, Estado, FechaReporte
- Cámaras: Numero, Ubicacion, Resolucion, Estado, IP

### **UNIQUE**
- Usuarios.Email
- Patrullas.Numero
- Incidentes.IdIncidente
- Camaras.Numero, Camaras.IP

### **CHECK**
- Incidentes.Prioridad IN ('Crítico', 'Moderado', 'Bajo')
- Incidentes.Estado IN ('Abierto', 'En Proceso', 'Resuelto', 'Cerrado')
- Patrullas.Estado IN ('En Servicio', 'Disponible', 'En Patrullaje')
- Camaras.Estado IN ('Activa', 'Inactiva', 'Mantenimiento')

---

## 📈 Volumen de Datos Estimado

| Tabla | Registros Estimados | Crecimiento |
|-------|---------------------|------------|
| Usuarios | 50-200 | Lento |
| Patrullas | 20-50 | Medio |
| Incidentes | 1,000-10,000/mes | Rápido |
| Cámaras | 30-100 | Lento |

---

## 🔐 Consideraciones de Seguridad

1. **Encriptación de Contraseñas:**
   - Las contraseñas de cámaras deben almacenarse encriptadas (AES-256)

2. **Auditoría:**
   - Registrar cambios en estados de incidentes
   - Rastrear quien modificó información crítica

3. **Acceso:**
   - Usuarios Admin: acceso completo
   - Supervisores: lectura/escritura sobre incidentes y patrullas
   - Agentes: solo sus propios datos

4. **Backup:**
   - Backup diario de la BD
   - Replicación a servidor secundario

---

## 📝 Script de Creación (SQL Server)

Ver archivo `CREAR_BASE_DATOS.sql` en la carpeta del proyecto.

---

## 🔄 Evolución Futura

Tablas planeadas para versiones futuras:
- **Reportes**: Análisis y estadísticas
- **AuditoriaLog**: Registro de cambios
- **AlertasAutomaticas**: Reglas y notificaciones
- **EquiposIoT**: Sensores inteligentes

---

**Última actualización:** 17/11/2025
**Versión:** 1.0
