"""
Script para corregir parámetros del procedimiento Paso1 (BigQuery no soporta DEFAULT)
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_parameters():
    """Corregir parámetros sin DEFAULT"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        return False
    
    print(f"Corrigiendo parámetros en: {file_path.name}")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Eliminar DEFAULT NULL de los parámetros
    # En BigQuery, los parámetros son siempre requeridos o se manejan con IF dentro del procedure
    content = re.sub(
        r'(\w+\s+(?:INT64|STRING|TIMESTAMP|FLOAT64|NUMERIC|BOOL))\s+DEFAULT\s+NULL',
        r'\1',
        content
    )
    
    print("✓ Eliminados DEFAULT de parámetros")
    print("\n⚠ NOTA IMPORTANTE:")
    print("  Los parámetros ya NO tienen valores por defecto.")
    print("  Debes llamar el procedimiento siempre con todos los parámetros:")
    print("  CALL `...Paso1`(NULL, NULL, NULL, NULL, '20210101', '20260101', 0);")
    
    # Guardar
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print("\n✓ Archivo corregido")
    return True

if __name__ == "__main__":
    fix_parameters()


