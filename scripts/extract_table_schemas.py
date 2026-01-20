"""
Extraer estructura de tablas desde SQL Server y generar CREATE TABLE para BigQuery
"""
import pyodbc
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

# Mapeo de tipos SQL Server a BigQuery
TYPE_MAPPINGS = {
    'int': 'INT64',
    'bigint': 'INT64',
    'smallint': 'INT64',
    'tinyint': 'INT64',
    'bit': 'BOOL',
    'decimal': 'NUMERIC',
    'numeric': 'NUMERIC',
    'money': 'NUMERIC',
    'smallmoney': 'NUMERIC',
    'float': 'FLOAT64',
    'real': 'FLOAT64',
    'datetime': 'TIMESTAMP',
    'datetime2': 'TIMESTAMP',
    'smalldatetime': 'TIMESTAMP',
    'date': 'DATE',
    'time': 'TIME',
    'varchar': 'STRING',
    'char': 'STRING',
    'nvarchar': 'STRING',
    'nchar': 'STRING',
    'text': 'STRING',
    'ntext': 'STRING',
    'uniqueidentifier': 'STRING',
    'varbinary': 'BYTES',
    'binary': 'BYTES',
}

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

def get_table_schema(conn, schema_name, table_name):
    """Obtener estructura de una tabla"""
    query = """
    SELECT 
        c.COLUMN_NAME,
        c.DATA_TYPE,
        c.CHARACTER_MAXIMUM_LENGTH,
        c.NUMERIC_PRECISION,
        c.NUMERIC_SCALE,
        c.IS_NULLABLE,
        c.COLUMN_DEFAULT
    FROM INFORMATION_SCHEMA.COLUMNS c
    WHERE c.TABLE_SCHEMA = ?
        AND c.TABLE_NAME = ?
    ORDER BY c.ORDINAL_POSITION
    """
    
    cursor = conn.cursor()
    cursor.execute(query, (schema_name, table_name))
    return cursor.fetchall()

def sql_to_bq_type(data_type, char_length, precision, scale):
    """Convertir tipo SQL Server a BigQuery"""
    data_type = data_type.lower()
    
    if data_type in TYPE_MAPPINGS:
        bq_type = TYPE_MAPPINGS[data_type]
        
        # Para NUMERIC, agregar precisión si existe
        if bq_type == 'NUMERIC' and precision:
            if scale and scale > 0:
                return f'NUMERIC({precision}, {scale})'
            else:
                return f'NUMERIC({precision})'
        
        return bq_type
    else:
        return 'STRING'  # Default

def generate_create_table_bq(schema_name, table_name, columns, bq_table_name):
    """Generar CREATE TABLE para BigQuery"""
    
    lines = []
    lines.append(f"-- Tabla de trabajo para stored procedure")
    lines.append(f"-- Origen: {schema_name}.{table_name}")
    lines.append(f"-- Destino: {bq_table_name}")
    lines.append("")
    lines.append(f"CREATE TABLE IF NOT EXISTS `{bq_table_name}` (")
    
    column_defs = []
    for col in columns:
        col_name = col.COLUMN_NAME
        bq_type = sql_to_bq_type(
            col.DATA_TYPE,
            col.CHARACTER_MAXIMUM_LENGTH,
            col.NUMERIC_PRECISION,
            col.NUMERIC_SCALE
        )
        
        # Nullable
        nullable = "" if col.IS_NULLABLE == 'YES' else " NOT NULL"
        
        column_defs.append(f"  {col_name} {bq_type}{nullable}")
    
    lines.append(",\n".join(column_defs))
    lines.append(");")
    lines.append("")
    
    return "\n".join(lines)

def extract_schemas():
    """Extraer schemas de las 7 tablas de trabajo"""
    
    # Tablas a extraer (las que faltan en el CSV)
    tables_to_extract = [
        ('dbo', 'Ingetek_SimuladorFechasPago_TabularArticulo'),
        ('dbo', 'Ingetek_SimuladorFechasPago_Fabricaciones_tbl'),
        ('dbo', 'Ingetek_SimuladorFechasPago_FacturaEmbarque_Articulo_tbl'),
        ('dbo', 'Ingetek_SimuladorFechasPago_FacturaEmbarque_tbl'),
        ('dbo', 'Ingetek_SimuladorFechasPago_RemisionEstimacion_SIN_Articulo_tbl'),
        ('dbo', 'Ingetek_SimuladorFechasPago_RemisionEstimacion_tbl'),
        ('dbo', 'Ingetek_SimuladorFechasPago_TabularPago'),
    ]
    
    print("="*70)
    print("EXTRAYENDO ESTRUCTURA DE TABLAS DE TRABAJO")
    print("="*70)
    print(f"\nConectando a {SERVER}.{DATABASE}...\n")
    
    try:
        conn = get_connection()
        print("✓ Conexión exitosa\n")
        
        # Directorio de salida
        output_dir = Path('bigquery/table_schemas')
        output_dir.mkdir(exist_ok=True, parents=True)
        
        all_create_statements = []
        
        for schema, table in tables_to_extract:
            print(f"Extrayendo: {schema}.{table}...")
            
            columns = get_table_schema(conn, schema, table)
            
            if columns:
                # Nombre en BigQuery
                bq_table = f"deasol-prj-sandbox.sandbox.{table}"
                
                # Generar CREATE TABLE
                create_sql = generate_create_table_bq(schema, table, columns, bq_table)
                
                # Guardar archivo individual
                output_file = output_dir / f"{table}.sql"
                with open(output_file, 'w', encoding='utf-8') as f:
                    f.write(create_sql)
                
                print(f"  ✓ {len(columns)} columnas")
                print(f"  ✓ Guardado en: {output_file}\n")
                
                all_create_statements.append(create_sql)
            else:
                print(f"  ✗ Tabla no encontrada o sin columnas\n")
        
        # Generar archivo consolidado
        consolidated_file = output_dir / '_ALL_TABLES.sql'
        with open(consolidated_file, 'w', encoding='utf-8') as f:
            f.write("-- TABLAS DE TRABAJO PARA STORED PROCEDURES INGETEK\n")
            f.write("-- Generado desde SQL Server: DEAFILIALES.Ingetek_Das\n")
            f.write("-- Destino: deasol-prj-sandbox.sandbox\n")
            f.write("="*70 + "\n\n")
            f.write("\n\n".join(all_create_statements))
        
        print("="*70)
        print("✓ EXTRACCIÓN COMPLETADA")
        print("="*70)
        print(f"\nArchivos generados:")
        print(f"  - Archivos individuales: {output_dir}/")
        print(f"  - Archivo consolidado: {consolidated_file}")
        print("\n✓ Scripts CREATE TABLE listos para BigQuery")
        
        conn.close()
        
        # Actualizar CSV con las tablas faltantes
        print("\n" + "="*70)
        print("ACTUALIZANDO CSV...")
        print("="*70)
        
        csv_file = Path('mappings/Tablas_SQL_BQ.csv')
        with open(csv_file, 'a', encoding='utf-8') as f:
            for schema, table in tables_to_extract:
                full_name = f"{schema}.{table}" if schema != 'dbo' else table
                bq_name = f"`deasol-prj-sandbox.sandbox.{table}`"
                f.write(f"{full_name},{bq_name}\n")
        
        print(f"✓ CSV actualizado: {csv_file}")
        print("\n⚠️ NOTA: Estas tablas debes CREARLAS en BigQuery antes de usar el stored procedure")
        
    except Exception as e:
        print(f"✗ Error: {str(e)}")
        return False
    
    return True

if __name__ == "__main__":
    extract_schemas()


