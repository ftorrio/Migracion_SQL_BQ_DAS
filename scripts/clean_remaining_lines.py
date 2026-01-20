"""
Limpiar líneas residuales del UPDATE comentado
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def clean_residual_lines():
    """Comentar líneas residuales que quedaron del UPDATE"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        return False
    
    print("Limpiando líneas residuales...")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    cleaned_lines = []
    i = 0
    changes = 0
    
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        
        # Si es una línea suelta que empieza con IFNULL, AND, o WHERE sin contexto
        if (i > 0 and 
            (stripped.startswith('IFNULL(') or 
             stripped.startswith('AND ') or
             stripped.startswith('WHERE ')) and
            not cleaned_lines[-1].strip().startswith('--') and
            not 'SELECT' in cleaned_lines[-1] and
            not 'UPDATE' in cleaned_lines[-1] and
            not 'DELETE' in cleaned_lines[-1]):
            
            # Comentar esta línea
            cleaned_lines.append(f"-- {line}")
            changes += 1
        else:
            cleaned_lines.append(line)
        
        i += 1
    
    # Guardar
    with open(file_path, 'w', encoding='utf-8') as f:
        f.writelines(cleaned_lines)
    
    print(f"✓ {changes} líneas residuales comentadas")
    return True

if __name__ == "__main__":
    clean_residual_lines()


