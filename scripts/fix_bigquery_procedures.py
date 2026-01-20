"""
Script para realizar correcciones finales en los stored procedures convertidos
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_procedure(file_path):
    """Aplicar correcciones finales a un stored procedure"""
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original = content
    changes = []
    
    # 1. Eliminar hints de SQL Server (NOLOCK, etc.)
    if 'with(nolock)' in content.lower():
        content = re.sub(r'\s+with\s*\(\s*nolock\s*\)', '', content, flags=re.IGNORECASE)
        changes.append("Eliminados hints WITH(NOLOCK)")
    
    # 2. Corregir CREATE PROC a CREATE OR REPLACE PROCEDURE
    if 'CREATE PROC ' in content:
        content = re.sub(
            r'CREATE PROC\s+',
            'CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.',
            content,
            flags=re.IGNORECASE
        )
        content = content.replace('CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.dbo.', 
                                  'CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.')
        content = re.sub(r'\.sandbox\.(\w+)\s+BEGIN', r'.sandbox.\1`\nBEGIN', content)
        changes.append("Corregido CREATE PROCEDURE")
    
    # 3. Corregir dobles backticks y mappings duplicados
    content = re.sub(r'`deasol-prj-sandbox\.sandbox\.`deasol-prj-sandbox\.sandbox\.', 
                     r'`deasol-prj-sandbox.sandbox.', 
                     content)
    if 'deasol-prj-sandbox.sandbox.`deasol-prj-sandbox.sandbox.' in original:
        changes.append("Corregidos mappings duplicados")
    
    # 4. Corregir CREATE OR REPLACE PROCEDURE con .dbo
    content = re.sub(
        r'CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox\.sandbox\.dbo`\.(\w+)',
        r'CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.\1`',
        content
    )
    
    # 5. Corregir sintaxis de parámetros
    # Buscar pattern: procedureName param1 TYPE -- comment
    # Debe ser: procedureName(param1 TYPE)
    pattern = r'(CREATE OR REPLACE PROCEDURE `[^`]+`)\s+(\w+)\s+(INT64|STRING|FLOAT64|BOOL|NUMERIC|DATE|TIMESTAMP)'
    match = re.search(pattern, content)
    if match:
        content = re.sub(
            pattern,
            r'\1(\2 \3)',
            content
        )
        changes.append("Corregida sintaxis de parámetros")
    
    # 6. Agregar punto y coma al final si falta
    if not content.strip().endswith(';'):
        content = content.rstrip() + ';\n'
        changes.append("Agregado punto y coma final")
    
    # 7. Eliminar comentarios de conversion en líneas individuales en el BEGIN
    content = re.sub(r' BEGIN -- .*?\n', ' \nBEGIN\n  ', content)
    
    # 8. Formatear mejor el archivo
    content = re.sub(r'\n{3,}', '\n\n', content)
    
    # Solo guardar si hubo cambios
    if content != original:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        return True, changes
    
    return False, []

def fix_all_procedures():
    """Corregir todos los stored procedures"""
    
    bigquery_dir = Path('bigquery')
    
    if not bigquery_dir.exists():
        print("✗ Directorio bigquery/ no encontrado")
        return
    
    print("Aplicando correcciones finales a los stored procedures...\n")
    
    total = 0
    modified = 0
    
    for sql_file in bigquery_dir.rglob('*_bq.sql'):
        total += 1
        
        # Omitir procedimientos de sistema
        if sql_file.stem.startswith('sp_') and sql_file.stem not in [
            'sp_alterdiagram_bq', 'sp_creatediagram_bq', 'sp_dropdiagram_bq',
            'sp_helpdiagrams_bq', 'sp_helpdiagramdefinition_bq', 
            'sp_renamediagram_bq', 'sp_upgraddiagrams_bq'
        ]:
            continue
        
        changed, changes_list = fix_procedure(sql_file)
        
        if changed:
            modified += 1
            print(f"✓ {sql_file.name}")
            for change in changes_list:
                print(f"  - {change}")
        else:
            print(f"  {sql_file.name} (sin cambios)")
    
    print(f"\n{'='*70}")
    print(f"Resumen:")
    print(f"  Total de archivos: {total}")
    print(f"  Archivos modificados: {modified}")
    print(f"  Archivos sin cambios: {total - modified}")
    print(f"{'='*70}\n")
    
    print("✓ Correcciones completadas")
    print("\n⚠ NOTA IMPORTANTE:")
    print("  Los siguientes procedimientos NO deben ser migrados (son de sistema):")
    print("  - sp_alterdiagram, sp_creatediagram, sp_dropdiagram")
    print("  - sp_helpdiagrams, sp_helpdiagramdefinition")
    print("  - sp_renamediagram, sp_upgraddiagrams")
    print("  - sp_BlitzWho (herramienta de diagnóstico)")

if __name__ == "__main__":
    fix_all_procedures()


