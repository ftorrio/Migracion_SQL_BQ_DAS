"""
Extraer todas las tablas únicas usadas en un stored procedure
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def extract_tables(file_path):
    """Extraer todas las tablas de un stored procedure"""
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    tables = set()
    
    # Patrones para encontrar tablas
    patterns = [
        r'FROM\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'JOIN\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'INTO\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'UPDATE\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'DELETE\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
    ]
    
    for pattern in patterns:
        matches = re.finditer(pattern, content, re.IGNORECASE)
        for match in matches:
            table = match.group(1).strip()
            # Filtrar aliases comunes
            if table.lower() not in ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 
                                     't0', 't1', 't2', 't3', 't4', 'aa', 'bb', 'cc', 'proy',
                                     'art', 'uni', 'cta', 'cte', 'cons', 'ubiest', 'mov', 
                                     'movdet', 'det', 'pro', 'fact', 'factdet', 'fabdet',
                                     'fabe', 'fabd', 'rma', 'sf', 'sfc', 'est', 'source', 'target']:
                # Excluir tablas temporales
                if not table.startswith('#'):
                    tables.add(table)
    
    return sorted(tables, key=lambda x: x.lower())

def format_for_yaml(tables):
    """Formatear tablas para YAML"""
    print("\n# Para copiar a mappings/table_mappings.yaml:\n")
    print("mappings:")
    for table in tables:
        # Extraer nombre base
        if '.' in table:
            base_name = table.split('.')[-1]
        else:
            base_name = table
        print(f"  '{table}': 'deasol-prj-sandbox.sandbox.{base_name}'")

def format_for_list(tables):
    """Formatear como lista simple"""
    print("\n" + "="*70)
    print("TABLAS IDENTIFICADAS EN EL PROCEDIMIENTO")
    print("="*70 + "\n")
    
    # Agrupar por schema
    by_schema = {}
    no_schema = []
    
    for table in tables:
        if '.' in table:
            schema, name = table.split('.', 1)
            if schema not in by_schema:
                by_schema[schema] = []
            by_schema[schema].append(name)
        else:
            no_schema.append(table)
    
    # Imprimir por schema
    for schema in sorted(by_schema.keys()):
        print(f"\n### {schema} ({len(by_schema[schema])} tablas):")
        for table in sorted(by_schema[schema]):
            print(f"  - {schema}.{table}")
    
    if no_schema:
        print(f"\n### Sin schema ({len(no_schema)} tablas):")
        for table in sorted(no_schema):
            print(f"  - {table}")
    
    print(f"\n{'='*70}")
    print(f"TOTAL: {len(tables)} tablas únicas")
    print("="*70)

if __name__ == "__main__":
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        sys.exit(1)
    
    print(f"Analizando: {file_path.name}\n")
    
    tables = extract_tables(file_path)
    
    # Mostrar lista organizada
    format_for_list(tables)
    
    # Mostrar formato YAML
    format_for_yaml(tables)
    
    # Guardar a archivo
    output_file = Path('docs/tablas_paso1.txt')
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write("TABLAS USADAS EN: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1\n")
        f.write("="*70 + "\n\n")
        for table in tables:
            f.write(f"{table}\n")
    
    print(f"\n\n✓ Lista guardada en: {output_file}")


