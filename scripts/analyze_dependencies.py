"""
Script para analizar dependencias entre stored procedures y tablas
"""
import re
import sys
from pathlib import Path
import json

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

class DependencyAnalyzer:
    """Analizador de dependencias"""
    
    def __init__(self, sql_dir='sql_server'):
        self.sql_dir = Path(sql_dir)
        self.dependencies = {}
        
    def extract_tables_from_sql(self, sql_content):
        """Extraer nombres de tablas referenciadas"""
        tables = set()
        
        # Patrones para detectar tablas en diferentes contextos
        patterns = [
            r'FROM\s+(\[?\w+\]?\.\[?\w+\]?|\[?\w+\]?)',
            r'JOIN\s+(\[?\w+\]?\.\[?\w+\]?|\[?\w+\]?)',
            r'INTO\s+(\[?\w+\]?\.\[?\w+\]?|\[?\w+\]?)',
            r'UPDATE\s+(\[?\w+\]?\.\[?\w+\]?|\[?\w+\]?)',
        ]
        
        for pattern in patterns:
            matches = re.finditer(pattern, sql_content, re.IGNORECASE)
            for match in matches:
                table_name = match.group(1)
                # Limpiar corchetes
                table_name = table_name.replace('[', '').replace(']', '')
                # Filtrar palabras reservadas y variables
                if not table_name.startswith('@') and table_name.upper() not in ['DELETED', 'INSERTED']:
                    tables.add(table_name)
        
        return list(tables)
    
    def extract_procedures_called(self, sql_content):
        """Extraer stored procedures llamados"""
        procedures = set()
        
        # Patrón para EXEC procedureName
        pattern = r'EXEC(?:UTE)?\s+(\[?\w+\]?\.\[?\w+\]?|\[?\w+\]?)'
        matches = re.finditer(pattern, sql_content, re.IGNORECASE)
        
        for match in matches:
            proc_name = match.group(1)
            # Limpiar corchetes
            proc_name = proc_name.replace('[', '').replace(']', '')
            procedures.add(proc_name)
        
        return list(procedures)
    
    def analyze_procedure(self, sql_file):
        """Analizar un stored procedure"""
        with open(sql_file, 'r', encoding='utf-8') as f:
            content = f.read()
        
        schema = sql_file.parent.name
        proc_name = sql_file.stem
        full_name = f"{schema}.{proc_name}"
        
        # Extraer información
        info = {
            'file': str(sql_file),
            'schema': schema,
            'name': proc_name,
            'full_name': full_name,
            'tables_used': self.extract_tables_from_sql(content),
            'procedures_called': self.extract_procedures_called(content),
            'has_output_parameters': 'OUTPUT' in content.upper(),
            'has_temp_tables': '#' in content,
            'has_transactions': 'BEGIN TRANSACTION' in content.upper(),
            'has_cursor': 'CURSOR' in content.upper(),
            'has_while': 'WHILE' in content.upper(),
            'lines': len(content.split('\n'))
        }
        
        return info
    
    def analyze_all(self):
        """Analizar todos los stored procedures"""
        all_procedures = []
        
        for sql_file in self.sql_dir.rglob('*.sql'):
            print(f"Analizando: {sql_file.name}")
            info = self.analyze_procedure(sql_file)
            all_procedures.append(info)
            self.dependencies[info['full_name']] = info
        
        return all_procedures
    
    def generate_report(self, output_file='docs/dependencies_report.md'):
        """Generar reporte de dependencias"""
        output_path = Path(output_file)
        output_path.parent.mkdir(exist_ok=True, parents=True)
        
        procedures = self.analyze_all()
        
        with open(output_path, 'w', encoding='utf-8') as f:
            f.write("# Reporte de Análisis de Dependencias\n\n")
            
            # Resumen general
            f.write("## Resumen General\n\n")
            f.write(f"- **Total de Stored Procedures:** {len(procedures)}\n")
            f.write(f"- **Procedures con OUTPUT:** {sum(1 for p in procedures if p['has_output_parameters'])}\n")
            f.write(f"- **Procedures con tablas temporales:** {sum(1 for p in procedures if p['has_temp_tables'])}\n")
            f.write(f"- **Procedures con transacciones:** {sum(1 for p in procedures if p['has_transactions'])}\n")
            f.write(f"- **Procedures con cursores:** {sum(1 for p in procedures if p['has_cursor'])}\n")
            f.write(f"- **Procedures con WHILE loops:** {sum(1 for p in procedures if p['has_while'])}\n\n")
            
            # Tablas únicas utilizadas
            all_tables = set()
            for proc in procedures:
                all_tables.update(proc['tables_used'])
            
            f.write("## Tablas Identificadas\n\n")
            f.write(f"Total de tablas únicas: {len(all_tables)}\n\n")
            for table in sorted(all_tables):
                f.write(f"- `{table}`\n")
            f.write("\n")
            
            # Detalle por procedimiento
            f.write("## Detalle por Stored Procedure\n\n")
            for proc in sorted(procedures, key=lambda x: x['full_name']):
                f.write(f"### {proc['full_name']}\n\n")
                f.write(f"- **Archivo:** `{proc['file']}`\n")
                f.write(f"- **Líneas de código:** {proc['lines']}\n")
                
                if proc['tables_used']:
                    f.write(f"- **Tablas utilizadas:**\n")
                    for table in proc['tables_used']:
                        f.write(f"  - `{table}`\n")
                
                if proc['procedures_called']:
                    f.write(f"- **Procedures llamados:**\n")
                    for called_proc in proc['procedures_called']:
                        f.write(f"  - `{called_proc}`\n")
                
                # Características especiales
                features = []
                if proc['has_output_parameters']:
                    features.append("⚠ OUTPUT parameters")
                if proc['has_temp_tables']:
                    features.append("⚠ Tablas temporales")
                if proc['has_transactions']:
                    features.append("⚠ Transacciones")
                if proc['has_cursor']:
                    features.append("⚠ Cursores")
                if proc['has_while']:
                    features.append("⚠ WHILE loops")
                
                if features:
                    f.write(f"- **Características especiales:**\n")
                    for feature in features:
                        f.write(f"  - {feature}\n")
                
                f.write("\n")
            
            # Grafo de dependencias
            f.write("## Dependencias entre Procedures\n\n")
            f.write("```mermaid\n")
            f.write("graph TD\n")
            for proc in procedures:
                safe_name = proc['full_name'].replace('.', '_')
                for called in proc['procedures_called']:
                    safe_called = called.replace('.', '_')
                    f.write(f"  {safe_name}[{proc['full_name']}] --> {safe_called}[{called}]\n")
            f.write("```\n\n")
        
        print(f"\n✓ Reporte generado: {output_path}")
        
        # También guardar JSON para procesamiento automático
        json_file = output_path.parent / 'dependencies.json'
        with open(json_file, 'w', encoding='utf-8') as f:
            json.dump(procedures, f, indent=2)
        
        print(f"✓ JSON generado: {json_file}")
        
        return procedures

if __name__ == "__main__":
    analyzer = DependencyAnalyzer()
    analyzer.generate_report()

