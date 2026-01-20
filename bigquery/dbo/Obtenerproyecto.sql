-- Schema: dbo
-- Procedure: Obtenerproyecto
-- Created: 2025-01-15 17:27:03.350000
-- Modified: 2025-01-15 17:27:03.350000
-- Original Database: Ingetek_Das

CREATE PROCEDURE [dbo].[Obtenerproyecto]
    @claproyecto INT -- Declara el parámetro de entrada
AS
BEGIN
    -- Ejecutar el SELECT desde la vista con el filtro por parámetro y agrupación
    SELECT 
        claproyecto, 
        nomproyecto
    FROM 
        vtaCatProyectoVw
    WHERE 
        claproyecto = @claproyecto -- Usa el parámetro en el filtro
    GROUP BY  
        claproyecto, 
        nomproyecto; -- Asegúrate de incluir todas las columnas del SELECT en el GROUP BY
END;
