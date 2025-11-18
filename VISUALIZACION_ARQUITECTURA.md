# 🎨 Visualización Completa - Arquitectura SeguridadChia

## 📊 PASO 1: Modelo Relacional OLTP

```
┌─────────────────────────────────────────────────────────────────────┐
│                     SeguridadChia (OLTP)                             │
│              Base de Datos Operacional en Tiempo Real                 │
└─────────────────────────────────────────────────────────────────────┘

┌──────────────────┐       ┌──────────────────┐       ┌──────────────────┐
│    USUARIOS      │       │    PATRULLAS     │       │     CÁMARAS      │
├──────────────────┤       ├──────────────────┤       ├──────────────────┤
│ IdUsuario (PK)   │       │ IdPatrulla (PK)  │       │ IdCamara (PK)    │
│ NombreCompleto   │       │ IdLider (FK)─┐   │       │ Numero           │
│ TipoUsuario      │◄──────│ Numero       │   │       │ Ubicacion        │
│ Email            │       │ Zona         │   │       │ Resolucion       │
│ Documento (UQ)   │       │ Estado       │   │       │ Estado           │
│ Teléfono         │       │ Latitud/Lng  │   │       │ IP (UQ)          │
│ Estado           │       │ Vehiculo     │   │       │ Puerto           │
└──────────────────┘       └──────────────┬──┘       │ Latitud/Longitud │
         │                               │           │ FechaInstalacion │
         │                               │           └──────────────────┘
         │                    1:N (Líder)│                    ▲
         │                               │                    │
         │                               └───────────────┐    │
         │                                               │    │
         │ 1:N (Reportero)                              │    │
         │◄──────────────────────────────────────────┐  │    │
         │                                           │  │    │
         │                                    ┌──────┴──┴────┴──┐
         │                                    │  INCIDENTES    │
         │                                    ├────────────────┤
         │   ┌──────────────────────────────┤ IdIncidente (PK)│
         │   │                              │ IdReportero (FK)│
         │   │                              │ IdPatrulla (FK) │
         │   │                              │ IdCamara (FK)   │
         │   │                              │ Titulo          │
         │   │                              │ Prioridad (CH)  │
         │   │                              │ Estado (CH)     │
         │   │                              │ Ubicacion       │
         │   │                              │ Latitud/Longitud│
         │   │                              │ FechaReporte    │
         │   │                              │ FechaResolucion │
         │   │                              └────────────────┘
         │   │
         │   └─ N:1 (Respuestas)
         │
    ┌────┴─────────────┐
    │   RESPUESTAS     │
    ├──────────────────┤
    │ IdRespuesta (PK) │
    │ IdIncidente (FK) │
    │ IdAgente (FK)───┐│
    │ TiempoRespuesta ││
    │ Notas           ││
    │ FechaRespuesta  ││
    └────────────────┘│
                      │
                      └─ N:1 (Usuario)
                      
┌─────────────────────┐
│ EVENTOS_VIGILANCIA  │
├─────────────────────┤
│ IdEvento (PK)       │
│ IdCamara (FK)────┐  │
│ TipoEvento       │  │
│ Severidad        │  │
│ URLGrabacion     │  │
│ FechaEvento      │  │
└─────────────────┘│  │
                   └──┘

─────────────────────────────────────────────────────────────────────
CARACTERÍSTICAS OLTP:
✓ Normalización (3FN): Reducir redundancia
✓ Transacciones: INSERT/UPDATE/DELETE frecuentes
✓ Índices selectivos: Solo en búsquedas críticas
✓ Relaciones 1:N claras: Integridad referencial
✓ Auditoría: Rastreo de cambios
─────────────────────────────────────────────────────────────────────
```

### Statisticas OLTP
- **Tablas principales:** 4
- **Tablas de soporte:** 4 (Respuestas, Eventos, Auditoría, Estadísticas)
- **Índices:** 22
- **Vistas:** 3
- **Procedimientos:** 3
- **Volumen estimado:** ~12 GB/año

---

## 📈 PASO 2: Modelo Multidimensional OLAP

