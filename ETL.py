import pandas as pd
from sqlalchemy import create_engine

# Configura tus datos de conexión
server = 'TU_SERVIDOR'
database_origen = 'SeguridadChia'
database_destino = 'DataWarehouse'  # Cambia si tu DW tiene otro nombre
username = 'TU_USUARIO'
password = 'TU_CONTRASEÑA'
driver = 'ODBC Driver 17 for SQL Server'

# Cadena de conexión origen
conn_str_origen = f"mssql+pyodbc://{username}:{password}@{server}/{database_origen}?driver={driver.replace(' ', '+')}"
engine_origen = create_engine(conn_str_origen)

# Extraer datos de Incidentes
query = """
SELECT 
    IdIncidente, 
    Titulo, 
    Descripcion, 
    IdReportero, 
    IdPatrullaAsignada, 
    Ubicacion, 
    Latitud, 
    Longitud, 
    Prioridad, 
    Estado, 
    IdCamara, 
    FechaReporte, 
    FechaResolucion, 
    NumeroBoleta, 
    PersonasAfectadas, 
    Observaciones
FROM Incidentes
"""
df = pd.read_sql_query(query, engine_origen)

# Ejemplo de transformación: convertir FechaReporte a solo fecha
df['FechaReporte'] = pd.to_datetime(df['FechaReporte']).dt.date

# Cadena de conexión destino
conn_str_destino = f"mssql+pyodbc://{username}:{password}@{server}/{database_destino}?driver={driver.replace(' ', '+')}"
engine_destino = create_engine(conn_str_destino)

# Cargar datos al Data Warehouse
df.to_sql('FactIncidentes', engine_destino, if_exists='append', index=False)

print("✅ ETL completado: datos de Incidentes cargados en FactIncidentes.")