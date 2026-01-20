"""
Extraer tablas únicas SIN duplicados
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def normalize_table_name(table):
    """Normalizar nombre de tabla (case insensitive)"""
    # Separar schema y nombre
    if '.' in table:
        parts = table.split('.')
        schema = parts[0].lower()
        name = parts[1].lower()
        return f"{schema}.{name}"
    else:
        return table.lower()

def extract_unique_tables():
    """Extraer tablas únicas sin duplicados"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1.sql')
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    tables_dict = {}  # normalized_name: original_name
    
    # Patrones para encontrar tablas
    patterns = [
        r'FROM\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'JOIN\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'INTO\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'UPDATE\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
        r'DELETE\s+([a-zA-Z0-9_]+\.[a-zA-Z0-9_]+|[a-zA-Z0-9_]+)',
    ]
    
    exclude_aliases = [
        'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 
        't0', 't1', 't2', 't3', 't4', 'aa', 'bb', 'cc', 'dd',
        'proy', 'art', 'uni', 'cta', 'cte', 'cons', 'ubiest', 
        'mov', 'movdet', 'det', 'pro', 'fact', 'factdet', 
        'fabdet', 'fabe', 'fabd', 'rma', 'sf', 'sfc', 'est',
        'source', 'target', 'ubi'
    ]
    
    for pattern in patterns:
        matches = re.finditer(pattern, content, re.IGNORECASE)
        for match in matches:
            table = match.group(1).strip()
            
            # Filtrar aliases y tablas temporales
            if (table.lower() not in exclude_aliases and 
                not table.startswith('#')):
                
                normalized = normalize_table_name(table)
                
                # Guardar la primera ocurrencia (o la más "canónica")
                if normalized not in tables_dict:
                    tables_dict[normalized] = table
                else:
                    # Preferir versiones con mayúsculas mixtas sobre todas minúsculas
                    if table != table.lower() and tables_dict[normalized] == tables_dict[normalized].lower():
                        tables_dict[normalized] = table
    
    # Obtener lista única
    unique_tables = sorted(set(tables_dict.values()), key=lambda x: x.lower())
    
    return unique_tables

if __name__ == "__main__":
    tables = extract_unique_tables()
    
    print("="*70)
    print("TABLAS DEL STORE: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1")
    print("="*70)
    print(f"\nTotal: {len(tables)} tablas únicas (sin duplicados)\n")
    
    # Agrupar por schema
    by_schema = {}
    no_schema = []
    
    for table in tables:
        if '.' in table:
            schema = table.split('.')[0]
            if schema not in by_schema:
                by_schema[schema] = []
            by_schema[schema].append(table)
        else:
            no_schema.append(table)
    
    # Imprimir por schema
    total_count = 0
    for schema in sorted(by_schema.keys(), key=str.lower):
        print(f"--- {schema} ({len(by_schema[schema])} tablas) ---")
        for table in sorted(by_schema[schema], key=str.lower):
            total_count += 1
            print(f"{total_count}. {table}")
        print()
    
    if no_schema:
        print(f"--- Sin schema ({len(no_schema)} tablas) ---")
        for table in sorted(no_schema, key=str.lower):
            total_count += 1
            print(f"{total_count}. {table}")
        print()
    
    print("="*70)
    print(f"TOTAL: {len(tables)} tablas")
    print("="*70)
    
    # Guardar archivo limpio
    output = Path('LISTA_TABLAS_PASO1_LIMPIA.txt')
    with open(output, 'w', encoding='utf-8') as f:
        f.write("TABLAS STORE: Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1\n")
        f.write("="*70 + "\n\n")
        for table in tables:
            f.write(f"{table}\n")
    
    print(f"\n✓ Lista limpia guardada en: {output}")


