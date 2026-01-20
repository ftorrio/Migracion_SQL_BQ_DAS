"""
Script para extraer stored procedures desde SQL Server
"""
import pyodbc
import os
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

# Configuración de conexión
SERVER = 'DEAFILIALES'
DATABASE = 'Ingetek_Das'
USERNAME = 'Integrafil'
PASSWORD = 'k#jM3l0!'

# Directorio de salida
OUTPUT_DIR = Path('sql_server')
OUTPUT_DIR.mkdir(exist_ok=True)

def get_connection():
    """Crear conexión a SQL Server"""
    connection_string = (
        f'DRIVER={{SQL Server}};'
        f'SERVER={SERVER};'
        f'DATABASE={DATABASE};'
        f'UID={USERNAME};'
        f'PWD={PASSWORD}'
    )
    return pyodbc.connect(connection_string)

def get_stored_procedures(conn):
    """Obtener lista de stored procedures"""
    query = """
    SELECT 
        SCHEMA_NAME(schema_id) as SchemaName,
        name as ProcedureName,
        type_desc as Type,
        create_date as CreatedDate,
        modify_date as ModifiedDate
    FROM sys.objects
    WHERE type = 'P'
        AND is_ms_shipped = 0
    ORDER BY SCHEMA_NAME(schema_id), name
    """
    cursor = conn.cursor()
    cursor.execute(query)
    return cursor.fetchall()

def get_procedure_definition(conn, schema_name, procedure_name):
    """Obtener definición de un stored procedure"""
    query = """
    SELECT OBJECT_DEFINITION(OBJECT_ID(?))
    """
    full_name = f'{schema_name}.{procedure_name}'
    cursor = conn.cursor()
    cursor.execute(query, full_name)
    result = cursor.fetchone()
    return result[0] if result else None

def extract_all_procedures():
    """Extraer todos los stored procedures"""
    print(f"Conectando a {SERVER}.{DATABASE}...")
    
    try:
        conn = get_connection()
        print("✓ Conexión exitosa\n")
        
        # Obtener lista de procedimientos
        procedures = get_stored_procedures(conn)
        print(f"Encontrados {len(procedures)} stored procedures:\n")
        
        # Extraer cada procedimiento
        for proc in procedures:
            schema_name = proc.SchemaName
            proc_name = proc.ProcedureName
            full_name = f"{schema_name}.{proc_name}"
            
            print(f"Extrayendo: {full_name}...")
            
            # Obtener definición
            definition = get_procedure_definition(conn, schema_name, proc_name)
            
            if definition:
                # Crear directorio por schema si no existe
                schema_dir = OUTPUT_DIR / schema_name
                schema_dir.mkdir(exist_ok=True)
                
                # Guardar a archivo
                file_path = schema_dir / f"{proc_name}.sql"
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(f"-- Schema: {schema_name}\n")
                    f.write(f"-- Procedure: {proc_name}\n")
                    f.write(f"-- Created: {proc.CreatedDate}\n")
                    f.write(f"-- Modified: {proc.ModifiedDate}\n")
                    f.write(f"-- Original Database: {DATABASE}\n")
                    f.write("\n")
                    f.write(definition)
                
                print(f"  ✓ Guardado en: {file_path}")
            else:
                print(f"  ✗ No se pudo obtener la definición")
        
        conn.close()
        print(f"\n✓ Extracción completada. Archivos guardados en: {OUTPUT_DIR}")
        
    except Exception as e:
        print(f"✗ Error: {str(e)}")
        return False
    
    return True

if __name__ == "__main__":
    extract_all_procedures()

