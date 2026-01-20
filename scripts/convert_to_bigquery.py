"""
Script para convertir stored procedures de SQL Server a BigQuery
"""
import re
import yaml
import sys
from pathlib import Path
import sqlparse

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

class SQLToBigQueryConverter:
    """Conversor de SQL Server a BigQuery"""
    
    def __init__(self, mappings_dir='mappings'):
        self.mappings_dir = Path(mappings_dir)
        self.load_mappings()
        
    def load_mappings(self):
        """Cargar archivos de mapeo"""
        # Cargar mapeo de tablas
        table_mapping_file = self.mappings_dir / 'table_mappings.yaml'
        if table_mapping_file.exists():
            with open(table_mapping_file, 'r', encoding='utf-8') as f:
                data = yaml.safe_load(f)
                self.table_mappings = data.get('mappings', {})
        else:
            self.table_mappings = {}
    
    def convert_procedure(self, sql_content, proc_name, schema_name='dbo'):
        """Convertir un stored procedure a sintaxis BigQuery"""
        
        converted = sql_content
        notes = []
        
        # 1. Remover comentarios de metadatos
        converted = re.sub(r'^-- Schema:.*\n', '', converted, flags=re.MULTILINE)
        converted = re.sub(r'^-- Procedure:.*\n', '', converted, flags=re.MULTILINE)
        converted = re.sub(r'^-- Created:.*\n', '', converted, flags=re.MULTILINE)
        converted = re.sub(r'^-- Modified:.*\n', '', converted, flags=re.MULTILINE)
        converted = re.sub(r'^-- Original Database:.*\n', '', converted, flags=re.MULTILINE)
        
        # 2. Convertir declaración de procedimiento
        # CREATE PROCEDURE a CREATE OR REPLACE PROCEDURE
        converted = re.sub(
            r'CREATE\s+PROCEDURE\s+(\[?[\w\.]+\]?)',
            r'CREATE OR REPLACE PROCEDURE `deasol-prj-sandbox.sandbox.\1`',
            converted,
            flags=re.IGNORECASE
        )
        
        # Limpiar corchetes de nombre
        converted = re.sub(r'\[(\w+)\]', r'\1', converted)
        
        # 3. Convertir declaración de parámetros
        # @parametro tipo a parametro tipo
        converted = re.sub(r'@(\w+)', r'\1', converted)
        
        # Tipos de datos SQL Server a BigQuery
        type_mappings = {
            r'\bVARCHAR\b': 'STRING',
            r'\bNVARCHAR\b': 'STRING',
            r'\bCHAR\b': 'STRING',
            r'\bNCHAR\b': 'STRING',
            r'\bTEXT\b': 'STRING',
            r'\bNTEXT\b': 'STRING',
            r'\bINT\b': 'INT64',
            r'\bBIGINT\b': 'INT64',
            r'\bSMALLINT\b': 'INT64',
            r'\bTINYINT\b': 'INT64',
            r'\bDECIMAL\b': 'NUMERIC',
            r'\bNUMERIC\b': 'NUMERIC',
            r'\bFLOAT\b': 'FLOAT64',
            r'\bREAL\b': 'FLOAT64',
            r'\bMONEY\b': 'NUMERIC',
            r'\bSMALLMONEY\b': 'NUMERIC',
            r'\bDATETIME\b': 'TIMESTAMP',
            r'\bDATETIME2\b': 'TIMESTAMP',
            r'\bSMALLDATETIME\b': 'TIMESTAMP',
            r'\bDATE\b': 'DATE',
            r'\bTIME\b': 'TIME',
            r'\bBIT\b': 'BOOL',
            r'\bUNIQUEIDENTIFIER\b': 'STRING',
        }
        
        for sql_type, bq_type in type_mappings.items():
            converted = re.sub(sql_type, bq_type, converted, flags=re.IGNORECASE)
        
        # 4. Convertir AS a BEGIN
        converted = re.sub(r'\bAS\s+BEGIN\b', 'BEGIN', converted, flags=re.IGNORECASE)
        
        # 5. Convertir funciones comunes
        function_conversions = {
            r'\bGETDATE\(\)': 'CURRENT_TIMESTAMP()',
            r'\bGETUTCDATE\(\)': 'CURRENT_TIMESTAMP()',
            r'\bISNULL\(': 'IFNULL(',
            r'\bLEN\(': 'LENGTH(',
            r'\bCHARINDEX\(': 'STRPOS(',
            r'\bNEWID\(\)': 'GENERATE_UUID()',
        }
        
        for sql_func, bq_func in function_conversions.items():
            converted = re.sub(sql_func, bq_func, converted, flags=re.IGNORECASE)
        
        # 6. Convertir TOP a LIMIT
        converted = re.sub(
            r'\bSELECT\s+TOP\s+(\d+)\b',
            r'SELECT',
            converted,
            flags=re.IGNORECASE
        )
        # Guardar nota de TOP para agregar LIMIT manualmente
        if re.search(r'\bTOP\s+\d+\b', sql_content, re.IGNORECASE):
            notes.append("⚠ Revisar conversión de TOP a LIMIT - puede requerir ajuste manual")
        
        # 7. Convertir variables de tabla a tablas temporales
        if re.search(r'DECLARE\s+@\w+\s+TABLE', converted, re.IGNORECASE):
            notes.append("⚠ Variables de tabla (@table) detectadas - convertir a TEMP TABLE")
        
        # 8. Detectar construcciones no soportadas
        unsupported_patterns = [
            (r'\bOUTPUT\b', "OUTPUT clause"),
            (r'\bBEGIN\s+TRANSACTION\b', "BEGIN TRANSACTION"),
            (r'\bCOMMIT\s+TRANSACTION\b', "COMMIT TRANSACTION"),
            (r'\bROLLBACK\s+TRANSACTION\b', "ROLLBACK TRANSACTION"),
            (r'\bWHILE\b', "WHILE loops"),
            (r'\bCURSOR\b', "CURSORS"),
            (r'@@ROWCOUNT', "@@ROWCOUNT"),
        ]
        
        for pattern, feature in unsupported_patterns:
            if re.search(pattern, converted, re.IGNORECASE):
                notes.append(f"⚠ {feature} detectado - requiere conversión manual")
        
        # 9. Aplicar mapeo de tablas
        for sql_table, bq_table in self.table_mappings.items():
            converted = re.sub(
                rf'\b{re.escape(sql_table)}\b',
                f'`{bq_table}`',
                converted,
                flags=re.IGNORECASE
            )
        
        # 10. Formatear SQL
        try:
            converted = sqlparse.format(
                converted,
                reindent=True,
                keyword_case='upper'
            )
        except:
            pass  # Si falla el formateo, continuar
        
        return converted, notes
    
    def convert_all_procedures(self, input_dir='sql_server', output_dir='bigquery'):
        """Convertir todos los stored procedures"""
        input_path = Path(input_dir)
        output_path = Path(output_dir)
        output_path.mkdir(exist_ok=True)
        
        conversion_report = []
        
        # Recorrer todos los archivos SQL
        for sql_file in input_path.rglob('*.sql'):
            print(f"\nConvirtiendo: {sql_file}")
            
            # Leer archivo original
            with open(sql_file, 'r', encoding='utf-8') as f:
                original_sql = f.read()
            
            # Extraer información del procedimiento
            schema_name = sql_file.parent.name
            proc_name = sql_file.stem
            
            # Convertir
            converted_sql, notes = self.convert_procedure(
                original_sql,
                proc_name,
                schema_name
            )
            
            # Crear estructura de directorios en output
            output_schema_dir = output_path / schema_name
            output_schema_dir.mkdir(exist_ok=True)
            
            # Guardar archivo convertido
            output_file = output_schema_dir / f"{proc_name}_bq.sql"
            with open(output_file, 'w', encoding='utf-8') as f:
                f.write(f"-- Converted from SQL Server to BigQuery\n")
                f.write(f"-- Original: {schema_name}.{proc_name}\n")
                f.write(f"-- Target: deasol-prj-sandbox.sandbox.{proc_name}\n")
                if notes:
                    f.write("\n-- ⚠ CONVERSION NOTES:\n")
                    for note in notes:
                        f.write(f"-- {note}\n")
                f.write("\n")
                f.write(converted_sql)
            
            print(f"  ✓ Guardado en: {output_file}")
            if notes:
                print("  Notas:")
                for note in notes:
                    print(f"    {note}")
            
            conversion_report.append({
                'original': str(sql_file),
                'converted': str(output_file),
                'notes': notes
            })
        
        # Guardar reporte de conversión
        report_file = output_path / 'conversion_report.txt'
        with open(report_file, 'w', encoding='utf-8') as f:
            f.write("REPORTE DE CONVERSIÓN SQL SERVER A BIGQUERY\n")
            f.write("=" * 70 + "\n\n")
            for item in conversion_report:
                f.write(f"Original: {item['original']}\n")
                f.write(f"Convertido: {item['converted']}\n")
                if item['notes']:
                    f.write("Notas:\n")
                    for note in item['notes']:
                        f.write(f"  - {note}\n")
                f.write("\n" + "-" * 70 + "\n\n")
        
        print(f"\n✓ Conversión completada. Reporte guardado en: {report_file}")
        return conversion_report

if __name__ == "__main__":
    converter = SQLToBigQueryConverter()
    converter.convert_all_procedures()

