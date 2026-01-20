"""
Script para generar el mapeo de tablas desde el archivo de dependencias
"""
import json
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def generate_table_mappings():
    """Generar archivo de mapeo de tablas"""
    
    # Leer JSON de dependencias
    json_file = Path('docs/dependencies.json')
    
    if not json_file.exists():
        print("✗ Archivo dependencies.json no encontrado")
        return False
    
    with open(json_file, 'r', encoding='utf-8') as f:
        procedures = json.load(f)
    
    # Extraer todas las tablas únicas
    all_tables = set()
    for proc in procedures:
        all_tables.update(proc['tables_used'])
    
    # Filtrar tablas que probablemente sean alias, variables temporales o keywords
    filtered_tables = []
    exclude_patterns = [
        'a', 'b', 'p', 'pg', 't0', 't1', 'proy', 'dorder', 'tally',
        'date', 'http', 'dds', '10',
        'sys.', 'msdb.', 'derp.', 'inputbuffer_cursor',
        'maxqueryduration', 'as', 'nvarchar'
    ]
    
    for table in sorted(all_tables):
        table_lower = table.lower()
        
        # Excluir si coincide con patrones
        should_exclude = False
        for pattern in exclude_patterns:
            if table_lower == pattern or table_lower.startswith(pattern + '.'):
                should_exclude = True
                break
        
        if not should_exclude and len(table) > 2:
            filtered_tables.append(table)
    
    # Generar archivo YAML
    output_file = Path('mappings/table_mappings.yaml')
    
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write("# Mapeo de tablas SQL Server a BigQuery\n")
        f.write("# Actualiza los nombres de las tablas en BigQuery según corresponda\n\n")
        f.write("# IMPORTANTE: Verifica que los nombres de las tablas en BigQuery sean correctos\n")
        f.write("# El formato debe ser: 'proyecto.dataset.tabla'\n\n")
        f.write("mappings:\n")
        
        for table in sorted(filtered_tables):
            # Limpiar nombre de tabla
            clean_table = table.replace('[', '').replace(']', '')
            
            # Extraer nombre base (sin schema)
            if '.' in clean_table:
                parts = clean_table.split('.')
                base_name = parts[-1]
            else:
                base_name = clean_table
            
            # Generar mapeo sugerido
            f.write(f"  '{clean_table}': 'deasol-prj-sandbox.sandbox.{base_name}'\n")
    
    print(f"✓ Archivo de mapeo generado: {output_file}")
    print(f"  Total de tablas mapeadas: {len(filtered_tables)}")
    print("\n⚠ IMPORTANTE: Revisa y actualiza el archivo con los nombres correctos de BigQuery\n")
    
    return True

if __name__ == "__main__":
    generate_table_mappings()


