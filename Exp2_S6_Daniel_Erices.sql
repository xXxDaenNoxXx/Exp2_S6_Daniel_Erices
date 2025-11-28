--CASO 1 
--TABLA PROFESIONAL p
--TABLA ASESORIA a 
--TABLA SECTOR s
--TABLA EMPRESA e
SELECT
--Este SELECT unifica la subconsulta que se encuentra en el FROM
     "ID",
     "PROFESIONAL",
    SUM(CASE WHEN tipo_sector = 'BANCA' THEN cantidad_asesorias END) AS "NRO_ASESORIA_BANCA", --esta linea identifica y cuenta todas las asesorias de banca 
    TO_CHAR(SUM(CASE WHEN tipo_sector = 'BANCA' THEN total_honorarios END),'$99G999G999') AS "MONTO_TOTAL_BANCA", --Esta linea suma los valores totales de la banca 
    SUM(CASE WHEN tipo_sector = 'RETAIL' THEN cantidad_asesorias END) AS "NRO_ASESORIA_RETAIL",--esta linea identifica y cuenta todas las asesorias de retail 
    TO_CHAR(SUM(CASE WHEN tipo_sector = 'RETAIL' THEN total_honorarios END),'$99G999G999') AS "MONTO_TOTAL_RETAIL",--Esta linea suma los valores totales de la retail
    SUM(cantidad_asesorias) AS "TOTAL ASESORIAS", --esta linea cuenta el total de asesorias por profesional
    TO_CHAR(SUM(total_honorarios), '$99G999G999') AS "TOTAL HONORARIOS" --esta linea suma el valor de cada una de las asesorias por profesional
FROM( --Esta subconsulta integra un UNIO ALL, de esta manera podemos obtener diferentes resultados de la misma columna como es banca y retail, cada consulta corresponde a una de las dos, 
--deben tener las mismas consultas para posteriormente poder consolidar en la consulta de arriba.
    SELECT --Primera consutal busca sumar e identificar las asesorias de banca
        p.id_profesional AS "ID",
        INITCAP(p.appaterno || ' ' || p.apmaterno || ' ' || p.nombre) AS "PROFESIONAL",
        COUNT(*) AS cantidad_asesorias, --cuenta todas las asesorias sin discriminar si es banca o retail
        SUM(a.honorario) AS total_honorarios, --suma el total de los honorarios
        'BANCA' AS tipo_sector  --se le da un nombre a la variable banca, se deja sin comillas para saber que nos es una columna
    FROM PROFESIONAL p
        INNER JOIN ASESORIA a ON p.id_profesional = a.id_profesional  --los inner join se deben repetir por cada consulta, tanto en la primera como en la segunda 
        INNER JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
        INNER JOIN SECTOR s ON e.cod_sector = s.cod_sector
    WHERE s.cod_sector = 3 --este es el filtro para la suma, donde 3 corresponde a la banca 
    GROUP BY p.id_profesional, p.nombre, p.appaterno, p.apmaterno --agrupa las variables que no suma o se cuentan

    UNION ALL   --esta linea une las dos consulta  
    
    SELECT
    -- esta consulta trabaja con los datos de retail para sumarlos y contarlos
        p.id_profesional AS "ID",
        INITCAP(p.appaterno || ' ' || p.apmaterno || ' ' || p.nombre) AS "PROFESIONAL",
        COUNT(*) AS cantidad_asesorias, --cuenta todas las asesorias sin discriminar si es banca o retail
        SUM(a.honorario) AS total_honorarios, --suma el total de los honorarios
        'RETAIL' AS tipo_sector --se le da un nombre a la variable retail, se deja sin comillas para saber que nos es una columna
    FROM PROFESIONAL p
        INNER JOIN ASESORIA a ON p.id_profesional = a.id_profesional
        INNER JOIN EMPRESA e ON a.cod_empresa = e.cod_empresa
        INNER JOIN SECTOR s ON e.cod_sector = s.cod_sector
    WHERE s.cod_sector = 4 --este es el filtro para la suma, donde 4 corresponde a la retail 
    GROUP BY p.id_profesional, p.nombre, p.appaterno, p.apmaterno
    )
GROUP BY "ID", "PROFESIONAL" --agrupa los datos externos de el primer select
ORDER BY "ID" ASC; -- ordena de manera ascendente los id de los profesionales



