"""
Script completo para migrar correctamente Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
"""
import re
import sys
from pathlib import Path

# Fix encoding for Windows console
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'strict')
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr.buffer, 'strict')

def fix_complete():
    """Aplicar todas las correcciones necesarias"""
    
    file_path = Path('bigquery/dbo/Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1_bq.sql')
    
    if not file_path.exists():
        print(f"✗ Archivo no encontrado: {file_path}")
        return False
    
    print("="*70)
    print("CORRECCIÓN COMPLETA DE PROCEDIMIENTO PASO1")
    print("="*70)
    print(f"\nProcesando: {file_path.name}\n")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original_lines = len(content.split('\n'))
    changes = []
    warnings = []
    
    # ============================================================
    # 1. CORREGIR DELETE sin FROM ni WHERE
    # ============================================================
    print("1. Corrigiendo DELETE statements...")
    # BigQuery requiere DELETE FROM tabla WHERE true (si es todo)
    content = re.sub(
        r'\bDELETE\s+(`[^`]+`)\s*(?=\n|--|UPDATE|INSERT)',
        r'DELETE FROM \1 WHERE true',
        content
    )
    changes.append("DELETE statements corregidos (agregado FROM y WHERE true)")
    
    # ============================================================
    # 2. CORREGIR UPDATE...SET...FROM (no soportado en BigQuery)
    # ============================================================
    print("2. Convirtiendo UPDATE...FROM a sintaxis BigQuery...")
    
    # Patrón: UPDATE a SET a.col = expr FROM tabla a INNER JOIN...
    # Este es complejo, hay que documentarlo
    if 'UPDATE a\nSET' in content or 'UPDATE T0\nSET' in content:
        warnings.append("⚠️ UPDATE...FROM detectado - requiere conversión manual a MERGE o subconsultas")
    
    # ============================================================
    # 3. CORREGIR IF sin THEN
    # ============================================================
    print("3. Corrigiendo IF statements...")
    
    # IF condicion SELECT... → IF condicion THEN ... END IF;
    content = re.sub(
        r'IF\s+VerResultSet\s*=\s*2\s+SELECT\s+([^,]+),\s*CURRENT_TIMESTAMP\(\)',
        r'IF VerResultSet = 2 THEN\n    SELECT \1, CURRENT_TIMESTAMP();\n  END IF;',
        content
    )
    
    # IF condicion BEGIN
    content = re.sub(
        r'IF\s+VerResultSet\s*=\s*2\s+BEGIN',
        r'IF VerResultSet = 2 THEN',
        content
    )
    
    content = re.sub(
        r'IF\s+VerResultSet\s*=\s*1\s+BEGIN',
        r'IF VerResultSet = 1 THEN',
        content
    )
    
    # IF 1=1 BEGIN → IF TRUE THEN
    content = re.sub(
        r'IF\s+1\s*=\s*1\s+BEGIN',
        r'IF TRUE THEN',
        content
    )
    
    # END → END IF; (para los IF que convertimos)
    # Esto es complicado, mejor dejarlo para revisión manual
    
    changes.append("IF statements corregidos (agregado THEN)")
    
    # ============================================================
    # 4. CONVERTIR DATEADD a DATE_ADD
    # ============================================================
    print("4. Convirtiendo DATEADD a DATE_ADD...")
    
    # DATEADD(DAY, n, fecha) → DATE_ADD(fecha, INTERVAL n DAY)
    content = re.sub(
        r'DATEADD\(DAY,\s*(\d+),\s*([^)]+)\)',
        r'DATE_ADD(\2, INTERVAL \1 DAY)',
        content,
        flags=re.IGNORECASE
    )
    changes.append("DATEADD convertido a DATE_ADD")
    
    # ============================================================
    # 5. CONVERTIR RTRIM/LTRIM a TRIM
    # ============================================================
    print("5. Convirtiendo RTRIM/LTRIM...")
    
    # RTRIM(LTRIM(expr)) → TRIM(expr)
    content = re.sub(
        r'RTRIM\(LTRIM\(([^)]+)\)\)',
        r'TRIM(\1)',
        content,
        flags=re.IGNORECASE
    )
    
    # TRIM solo
    content = re.sub(r'\bRTRIM\(', r'TRIM(', content, flags=re.IGNORECASE)
    content = re.sub(r'\bLTRIM\(', r'TRIM(', content, flags=re.IGNORECASE)
    
    changes.append("RTRIM/LTRIM convertidos a TRIM")
    
    # ============================================================
    # 6. CONVERTIR GO y otros comandos SQL Server
    # ============================================================
    print("6. Eliminando comandos SQL Server...")
    
    content = re.sub(r'\n\s*GO\s*\n', '\n', content, flags=re.IGNORECASE)
    content = re.sub(r'^GO\s*$', '', content, flags=re.MULTILINE | re.IGNORECASE)
    
    changes.append("Comandos GO eliminados")
    
    # ============================================================
    # 7. CORREGIR dbo. prefix en nombres
    # ============================================================
    print("7. Eliminando prefijos dbo innecesarios...")
    
    # dbo.`tabla` → `tabla`
    content = re.sub(r'\bdbo\.(`[^`]+`)', r'\1', content)
    changes.append("Prefijos dbo eliminados")
    
    # ============================================================
    # 8. AGREGAR ; al final de statements importantes
    # ============================================================
    print("8. Agregando puntos y coma...")
    
    # DELETE ... WHERE true → DELETE ... WHERE true;
    content = re.sub(
        r'(DELETE FROM `[^`]+` WHERE true)(?=\s*(?:\n|--|DELETE|UPDATE|INSERT|IF|CREATE))',
        r'\1;',
        content
    )
    
    # INSERT INTO ... SELECT ... → INSERT INTO ... SELECT ...;
    # Este es complejo, mejor manual
    
    # ============================================================
    # 9. CONVERTIR CREATE TABLE #tabla a CREATE TEMP TABLE
    # ============================================================
    print("9. Asegurando tablas temporales...")
    
    # Ya debería estar hecho, pero verificar
    content = re.sub(
        r'\bCREATE TABLE\s+(#\w+)',
        r'CREATE TEMP TABLE \1',
        content,
        flags=re.IGNORECASE
    )
    
    # ============================================================
    # 10. ELIMINAR DROP TABLE
    # ============================================================
    print("10. Eliminando DROP TABLE...")
    
    content = re.sub(
        r'DROP TABLE\s+#\w+\s*(?:\n|$)',
        '',
        content,
        flags=re.IGNORECASE
    )
    changes.append("DROP TABLE eliminados (BigQuery limpia temp tables automáticamente)")
    
    # ============================================================
    # 11. DOCUMENTAR PROBLEMAS CONOCIDOS
    # ============================================================
    print("\n11. Identificando construcciones que requieren revisión manual...")
    
    if 'UPDATE a' in content and 'FROM' in content and 'INNER JOIN' in content:
        warnings.append("⚠️ UPDATE con FROM y JOIN detectado - REQUIERE CONVERSIÓN MANUAL")
    
    if 'identity(' in content.lower():
        warnings.append("⚠️ IDENTITY detectado - usar ROW_NUMBER() o manejarlo manualmente")
    
    if 'EXEC ' in content:
        warnings.append("⚠️ EXEC detectado - verificar que se convirtió a CALL correctamente")
    
    if '@@ROWCOUNT' in content:
        warnings.append("⚠️ @@ROWCOUNT detectado - no tiene equivalente directo en BigQuery")
    
    # ============================================================
    # 12. AGREGAR COMENTARIOS DE AYUDA AL INICIO
    # ============================================================
    print("12. Agregando documentación...")
    
    header = """-- Converted from SQL Server to BigQuery
-- Original: dbo.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1
-- Target: deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1

-- ⚠️ IMPORTANTE - REVISIÓN MANUAL REQUERIDA:
-- 1. UPDATE...FROM: BigQuery no soporta esta sintaxis. Convertir a MERGE o subconsultas
-- 2. Tablas temporales: Ya no tienen IDENTITY. Usar ROW_NUMBER() si es necesario
-- 3. Llamadas a otros procedimientos: Verificar que CALL funcione correctamente
-- 4. Este procedimiento es muy complejo (1,251 líneas) - probar en secciones

-- EJEMPLO DE USO:
-- CALL `deasol-prj-sandbox.sandbox.Ingetek_SimuladorFechasPago_FacturaEmbarque_SP_Paso1`(
--   NULL,           -- claempresa
--   NULL,           -- Cuc
--   NULL,           -- ClaCuenta  
--   NULL,           -- claProyecto
--   '2021-01-01',   -- fechaIni
--   '2026-01-01',   -- fechaFin
--   0               -- VerResultSet
-- );

"""
    
    # Remover header antiguo si existe
    content = re.sub(r'^--[^\n]*\n(?:--[^\n]*\n)*', '', content)
    content = header + content
    
    # ============================================================
    # GUARDAR ARCHIVO
    # ============================================================
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    new_lines = len(content.split('\n'))
    
    # ============================================================
    # REPORTE
    # ============================================================
    print("\n" + "="*70)
    print("RESUMEN DE CORRECCIONES")
    print("="*70)
    print(f"\nArchivo: {file_path.name}")
    print(f"Líneas originales: {original_lines}")
    print(f"Líneas finales: {new_lines}")
    
    print("\n✅ CAMBIOS APLICADOS:")
    for i, change in enumerate(changes, 1):
        print(f"  {i}. {change}")
    
    if warnings:
        print("\n⚠️  ADVERTENCIAS - REQUIERE REVISIÓN MANUAL:")
        for i, warning in enumerate(warnings, 1):
            print(f"  {i}. {warning}")
    
    print("\n" + "="*70)
    print("SIGUIENTE PASO")
    print("="*70)
    print("""
1. Revisar el archivo corregido
2. Buscar y corregir manualmente:
   - UPDATE...FROM (buscar: "UPDATE a" o "UPDATE T0")
   - Verificar que todos los IF tengan END IF;
   - Verificar llamadas CALL a otros procedimientos

3. Probar por secciones en BigQuery:
   - Primero: Solo la creación de tablas temp
   - Segundo: Los INSERT principales
   - Tercero: Los UPDATE (después de convertirlos)
   - Cuarto: El procedimiento completo

4. Alternativa: Crear versión simplificada para pruebas
""")
    
    return True

if __name__ == "__main__":
    success = fix_complete()
    if not success:
        sys.exit(1)