```
┌─────────────────────────────────────────────────────────────────────┐
│              SeguridadChia_DW (OLAP/Data Warehouse)                  │
│          Base de Datos Analítica para Reporting e Insights           │
└─────────────────────────────────────────────────────────────────────┘

CAPAS DE DIMENSIONES SNOWFLAKE:

                        ┌──────────────────┐
                        │   DIM_TIEMPO     │
                        ├──────────────────┤
                        │ IdFecha (PK)     │
                        │ Año, Trimestre   │
                        │ Mes, Semana, Día │
                        │ Nombre Día       │
                        │ EsFestivo        │
                        │ EsFinSemana      │
                        └────────┬─────────┘
                                 │
                    1:N (Diaria)  │
                                 ▼
        ┌────────────────────────────────────────┐
        │   HECHOS_INCIDENTES                    │
        │   (Tabla de Hechos Principal)          │
        ├────────────────────────────────────────┤
        │ IdIncidenteHecho (PK, Surrog)          │
        │ IdFecha (FK) ───┐                      │
        │ IdUsuario (FK)  │ N:1 (Dimensiones)    │
        │ IdPatrulla (FK) │                      │
        │ IdCamara (FK)   │                      │
        │ IdUbicacion (FK)│                      │
        │ IdPrioridad (FK)│                      │
        │ IdStatus (FK) ──┤                      │
        │                 │                      │
        │ MEDIDAS:        │                      │
        │ CantIncidentes  │                      │
        │ CantResueltos   │                      │
        │ CantPendientes  │                      │
        │ CantCriticos    │                      │
        │ TiempoPromResol │                      │
        │ CantPersonasAf  │                      │
        │ CantAgentesMovl │                      │
        │ SumaTiempoResp  │                      │
        └────────┬────────────────────────────────┘
                 │
    ┌────────────┼────────────┬──────────────┬─────────────┐
    │            │            │              │             │
N:1 │        N:1 │        N:1 │          N:1 │         N:1 │
    │            │            │              │             │
    ▼            ▼            ▼              ▼             ▼
┌─────────┐ ┌─────────┐ ┌─────────┐ ┌──────────┐ ┌─────────────┐
│DIM_USER │ │DIM_PAT  │ │DIM_CAM  │ │DIM_UBIC  │ │DIM_PRIOR/ST│
├─────────┤ ├─────────┤ ├─────────┤ ├──────────┤ ├─────────────┤
│IdUsuario│ │IdPatr   │ │IdCamara │ │IdUbicaci │ │IdPrioridad  │
│Nombre   │ │Numero   │ │Numero   │ │Direccion │ │Nombre       │
│TipoUser │ │Zona     │ │Ubicacion│ │Latitud   │ │Nivel        │
│Email    │ │Lider    │ │Resolucn │ │Longitud  │ │Color        │
│Estado   │ │Vehiculo │ │IP       │ │Zona      │ │Status       │
│Vigencia │ │Vigencia │ │Vigencia │ │Ciudad    │ │             │
│EsActual │ │EsActual │ │EsActual │ │EsActual  │ │             │
└─────────┘ └─────────┘ └─────────┘ └──────────┘ └─────────────┘

OTRAS TABLAS DE HECHOS (Dimensiones compartidas):

    ┌─────────────────────────┐
    │  HECHOS_EVENTOS         │
    ├─────────────────────────┤
    │ IdEventoHecho (PK)      │
    │ IdFecha, IdCamara (FK)  │
    │ IdUbicacion, TipoEvento │
    │ Medidas: CantEventos    │
    │          CantAlertas    │
    │          CantAnomalias  │
    └─────────────────────────┘

    ┌─────────────────────────┐
    │  HECHOS_RESPUESTA       │
    ├─────────────────────────┤
    │ IdRespuestaHecho (PK)   │
    │ IdFecha, IdUsuario (FK) │
    │ IdPatrulla              │
    │ Medidas: CantRespuestas │
    │          TiempoPromedio │
    │          CantExitosas   │
    └─────────────────────────┘

─────────────────────────────────────────────────────────────────────
CARACTERÍSTICAS OLAP:
✓ Desnormalización controlada: Hechos + Dimensiones
✓ Tablas de hechos: Granularidad diaria
✓ Dimensiones normalizadas: Snowflake pattern
✓ SCD Type 2: Historial completo de cambios
✓ Índices densos: Optimizados para lectura
✓ ETL nocturno: Batch de actualización
─────────────────────────────────────────────────────────────────────
```

### Estadísticas OLAP
- **Tablas de hechos:** 3
- **Dimensiones:** 7
- **Dimensiones conformed:** DIM_TIEMPO (compartida)
- **Índices:** 20
- **Vistas analíticas:** 4
- **Procedimientos ETL:** 2
- **Volumen estimado:** ~50 GB/año

---

## 🔄 Flujo ETL: OLTP → OLAP

