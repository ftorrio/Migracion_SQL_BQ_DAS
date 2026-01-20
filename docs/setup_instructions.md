# Instrucciones de Configuración

## Prerrequisitos

### 1. Python 3.8 o superior
```bash
python --version
```

### 2. Acceso a SQL Server
- Servidor: DEAFILIALES
- Base de Datos: Ingetek_Das
- Credenciales válidas

### 3. Acceso a BigQuery
- Proyecto: deasol-prj-sandbox
- Permisos necesarios:
  - `bigquery.datasets.get`
  - `bigquery.routines.create`
  - `bigquery.routines.update`
  - `bigquery.jobs.create`

## Instalación

### Paso 1: Clonar/Descargar el proyecto

```bash
cd C:\Fabian\Cursor\Migrar_SQL_BQ
```

### Paso 2: Crear entorno virtual (recomendado)

```bash
python -m venv venv

# Windows
venv\Scripts\activate

# Linux/Mac
source venv/bin/activate
```

### Paso 3: Instalar dependencias

```bash
pip install -r requirements.txt
```

### Paso 4: Configurar credenciales de BigQuery

1. **Obtener archivo de credenciales JSON:**
   - Ve a [Google Cloud Console](https://console.cloud.google.com)
   - Selecciona el proyecto `deasol-prj-sandbox`
   - Ve a "IAM & Admin" > "Service Accounts"
   - Crea o selecciona una cuenta de servicio
   - Genera una nueva clave JSON
   - Descarga el archivo

2. **Configurar variable de entorno:**

```bash
# Windows (PowerShell)
$env:GOOGLE_APPLICATION_CREDENTIALS="C:\ruta\a\tu\credenciales.json"

# Windows (CMD)
set GOOGLE_APPLICATION_CREDENTIALS=C:\ruta\a\tu\credenciales.json

# Linux/Mac
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/your/credentials.json"
```

3. **Crear archivo .env (opcional):**

Copia `.env.template` a `.env` y configura las variables:

```
SQL_SERVER=DEAFILIALES
SQL_DATABASE=Ingetek_Das
SQL_USERNAME=Integrafil
SQL_PASSWORD=k#jM3l0!

BQ_PROJECT=deasol-prj-sandbox
BQ_DATASET=sandbox
GOOGLE_APPLICATION_CREDENTIALS=C:\ruta\a\credenciales.json
```

### Paso 5: Verificar conectividad

#### Probar conexión a SQL Server:

```python
import pyodbc

conn_str = (
    "DRIVER={SQL Server};"
    "SERVER=DEAFILIALES;"
    "DATABASE=Ingetek_Das;"
    "UID=Integrafil;"
    "PWD=k#jM3l0!"
)

try:
    conn = pyodbc.connect(conn_str)
    print("✓ Conexión exitosa a SQL Server")
    conn.close()
except Exception as e:
    print(f"✗ Error: {e}")
```

#### Probar conexión a BigQuery:

```python
from google.cloud import bigquery

try:
    client = bigquery.Client(project='deasol-prj-sandbox')
    dataset = client.get_dataset('sandbox')
    print(f"✓ Conexión exitosa a BigQuery: {dataset.full_dataset_id}")
except Exception as e:
    print(f"✗ Error: {e}")
```

## Uso

### Opción 1: Ejecutar todo el proceso automáticamente

```bash
python scripts/main_migration.py
```

Este script ejecutará todos los pasos en orden:
1. Extraer stored procedures
2. Analizar dependencias
3. Convertir a BigQuery
4. Generar reportes
5. (Opcional) Desplegar a BigQuery

### Opción 2: Ejecutar pasos individuales

#### Paso 1: Extraer stored procedures de SQL Server

```bash
python scripts/extract_stored_procedures.py
```

Resultado: Archivos SQL en `sql_server/`

#### Paso 2: Analizar dependencias

```bash
python scripts/analyze_dependencies.py
```

Resultado: 
- `docs/dependencies_report.md`
- `docs/dependencies.json`
- `mappings/table_mappings.yaml` (actualizado)

#### Paso 3: Revisar y actualizar mapeo de tablas

Edita `mappings/table_mappings.yaml` con los nombres correctos de las tablas en BigQuery.

#### Paso 4: Convertir a BigQuery

```bash
python scripts/convert_to_bigquery.py
```

Resultado: Archivos SQL convertidos en `bigquery/`

#### Paso 5: Revisar conversiones

- Revisa los archivos en `bigquery/`
- Lee `bigquery/conversion_report.txt`
- Ajusta manualmente las conversiones según sea necesario

#### Paso 6: Desplegar a BigQuery

**Dry run primero (sin cambios reales):**
```bash
python scripts/deploy_to_bigquery.py --dry-run
```

**Despliegue real:**
```bash
python scripts/deploy_to_bigquery.py
```

## Estructura de Archivos Generados

```
Migrar_SQL_BQ/
├── sql_server/              # Stored procedures originales
│   ├── dbo/
│   │   ├── Procedure1.sql
│   │   └── Procedure2.sql
│   └── Carsch/
│       └── Procedure3.sql
│
├── bigquery/                # Stored procedures convertidos
│   ├── dbo/
│   │   ├── Procedure1_bq.sql
│   │   └── Procedure2_bq.sql
│   ├── Carsch/
│   │   └── Procedure3_bq.sql
│   └── conversion_report.txt
│
├── docs/                    # Documentación y reportes
│   ├── dependencies_report.md
│   └── dependencies.json
│
└── mappings/                # Archivos de mapeo
    ├── table_mappings.yaml
    └── function_mappings.yaml
```

## Troubleshooting

### Error: "Unable to connect to SQL Server"

**Causas posibles:**
- Servidor no accesible
- Credenciales incorrectas
- Driver ODBC no instalado
- Firewall bloqueando conexión

**Solución:**
1. Verifica que puedes conectarte con SQL Server Management Studio
2. Instala el driver ODBC si falta: [Microsoft ODBC Driver for SQL Server](https://docs.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server)

### Error: "Unable to connect to BigQuery"

**Causas posibles:**
- GOOGLE_APPLICATION_CREDENTIALS no configurado
- Archivo de credenciales inválido
- Falta de permisos

**Solución:**
1. Verifica que la variable de entorno esté configurada
2. Verifica que el archivo JSON sea válido
3. Verifica permisos de la cuenta de servicio

### Error: "Dataset not found"

**Solución:**
Verifica que el dataset `sandbox` existe en el proyecto `deasol-prj-sandbox`.

```python
from google.cloud import bigquery
client = bigquery.Client(project='deasol-prj-sandbox')

# Listar datasets
for dataset in client.list_datasets():
    print(dataset.dataset_id)
```

## Próximos Pasos

1. Ejecuta el proceso de migración
2. Revisa los archivos convertidos
3. Prueba cada stored procedure en BigQuery
4. Valida resultados comparando con SQL Server
5. Actualiza aplicaciones cliente para usar BigQuery
6. Documenta cambios específicos de tu proyecto

## Soporte

Para ayuda adicional:
1. Consulta la [Guía de Conversión](conversion_guide.md)
2. Revisa los reportes generados
3. Consulta la documentación de BigQuery


