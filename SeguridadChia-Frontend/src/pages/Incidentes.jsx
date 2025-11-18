import { useState } from 'react'
import '../styles/Incidentes.css'

export default function Incidentes() {
  const [incidentes, setIncidentes] = useState([
    { id: 1, titulo: 'Intento de Robo', ubicacion: 'Zona Norte', fecha: '2025-11-12 09:45', estado: 'Crítico' },
    { id: 2, titulo: 'Vehículo Abandonado', ubicacion: 'Zona Central', fecha: '2025-11-12 08:20', estado: 'Moderado' },
    { id: 3, titulo: 'Persona Merodeando', ubicacion: 'Parque Principal', fecha: '2025-11-12 07:15', estado: 'Bajo' },
    { id: 4, titulo: 'Pelea en Calle', ubicacion: 'Zona Sur', fecha: '2025-11-12 06:30', estado: 'Crítico' },
  ])

  return (
    <div className="incidentes">
      <div className="header">
        <h2>🚨 Gestor de Incidentes</h2>
        <button className="btn-nuevo">+ Nuevo Incidente</button>
      </div>

      <div className="filters">
        <input type="text" placeholder="Buscar incidente..." className="search-input" />
        <select className="filter-select">
          <option>Todos los Estados</option>
          <option>Crítico</option>
          <option>Moderado</option>
          <option>Bajo</option>
        </select>
      </div>

      <table className="incidentes-table">
        <thead>
          <tr>
            <th>ID</th>
            <th>Título</th>
            <th>Ubicación</th>
            <th>Fecha</th>
            <th>Estado</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          {incidentes.map(inc => (
            <tr key={inc.id} className={`estado-${inc.estado.toLowerCase()}`}>
              <td>#{inc.id}</td>
              <td>{inc.titulo}</td>
              <td>{inc.ubicacion}</td>
              <td>{inc.fecha}</td>
              <td>
                <span className={`badge badge-${inc.estado.toLowerCase()}`}>
                  {inc.estado}
                </span>
              </td>
              <td className="actions">
                <button className="btn-edit">✏️ Editar</button>
                <button className="btn-delete">🗑️ Eliminar</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
