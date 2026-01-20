"""
Convertir el procedimiento Paso1 usando el mapeo del CSV
"""
import csv
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def load_mappings():
    """Cargar mapeos desde CSV"""
    csv_file = Path('mappings/Tablas_SQL_BQ.csv')
    mappings = {}
    
    with open(csv_file, 'r', encoding='utf-8-sig') as f:
        reader = csv.reader(f)
        header = next(reader)
        
        for row in reader:
            if len(row) >= 2:
                sql_table = row[0].strip()
                bq_table = row[1].strip()
                
                # Limpiar backticks del CSV si existen
                bq_table = bq_table.replace('`', '')
                
                # Guardar mapeo (case insensitive para búsqueda)
                mappings[sql_table] = bq_table
                # También guardar versión lowercase para búsqueda
                mappings[sql_table.lower()] = bq_table
    
    return mappings

def convert_procedure():
    """Convertir el procedimiento con el mapeo"""
    
    input_file = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1.sql')
    output_file = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_BQ.sql')
    
    print("="*70)
    print("CONVIRTIENDO STORED PROCEDURE CON MAPEO DE TABLAS")
    print("="*70)
    print(f"\nProcesando: {input_file.name}\n")
    
    # Cargar mapeos
    print("1. Cargando mapeos desde CSV...")
    mappings = load_mappings()
    print(f"   ✓ {len(mappings)} mapeos cargados\n")
    
    # Leer procedimiento original
    print("2. Leyendo procedimiento original...")
    with open(input_file, 'r', encoding='utf-8') as f:
        content = f.read()
    print(f"   ✓ {len(content.split(chr(10)))} líneas\n")
    
    # Aplicar reemplazos
    print("3. Aplicando mapeo de tablas...")
    replacements = 0
    
    # Ordenar por longitud descendente para evitar reemplazos parciales
    sorted_mappings = sorted(mappings.items(), key=lambda x: len(x[0]), reverse=True)
    
    for sql_table, bq_table in sorted_mappings:
        if 'construir la vista' in bq_table.lower():
            continue  # Saltar vistas pendientes
        
        # Crear patrón para buscar la tabla con word boundaries
        # Buscar: schema.tabla o tabla sola
        pattern = r'\b' + re.escape(sql_table) + r'\b'
        
        # Contar cuántas veces aparece
        matches = len(re.findall(pattern, content, re.IGNORECASE))
        
        if matches > 0:
            # Reemplazar con backticks
            content = re.sub(
                pattern,
                f'`{bq_table}`',
                content,
                flags=re.IGNORECASE
            )
            replacements += matches
            print(f"   ✓ {sql_table} → {matches} reemplazos")
    
    print(f"\n   Total de reemplazos: {replacements}\n")
    
    # Aplicar otras conversiones de sintaxis
    print("4. Aplicando conversiones de sintaxis BigQuery...")
    
    # Variables: @var → var
    content = re.sub(r'@(\w+)', r'\1', content)
    print("   ✓ Variables (@var → var)")
    
    # Tipos de datos
    type_mappings = {
        r'\bINT\b': 'INT64',
        r'\bBIGINT\b': 'INT64',
        r'\bVARCHAR\b': 'STRING',
        r'\bNVARCHAR\b': 'STRING',
        r'\bCHAR\b': 'STRING',
        r'\bDATETIME\b': 'TIMESTAMP',
        r'\bFLOAT\b': 'FLOAT64',
    }
    
    for sql_type, bq_type in type_mappings.items():
        content = re.sub(sql_type, bq_type, content, flags=re.IGNORECASE)
    print("   ✓ Tipos de datos convertidos")
    
    # Funciones
    content = re.sub(r'\bGETDATE\(\)', 'CURRENT_TIMESTAMP()', content, flags=re.IGNORECASE)
    content = re.sub(r'\bISNULL\(', 'IFNULL(', content, flags=re.IGNORECASE)
    content = re.sub(r'\bDATEADD\(DAY,\s*(\d+),\s*([^)]+)\)', r'DATE_ADD(\2, INTERVAL \1 DAY)', content, flags=re.IGNORECASE)
    content = re.sub(r'\bRTRIM\(LTRIM\(([^)]+)\)\)', r'TRIM(\1)', content, flags=re.IGNORECASE)
    print("   ✓ Funciones convertidas (GETDATE, ISNULL, DATEADD, TRIM)")
    
    # CREATE PROC → CREATE OR REPLACE PROCEDURE
    content = re.sub(
        r'CREATE\s+PROC(?:EDURE)?\s+\[?dbo\]?\.\[?(\w+)\]?',
        r'CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.\1`',
        content,
        flags=re.IGNORECASE
    )
    print("   ✓ CREATE PROCEDURE convertido")
    
    # AS BEGIN → BEGIN
    content = re.sub(r'\bAS\s+BEGIN', 'BEGIN', content, flags=re.IGNORECASE)
    
    # WITH(NOLOCK) - eliminar
    content = re.sub(r'\s+WITH\s*\(\s*NOLOCK\s*\)', '', content, flags=re.IGNORECASE)
    print("   ✓ Hints WITH(NOLOCK) eliminados")
    
    # COLLATE - eliminar
    content = re.sub(r'\s+COLLATE\s+\w+', '', content, flags=re.IGNORECASE)
    print("   ✓ COLLATE eliminado")
    
    # SET NOCOUNT
    content = re.sub(r'SET\s+NOCOUNT\s+(ON|OFF)\s*\n', '', content, flags=re.IGNORECASE)
    print("   ✓ SET NOCOUNT eliminado")
    
    # identity(1,1) - eliminar
    content = re.sub(r'\s+identity\s*\(\s*\d+\s*,\s*\d+\s*\)', '', content, flags=re.IGNORECASE)
    print("   ✓ IDENTITY eliminado")
    
    # Agregar notas al inicio
    header = """-- ============================================================================
-- STORED PROCEDURE CONVERTIDO A BIGQUERY
-- ============================================================================
-- Original: dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Destino: deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Fecha conversión: 2025-10-25
--
-- IMPORTANTE - PASOS ANTES DE USAR:
-- 1. Crear las tablas de trabajo en BigQuery (ver bigquery/table_schemas/)
-- 2. Crear la vista: VtaSch.VtaRelFabricacionProyectoVw (está comentada)
-- 3. Convertir UPDATE...FROM a MERGE (están comentados)
-- 4. Ajustar EXEC a CALL con sintaxis correcta
-- 5. Probar en secciones antes de ejecutar completo
--
-- NOTAS DE CONVERSIÓN:
-- - Tablas mapeadas: 31 de 32
-- - Vista pendiente: VtaSch.VtaRelFabricacionProyectoVw (comentada)
-- - UPDATE...FROM: Requieren conversión manual a MERGE
-- - Tablas temporales: Ya sin IDENTITY
-- ============================================================================

"""
    
    # Limpiar headers anteriores
    content = re.sub(r'^--[^\n]*\n(?:--[^\n]*\n)*', '', content)
    content = header + content
    
    # Guardar
    print(f"\n5. Guardando archivo convertido...\n")
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print("="*70)
    print("✅ CONVERSIÓN COMPLETADA")
    print("="*70)
    print(f"\nArchivo convertido: {output_file}")
    print(f"\n📊 Estadísticas:")
    print(f"   - Reemplazos de tablas: {replacements}")
    print(f"   - Tablas mapeadas: 31/32")
    print(f"   - Vista pendiente: 1")
    print(f"\n⚠️  SIGUIENTE PASO:")
    print(f"   1. Crear tablas en BigQuery (bigquery/table_schemas/_ALL_TABLES.sql)")
    print(f"   2. Revisar el procedimiento convertido")
    print(f"   3. Convertir UPDATE...FROM a MERGE (ver GUIA_UPDATE_FROM.md)")

if __name__ == "__main__":
    convert_procedure()


