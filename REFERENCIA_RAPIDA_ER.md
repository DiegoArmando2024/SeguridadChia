# 🎯 Referencia Rápida - Modelo de Datos SeguridadChia

## 📊 Diagrama ASCII del Modelo ER

```
                            ┌──────────────────┐
                            │    USUARIOS      │
                            │──────────────────│
                            │ IdUsuario (PK)   │
                            │ NombreCompleto   │
                            │ TipoUsuario      │
                            │ Email            │
                            │ Documento        │
                            │ Estado           │
                            └────────┬─────────┘
                                     │
                  ┌──────────────────┼──────────────────┐
                  │ 1:N (Líder)      │      │1:N         │
                  ▼                  ▼      (Reportero)  ▼
        ┌──────────────────┐  ┌──────────────────────────────────┐
        │   PATRULLAS      │  │        INCIDENTES                │
        │──────────────────│  │──────────────────────────────────│
        │ IdPatrulla (PK)  │  │ IdIncidente (PK)                 │
        │ IdLider (FK) ────┼──┤ IdReportero (FK) ────────────┐   │
        │ Numero           │  │ IdPatrulla (FK) ─────────┐   │   │
        │ Zona             │  │ IdCamara (FK) ────┐      │   │   │
        │ Estado           │  │ Titulo             │      │   │   │
        │ Latitud/Longitud │  │ Prioridad          │      │   │   │
        │ Vehiculo         │  │ Estado             │      │   │   │
        └──────────────────┘  │ Ubicacion          │      │   │   │
                              │ Latitud/Longitud   │      │   │   │
                              │ FechaReporte       │      │   │   │
                              │ FechaResolucion    │      │   │   │
                              └────────┬───────────┘      │   │   │
                                       │                  │   │   │
                          1:N (Responde)│                  │   │   │
                                       │                  │   │   │
                      ┌────────────────┴──────────────────┼───┼───┤
                      ▼                                   │   │   │
            ┌──────────────────┐                         │   │   │
            │   RESPUESTAS     │                         │   │   │
            │──────────────────│                         │   │   │
            │ IdRespuesta (PK) │                         │   │   │
            │ IdIncidente (FK)─┼──────┐                  │   │   │
            │ IdAgente (FK)    │      │                  │   │   │
            │ TiempoRespuesta  │      │                  │   │   │
            │ Notas            │      │                  │   │   │
            └──────────────────┘      │                  │   │   │
                                      │                  │   │   │
                           1:N        │                  │   │   │
                                      │                  │   │   │
                                      └──────────────────┼───┼───┤
                                                         │   │   │
                  ┌──────────────────────────────────────┼───┘   │
                  │                                      │        │
                  │                         N:1 (Captura)│        │
                  │                                      ▼        │
                  │                          ┌──────────────────┐ │
                  │                          │     CÁMARAS      │ │
                  │                          │──────────────────│ │
                  │                          │ IdCamara (PK)    │ │
                  │                          │ Numero           │ │
                  │                          │ Ubicacion        │ │
                  │                          │ Resolucion       │ │
                  │                          │ Estado           │ │
                  │                          │ IP               │ │
                  │                          │ Latitud/Longitud │ │
                  └──────────────────────────┤ Puerto           │ │
                                             └──────────────────┘ │
                                                                   │
                                          1:N (Eventos)           │
                                                 │                │
                                                 ▼                │
                                    ┌──────────────────────────┐  │
                                    │ EVENTOS_VIGILANCIA       │  │
                                    │──────────────────────────│  │
                                    │ IdEvento (PK)            │  │
                                    │ IdCamara (FK) ───────────┼──┘
                                    │ TipoEvento               │
                                    │ Descripcion              │
                                    │ Severidad                │
                                    │ URLGrabacion             │
                                    │ FechaEvento              │
                                    └──────────────────────────┘
```

---

## 📋 Tabla de Relaciones

