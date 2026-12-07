# Análisis complementarios: Análisis de efectos a corto plazo de la contaminación del aire sobre la mortalidad y Análisis de efectos a largo plazo de la contaminación del aire sobre la mortalidad a nivel localidad.

## Descripción

Este repositorio reúne los scripts de R de los análisis complementarios de mortalidad del informe *Producto 1.3. Estudio de la contaminación del aire con la morbilidad y mortalidad* (EpiAndes, Universidad de los Andes; proyecto Breathe Cities y Secretaría Distrital de Salud de Bogotá).


1. Efecto a corto plazo a nivel de ciudad. Serie de tiempo diaria de muertes en Bogotá con un modelo cuasi-Poisson y rezago distribuido no lineal (DLNM). Se ajusta un modelo por contaminante y por rezago acumulado (0-3, 0-7, 0-15, 0-21 y 0-28 días), controlando por día de la semana y tendencia temporal. Se reporta el riesgo relativo (RR) del efecto acumulado y el criterio de información cuasi-Akaike (QAIC).
2. Efecto a largo plazo a nivel de localidad. Modelos binomiales negativos para las 19 localidades, con la concentración ponderada por población categorizada en dos grupos según el punto de inflexión de la curva LOESS, ajustados por sexo, edad y terciles del índice de pobreza multidimensional (IPM). Se reporta la razón de tasas de incidencia (IRR), el AIC y el pseudo-R².

En ambos casos el desenlace es la mortalidad por causas naturales, circulatorias y respiratorias en personas de 18 años y más, y se excluyen 2020 y 2021 por la pandemia de COVID-19. Los resultados y su interpretación están en la sección 3.3 del informe (Tablas 26, 27 y 28) y en el Anexo 4.

## Estructura

```text
.
├── README.md
├── requirements.txt                     paquetes de R y versiones
└── scripts/
    ├── serie_tiempo_ciudad/
    │   ├── dlnm_mortalidad_2010_2024.R      periodo completo
    │   ├── dlnm_mortalidad_2010_2015.R      sensibilidad, antes de la pandemia
    │   └── dlnm_mortalidad_2016_2024.R      sensibilidad; es el periodo de las Tablas 26 y 27
    └── binomial_negativa_localidad/
        └── bn_localidad_<contaminante>.R    PM25, PM10, NO2, OZONO, SO2 y CO
```

La cabecera de cada script indica su propósito, el periodo, el nombre del archivo original y la tabla del informe a la que corresponde.

## Datos necesarios

Las bases no se incluyen porque provienen de información de la Secretaría Distrital de Salud sujeta a avales de ética. Deben solicitarse al equipo del proyecto (EpiAndes, Universidad de los Andes). Las concentraciones de contaminantes se calcularon con datos de la Red de Monitoreo de Calidad del Aire de Bogotá (RMCAB).

### Serie de tiempo (una fila por día)

| Archivo | Periodo | Script |
|---|---|---|
| all_ballages.xlsx | 2010-2024, sin 2020 ni 2021 (4.748 días) | dlnm_mortalidad_2010_2024.R |
| all_bd1015ages.xlsx | 2010-2015 (2.191 días) | dlnm_mortalidad_2010_2015.R |
| all_bd1624ages.xlsx | 2016-2024, sin 2020 ni 2021 (2.557 días) | dlnm_mortalidad_2016_2024.R |

| Columna | Descripción |
|---|---|
| muertes_natural | Muertes diarias por causas naturales |
| casos_circul | Muertes diarias por enfermedades circulatorias (CIE-10 I00-I99) |
| casos_resp_tot | Muertes diarias por enfermedades respiratorias, incluidas las infecciones respiratorias agudas |
| dia_semana | Día de la semana (lun, mar, ...), se usa como variable categórica |
| tiempo | Número consecutivo del día desde el inicio del periodo; en los periodos sin 2020-2021 conserva el salto |
| PM25, PM10, NO2, OZONO, SO2, CO | Concentración promedio diaria de la ciudad (µg/m³) |

Las bases traen además Fecha, muertes_total, anio, mes y otras columnas descriptivas que los modelos no usan.

### Localidades (una fila por localidad)

Archivo BDFIL_LOC_2010_2024_may18_ponderado.xlsx, periodo 2010-2024 sin 2020 ni 2021, 19 filas.

