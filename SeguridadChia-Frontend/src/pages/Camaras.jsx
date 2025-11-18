import { useState } from 'react'
import '../styles/Camaras.css'

export default function Camaras() {
  const [camaras, setcamaras] = useState([
    { id: 1, numero: 'CAM-01', ubicacion: 'Entrada Principal', estado: 'Activa', resolucion: '1080p', ultimaActividad: '2025-11-12 10:30' },
    { id: 2, numero: 'CAM-02', ubicacion: 'Pasillo Central', estado: 'Activa', resolucion: '4K', ultimaActividad: '2025-11-12 10:35' },
    { id: 3, numero: 'CAM-03', ubicacion: 'Zona de Estacionamiento', estado: 'Inactiva', resolucion: '720p', ultimaActividad: '2025-11-12 08:45' },
    { id: 4, numero: 'CAM-04', ubicacion: 'Zona de Carga', estado: 'Activa', resolucion: '1080p', ultimaActividad: '2025-11-12 10:32' },
    { id: 5, numero: 'CAM-05', ubicacion: 'Área Administrativa', estado: 'Activa', resolucion: '4K', ultimaActividad: '2025-11-12 10:33' },
  ])

  return (
    <div className="camaras">
      <div className="header">
        <h2>📹 Gestión de Cámaras</h2>
        <button className="btn-nuevo">+ Nueva Cámara</button>
      </div>

      <div className="filters">
        <input type="text" placeholder="Buscar cámara..." className="search-input" />
        <select className="filter-select">
          <option>Todos los Estados</option>
          <option>Activa</option>
          <option>Inactiva</option>
        </select>
      </div>

      <div className="camaras-grid">
        {camaras.map(cam => (
          <div key={cam.id} className={`camera-card ${cam.estado.toLowerCase()}`}>
            <div className="camera-preview">
              <div className="video-placeholder">
                📹 {cam.numero}
              </div>
              <span className={`status-badge ${cam.estado.toLowerCase()}`}>
                {cam.estado === 'Activa' ? '🟢' : '🔴'} {cam.estado}
              </span>
            </div>
            <div className="camera-info">
              <h4>{cam.numero}</h4>
              <p><strong>Ubicación:</strong> {cam.ubicacion}</p>
              <p><strong>Resolución:</strong> {cam.resolucion}</p>
              <p><strong>Última Actividad:</strong> {cam.ultimaActividad}</p>
            </div>
            <div className="camera-actions">
              <button className="btn-view">👁️ Ver</button>
              <button className="btn-config">⚙️ Configurar</button>
              <button className="btn-delete">🗑️ Eliminar</button>
            </div>
          </div>
        ))}
      </div>

      <div className="camera-status-summary">
        <h3>📊 Resumen de Cámaras</h3>
        <div className="summary-stats">
          <div className="summary-item">
            <span>Total de Cámaras</span>
            <strong>{camaras.length}</strong>
          </div>
          <div className="summary-item">
            <span>Cámaras Activas</span>
            <strong className="active">{camaras.filter(c => c.estado === 'Activa').length}</strong>
          </div>
          <div className="summary-item">
            <span>Cámaras Inactivas</span>
            <strong className="inactive">{camaras.filter(c => c.estado === 'Inactiva').length}</strong>
          </div>
        </div>
      </div>
    </div>
  )
}