| De | A | Relación | Tipo | Descripción |
|---|---|----------|------|-------------|
| Usuarios | Patrullas | 1:N | Líder | Un usuario lidera múltiples patrullas |
| Usuarios | Incidentes | 1:N | Reportero | Un usuario reporta múltiples incidentes |
| Patrullas | Incidentes | 1:N | Asignación | Una patrulla atiende múltiples incidentes |
| Usuarios | Respuestas | 1:N | Agente | Un agente genera múltiples respuestas |
| Incidentes | Respuestas | 1:N | Seguimiento | Un incidente tiene múltiples respuestas |
| Cámaras | Incidentes | 1:N | Captura | Una cámara captura múltiples incidentes |
| Cámaras | Eventos | 1:N | Origen | Una cámara genera múltiples eventos |

---

## 🔑 Claves y Restricciones

### Claves Primarias
- `Usuarios.IdUsuario`
- `Patrullas.IdPatrulla`
- `Camaras.IdCamara`
- `Incidentes.IdIncidente`
- `Respuestas.IdRespuesta`
- `EventosVigilancia.IdEvento`

### Claves Únicas (UNIQUE)
- `Usuarios.Email`
- `Usuarios.Documento`
- `Patrullas.Numero`
- `Camaras.Numero`
- `Camaras.IP`

### Restricciones CHECK

**Usuarios:**
- `TipoUsuario` IN ('Admin', 'Agente', 'Patrullero', 'Supervisor')

**Patrullas:**
- `Estado` IN ('En Servicio', 'Disponible', 'En Patrullaje')

**Cámaras:**
- `Estado` IN ('Activa', 'Inactiva', 'Mantenimiento')

**Incidentes:**
- `Prioridad` IN ('Crítico', 'Moderado', 'Bajo')
- `Estado` IN ('Abierto', 'En Proceso', 'Resuelto', 'Cerrado')

---

## 🏗️ Tabla de Volumen de Datos

| Tabla | Registros Iniciales | Crecimiento | Tipo |
|-------|---------------------|-------------|------|
| Usuarios | 50-100 | Lento | Maestro |
| Patrullas | 10-20 | Bajo | Maestro |
| Cámaras | 20-50 | Bajo | Maestro |
| Incidentes | 10-100/día | Rápido | Transaccional |
| Respuestas | 20-200/día | Muy Rápido | Log |
| EventosVigilancia | 1000-10000/día | Muy Rápido | Log |
| AuditoriaLog | 500-5000/día | Muy Rápido | Log |

---

## 💾 Estrategia de Índices

### Índices Críticos (Búsquedas Frecuentes)
```sql
-- Búsquedas por estado
CREATE INDEX IX_Incidentes_Estado ON Incidentes(Estado);
CREATE INDEX IX_Camaras_Estado ON Camaras(Estado);

-- Búsquedas de ubicación (GPS)
CREATE INDEX IX_Camaras_GPS ON Camaras(Latitud, Longitud);
CREATE INDEX IX_Patrullas_GPS ON Patrullas(Latitud, Longitud);
CREATE INDEX IX_Incidentes_GPS ON Incidentes(Latitud, Longitud);

-- Búsquedas por usuario
CREATE INDEX IX_Incidentes_Reportero ON Incidentes(IdReportero);
CREATE INDEX IX_Patrullas_Lider ON Patrullas(IdLider);
```

### Índices de Rendimiento (Consultas Agregadas)
```sql
-- Reportes y estadísticas
CREATE INDEX IX_Incidentes_Fecha ON Incidentes(FechaReporte);
CREATE INDEX IX_Respuestas_Fecha ON Respuestas(FechaRespuesta);
CREATE INDEX IX_Eventos_Fecha ON EventosVigilancia(FechaEvento);
```

---

## 🔒 Modelo de Seguridad

### Roles Sugeridos

| Rol | Permisos |
|-----|----------|
| **Admin** | CRUD completo en todas las tablas |
| **Supervisor** | Leer/Crear/Actualizar incidentes y patrullas; Leer usuarios |
| **Agente** | Crear incidentes, registrar respuestas |
| **Patrullero** | Ver incidentes asignados, actualizar ubicación |

