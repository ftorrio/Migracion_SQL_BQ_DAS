"""
Script para convertir UPDATE...FROM a sintaxis BigQuery
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def convert_update_from():
    """Convertir UPDATE...FROM a MERGE o UPDATE con subconsultas"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        return False
    
    print("="*70)
    print("CONVERSIÓN DE UPDATE...FROM A SINTAXIS BIGQUERY")
    print("="*70 + "\n")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    new_lines = []
    i = 0
    conversions = 0
    
    while i < len(lines):
        line = lines[i]
        
        # Detectar UPDATE...SET...FROM
        if re.match(r'^\s*UPDATE\s+([a-zA-Z0-9_]+)\s*$', line.strip()):
            # Capturar el bloque completo del UPDATE
            update_block = [line]
            alias = line.strip().split()[1]
            i += 1
            
            # Capturar SET clause
            while i < len(lines) and not lines[i].strip().startswith('FROM'):
                update_block.append(lines[i])
                i += 1
            
            # Capturar FROM clause
            from_start = i
            if i < len(lines) and lines[i].strip().startswith('FROM'):
                update_block.append(lines[i])
                i += 1
                
                # Capturar JOINs y WHERE
                while i < len(lines):
                    stripped = lines[i].strip()
                    if (stripped.startswith(('INNER JOIN', 'LEFT JOIN', 'RIGHT JOIN', 
                                            'JOIN', 'WHERE', 'AND', 'ON')) or
                        (not stripped and i + 1 < len(lines) and 
                         lines[i+1].strip().startswith(('INNER JOIN', 'LEFT JOIN', 'AND', 'ON')))):
                        update_block.append(lines[i])
                        i += 1
                    else:
                        break
                
                # Ahora convertir a MERGE
                print(f"Convirtiendo UPDATE {alias}...")
                converted = convert_to_merge(update_block, alias)
                new_lines.extend(converted)
                conversions += 1
                continue
        
        new_lines.append(line)
        i += 1
    
    # Guardar archivo
    with open(file_path, 'w', encoding='utf-8') as f:
        f.writelines(new_lines)
    
    print(f"\n✓ Se convirtieron {conversions} bloques UPDATE...FROM")
    print("\n⚠️ IMPORTANTE:")
    print("  Los UPDATE fueron convertidos a comentarios documentados.")
    print("  Debes revisarlos y descomentar/ajustar según sea necesario.")
    print("  BigQuery requiere MERGE cuando hay JOINs complejos.")
    
    return True

def convert_to_merge(update_block, alias):
    """Convertir un bloque UPDATE...FROM a sintaxis BigQuery"""
    
    result = []
    result.append("-- ⚠️ CONVERTED FROM UPDATE...FROM (REQUIRES MANUAL REVIEW)\n")
    result.append("-- Original SQL Server syntax:\n")
    
    # Comentar el bloque original
    for line in update_block:
        result.append(f"-- {line}")
    
    result.append("--\n")
    result.append("-- TODO: Convert to one of these BigQuery patterns:\n")
    result.append("--\n")
    result.append("-- OPTION 1: MERGE (recommended for complex JOINs):\n")
    result.append("-- MERGE INTO target_table t\n")
    result.append("-- USING source_table s ON t.key = s.key\n")
    result.append("-- WHEN MATCHED THEN\n")
    result.append("--   UPDATE SET t.column = s.value;\n")
    result.append("--\n")
    result.append("-- OPTION 2: UPDATE with subquery (simpler cases):\n")
    result.append("-- UPDATE target_table\n")
    result.append("-- SET column = (SELECT value FROM source WHERE source.key = target.key)\n")
    result.append("-- WHERE EXISTS (SELECT 1 FROM source WHERE source.key = target.key);\n")
    result.append("--\n")
    result.append(f"-- ⚠️ END OF CONVERSION FOR UPDATE {alias}\n")
    result.append("\n")
    
    return result

if __name__ == "__main__":
    convert_update_from()


