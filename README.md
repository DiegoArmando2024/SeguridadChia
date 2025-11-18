# 🛡️ SeguridadChia - Sistema de Vigilancia Inteligente

Sistema completo de gestión de seguridad y vigilancia con backend ASP.NET Core y frontend React + Vite.

> **📚 Documentación de Base de Datos:**
> 
> **Modelo Transaccional (OLTP):**
> - 📊 [Modelo Relacional (ER)](./MODELO_RELACIONAL.md) - Diagrama entidad-relación, tablas y relaciones
> - � [Referencia Rápida ER](./REFERENCIA_RAPIDA_ER.md) - Diagramas ASCII, índices y ejemplos
> - �🗄️ [Script SQL](./CREAR_BASE_DATOS.sql) - Crear BD operacional con todas las tablas
>
> **Modelo Multidimensional (OLAP):**
> - 📊 [Modelo Multidimensional](./MODELO_MULTIDIMENSIONAL.md) - Data Warehouse, esquema Snowflake
> - 📈 [Dimensiones y Hechos](./MODELO_MULTIDIMENSIONAL.json) - Definición analítica en JSON
> - 🗄️ [Script DW](./CREAR_DATA_WAREHOUSE.sql) - Crear Data Warehouse para análisis

## 📋 Requisitos Previos

