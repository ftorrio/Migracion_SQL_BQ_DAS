"""
Script para verificar que todo esté configurado correctamente
"""
import sys
import os
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def check_python_version():
    """Verificar versión de Python"""
    print("Verificando Python...")
    version = sys.version_info
    if version.major >= 3 and version.minor >= 8:
        print(f"  ✓ Python {version.major}.{version.minor}.{version.micro}")
        return True
    else:
        print(f"  ✗ Python {version.major}.{version.minor}.{version.micro} - Se requiere 3.8+")
        return False

def check_packages():
    """Verificar que los paquetes necesarios estén instalados"""
    print("\nVerificando paquetes instalados...")
    
    required_packages = {
        'pyodbc': 'Conexión a SQL Server',
        'google.cloud.bigquery': 'Conexión a BigQuery',
        'sqlparse': 'Formateo de SQL',
        'yaml': 'Lectura de configuración',
    }
    
    all_installed = True
    
    for package, description in required_packages.items():
        try:
            __import__(package.replace('.', '/'))
            print(f"  ✓ {package} - {description}")
        except ImportError:
            print(f"  ✗ {package} - {description} - NO INSTALADO")
            all_installed = False
    
    if not all_installed:
        print("\n  Instala las dependencias faltantes con:")
        print("  pip install -r requirements.txt")
    
    return all_installed

def check_sql_server_connectivity():
    """Verificar conectividad a SQL Server"""
    print("\nVerificando conexión a SQL Server...")
    
    try:
        import pyodbc
        
        conn_str = (
            "DRIVER={SQL Server};"
            "SERVER=DEAFILIALES;"
            "DATABASE=Ingetek_Das;"
            "UID=Integrafil;"
            "PWD=k#jM3l0!"
        )
        
        conn = pyodbc.connect(conn_str, timeout=5)
        cursor = conn.cursor()
        cursor.execute("SELECT @@VERSION")
        version = cursor.fetchone()[0]
        print(f"  ✓ Conectado a SQL Server")
        print(f"    {version.split(chr(10))[0]}")  # Primera línea de la versión
        conn.close()
        return True
        
    except ImportError:
        print("  ✗ pyodbc no instalado")
        return False
    except Exception as e:
        print(f"  ✗ Error de conexión: {str(e)}")
        print("    Verifica:")
        print("    - Servidor accesible: DEAFILIALES")
        print("    - Credenciales correctas")
        print("    - Driver ODBC instalado")
        return False

def check_bigquery_connectivity():
    """Verificar conectividad a BigQuery"""
    print("\nVerificando conexión a BigQuery...")
    
    # Verificar variable de entorno
    credentials_path = os.getenv('GOOGLE_APPLICATION_CREDENTIALS')
    if not credentials_path:
        print("  ✗ GOOGLE_APPLICATION_CREDENTIALS no configurado")
        print("    Configura la variable de entorno con la ruta a tu archivo JSON")
        return False
    
    credentials_file = Path(credentials_path)
    if not credentials_file.exists():
        print(f"  ✗ Archivo de credenciales no encontrado: {credentials_path}")
        return False
    
    print(f"  ✓ Archivo de credenciales encontrado")
    
    try:
        from google.cloud import bigquery
        
        client = bigquery.Client(project='deasol-prj-sandbox')
        
        # Verificar proyecto
        project = client.project
        print(f"  ✓ Conectado al proyecto: {project}")
        
        # Verificar dataset
        try:
            dataset = client.get_dataset('sandbox')
            print(f"  ✓ Dataset verificado: {dataset.full_dataset_id}")
            return True
        except Exception as e:
            print(f"  ✗ Dataset 'sandbox' no encontrado o sin permisos")
            print(f"    Error: {str(e)}")
            return False
            
    except ImportError:
        print("  ✗ google-cloud-bigquery no instalado")
        return False
    except Exception as e:
        print(f"  ✗ Error de conexión: {str(e)}")
        return False

def check_directory_structure():
    """Verificar estructura de directorios"""
    print("\nVerificando estructura de directorios...")
    
    required_dirs = [
        'scripts',
        'mappings',
        'docs',
    ]
    
    all_exist = True
    
    for dir_name in required_dirs:
        dir_path = Path(dir_name)
        if dir_path.exists():
            print(f"  ✓ {dir_name}/")
        else:
            print(f"  ✗ {dir_name}/ - NO EXISTE")
            all_exist = False
    
    return all_exist

def check_required_files():
    """Verificar archivos requeridos"""
    print("\nVerificando archivos requeridos...")
    
    required_files = [
        'requirements.txt',
        'README.md',
        'scripts/extract_stored_procedures.py',
        'scripts/analyze_dependencies.py',
        'scripts/convert_to_bigquery.py',
        'scripts/deploy_to_bigquery.py',
        'scripts/main_migration.py',
        'mappings/table_mappings.yaml',
        'mappings/function_mappings.yaml',
        'docs/conversion_guide.md',
        'docs/setup_instructions.md',
    ]
    
    all_exist = True
    
    for file_name in required_files:
        file_path = Path(file_name)
        if file_path.exists():
            print(f"  ✓ {file_name}")
        else:
            print(f"  ✗ {file_name} - NO EXISTE")
            all_exist = False
    
    return all_exist

def main():
    """Ejecutar todas las verificaciones"""
    print("=" * 70)
    print("  VERIFICACIÓN DE CONFIGURACIÓN - Migración SQL Server a BigQuery")
    print("=" * 70)
    
    results = {
        'Python': check_python_version(),
        'Paquetes': check_packages(),
        'SQL Server': check_sql_server_connectivity(),
        'BigQuery': check_bigquery_connectivity(),
        'Directorios': check_directory_structure(),
        'Archivos': check_required_files(),
    }
    
    print("\n" + "=" * 70)
    print("  RESUMEN")
    print("=" * 70 + "\n")
    
    for component, status in results.items():
        status_icon = "✓" if status else "✗"
        print(f"  {status_icon} {component}")
    
    print()
    
    all_ok = all(results.values())
    
    if all_ok:
        print("✓ Todo está configurado correctamente!")
        print("\nPuedes continuar con la migración ejecutando:")
        print("  python scripts/main_migration.py")
    else:
        print("✗ Hay problemas con la configuración.")
        print("\nRevisa los errores anteriores y:")
        print("  1. Instala dependencias: pip install -r requirements.txt")
        print("  2. Configura credenciales de BigQuery")
        print("  3. Verifica conectividad a SQL Server")
        print("\nConsulta docs/setup_instructions.md para más detalles")
    
    print()
    
    return all_ok

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)

