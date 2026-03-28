-- CASO 1
-- MOSTRAR PROPIEDADES CON VALOR DE ARRIENDO INFERIOR A UNA VARIABLE
-- EN EL LISTADO, CONSIDERAR SOLO AQUELLAS QUE TIENEN INGRESADO CANTIDAD DE DORMITORIOS
-- NULLS OUT
-- CALCULO DE ARRIENDO AJUSTANDO .10 DEL VALOR DEL GASTO COMUN
-- MOSTRAR INFO DE LA UBICACION DE LA COMUNA, SOLO MOSTRAR CODIGO

-- SE DEBE ORDENAR LA INFO DESDE EL GC ASC Y NULOS AL FINAL Y POR VALOR DE ARRIENDO DESC
-- debe contener una funcion sql de 1 fila, restriccion de datos, clausula de ordenamiento, y variable de sust
-- no usar WITH

-- PENDING
-- FECHA EN ESP

select 
    nro_propiedad as "PROPIEDAD",
    UPPER(direccion_propiedad) as "DIRECCION",
    TO_CHAR(valor_arriendo, 'L999G999') AS "ARRIENDO",
    TO_CHAR(valor_gasto_comun, 'L999G999') AS "GGCC_ACTUAL",
    TO_CHAR(valor_gasto_comun * 1.1, 'L999G999') AS "GGCC_AJUSTADO",
    'Propiedad ubicada en comuna ' || id_comuna AS "UBICACION"
from propiedad
where nro_dormitorios is not null and valor_arriendo < &VALOR_MAXIMO
order by valor_gasto_comun asc nulls last, valor_arriendo desc;

-- CASO 2
-- PROPIEDADES ARRENDADAS DURANTE UN PERIODO X DE TIEMPO, X VARIABLE
-- X SE CONTABILIZA COMO LA CANTIDAD DE DIAS DE ARRIENDO MINIMO QUE TIENE LA PROPIEDAD
-- SIN FECHA DE TERMINO > MOSTRAR COMO PROPIEDAD ACTUALMENTE ARRENDADA, SE ASUME QUE AUN ESTA EN ARREINDO, SE EJECUTA EN BASE EN BASE A LA FECHA DE HOY, EL REPORTE DEBE MOSTRAR CANTIDAD DE DIAS ARRENDADOS, LOS ANNOS EN ARRIENDO
-- CLASIFICACION DEL ESTADO FILTRANDO LA CANTIDAD DE ANOS DE ARRIENDO; ARRIENDO >= 10 COMPROMISO DE VENTA; 9 > ARRIENDO > 5 CLIENTE ANTIGUO; ELSE CLIENTE NUEVO

-- SE DEBE ORDENAR LA INFO POR DIAS ARRENDADOS EN FORMA DESC
-- debe contener una funcion sql de 1 fila, restriccion de datos, clausula de ordenamiento
-- no usar WITH


SELECT 
    nro_propiedad AS "PROPIEDAD",
    numrut_cli AS "CODIGO ARRENDATARIO",
    TO_CHAR(fecini_arriendo, 'dd.Mon.YYYY', 'NLS_DATE_LANGUAGE = spanish') AS "FECHA INICIO ARRIENDO",
    NVL(
        TO_CHAR(fecter_arriendo, 'dd.Mon.YYYY', 'NLS_DATE_LANGUAGE = spanish')
    , 'PROPIEDAD ACTUALMENTE ARRENDADA') AS "FECHA TERMINO ARRIENDO",
    ROUND(
        TO_NUMBER(
            NVL(fecter_arriendo, sysdate)-fecini_arriendo)
        ,0) AS "DIAS ARRIENDO",
    nvl(extract(year from fecter_arriendo),extract(year from sysdate))-extract(year from fecini_arriendo) AS "AÑOS ARRIENDO",
    case
        when nvl(extract(year from fecter_arriendo),extract(year from sysdate))-extract(year from fecini_arriendo) >= 10 then 'COMPROMISO DE VENTA'
        when (
            9 >= nvl(extract(year from fecter_arriendo),extract(year from sysdate))-extract(year from fecini_arriendo) 
            AND 
            nvl(extract(year from fecter_arriendo),extract(year from sysdate))-extract(year from fecini_arriendo) >= 5) 
            then 'CLIENTE ANTIGUO'
        ELSE 'CLIENTE NUEVO'
    end AS "CLASIFICACION ESTADO"
from
ARRIENDO_PROPIEDAD
order by "DIAS ARRIENDO" desc;

-- CASO 3
-- MOSTRAR EL PROMEDIO DE LOS VALORES AGRUPADOS POR EL TIPO DE PROPIEDAD, REDONDEAR EN UN FORMATO ESPECIFICO REQUERIDO POR CLIENTE
-- POR CADA TIPO DE PROPIEDAD MOSTRAR EL VLAOR PROMEDIO DEL GASTO COMUN, EL PROMEDIO DEL ARRIENDO CON RESPECTIVA CANTIDAD DE PROPIEDADES
-- ELEGIR UN VALOR DE ARRIENDO PROMEDIO MINIMO PARA APLICAR Y FILTRAR RESULTADOS

-- CONSIDERAR ALIAS
-- RESPETAR FORMATOS DE CADA COLUMNA
-- LA INFORMACION DEBE ORDENARSE POR TIPO DE PROPIEDAD ASC Y PROMEDIO DE ARRIENDO DESC
-- DEBE CONTENER FUNCIONES DE UNA FILA, FUNCIONES DE GRUPO, GRUPO DE DATOS Y RESTRICCION DE GRUPO DE DATOS, CLAUSULAS DE ORDENAMIENTO

select * from propiedad;

select
    id_tipo_propiedad as "TIPO PROPIEDAD",
    case
        when id_tipo_propiedad = 'A' then 'Casa'
        when id_tipo_propiedad = 'B' then 'Departamento'
        when id_tipo_propiedad = 'C' then 'Local'
        when id_tipo_propiedad = 'D' then 'Parcela sin casa'
        when id_tipo_propiedad = 'E' then 'Parcela con casa'
    end AS "DESCRIPCION",
    TO_CHAR(round(avg(valor_gasto_comun), 0), 'L999G999G999') AS "PROMEDIO GASTO COMUN",
    count(nro_propiedad) AS "CANTIDAD PROPIEDADES",
    TO_CHAR(round(avg(valor_arriendo),0), 'L999G999G999') AS "PROMEDIO VALOR ARRIENDO"
from propiedad
group by id_tipo_propiedad
HAVING avg(valor_arriendo) > &VALOR_MINIMO
ORDER BY "TIPO PROPIEDAD" ASC, "PROMEDIO VALOR ARRIENDO" DESC;