### Encriptación Requerida
- `Usuarios.Contraseña` → SHA-256 o bcrypt
- `Camaras.Contraseña` → AES-256
- `Usuarios.Documento` → Considerar hasheado

---

## 📊 Ejemplo de Datos

### USUARIOS
```
IdUsuario | NombreCompleto        | TipoUsuario | Email               | Estado
1         | Juan Administrador    | Admin       | admin@seguridadchia | 1
2         | María Supervisora     | Supervisor  | supervisor@...      | 1
3         | Carlos Agente         | Agente      | agente@...          | 1
4         | Patricia Patrullera   | Patrullero  | patrullero@...      | 1
```

### PATRULLAS
```
IdPatrulla | Numero | IdLider | Zona   | Estado      | Latitud | Longitud
1          | P-001  | 4       | Centro | En Servicio | 4.7110  | -74.0721
2          | P-002  | 4       | Norte  | Disponible  | 4.7500  | -74.0500
```

### CÁMARAS
```
IdCamara | Numero  | Ubicacion          | Estado  | IP            | Resolucion
1        | CAM-001 | Entrada Principal  | Activa  | 192.168.1.10  | 1080p
2        | CAM-002 | Zona Sur           | Activa  | 192.168.1.11  | 4K
3        | CAM-003 | Almacén            | Inactiva| 192.168.1.12  | 720p
```

### INCIDENTES
```
IdIncidente | Titulo           | Prioridad | Estado     | Reportero | Patrulla | FechaReporte
1           | Intrusión Zona S | Crítico   | En Proceso | 3         | 1        | 2025-11-17
2           | Falla CAM-001    | Moderado  | Abierto    | 3         | NULL     | 2025-11-17
```

---

## 🔄 Flujo de Datos Típico

### 1️⃣ Reporte de Incidente
```
Usuario (Agente) → Crea Incidente
                ↓
          Incidente en BD
         (Estado: Abierto)
```

### 2️⃣ Asignación de Patrulla
```
Supervisor → Asigna Patrulla
         ↓
  Incidente actualizado
   (Estado: En Proceso)
   (IdPatrullaAsignada: X)
```

### 3️⃣ Respuesta de Patrulla
```
Patrullero → Registra Respuesta
          ↓
   Tabla Respuestas ← InsertedRow
```

### 4️⃣ Resolución
```
Patrullero → Marca Resuelto
          ↓
   Incidente actualizado
   (Estado: Resuelto)
   (FechaResolucion: NOW)
```

---

## 🎯 Consultas Comunes

### Incidentes sin atender
```sql
SELECT * FROM Incidentes 
WHERE Estado = 'Abierto' 
ORDER BY Prioridad DESC, FechaReporte ASC;
```

### Desempeño de patrullas
```sql
SELECT 
    p.Numero,
    COUNT(i.IdIncidente) AS Incidentes,
    AVG(DATEDIFF(MINUTE, i.FechaReporte, i.FechaResolucion)) AS TiempoPromedio
FROM Patrullas p
LEFT JOIN Incidentes i ON p.IdPatrulla = i.IdPatrullaAsignada
GROUP BY p.Numero;
```

### Cámaras activas con eventos
```sql
SELECT 
    c.Numero,
    COUNT(ev.IdEvento) AS Eventos
FROM Camaras c
LEFT JOIN EventosVigilancia ev ON c.IdCamara = ev.IdCamara 
    AND ev.FechaEvento > DATEADD(HOUR, -24, GETDATE())
WHERE c.Estado = 'Activa'
GROUP BY c.Numero;
```

---

## 📞 Soporte

Para más detalles, ver:
- **📄 MODELO_RELACIONAL.md** - Documentación detallada
- **🗄️ CREAR_BASE_DATOS.sql** - Script de creación completo
- **📊 MODELO_ER.json** - Formato JSON para herramientas

**Última actualización:** 17/11/2025 | **Versión:** 1.0
