import { useState } from 'react'
import '../styles/Patrullas.css'

export default function Patrullas() {
  const [patrullas, setPatrullas] = useState([
    { id: 1, numero: 'P-001', agentes: 'Carlos Mendez, José López', zona: 'Zona Norte', estado: 'En Servicio', gps: '10.4°N 75.5°W' },
    { id: 2, numero: 'P-002', agentes: 'María García, Pedro Santos', zona: 'Zona Central', estado: 'En Servicio', gps: '10.3°N 75.4°W' },
    { id: 3, numero: 'P-003', agentes: 'Juan Rodríguez', zona: 'Zona Sur', estado: 'Disponible', gps: '10.2°N 75.3°W' },
    { id: 4, numero: 'P-004', agentes: 'Ana Martínez, Luis Fernández', zona: 'Zona Este', estado: 'En Patrullaje', gps: '10.35°N 75.35°W' },
  ])

  return (
    <div className="patrullas">
      <div className="header">
        <h2>🚗 Gestión de Patrullas</h2>
        <button className="btn-nuevo">+ Nueva Patrulla</button>
      </div>

      <div className="filters">
        <input type="text" placeholder="Buscar patrulla..." className="search-input" />
        <select className="filter-select">
          <option>Todos los Estados</option>
          <option>En Servicio</option>
          <option>Disponible</option>
          <option>En Patrullaje</option>
        </select>
      </div>

      <table className="patrullas-table">
        <thead>
          <tr>
            <th>Número</th>
            <th>Agentes Asignados</th>
            <th>Zona</th>
            <th>Estado</th>
            <th>GPS</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          {patrullas.map(patrulla => (
            <tr key={patrulla.id} className={`estado-${patrulla.estado.toLowerCase().replace(' ', '-')}`}>
              <td className="numero">{patrulla.numero}</td>
              <td>{patrulla.agentes}</td>
              <td>{patrulla.zona}</td>
              <td>
                <span className={`badge badge-${patrulla.estado.toLowerCase().replace(' ', '-')}`}>
                  {patrulla.estado}
                </span>
              </td>
              <td className="gps">{patrulla.gps}</td>
              <td className="actions">
                <button className="btn-track">📍 Rastrear</button>
                <button className="btn-edit">✏️ Editar</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      <div className="map-container">
        <h3>📍 Mapa de Ubicación de Patrullas</h3>
        <div className="map-placeholder">
          Mapa interactivo de patrullas (integración con Google Maps)
        </div>
      </div>
    </div>
  )
}
