"""
Corregir backticks duplicados en el archivo
"""
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_backticks():
    """Corregir backticks duplicados"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_BQ.sql')
    
    print("Corrigiendo backticks duplicados...")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Contar antes
    before = content.count('`deasol-prj-sandbox.sandbox.`deasol-prj-sandbox.sandbox.')
    
    # Corregir duplicados
    content = content.replace(
        '`deasol-prj-sandbox.sandbox.`deasol-prj-sandbox.sandbox.',
        '`deasol-prj-sandbox.sandbox.'
    )
    
    # Corregir dobles backticks al final
    content = content.replace('``', '`')
    
    # Guardar
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"✓ Corregidos {before} backticks duplicados")
    print("✓ Archivo guardado")

if __name__ == "__main__":
    fix_backticks()


