"""
Script principal para orquestar todo el proceso de migración
"""
import sys
from pathlib import Path

# Agregar el directorio scripts al path para imports
sys.path.insert(0, str(Path(__file__).parent))

from extract_stored_procedures import extract_all_procedures
from analyze_dependencies import DependencyAnalyzer
from convert_to_bigquery import SQLToBigQueryConverter
from deploy_to_bigquery import BigQueryDeployer

def print_header(text):
    """Imprimir encabezado"""
    print("\n" + "=" * 70)
    print(f"  {text}")
    print("=" * 70 + "\n")

def main():
    """Proceso principal de migración"""
    
    print_header("MIGRACIÓN SQL SERVER A BIGQUERY")
    print("Este script ejecutará los siguientes pasos:\n")
    print("1. Extraer stored procedures de SQL Server")
    print("2. Analizar dependencias y tablas utilizadas")
    print("3. Convertir sintaxis de T-SQL a BigQuery SQL")
    print("4. Generar reportes de conversión")
    print("5. (Opcional) Desplegar a BigQuery\n")
    
    response = input("¿Deseas continuar? (s/n): ")
    if response.lower() != 's':
        print("Operación cancelada.")
        return
    
    # PASO 1: Extraer stored procedures
    print_header("PASO 1: Extrayendo stored procedures de SQL Server")
    try:
        if not extract_all_procedures():
            print("✗ Error en la extracción. Abortando.")
            return
    except Exception as e:
        print(f"✗ Error: {str(e)}")
        return
    
    # PASO 2: Analizar dependencias
    print_header("PASO 2: Analizando dependencias")
    try:
        analyzer = DependencyAnalyzer()
        procedures = analyzer.generate_report()
        
        # Extraer todas las tablas únicas para el mapeo
        all_tables = set()
        for proc in procedures:
            all_tables.update(proc['tables_used'])
        
        print(f"\n✓ Identificadas {len(all_tables)} tablas únicas")
        
        # Actualizar archivo de mapeo de tablas
        mappings_file = Path('mappings/table_mappings.yaml')
        with open(mappings_file, 'w', encoding='utf-8') as f:
            f.write("# Mapeo de tablas SQL Server a BigQuery\n")
            f.write("# Actualizar con los nombres correctos de las tablas en BigQuery\n\n")
            f.write("mappings:\n")
            for table in sorted(all_tables):
                # Generar mapeo sugerido
                clean_table = table.replace('dbo.', '').replace('[', '').replace(']', '')
                f.write(f"  '{table}': 'deasol-prj-sandbox.sandbox.{clean_table}'\n")
        
        print(f"✓ Archivo de mapeo actualizado: {mappings_file}")
        print("\n⚠ IMPORTANTE: Revisa y actualiza mappings/table_mappings.yaml")
        print("   con los nombres correctos de las tablas en BigQuery antes de continuar.\n")
        
    except Exception as e:
        print(f"✗ Error: {str(e)}")
        return
    
    # PASO 3: Convertir a BigQuery
    print_header("PASO 3: Convirtiendo stored procedures a BigQuery")
    
    response = input("¿Continuar con la conversión? (s/n): ")
    if response.lower() != 's':
        print("Conversión omitida.")
        return
    
    try:
        converter = SQLToBigQueryConverter()
        converter.convert_all_procedures()
    except Exception as e:
        print(f"✗ Error: {str(e)}")
        return
    
    # PASO 4: Revisión manual
    print_header("REVISIÓN REQUERIDA")
    print("Antes de desplegar a BigQuery, revisa:\n")
    print("1. Los archivos convertidos en el directorio 'bigquery/'")
    print("2. El reporte de conversión: bigquery/conversion_report.txt")
    print("3. El reporte de dependencias: docs/dependencies_report.md")
    print("4. Que el mapeo de tablas sea correcto: mappings/table_mappings.yaml\n")
    
    # PASO 5: Desplegar (opcional)
    print_header("PASO 5: Despliegue a BigQuery (Opcional)")
    
    response = input("¿Deseas desplegar a BigQuery ahora? (s/n): ")
    if response.lower() == 's':
        print("\nOpciones de despliegue:")
        print("1. Dry run (simular sin cambios)")
        print("2. Despliegue real")
        print("3. Omitir despliegue")
        
        option = input("\nSelecciona una opción (1-3): ")
        
        if option == '1':
            deployer = BigQueryDeployer()
            deployer.deploy_all(dry_run=True)
        elif option == '2':
            print("\n⚠ ADVERTENCIA: Esto creará/actualizará stored procedures en BigQuery")
            confirm = input("¿Estás seguro? (escribe 'SI' para confirmar): ")
            if confirm == 'SI':
                deployer = BigQueryDeployer()
                deployer.deploy_all(dry_run=False)
            else:
                print("Despliegue cancelado.")
        else:
            print("Despliegue omitido.")
    
    print_header("MIGRACIÓN COMPLETADA")
    print("Revisa los archivos generados y los reportes.")
    print("\nPróximos pasos sugeridos:")
    print("1. Revisar y ajustar los stored procedures convertidos")
    print("2. Probar cada procedimiento en BigQuery")
    print("3. Validar resultados vs SQL Server")
    print("4. Actualizar aplicaciones para usar BigQuery\n")

if __name__ == "__main__":
    main()