### Backend (.NET)
- **.NET SDK 10.0+** → [Descargar](https://dotnet.microsoft.com/download)
- **SQL Server** (local o remoto) → [Descargar](https://www.microsoft.com/en-us/sql-server/sql-server-downloads)

### Frontend (Node.js)
- **Node.js v16+** → [Descargar](https://nodejs.org/)
- **npm v8+** (viene con Node.js)

---

## 🚀 Inicio Rápido

### 1️⃣ Backend (ASP.NET Core API)

```powershell
# Navegar a la carpeta del backend
cd "C:\Users\Diego_Armando_G\Downloads\sql\SeguridadChia"

# Ejecutar la API
dotnet run

# Resultado esperado:
# "Now listening on: http://localhost:5242"
# "Application started. Press Ctrl+C to shut down."
```

**URL del Backend:** `http://localhost:5242`  
**Swagger (API Docs):** `http://localhost:5242/swagger`

---

### 2️⃣ Frontend (React + Vite)

En una **terminal diferente**:

```powershell
# Navegar a la carpeta del frontend
cd "C:\Users\Diego_Armando_G\Downloads\sql\SeguridadChia-Frontend"

# Instalar dependencias (solo la primera vez)
npm install

# Ejecutar servidor de desarrollo
npm run dev

# Resultado esperado:
# "Local: http://localhost:5173/"
```

**URL del Frontend:** `http://localhost:5173`

---

## 🔧 Configuración de Conexión

### Backend ↔ Frontend

El frontend está configurado para conectar con el backend mediante proxy en `vite.config.js`:

```javascript
proxy: {
  '/api': {
    target: 'http://localhost:5242',
    changeOrigin: true,
    rewrite: (path) => path.replace(/^\/api/, '')
  }
}
```

Esto permite que las peticiones HTTP se envíen automáticamente a `http://localhost:5242`.

---

## 📁 Estructura del Proyecto

```
sql/
├── SeguridadChia/                    # Backend (ASP.NET Core)
│   ├── Program.cs                    # Punto de entrada
│   ├── SeguridadChia.csproj         # Configuración del proyecto
│   ├── appsettings.json             # Configuración
│   ├── Properties/
│   │   └── launchSettings.json       # Configuración de puertos
│   └── bin/Debug/net10.0/           # Archivos compilados
│
├── SeguridadChia-Frontend/           # Frontend (React + Vite)
│   ├── package.json                  # Dependencias
│   ├── vite.config.js               # Configuración de Vite
│   ├── index.html                   # HTML principal
│   ├── src/
│   │   ├── App.jsx                  # Componente principal
│   │   ├── main.jsx                 # Punto de entrada
│   │   ├── pages/
│   │   │   ├── Dashboard.jsx        # 📊 Dashboard
│   │   │   ├── Incidentes.jsx       # 🚨 Gestión de incidentes
│   │   │   ├── Patrullas.jsx        # 🚗 Seguimiento de patrullas
│   │   │   └── Camaras.jsx          # 📹 Monitoreo de cámaras
│   │   └── styles/
│   │       ├── Dashboard.css
│   │       ├── Incidentes.css
│   │       ├── Patrullas.css
│   │       └── Camaras.css
│   └── node_modules/                # Dependencias instaladas
│
└── backups/                         # Copias de seguridad del proyecto
    ├── SeguridadChia-backup-YYYYMMDD-HHMMSS.zip
    └── SeguridadChia-Frontend-backup-YYYYMMDD-HHMMSS.zip
```

---

## 🎯 Funcionalidades Principales

### 📊 Dashboard
- Estadísticas en tiempo real (incidentes, patrullas, cámaras)
- Estado de sistemas (BD, cámaras, comunicaciones)
- Últimos incidentes registrados

### 🚨 Gestión de Incidentes
- Tabla completa de incidentes con búsqueda y filtros
- Estados: Crítico, Moderado, Bajo
- Acciones: Editar, eliminar
- Información: Ubicación, fecha, descripción

### 🚗 Gestión de Patrullas
- Tabla de patrullas asignadas
- Rastreo GPS en tiempo real
- Estados: En Servicio, Disponible, En Patrullaje
- Visualización de ubicación en mapa (integración futura)

### 📹 Monitoreo de Cámaras
- Grid de cámaras con estado visual
- Resolución: 720p, 1080p, 4K
- Control: Ver feed, configurar, eliminar
- Resumen de estado: Activas/Inactivas

---

## 🔌 Puertos Utilizados

| Servicio | Puerto | URL |
|----------|--------|-----|
| Backend API | 5242 | http://localhost:5242 |
| Swagger API Docs | 5242 | http://localhost:5242/swagger |
| Frontend (Vite) | 5173 | http://localhost:5173 |

---

## ⚙️ Comandos Útiles

### Backend (dotnet)
```powershell
# Compilar sin ejecutar
dotnet build

# Limpiar archivos compilados
dotnet clean

# Ejecutar tests (si los hay)
dotnet test

# Crear migraciones de BD (si usas EF Core)
dotnet ef migrations add "NombreMigracion"
dotnet ef database update
```

### Frontend (npm)
```powershell
# Instalar dependencias
npm install

# Ejecutar en desarrollo (con hot reload)
npm run dev

# Compilar para producción
npm run build

# Previsualizar build de producción
npm run preview
```

---

## 🛠️ Solución de Problemas

### ❌ Error: "Port 5242 already in use"
El backend ya está ejecutándose en otro terminal o proceso.

**Solución:**
```powershell
# Encontrar proceso usando puerto 5242
netstat -ano | findstr ":5242"

# Terminar el proceso (reemplaza XXXX con el PID)
taskkill /PID XXXX /F

# O cambiar el puerto en launchSettings.json
```

### ❌ Error: "npm: command not found"
Node.js no está instalado o no está en el PATH.

**Solución:**
- Descarga e instala [Node.js](https://nodejs.org/)
- Reinicia PowerShell después de instalar
- Verifica: `node --version` y `npm --version`

### ❌ Error: "Failed to bind to address http://127.0.0.1:5242"
El puerto 5242 está en uso por otro proceso.

**Solución:** Ver "Port 5242 already in use" arriba.

### ❌ Frontend no conecta con Backend
El proxy no funciona correctamente.

**Solución:**
1. Verifica que el backend esté ejecutándose en `http://localhost:5242`
2. Comprueba `vite.config.js` tiene la configuración correcta
3. Reinicia el frontend: `npm run dev`

---

## 📝 Backups

Se han creado automáticamente dos backups en la carpeta `backups/`:

```powershell
# Ver backups creados
Get-ChildItem "C:\Users\Diego_Armando_G\Downloads\sql\backups\" -Name "*.zip"

# Restaurar desde backup (si es necesario)
# 1. Extraer ZIP en el destino
# 2. Reinstalar dependencias: npm install (frontend)
```

---

## 🚀 Despliegue a Producción

### Backend
```powershell
# Compilar para producción
dotnet build -c Release

# Publicar
dotnet publish -c Release -o ./publish

# Ejecución en servidor
dotnet SeguridadChia.dll --urls "http://0.0.0.0:5242"
```

### Frontend
```powershell
# Compilar para producción
npm run build

# Resultado en carpeta: dist/
# Servir con un servidor HTTP (Nginx, Apache, Node.js, etc.)
```

---

## 📞 Soporte

Si encuentras problemas:

1. **Verifica los logs** en la terminal del backend/frontend
2. **Comprueba la conectividad:**
   ```powershell
   Test-NetConnection -ComputerName localhost -Port 5242
   Test-NetConnection -ComputerName localhost -Port 5173
   ```
3. **Reinicia ambos servidores** en orden: Backend primero, Frontend después
4. **Limpia caché:** `npm cache clean --force` y `dotnet clean`

---

## 📄 Licencia

SeguridadChia © 2025 - Todos los derechos reservados.

---

## ✅ Checklist de Inicio

- [ ] Backend (dotnet) ejecutándose en `http://localhost:5242`
- [ ] Swagger accesible en `http://localhost:5242/swagger`
- [ ] Frontend (npm run dev) ejecutándose en `http://localhost:5173`
- [ ] Navegador muestra la interfaz de SeguridadChia
- [ ] Puedes navegar entre páginas (Dashboard, Incidentes, Patrullas, Cámaras)
- [ ] Backend y Frontend conectan correctamente (sin errores en consola)

---

**¡Listo para empezar! 🎉**
