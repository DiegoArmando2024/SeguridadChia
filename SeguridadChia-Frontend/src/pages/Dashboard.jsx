import { useState, useEffect } from 'react'
import '../styles/Dashboard.css'

export default function Dashboard() {
  const [stats, setStats] = useState({
    incidentesActivos: 5,
    patrullasEnServicio: 12,
    camarasActivas: 24,
    alertasHoy: 18
  })

  return (
    <div className="dashboard">
      <h2>📊 Dashboard</h2>
      
      <div className="stats-grid">
        <div className="stat-card">
          <div className="stat-icon">🚨</div>
          <div className="stat-content">
            <h3>Incidentes Activos</h3>
            <p className="stat-number">{stats.incidentesActivos}</p>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon">🚗</div>
          <div className="stat-content">
            <h3>Patrullas en Servicio</h3>
            <p className="stat-number">{stats.patrullasEnServicio}</p>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon">📹</div>
          <div className="stat-content">
            <h3>Cámaras Activas</h3>
            <p className="stat-number">{stats.camarasActivas}</p>
          </div>
        </div>

        <div className="stat-card">
          <div className="stat-icon">⚠️</div>
          <div className="stat-content">
            <h3>Alertas Hoy</h3>
            <p className="stat-number">{stats.alertasHoy}</p>
          </div>
        </div>
      </div>

      <div className="charts-section">
        <div className="chart-container">
          <h3>Últimos Incidentes</h3>
          <div className="incident-list">
            <div className="incident-item urgent">
              <span className="time">09:45</span>
              <span className="description">Intento de robo en zona Norte</span>
              <span className="badge urgent">Crítico</span>
            </div>
            <div className="incident-item warning">
              <span className="time">08:20</span>
              <span className="description">Vehículo abandonado</span>
              <span className="badge warning">Moderado</span>
            </div>
            <div className="incident-item">
              <span className="time">07:15</span>
              <span className="description">Persona merodeando en parque</span>
              <span className="badge">Bajo</span>
            </div>
          </div>
        </div>

        <div className="chart-container">
          <h3>Estado de Sistemas</h3>
          <div className="system-status">
            <div className="status-item">
              <span>Base de Datos</span>
              <span className="status-indicator online">●</span>
            </div>
            <div className="status-item">
              <span>Cámaras de Video</span>
              <span className="status-indicator online">●</span>
            </div>
            <div className="status-item">
              <span>Comunicaciones</span>
              <span className="status-indicator online">●</span>
            </div>
            <div className="status-item">
              <span>Servidor API</span>
              <span className="status-indicator online">●</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