--CASO 2
--TABLA PROFESIONAL p
--TABLA PROFESION pf 
--TABLA ASESORIA a 
DROP TABLE REPORTE_MES; --se lanza el drop de la tabla para limpiar la informacion 
CREATE TABLE REPORTE_MES AS --se crea el reporte
    SELECT
        p.id_profesional AS "ID_PROF",--SE OBTIENE EL ID DEL PROFESIONAL 
        INITCAP(p.appaterno || ' ' || p.apmaterno || ' ' || p.nombre) AS "NOMBRE_COMPLETO",--se concatena la informacion del profesional
        INITCAP(pf.nombre_profesion) AS "NOMBRE_PROFESION",
        INITCAP(c.nom_comuna) AS "NOMBRE_COMUNA",
        COUNT(*) AS "NRO_ASESORIA",--se cuenta el numero de asesoria 
        ROUND(SUM(a.honorario)) AS "MONTO_TOTAL_HONORARIOS", --se suma y se redondea los honorarios
        ROUND(AVG(a.honorario)) AS "PROMEDIO_HONORARIOS",--se obtiene el promedio de los honorarios
        ROUND(MIN(a.honorario)) AS "HONORARIO_MINIMO",--se saca el valor minimo de los honorarios 
        ROUND(MAX(a.honorario)) AS "HONORARIO_MAXIMO"--se obtiene el valor maximo de los honorarios        
    FROM PROFESIONAL p
        INNER JOIN PROFESION pf ON p.cod_profesion = pf.cod_profesion--se une la tabla de profesion con profesional
        INNER JOIN COMUNA c ON p.cod_comuna = c.cod_comuna --se une la tabla comuna y profesional
        INNER JOIN ASESORIA a ON p.id_profesional = a.id_profesional--se une la tabla asesoria con profesional
    WHERE
        EXTRACT(MONTH FROM a.fin_asesoria) = 4--solo se extrae el mes correspondiente al valor 4 = abril
        AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT(YEAR FROM SYSDATE) -1--se extrae el año, en la primer EXTRACT se obtiene el año en el cual finalizó la asesoria, y en
        --el segundo EXTRACT se saca el año del sistema y se le resta 1, para que de el año pasado, de esta menera esta consulta WHERE le dice a ORACLE que solo cuente las asesorias 
        --correspondientes a abril del año pasado 
    GROUP BY p.id_profesional, p.appaterno, p.apmaterno, p.nombre,--agrupa las variables que no se sumaron ni se contaron
            pf.nombre_profesion, c.nom_comuna;

--Este SELECT muestra el reporte_mes y ademas lo ordena por id_prof de manera ascendente
SELECT * 
FROM REPORTE_MES
ORDER BY "ID_PROF" ASC;



--CASO 3
--TABLA ASESORIA a

DROP TABLE RESUMEN_COMPRA_AVANCE_PUNTOS;--se elimina la tabla 
CREATE TABLE RESUMEN_COMPRA_AVANCE_PUNTOS AS --se crea la tabla 
    SELECT
        SUM(a.honorario) AS "HONORARIO", --se suman todos los honorarios
        p.id_profesional AS "ID_PROFESIONAL", 
        p.numrun_prof AS "NUMRUN_PROF",
        p.sueldo AS "SUELDO"
    FROM PROFESIONAL p
        INNER JOIN ASESORIA a ON p.id_profesional = a.id_profesional --se unen las tablas asesoria con profesional 
    WHERE 
        EXTRACT (MONTH FROM a.fin_asesoria) = 3 --solo se extrae el mes correspondiente al valor 3 = marzo
        AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT (YEAR FROM SYSDATE) - 1--(es un copy/paste de arriba)se extrae el año, en la primer EXTRACT se obtiene el año en el cual finalizó la asesoria, y en
        --el segundo EXTRACT se saca el año del sistema y se le resta 1, para que de el año pasado, de esta menera esta consulta WHERE le dice a ORACLE que solo cuente las asesorias 
        --correspondientes a abril del año pasado 
    GROUP BY p.id_profesional, p.numrun_prof, p.sueldo --agrupa las variables que no se sumaron ni se contaron
    ORDER BY p.id_profesional;
--muestra los datos de RESUMEN_COMPRA_AVANCE_PUNTOS
SELECT * FROM RESUMEN_COMPRA_AVANCE_PUNTOS;

UPDATE RESUMEN_COMPRA_AVANCE_PUNTOS r --se acutalizan los datos de la tabla RESUMEN_COMPRA_AVANCE_PUNTOS
    SET r.sueldo = ( -- se indica que columna se debe actualizar e inicia la subconsulta para poder realizar las oporaciones solicitadas
        SELECT CASE 
            WHEN SUM(a.honorario)< 1000000 THEN r.sueldo * 1.1 --si cumple con la condicion, se ajusta al 10% del sueldo
            ELSE r.sueldo * 1.15 --en caso contrario, se ajusta el 15% del sueldo
            END  
        FROM PROFESIONAL p --esto llama a la tabla profesional
            INNER JOIN ASESORIA a ON a.id_profesional = p.id_profesional  --se unen las tablas asesoria con profesional 
        WHERE a.id_profesional = r.id_profesional --el indica que ambos valores deben ser identicos para realizar las modificaciones
        AND EXTRACT (MONTH FROM a.fin_asesoria) = 3--(es un copy/paste de arriba)se extrae el año, en la primer EXTRACT se obtiene el año en el cual finalizó la asesoria, y en
        --el segundo EXTRACT se saca el año del sistema y se le resta 1, para que de el año pasado, de esta menera esta consulta WHERE le dice a ORACLE que solo cuente las asesorias 
        --correspondientes a abril del año pasado 
        AND EXTRACT(YEAR FROM a.fin_asesoria) = EXTRACT (YEAR FROM SYSDATE) - 1 
        GROUP BY r.id_profesional, r.sueldo
    );

COMMIT;--Se confirma las modificaciones y las actualizan, sin esto, oracle no muestra los datos actualizados (ya que arroja un error), luego de este COMMIT no se pueden deshacer los cambios 

SELECT * FROM RESUMEN_COMPRA_AVANCE_PUNTOS; --muestra la tabla con los datos actualizados.