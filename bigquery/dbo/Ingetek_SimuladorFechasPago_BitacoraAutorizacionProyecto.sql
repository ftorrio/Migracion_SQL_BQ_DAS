-- Schema: dbo
-- Procedure: Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto
-- Created: 2025-09-24 10:55:22.123000
-- Modified: 2025-09-24 10:55:22.123000
-- Original Database: Ingetek_Das

CREATE PROC dbo.Ingetek_SimuladorFechasPago_BitacoraAutorizacionProyecto
	@claProyecto INT
AS
   CREATE TABLE #Bitacora(
        Id                  INT IDENTITY(1,1),
        ClaProyecto         INT,
		NomProyecto			VARCHAR(500),
        ClaEstatus          INT,
        ComentariosRevision VARCHAR(600),
        ComentariosRechazo  VARCHAR(600),
        ComentariosAutorizacion	VARCHAR(600),		-- 20190109
        ClaUsuarioMod       INT,
        NombrePcMod         VARCHAR(80),
        FechaUltimaMod      DATETIME,
        Evento              VARCHAR(80)
    )

    CREATE TABLE #TransicionEstatus(
        ClaEstatusAnterior  INT,
        ClaEstatusActual    INT,
        Transicion          INT,
        Nombre              VARCHAR(80)
    )

    INSERT INTO #TransicionEstatus(ClaEstatusAnterior, ClaEstatusActual, Transicion, Nombre)
    SELECT 0, 9, -1, 'Alta de Proyecto'	UNION
    SELECT 9, 1, 0, 'Aprobó Cotización'	UNION
    SELECT 9, 2, 1, 'Solicitó Autorización'	UNION
    SELECT 1, 2, 2, 'Solicitó Autorización' UNION
    SELECT 2, 1, 3, 'Rechazó Ventas' UNION
    SELECT 2, 5, 4, 'Rechazó Ventas' UNION
    SELECT 5, 2, 5, 'Solicitó Autorización' UNION
    SELECT 2, 3, 6, 'Autorizó' UNION
    SELECT 2, 7, 7, 'Autorizó Ventas' UNION
    SELECT 7, 8, 8, 'Solicitó Autorización' UNION
    SELECT 8, 1, 9, 'Rechazó Riesgos' UNION
    SELECT 8, 5, 10, 'Rechazó Riesgos' UNION
    SELECT 8, 3, 11, 'Autorizó Riesgos' UNION
    SELECT 3, 5, 12, 'Revisión' UNION
    SELECT 7, 5, 12, 'Revisión' UNION
    SELECT 3, 4, 13, 'Cierre' UNION
    SELECT 1, 6, 14, 'Marcó como NO Ganado' UNION
    SELECT 9, 10, 15, 'Cancelado' UNION
	SELECT 3, 11, 16, 'Suspensión' UNION
	SELECT 11, 3, 17, 'Reactivación'


--/ 20220726

    -- INSERTA DATOS DE LA BITACORA
	-- drop table #Bitacora
    INSERT INTO #Bitacora(ClaProyecto, NomProyecto, ClaEstatus, ComentariosRevision, ComentariosRechazo, ComentariosAutorizacion, ClaUsuarioMod, NombrePcMod, FechaUltimaMod)
    SELECT a.ClaProyecto, b.NomProyecto, a.ClaEstatus, a.ComentariosRevision, a.ComentariosRechazo, a.ComentariosAutorizacion, a.ClaUsuarioMod, a.NombrePcMod, a.fuc
    FROM VTASch.VtaTraControlProyectoBita a WITH(NOLOCK)
	INNER JOIN VtaSch.vtaCatProyectoVw b WITH(NOLOCK)
	ON b.ClaProyecto = a.ClaProyecto
	where b.claProyecto = @claProyecto
    ORDER BY fuc


    DECLARE
        @nId                    INT,
        @nIdAnterior            INT,
        @nClaEstatusActual      INT,
        @nClaEstatusAnterior    INT,
        @nCont                  INT

    SELECT @nId = MIN(id) FROM #Bitacora

    WHILE ISNULL(@nId, 0) > 0
    BEGIN

        SELECT @nClaEstatusActual = ClaEstatus FROM #Bitacora WHERE id = @nId
        SELECT @nClaEstatusAnterior = ClaEstatus FROM #Bitacora WHERE id = @nIdAnterior

        UPDATE B                -- LOS EVENTOS DE REVISION Y CIERRE PUEDEN SER MANUALES O EN AUTOMATICO POR EL SISTEMA
        SET Evento = E.Nombre   + CASE WHEN E.Transicion IN(12,13) THEN CASE WHEN B.ClaUsuarioMod IN (0,1) THEN ' Automático' ELSE ' Manual' END ELSE '' END
        FROM #Bitacora B
        INNER JOIN #TransicionEstatus E  ON  E.ClaEstatusActual = @nClaEstatusActual AND E.ClaEstatusAnterior    = ISNULL(@nClaEstatusAnterior, 0)
        WHERE B.Id = @nId

        SELECT @nCont = 1

        WHILE @nCont > 0
        BEGIN
            IF @nClaEstatusActual = ISNULL((SELECT ClaEstatus FROM #Bitacora WHERE id = @nId + @nCont), 0)
            BEGIN
                DELETE FROM #Bitacora WHERE id = @nId + @nCont
				SELECT @nCont = @nCont + 1
            END
            ELSE
            BEGIN
                SELECT  @nIdAnterior    = @nId,--@nId + @nCont - 1,
                        @nCont          = 0
            END
        END

        SELECT @nId = MIN(id) FROM #Bitacora WHERE id > @nId
    END

    SELECT  b.ClaProyecto, b.nomProyecto, ISNULL(B.Evento, 'EXTRAORDINARIO') AS Evento, B.FechaUltimaMod,
            CASE WHEN B.ClaUsuarioMod IN (0,1)  THEN 'SISTEMA' ELSE ISNULL(USR.NombreUsuario,'')+' '+ISNULL(ApellidoPaterno,'')+' '+ISNULL(ApellidoMaterno,'') END AS Usuario,
            B.NombrePcMod,
            COALESCE(B.ComentariosRechazo, B.ComentariosRevision, ComentariosAutorizacion) AS Comentarios,		-- 20190109
            EST.NomEstatusProyecto AS Estatus
    FROM #Bitacora B
    LEFT JOIN dbo.TiTraUsuario    USR (NOLOCK)
        ON USR.idUsuario = B.ClaUsuarioMod
    INNER JOIN VtaSch.VtaCatEstatusProyecto   EST (NOLOCK)
        ON EST.ClaEstatusProyecto = B.ClaEstatus
    ORDER BY b.ClaProyecto, B.FechaUltimaMod DESC

    DROP TABLE #Bitacora, #TransicionEstatus

	

	
	