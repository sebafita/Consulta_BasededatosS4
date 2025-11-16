/* ==========================================================
   FORMATO FECHA
   ========================================================== */
ALTER SESSION SET nls_date_format = 'DD/MM/YYYY';

--------------------------------------------------------------
-- CASO 1: LISTADO DE TRABAJADORES
--------------------------------------------------------------

SELECT
    UPPER(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre)
        AS "Nombre Completo Trabajador",
    TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut
        AS "RUT Trabajador",
    UPPER(tt.desc_categoria)
        AS "Tipo Trabajador",
    UPPER(cc.nombre_ciudad)
        AS "Ciudad Trabajador",
    TO_CHAR(t.sueldo_base, '$9G999G999')
        AS "Sueldo Base"
FROM trabajador t
     JOIN tipo_trabajador tt
       ON t.id_categoria_t = tt.id_categoria
     JOIN comuna_ciudad cc
       ON t.id_ciudad = cc.id_ciudad
WHERE t.sueldo_base BETWEEN 650000 AND 3000000
ORDER BY
    cc.nombre_ciudad DESC,
    t.sueldo_base ASC
;

--------------------------------------------------------------
-- CASO 2: LISTADO DE CAJEROS
--------------------------------------------------------------

SELECT
    TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut
        AS "RUT Trabajador",
    UPPER(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre)
        AS "Nombre Trabajador",
    COUNT(tc.nro_ticket)
        AS "Total Tickets",
    TO_CHAR(SUM(tc.monto_ticket), '$9G999G999')
        AS "Total Vendido",
    TO_CHAR(SUM(ct.valor_comision), '$9G999G999')
        AS "Comision Total",
    UPPER(tt.desc_categoria)
        AS "Tipo Trabajador",
    UPPER(cc.nombre_ciudad)
        AS "Ciudad Trabajador"
FROM trabajador t
     JOIN tipo_trabajador tt
       ON t.id_categoria_t = tt.id_categoria
     JOIN comuna_ciudad cc
       ON t.id_ciudad = cc.id_ciudad
     JOIN tickets_concierto tc
       ON tc.numrut_t = t.numrut
     JOIN comisiones_ticket ct
       ON ct.nro_ticket = tc.nro_ticket
WHERE UPPER(tt.desc_categoria) = 'CAJERO'
GROUP BY
    t.numrut, t.dvrut,
    t.appaterno, t.apmaterno, t.nombre,
    tt.desc_categoria,
    cc.nombre_ciudad
HAVING
    SUM(tc.monto_ticket) > 50000
ORDER BY
    SUM(tc.monto_ticket) DESC
;
SELECT
    TO_CHAR(t.numrut, '99G999G999') || '-' || t.dvrut
        AS "RUT Trabajador",
    UPPER(t.appaterno || ' ' || t.apmaterno || ' ' || t.nombre)
        AS "Nombre Trabajador",
    EXTRACT(YEAR FROM t.fecing)
        AS "Anio Ingreso",
    TRUNC(MONTHS_BETWEEN(TRUNC(SYSDATE), t.fecing) / 12)
        AS "Anios Antiguedad",
    NVL(COUNT(af.numrut_carga), 0)
        AS "Num Cargas Familiares",
    CASE
        WHEN UPPER(i.nombre_isapre) = 'FONASA' THEN 'FONASA'
        ELSE 'ISAPRE'
    END
        AS "Sistema Salud",
    TO_CHAR(t.sueldo_base, '$9G999G999')
        AS "Sueldo Base",
    TO_CHAR(
        ROUND(
            CASE
                WHEN TRUNC(MONTHS_BETWEEN(TRUNC(SYSDATE), t.fecing) / 12) <= 10
                     THEN t.sueldo_base * 0.10
                ELSE t.sueldo_base * 0.15
            END
        ), '$9G999G999'
    )
        AS "Bono Antiguedad",
    TO_CHAR(
        ROUND(
            CASE
                WHEN UPPER(i.nombre_isapre) = 'FONASA'
                     THEN t.sueldo_base * 0.01
                ELSE 0
            END
        ), '$9G999G999'
    )
        AS "Bono FONASA",
    TO_CHAR(
        ROUND(
            (
                CASE
                    WHEN TRUNC(MONTHS_BETWEEN(TRUNC(SYSDATE), t.fecing) / 12) <= 10
                         THEN t.sueldo_base * 0.10
                    ELSE t.sueldo_base * 0.15
                END
            ) +
            (
                CASE
                    WHEN UPPER(i.nombre_isapre) = 'FONASA'
                         THEN t.sueldo_base * 0.01
                    ELSE 0
                END
            )
        ), '$9G999G999'
    )
        AS "Total Bonificacion",
    UPPER(ecv.desc_estcivil)
        AS "Estado Civil Actual"
FROM trabajador t
     JOIN isapre i
       ON t.cod_isapre = i.cod_isapre
     LEFT JOIN asignacion_familiar af
       ON af.numrut_t = t.numrut
     JOIN est_civil ec
       ON ec.numrut_t = t.numrut
     JOIN estado_civil ecv
       ON ec.id_estcivil_est = ecv.id_estcivil
WHERE ec.fecini_estcivil <= TRUNC(SYSDATE)
  AND (ec.fecter_estcivil IS NULL
       OR ec.fecter_estcivil > TRUNC(SYSDATE))
GROUP BY
    t.numrut, t.dvrut,
    t.appaterno, t.apmaterno, t.nombre,
    t.fecing,
    t.sueldo_base,
    i.nombre_isapre,
    ecv.desc_estcivil
ORDER BY
    t.numrut
;
