"""
Limpieza final de detalles menores en los stored procedures
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def final_cleanup(file_path):
    """Limpieza final de detalles"""
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original = content
    changes = []
    
    # 1. Corregir dobles backticks al final de nombres de tabla
    if '``' in content:
        content = content.replace('``', '`')
        changes.append("Corregidos dobles backticks")
    
    # 2. Asegurar que CONVERT tenga la sintaxis correcta
    # CONVERT(VARCHAR, ...) ya debe estar como CONVERT(STRING, ...)
    # Pero verificar CAST también
    content = re.sub(r'CAST\s*\(\s*([^)]+)\s+AS\s+VARCHAR\s*\)', r'CAST(\1 AS STRING)', content, flags=re.IGNORECASE)
    
    # 3. Limpiar espacios múltiples
    content = re.sub(r' {2,}', ' ', content)
    
    # 4. Asegurar formato consistente de BEGIN
    content = re.sub(r'\)\s*\n\s*BEGIN', r')\nBEGIN', content)
    
    # Solo guardar si hubo cambios
    if content != original:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        return True, changes
    
    return False, []

def cleanup_all():
    """Limpiar todos los archivos"""
    
    bigquery_dir = Path('bigquery')
    
    if not bigquery_dir.exists():
        print("✗ Directorio bigquery/ no encontrado")
        return
    
    print("Aplicando limpieza final...\n")
    
    total = 0
    modified = 0
    
    for sql_file in bigquery_dir.rglob('*_bq.sql'):
        total += 1
        changed, changes_list = final_cleanup(sql_file)
        
        if changed:
            modified += 1
            print(f"✓ {sql_file.name}")
            for change in changes_list:
                print(f"  - {change}")
    
    if modified > 0:
        print(f"\n✓ {modified} archivos limpiados")
    else:
        print("\n✓ No se requirieron cambios adicionales")

if __name__ == "__main__":
    cleanup_all()


