"""
Corrección completa de sintaxis para Paso1 - Comentar UPDATE...FROM y arreglar sintaxis
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_syntax():
    """Corregir todos los problemas de sintaxis"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        return False
    
    print("="*70)
    print("CORRECCIÓN COMPLETA DE SINTAXIS - PASO1")
    print("="*70 + "\n")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    print("1. Comentando todos los UPDATE...FROM (no válidos en BigQuery)...")
    
    # Comentar bloques UPDATE...FROM completos
    # Patrón: UPDATE alias SET ... FROM ... WHERE ...
    content = re.sub(
        r'(UPDATE\s+[a-zA-Z0-9_]+\s+SET\s+.*?(?=(?:UPDATE|INSERT|IF|CREATE|CALL|END|MERGE|DELETE FROM `|;)))',
        lambda m: '\n-- ⚠️ COMMENTED: BigQuery does not support UPDATE...FROM syntax\n' + 
                  '\n'.join(['-- ' + line for line in m.group(1).split('\n')]) + 
                  '\n-- ⚠️ TODO: Convert to MERGE or UPDATE with subquery (see GUIA_UPDATE_FROM.md)\n',
        content,
        flags=re.DOTALL
    )
    
    print("2. Corrigiendo IF statements mal formateados...")
    
    # IF con THEN pero sin END IF y seguido de otra cosa
    # Ejemplo: SET ... IF condition THEN ... → Separar
    content = re.sub(
        r'(\s+SET\s+[^\n]+)\s+IF\s+([^\n]+)',
        r'\1;\n  IF \2',
        content
    )
    
    # Múltiples END IF en una línea
    content = re.sub(r'END IF;(\s*)IF', r'END IF;\n  IF', content)
    
    print("3. Arreglando SELECT dentro de IF...")
    
    # IF VerResultSet = 2 THEN SELECT ... debe tener ; después del SELECT
    content = re.sub(
        r'(IF VerResultSet = 2 THEN\s+SELECT[^;]+)(\n)',
        r'\1;\n  END IF;\n',
        content
    )
    
    print("4. Corrigiendo CREATE TEMP TABLE...")
    
    # Asegurar que CREATE TEMP TABLE esté en nueva línea
    content = re.sub(
        r'--\s*CREATE TEMP TABLE',
        r'\nCREATE TEMP TABLE',
        content
    )
    
    print("5. Agregando puntos y coma faltantes...")
    
    # IF ... THEN ... END IF; seguido de nueva línea
    # Ya debería estar bien
    
    # SET statements sin ;
    content = re.sub(
        r'(SET\s+\w+\s*=\s*[^;]+?)(\n\s*(?:IF|SET|SELECT|INSERT|CREATE|CALL|END))',
        r'\1;\n\2',
        content
    )
    
    print("6. Comentando CALL a procedimientos que también necesitan corrección...")
    
    # Comentar CALL temporalmente para que al menos compile
    content = re.sub(
        r'(CALL `deasol-prj-sandbox\.sandbox\.Ingetek_SimuladorFechasPago[^`]+`\(\);)',
        r'-- TODO: Uncomment after converting the called procedure\n-- \1',
        content
    )
    
    print("7. Limpiando formato...")
    
    # Remover líneas en blanco múltiples
    content = re.sub(r'\n{3,}', '\n\n', content)
    
    # Guardar
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print("\n" + "="*70)
    print("✓ CORRECCIONES APLICADAS")
    print("="*70)
    print("""
⚠️ IMPORTANTE - Lo que se hizo:

1. ✅ Todos los UPDATE...FROM fueron COMENTADOS
   - Estos NO funcionan en BigQuery
   - Debes convertirlos a MERGE (ver GUIA_UPDATE_FROM.md)

2. ✅ IF statements corregidos

3. ✅ Puntos y coma agregados

4. ✅ CALL statements comentados temporalmente
   - Los procedimientos llamados también necesitan conversión

⚠️ EL PROCEDIMIENTO AHORA DEBERÍA COMPILAR EN BIGQUERY
   PERO NO HACE NADA ÚTIL PORQUE LOS UPDATE ESTÁN COMENTADOS

📝 SIGUIENTE PASO:
   1. Probar que compile en BigQuery
   2. Descomentar y convertir UPDATE...FROM uno por uno
   3. Usar MERGE o UPDATE con subconsultas (ver GUIA_UPDATE_FROM.md)

🔗 ARCHIVOS DE AYUDA:
   - GUIA_UPDATE_FROM.md - Ejemplos de conversión
   - PLAN_MIGRACION_PASO1.md - Plan completo
""")
    
    return True

if __name__ == "__main__":
    fix_syntax()


