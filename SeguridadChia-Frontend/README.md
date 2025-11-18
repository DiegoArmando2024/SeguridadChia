# 🛡️ SeguridadChia Frontend

Sistema de Vigilancia Inteligente - Interfaz Web

## 🚀 Características

- **Dashboard**: Monitoreo en tiempo real de incidentes, patrullas y cámaras
- **Gestión de Incidentes**: Crear, editar y eliminar reportes de incidentes
- **Seguimiento de Patrullas**: Ubicación GPS y estado de patrullas en tiempo real
- **Monitoreo de Cámaras**: Estado y visualización de cámaras de vigilancia

## 📋 Requisitos Previos

- Node.js v16+ 
- npm v8+

## 🔧 Instalación

```bash
cd SeguridadChia-Frontend
npm install
```

## 🎯 Desarrollo

Para ejecutar el servidor de desarrollo:

```bash
npm run dev
```

La aplicación estará disponible en `http://localhost:5173`

## 🏗️ Compilación

Para compilar para producción:

```bash
npm run build
```

## 📁 Estructura del Proyecto

```
src/
├── App.jsx              # Componente principal
├── App.css              # Estilos principales
├── main.jsx             # Punto de entrada
├── index.css            # Estilos globales
├── pages/               # Páginas de la aplicación
│   ├── Dashboard.jsx
│   ├── Incidentes.jsx
│   ├── Patrullas.jsx
│   └── Camaras.jsx
└── styles/              # Archivos CSS específicos
    ├── Dashboard.css
    ├── Incidentes.css
    ├── Patrullas.css
    └── Camaras.css
```

## 🔗 Integración con Backend

La aplicación está configurada para conectarse con la API en `http://localhost:5242`

## 📝 Notas

- Tema oscuro optimizado para seguridad
- Interfaz moderna y responsiva
- Colores de alerta: 🔴 Crítico, 🟠 Moderado, 🟢 Bajo

## 👨‍💻 Autor

SeguridadChia Team - 2025
