SELECT
       p.id_profesional AS ID_PROFESIONAL,
       p.appaterno || ' ' || p.apmaterno || ' ' || p.nombre AS NOMBRE_COMPLETO,

       -- Nº ASESORÍAS BANCA
       (SELECT COUNT(*)
        FROM asesoria a
        JOIN empresa e ON a.cod_empresa = e.cod_empresa
        WHERE a.id_profesional = p.id_profesional
          AND e.cod_sector = 3) AS CANT_BANCA,

       -- MONTO BANCA
       (SELECT TO_CHAR(SUM(a.honorario), '999G999G999')
        FROM asesoria a
        JOIN empresa e ON a.cod_empresa = e.cod_empresa
        WHERE a.id_profesional = p.id_profesional
          AND e.cod_sector = 3) AS MONTO_BANCA,

       -- Nº ASESORÍAS RETAIL
       (SELECT COUNT(*)
        FROM asesoria a
        JOIN empresa e ON a.cod_empresa = e.cod_empresa
        WHERE a.id_profesional = p.id_profesional
          AND e.cod_sector = 4) AS CANT_RETAIL,

       -- MONTO RETAIL
       (SELECT TO_CHAR(SUM(a.honorario), '999G999G999')
        FROM asesoria a
        JOIN empresa e ON a.cod_empresa = e.cod_empresa
        WHERE a.id_profesional = p.id_profesional
          AND e.cod_sector = 4) AS MONTO_RETAIL,

       -- TOTAL ASESORIAS
       ((SELECT COUNT(*)
         FROM asesoria a
         JOIN empresa e ON a.cod_empresa = e.cod_empresa
         WHERE a.id_profesional = p.id_profesional
           AND e.cod_sector = 3)
        +
        (SELECT COUNT(*)
         FROM asesoria a
         JOIN empresa e ON a.cod_empresa = e.cod_empresa
         WHERE a.id_profesional = p.id_profesional
           AND e.cod_sector = 4)) AS TOTAL_ASESORIAS,

       -- TOTAL HONORARIOS
       TO_CHAR(
           NVL((SELECT SUM(a.honorario)
                FROM asesoria a
                JOIN empresa e ON a.cod_empresa = e.cod_empresa
                WHERE a.id_profesional = p.id_profesional
                  AND e.cod_sector IN (3,4)), 0),
           '999G999G999'
       ) AS TOTAL_HONORARIOS

FROM profesional p

WHERE p.id_profesional IN (
        -- PROFESIONALES CON BANCA
        SELECT a.id_profesional
        FROM asesoria a
        JOIN empresa e ON a.cod_empresa = e.cod_empresa
        WHERE e.cod_sector = 3
        
        INTERSECT
        
        -- PROFESIONALES CON RETAIL
        SELECT a.id_profesional
        FROM asesoria a
        JOIN empresa e ON a.cod_empresa = e.cod_empresa
        WHERE e.cod_sector = 4
)
ORDER BY p.id_profesional;

-------
-------
--Caso 2 resumen de honorarios
CREATE TABLE REPORTE_MES (
    ID_PROFESIONAL     NUMBER,
    NOMBRE_COMPLETO    VARCHAR2(200),
    PROFESION          VARCHAR2(100),
    COMUNA             VARCHAR2(100),
    CANT_ASESORIAS     NUMBER,
    TOTAL_HONORARIOS   NUMBER,
    PROMEDIO_HONORARIOS NUMBER,
    MIN_HONORARIO      NUMBER,
    MAX_HONORARIO      NUMBER
);

COMMIT;


INSERT INTO REPORTE_MES
SELECT
    p.id_profesional,

    -- Nombre completo real según tus columnas
    p.APPATERNO || ' ' || p.APMATERNO || ' ' || p.NOMBRE AS nombre_completo,

    pr.NOMBRE_PROFESION AS profesion,
    c.NOM_COMUNA AS comuna,

    -- Cantidad de asesorías de abril del año pasado
    COUNT(*) AS cant_asesorias,

    -- Total honorarios redondeado
    ROUND(SUM(a.honorario)) AS total_honorarios,

    -- Promedio honorarios redondeado
    ROUND(AVG(a.honorario)) AS promedio_honorarios,

    -- Mínimo honorario
    ROUND(MIN(a.honorario)) AS minimo,

    -- Máximo honorario
    ROUND(MAX(a.honorario)) AS maximo

FROM profesional p
JOIN asesoria a ON p.id_profesional = a.id_profesional
JOIN profesion pr ON p.cod_profesion = pr.cod_profesion
JOIN comuna c ON p.cod_comuna = c.cod_comuna

-- asesorías finalizadas en abril del año pasado
WHERE EXTRACT(MONTH FROM a.fin_asesoria) = 4
  AND EXTRACT(YEAR  FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1

GROUP BY
    p.id_profesional,
    p.APPATERNO,
    p.APMATERNO,
    p.NOMBRE,
    pr.NOMBRE_PROFESION,
    c.NOM_COMUNA

ORDER BY p.id_profesional;

COMMIT;


SELECT * FROM REPORTE_MES ORDER BY ID_PROFESIONAL;

-----
-----
--caso 3

SELECT
    p.id_profesional,
    SUM(a.honorario) AS honorarios_marzo,
    p.numrun_prof,
    p.sueldo AS sueldo_actual
FROM profesional p
LEFT JOIN asesoria a
       ON p.id_profesional = a.id_profesional
       AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
       AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
GROUP BY
    p.id_profesional,
    p.numrun_prof,
    p.sueldo
ORDER BY p.id_profesional;



UPDATE profesional p
SET p.sueldo =
    p.sueldo *
    (CASE
        WHEN (
            SELECT NVL(SUM(a.honorario),0)
            FROM asesoria a
            WHERE a.id_profesional = p.id_profesional
            AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
            AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
        ) < 1000000
        THEN 1.10
        ELSE 1.15
    END);



COMMIT;


SELECT
    p.id_profesional,
    SUM(a.honorario) AS honorarios_marzo,
    p.numrun_prof,
    p.sueldo AS sueldo_actualizado
FROM profesional p
LEFT JOIN asesoria a
       ON p.id_profesional = a.id_profesional
       AND EXTRACT(MONTH FROM a.fin_asesoria) = 3
       AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) - 1
GROUP BY
    p.id_profesional,
    p.numrun_prof,
    p.sueldo
ORDER BY p.id_profesional;












