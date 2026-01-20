"""
Procesar el CSV de mapeo y verificar tablas faltantes
"""
import csv
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def normalize_table(table):
    """Normalizar nombre de tabla"""
    return table.strip().lower().replace('[', '').replace(']', '')

def process_csv():
    """Procesar CSV de mapeo"""
    
    csv_file = Path('mappings/Tablas_SQL_BQ.csv')
    tables_file = Path('LISTA_TABLAS_PASO1_LIMPIA.txt')
    
    # Leer CSV
    mappings = {}
    print("="*70)
    print("PROCESANDO MAPEO DE TABLAS")
    print("="*70 + "\n")
    
    print("Leyendo CSV...")
    with open(csv_file, 'r', encoding='utf-8-sig') as f:  # utf-8-sig para BOM
        reader = csv.reader(f)
        header = next(reader)  # Leer header
        print(f"Columnas encontradas: {header}\n")
        
        for row in reader:
            if len(row) >= 2:
                sql_table = row[0].strip()
                bq_table = row[1].strip()
            
            # Normalizar para búsqueda
            normalized = normalize_table(sql_table)
            mappings[normalized] = {
                'sql_original': sql_table,
                'bq_table': bq_table
            }
    
    print(f"✓ Leídas {len(mappings)} equivalencias del CSV\n")
    
    # Leer tablas requeridas
    required_tables = []
    with open(tables_file, 'r', encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith('=') and not line.startswith('TABLAS'):
                required_tables.append(line)
    
    print(f"✓ Identificadas {len(required_tables)} tablas en el procedimiento\n")
    
    # Verificar coincidencias
    print("="*70)
    print("VERIFICACIÓN DE MAPEO")
    print("="*70 + "\n")
    
    found = []
    missing = []
    needs_view = []
    
    for table in required_tables:
        normalized = normalize_table(table)
        if normalized in mappings:
            mapping = mappings[normalized]
            if 'construir la vista' in mapping['bq_table'].lower():
                needs_view.append(table)
                print(f"⚠️  {table}")
                print(f"    → REQUIERE CONSTRUIR VISTA\n")
            else:
                found.append(table)
                print(f"✓ {table}")
                print(f"    → {mapping['bq_table']}\n")
        else:
            missing.append(table)
            print(f"✗ {table}")
            print(f"    → NO ENCONTRADO EN CSV\n")
    
    # Resumen
    print("="*70)
    print("RESUMEN")
    print("="*70)
    print(f"\n✓ Tablas mapeadas: {len(found)}")
    print(f"⚠️  Requieren construir vista: {len(needs_view)}")
    print(f"✗ Tablas faltantes en CSV: {len(missing)}")
    
    if missing:
        print("\n" + "="*70)
        print("TABLAS FALTANTES EN EL CSV:")
        print("="*70)
        for table in missing:
            print(f"  - {table}")
        
        print("\n⚠️ Por favor, agrega estas tablas al CSV:")
        print("   mappings/Tablas_SQL_BQ.csv")
    
    if needs_view:
        print("\n" + "="*70)
        print("TABLAS QUE REQUIEREN CONSTRUIR VISTA:")
        print("="*70)
        for table in needs_view:
            print(f"  - {table}")
    
    # Generar YAML actualizado
    print("\n" + "="*70)
    print("GENERANDO YAML...")
    print("="*70)
    
    yaml_file = Path('mappings/table_mappings_PASO1_FINAL.yaml')
    with open(yaml_file, 'w', encoding='utf-8') as f:
        f.write("# Mapeo de tablas para Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1\n")
        f.write("# Generado desde Tablas_SQL_BQ.csv\n\n")
        f.write("mappings:\n")
        
        for table in required_tables:
            normalized = normalize_table(table)
            if normalized in mappings:
                mapping = mappings[normalized]
                bq_table = mapping['bq_table']
                
                if 'construir la vista' not in bq_table.lower():
                    f.write(f"  '{table}': {bq_table}\n")
                else:
                    f.write(f"  # '{table}': PENDIENTE - Construir vista\n")
            else:
                f.write(f"  # '{table}': ??? FALTA EN CSV\n")
    
    print(f"✓ YAML generado: {yaml_file}\n")
    
    return len(missing) == 0 and len(needs_view) == 0

if __name__ == "__main__":
    success = process_csv()
    
    if success:
        print("\n✅ MAPEO COMPLETO - Listo para convertir el procedimiento")
    else:
        print("\n⚠️  MAPEO INCOMPLETO - Completa las tablas faltantes primero")

