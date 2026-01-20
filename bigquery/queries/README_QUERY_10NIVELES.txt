================================================================================
QUERY CON 10 NIVELES DE REFACTURACIÓN - PRUEBA EXTREMA
================================================================================
Archivo: Ingetek_Refact_3NIVELES.sql
Fecha: 26 de Octubre, 2025
Estado: EN PRUEBA
================================================================================

DETECCIÓN:
----------
Este query detecta hasta 10 niveles de refacturación usando LEFT JOINs en cascada.

Cadena máxima:
Fact1 → Fact2 → Fact3 → Fact4 → Fact5 → Fact6 → Fact7 → Fact8 → Fact9 → Fact10 → Fact11

Total de JOINs: 20 (2 por nivel × 10 niveles)

================================================================================
ESCENARIOS POSIBLES:
-------------------

✅ ÉXITO (Termina en 5-10 minutos)
   → Excelente! Tienes detección completa
   → Crear respaldo inmediatamente
   → Usar para producción

⚠️ LENTO (Termina en 10-20 minutos)
   → Funciona pero es muy lento
   → Usar solo cuando sea necesario
   → Considerar reducir a 7-8 niveles

❌ FALLA (Excede recursos)
   → BigQuery no puede procesarlo
   → Volver a respaldo de 6 niveles
   → 6 niveles es el máximo viable

================================================================================
RECOMENDACIÓN:
--------------

Si el query:
- Termina en < 10 min: ✓ Usar este
- Termina en 10-20 min: Reducir a 7-8 niveles
- Excede recursos: Volver a 6 niveles (respaldo anterior)

================================================================================
RESPALDO DISPONIBLE:
--------------------

Si falla, restaurar desde:
RESPALDOS/Respaldo_6Niveles_20251027_1038/

Ese tiene 6 niveles PROBADOS Y FUNCIONALES ✓

================================================================================

