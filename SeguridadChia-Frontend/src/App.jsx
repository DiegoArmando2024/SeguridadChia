import { useState } from 'react'
import './App.css'
import Dashboard from './pages/Dashboard'
import Incidentes from './pages/Incidentes'
import Patrullas from './pages/Patrullas'
import Camaras from './pages/Camaras'

function App() {
  const [currentPage, setCurrentPage] = useState('dashboard')

  const renderPage = () => {
    switch(currentPage) {
      case 'dashboard':
        return <Dashboard />
      case 'incidentes':
        return <Incidentes />
      case 'patrullas':
        return <Patrullas />
      case 'camaras':
        return <Camaras />
      default:
        return <Dashboard />
    }
  }

  return (
    <div className="app">
      <nav className="navbar">
        <div className="navbar-brand">
          <h1>🛡️ SeguridadChia</h1>
          <p>Sistema de Vigilancia Inteligente</p>
        </div>
        <ul className="navbar-menu">
          <li>
            <button 
              className={currentPage === 'dashboard' ? 'active' : ''}
              onClick={() => setCurrentPage('dashboard')}
            >
              📊 Dashboard
            </button>
          </li>
          <li>
            <button 
              className={currentPage === 'incidentes' ? 'active' : ''}
              onClick={() => setCurrentPage('incidentes')}
            >
              🚨 Incidentes
            </button>
          </li>
          <li>
            <button 
              className={currentPage === 'patrullas' ? 'active' : ''}
              onClick={() => setCurrentPage('patrullas')}
            >
              🚗 Patrullas
            </button>
          </li>
          <li>
            <button 
              className={currentPage === 'camaras' ? 'active' : ''}
              onClick={() => setCurrentPage('camaras')}
            >
              📹 Cámaras
            </button>
          </li>
        </ul>
      </nav>

      <main className="main-content">
        {renderPage()}
      </main>
    </div>
  )
}

export default App
