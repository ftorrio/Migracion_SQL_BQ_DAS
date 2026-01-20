"""
Script para corregir el procedimiento Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_paso1():
    """Corregir el procedimiento Paso1"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        return False
    
    print(f"Corrigiendo: {file_path.name}")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    changes = []
    
    # 1. Corregir la declaración del procedimiento (línea 12)
    # De: CREATE OR REPLACE PROCEDURE `..._Paso1 claempresa INT64 = NULL,
    # A:  CREATE OR REPLACE PROCEDURE `..._Paso1`(claempresa INT64 DEFAULT NULL,
    content = re.sub(
        r"CREATE OR REPLACE PROCEDURE `(deasol-prj-sandbox\.sandbox\.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1)\s+(\w+\s+\w+\s*=\s*NULL)",
        r"CREATE OR REPLACE PROCEDURE `\1`(\n  \2",
        content
    )
    changes.append("Corregida declaración del procedimiento")
    
    # 2. Reemplazar = NULL con DEFAULT NULL en parámetros
    content = re.sub(r'(\w+\s+(?:INT64|STRING|TIMESTAMP|FLOAT64))\s*=\s*NULL', r'\1 DEFAULT NULL', content)
    changes.append("Corregidos parámetros DEFAULT NULL")
    
    # 3. Agregar paréntesis de cierre y BEGIN
    content = re.sub(
        r'(VerResultSet INT64 DEFAULT 0)\s+BEGIN',
        r'\1\n)\nBEGIN',
        content
    )
    changes.append("Agregado paréntesis de cierre de parámetros")
    
    # 4. Eliminar SET NOCOUNT ON/OFF (no existe en BigQuery)
    content = re.sub(r'SET NOCOUNT ON\s*\n', '', content, flags=re.IGNORECASE)
    content = re.sub(r'SET NOCOUNT OFF\s*\n', '', content, flags=re.IGNORECASE)
    changes.append("Eliminado SET NOCOUNT")
    
    # 5. Convertir CREATE TABLE con IDENTITY a CREATE TEMP TABLE
    # BigQuery no soporta IDENTITY, hay que eliminar esa parte
    content = re.sub(
        r'CREATE TABLE (#\w+)\s*\(([^)]+)identity\(1,\s*1\)([^)]+)\)',
        r'CREATE TEMP TABLE \1 (\2\3)',
        content,
        flags=re.IGNORECASE
    )
    changes.append("Convertidas tablas temporales (eliminado IDENTITY)")
    
    # 6. Convertir EXEC a CALL
    content = re.sub(
        r'\bEXEC\s+(Ingetek_SimuladorFechasPago_\w+)',
        r"CALL `deasol-prj-sandbox.sandbox.\1`()",
        content,
        flags=re.IGNORECASE
    )
    content = re.sub(
        r'\bEXEC\s+dbo\.(Ingetek_SimuladorFechasPago_\w+)',
        r"CALL `deasol-prj-sandbox.sandbox.\1`()",
        content,
        flags=re.IGNORECASE
    )
    changes.append("Convertidos EXEC a CALL")
    
    # 7. Eliminar DROP TABLE (comentado pero limpiarlo)
    content = re.sub(r'DROP TABLE (#\w+)\s*\n', '', content, flags=re.IGNORECASE)
    
    # 8. Corregir IF sin THEN
    # De: IF fechaIni IS NULL SELECT...
    # A:  IF fechaIni IS NULL THEN SET fechaIni = '19000101'; END IF;
    content = re.sub(
        r'IF fechaIni IS NULL\s+SELECT fechaIni = ([^\s]+)',
        r"IF fechaIni IS NULL THEN\n    SET fechaIni = \1;\n  END IF;",
        content
    )
    content = re.sub(
        r'IF fechaFin IS NULL\s+SELECT fechaFin = ([^\s]+)',
        r"IF fechaFin IS NULL THEN\n    SET fechaFin = \1;\n  END IF;",
        content
    )
    changes.append("Corregidas sentencias IF")
    
    # 9. Convertir SELECT @var = expr a SET var = expr
    content = re.sub(
        r'SELECT\s+(fechaFin|fechaIni)\s*=\s*([^\n]+)',
        r'SET \1 = \2;',
        content
    )
    
    # 10. Corregir UPDATE con FROM (no soportado directamente en BigQuery)
    # Esto es complejo, por ahora solo documentar
    
    # 11. Eliminar COLLATE SQL_Latin1_General_CP1_CI_AS
    content = re.sub(r'\s+COLLATE SQL_Latin1_General_CP1_CI_AS', '', content)
    changes.append("Eliminadas cláusulas COLLATE")
    
    # 12. Agregar punto y coma al final si falta
    if not content.strip().endswith(';'):
        content = content.rstrip() + ';\n'
    
    # Guardar archivo corregido
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"✓ Archivo corregido")
    for change in changes:
        print(f"  - {change}")
    
    return True

if __name__ == "__main__":
    success = fix_paso1()
    if success:
        print("\n✓ Corrección completada")
        print("\n⚠ NOTAS IMPORTANTES:")
        print("  - Las tablas temporales ahora son CREATE TEMP TABLE")
        print("  - IDENTITY fue eliminado (BigQuery no lo soporta)")
        print("  - Debes agregar consecutivos manualmente si son necesarios")
        print("  - Revisa las sentencias UPDATE con FROM (pueden requerir ajustes)")
        print("  - Este procedimiento es complejo y requerirá revisión manual adicional")
    else:
        print("\n✗ Error en la corrección")