| Columna | Descripción |
|---|---|
| LOCALIDAD | Nombre de la localidad |
| muertes_natural, casos_circul, casos_resp_tot | Muertes del periodo por causa |
| MAYORES_20AÑOS | Población de 20 años y más (CNPV 2018); offset de los modelos |
| PM25, PM10, NO2, OZONO, SO2, CO | Concentración promedio ponderada por población (µg/m³) |
| IPM_PROMEDIO_simple | Índice de pobreza multidimensional promedio; con él se calculan los terciles |
| prop_male, prop_age60 | Proporción de hombres y de personas de 60 años y más |
| male_cat, age60_cat2 | Indicadoras: 1 si prop_male >= 0,45 y si prop_age60 >= 0,20 |

## Cómo replicar

### 1. Instalar R y los paquetes

Los resultados del informe se reprodujeron con R 4.5.0 (el informe se elaboró con R 4.4.1). El archivo requirements.txt lista los paquetes que cargan los scripts y la versión usada. Para instalarlos, desde la carpeta del repositorio:

```r
paquetes <- sub("==.*", "", grep("^[^#]", readLines("requirements.txt"), value = TRUE))
install.packages(paquetes)
```

Los scripts de localidad cargan muchos paquetes, pero los modelos solo usan MASS, readxl, dplyr, VGAM y DescTools.

### 2. Indicar la carpeta de los datos

En el repositorio la ruta de los datos está vacía. Cada script tiene, al comienzo, una línea

```r
setwd("")
```

con un comentario que indica el archivo que debe estar en esa carpeta. Escriba ahí la ruta donde guardó las bases, por ejemplo setwd("C:/proyecto/datos"). Si la ruta queda vacía, el script se detiene en esa línea.

### 3. Serie de tiempo a nivel de ciudad

En cada script de serie de tiempo hay dos parámetros justo después de leer la base:

```r
desenlace <- "muertes_natural"   # muertes_natural, casos_circul o casos_resp_tot
n_anios <- 7                     # años con datos: 13, 6 o 7 según el periodo
```

n_anios ya tiene el valor correcto para cada periodo y define los grados de libertad de la tendencia (7 por año). Para obtener las tres causas, ejecute el script tres veces cambiando desenlace. Cada corrida tarda menos de 20 segundos y guarda en la carpeta de datos un Excel cuyo nombre incluye el desenlace y el periodo (por ejemplo, resultados_DLNM_all_mortalidad_muertes_natural_OMS_SIN_LOC_2016_2024.xlsx), con estas hojas:

- Resumen_general: RR, IC 95 % y QAIC por contaminante y rezago;
- Resumen_dia_semana: RR de cada día de la semana;
- Cont_PM25, Cont_PM10, etc.: los resultados de cada contaminante por separado.

El archivo trae dos filas por combinación, Modelo1_ajustado y Modelo2_sin_meteo, con resultados idénticos, porque las bases no incluyen temperatura ni humedad. El informe reporta Modelo2_sin_meteo.

Los RR se expresan por incrementos de 5 µg/m³ de PM2.5, 15 de PM10 y 10 de NO2 (valores guía de la OMS), y de 19 µg/m³ de O3, 3,5 de SO2 y 417 de CO (rango intercuartílico de la serie). Son los mismos en los tres periodos.

### 4. Modelos por localidad

Ejecute completo cada script de localidad, por ejemplo bn_localidad_PM25.R (en RStudio, Source). Los scripts tienen caracteres especiales (MAYORES_20AÑOS), así que deben abrirse con codificación UTF-8. Los resultados aparecen en la consola.

La Tabla 28 del informe sale de tres modelos, uno por causa, con la misma especificación: sexo (male_cat), edad (age60_cat2), contaminante categorizado y terciles de IPM, con log(MAYORES_20AÑOS) como offset.

| Modelo | Desenlace | Columna de la Tabla 28 |
|---|---|---|
| M9 | muertes_natural | Causas naturales |
| M13 | casos_circul | Causas circulatorias |
| M15 | casos_resp_tot | Causas respiratorias |

Al final de cada script se imprimen el AIC y los pseudo-R² de McFadden y Nagelkerke de los tres modelos.

El coeficiente de exposición se llama PM25_catbajo, NO2_catbajo, etc., y compara las localidades de concentración baja con las de concentración alta, que son la referencia.

Los scripts traen además modelos exploratorios que no se reportan en el informe: M10 (interacción entre terciles de IPM y contaminante) y M11, M12 y M14 (estratificados por tercil de IPM). Con 19 localidades no se pueden estimar bien, y en varios estratos el script informa que el modelo no se pudo ajustar y sigue.
