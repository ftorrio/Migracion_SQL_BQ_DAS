"""
Convertir todos los campos DATETIME a TIMESTAMP en el query
"""
import re
import sys
from pathlib import Path

# Fix encoding
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_datetime_fields():
    """Convertir campos de fecha a TIMESTAMP"""
    
    file_path = Path('bigquery/queries/Ingetek_SimuladorFechasPago_FacturaEmbarque_QUERY.sql')
    
    print("Convirtiendo campos DATETIME a TIMESTAMP...")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Lista de campos de fecha conocidos
    date_fields = [
        'FechaCaptura', 'fechaBaseFabricacion', 'FechaPromesaOriginal', 'FechaPromesaActual',
        'FechaNecesitaCliente', 'FechaPedidoCliente', 'FechaUltimaMod', 'fechaFactura',
        'fechavenceNormal', 'FechaVenceConf', 'fechaentsal', 'FechaFactura',
        'fecharecibido', 'fechaNecesita', 'FechaPod', 'FechaInsert'
    ]
    
    conversions = 0
    
    # Para cada campo de fecha, agregar CAST cuando sea necesario
    for field in date_fields:
        # Patrón: campo_fecha (sin CAST antes)
        pattern = r'(?<!CAST\()([a-zA-Z0-9_]+\.' + field + r')(?!\s+AS\s+TIMESTAMP)'
        replacement = r'CAST(\1 AS TIMESTAMP)'
        
        matches = len(re.findall(pattern, content))
        if matches > 0:
            content = re.sub(pattern, replacement, content)
            conversions += matches
            print(f"  ✓ {field}: {matches} conversiones")
    
    # Guardar
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"\n✓ Total de conversiones: {conversions}")
    print("✓ Archivo actualizado")

if __name__ == "__main__":
    fix_datetime_fields()