```
┌─────────────────────┐
│ SeguridadChia       │
│ (OLTP)              │
└──────────┬──────────┘
           │
      23:00 UTC
           │
           ▼
╔═════════════════════════════════════════════════════════════╗
║            PROCESO ETL (Extracción Transformación Carga)    ║
╠═════════════════════════════════════════════════════════════╣
║                                                              ║
║ 1. EXTRACCIÓN                                               ║
║    └─ Leer transacciones del día desde SeguridadChia        ║
║       Usuarios, Patrullas, Cámaras, Incidentes, Eventos    ║
║                                                              ║
║ 2. VALIDACIÓN                                               ║
║    └─ Verificar integridad referencial                      ║
║    └─ Validar rangos de datos                               ║
║    └─ Detectar anomalías                                    ║
║                                                              ║
║ 3. TRANSFORMACIÓN                                           ║
║    └─ Calcular medidas (COUNT, SUM, AVG)                    ║
║    └─ Asignar claves subrogadas a dimensiones              ║
║    └─ Aplicar reglas de negocio                            ║
║    └─ SCD Type 2: Actualizar vigencia de dimensiones       ║
║                                                              ║
║ 4. CARGA                                                    ║
║    └─ INSERT en HECHOS_INCIDENTES                           ║
║    └─ INSERT en HECHOS_EVENTOS                              ║
║    └─ INSERT en HECHOS_RESPUESTA                            ║
║    └─ UPDATE en dimensiones (SCD)                           ║
║                                                              ║
║ 5. VERIFICACIÓN                                             ║
║    └─ Reconciliación de conteos                             ║
║    └─ Validar métricas de carga                             ║
║    └─ Generar reporte de ejecución                          ║
║                                                              ║
╚═════════════════════════════════════════════════════════════╝
           │
      ~5 minutos
           │
           ▼
┌────────────────────────────┐
│ SeguridadChia_DW           │
│ (OLAP)                     │
│ Listo para Análisis        │
└────────────────┬───────────┘
                 │
      Vistas Analíticas
                 │
        ┌────────┼────────┐
        │        │        │
        ▼        ▼        ▼
┌──────────┐┌──────────┐┌──────────┐
│Dashboard ││ Reportes ││ Analytics│
└──────────┘└──────────┘└──────────┘
```

---

## 📊 Comparativa Visual: OLTP vs OLAP

### Estructura

```
OLTP:                          OLAP:
┌─────────────────┐           ┌─────────────────────┐
│   USUARIOS      │           │  HECHOS_INCIDENTES  │
├─────────────────┤           ├─────────────────────┤
│ PK: IdUsuario   │           │ PK: IdIncidenteHecho│
│ Datos normales  │    ←→      │ FK: IdFecha         │
│ 1:N Patrullas   │           │ FK: IdUsuario       │
│ 1:N Incidentes  │           │ FK: IdPatrulla      │
└─────────────────┘           │ Medidas: 8          │
                              └─────────────────────┘
Pocos registros (~200)         Millones de registros
Actualizaciones frecuentes      Inserciones batch
Índices selectivos              Índices densos
```

### Consultas Típicas

```
OLTP:                          OLAP:
SELECT * FROM Incidentes       SELECT 
WHERE IdIncidente = 123        t.Fecha,
                               COUNT(*) AS Incidentes,
Tiempo: < 100ms                SUM(Resueltos) AS Resueltos
                               FROM HECHOS_INCIDENTES h
                               JOIN DIM_TIEMPO t
                               GROUP BY t.Fecha
                               
                               Tiempo: < 2 segundos
```

---

## 🎯 Casos de Uso

### OLTP (SeguridadChia)
- ✓ Crear incidente en tiempo real
- ✓ Asignar patrulla a zona
- ✓ Actualizar ubicación GPS
- ✓ Registrar evento de cámara
- ✓ Marcar incidente resuelto

### OLAP (SeguridadChia_DW)
- ✓ Dashboard de incidentes hoy
- ✓ Trending de incidentes x zona
- ✓ Efectividad de patrullas
- ✓ Heatmap de eventos
- ✓ Alertas predictivas

---

## 🚀 Próximo Paso: Paso 3

**Consultas Analíticas Avanzadas**

```sql
-- Top 5 Zonas con más Incidentes
SELECT TOP 5 Zona, COUNT(*) AS Incidentes
FROM vw_AnalisisZonas
ORDER BY Incidentes DESC;

-- Efectividad por Hora del Día
SELECT HOUR(FechaReporte) AS Hora, 
       COUNT(*) AS Incidentes,
       AVG(DATEDIFF(MINUTE, FechaReporte, FechaResolucion)) AS PromMin
FROM Incidentes
GROUP BY HOUR(FechaReporte);

-- Patrullas Overflooding
SELECT p.Numero, COUNT(i.IdIncidente) AS Carga
FROM Patrullas p
LEFT JOIN Incidentes i ON p.IdPatrulla = i.IdPatrullaAsignada
GROUP BY p.Numero
HAVING COUNT(i.IdIncidente) > 100;
```

---

**Generado:** 17/11/2025 | **Versión:** 1.0 | **Estado:** ✅ LISTO
