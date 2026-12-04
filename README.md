# Mortalidad y contaminación del aire en Bogotá: análisis complementarios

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

Hay un script por contaminante (bn_localidad_PM25.R, bn_localidad_PM10.R, etc.). Todos tienen la misma estructura; solo cambia el contaminante que entra al modelo. Se ejecutan completos (en RStudio, Source) y los resultados aparecen en la consola; no guardan archivos. Como la base tiene caracteres especiales (MAYORES_20AÑOS), los scripts deben abrirse con codificación UTF-8.

Cada script hace lo siguiente:

1. Lee BDFIL_LOC_2010_2024_may18_ponderado.xlsx.
2. Divide la concentración por el mismo incremento de la serie de tiempo (5 µg/m³ para PM2.5, 15 para PM10, 10 para NO2 y el rango intercuartílico para O3, SO2 y CO). Como después la exposición se categoriza, este paso no cambia los resultados.
3. Categoriza la exposición en dos grupos, baja y alta. El corte se escogió a partir del punto de inflexión de la curva LOESS entre la concentración y la tasa de mortalidad (Figura 18 del informe), aproximado al estadístico más cercano. Las localidades con concentración menor o igual al corte quedan en la categoría baja.
4. Calcula los terciles del índice de pobreza multidimensional (IPM_PROMEDIO_simple): [0,0416; 0,0788], (0,0788; 0,116] y (0,116; 0,201], con 7, 6 y 6 localidades. El primero es la referencia.
5. Ajusta los modelos binomiales negativos (MASS::glm.nb) y muestra la tabla de IRR, el AIC y los pseudo-R².

| Contaminante | Punto de inflexión LOESS | Corte usado | Localidades baja / alta |
|---|---|---|---|
| PM2.5 | 16,2 µg/m³ | Percentil 25 (16,1) | 5 / 14 |
| PM10 | 37,9 µg/m³ | Percentil 25 (36,6) | 5 / 14 |
| NO2 | 30,4 µg/m³ | Mediana (30,6) | 10 / 9 |
| O3 | 74,1 µg/m³ | Mediana (75,1) | 10 / 9 |
| SO2 | 4,0 µg/m³ | Mínimo (3,97) | 1 / 18 |
| CO | 936,9 µg/m³ | Mediana (913,9) | 10 / 9 |

La categoría de referencia es la de concentración alta. Por eso el coeficiente de exposición se llama PM25_catbajo, NO2_catbajo, etc., y su IRR compara las localidades de concentración baja con las de concentración alta: un IRR mayor que 1 indica una tasa más alta en las localidades menos contaminadas. Para leerlo como alta frente a baja se toma el inverso (1/IRR). Con el percentil 25, PM2.5 y PM10 dejan en la categoría baja las mismas cinco localidades (Barrios Unidos, Candelaria, San Cristóbal, Santa Fe y Usaquén), por lo que sus resultados son idénticos.

La Tabla 28 del informe sale de tres modelos con la misma especificación, uno por causa:

```r
glm.nb(muertes ~ male_cat + age60_cat2 + PM25_cat + TERCIPM + offset(log(MAYORES_20AÑOS)), data = bdf)
```

| Modelo | Desenlace | Columna de la Tabla 28 |
|---|---|---|
| M9 | muertes_natural | Causas naturales |
| M13 | casos_circul | Causas circulatorias |
| M15 | casos_resp_tot | Causas respiratorias |

Por cada modelo la consola muestra si convergió, el parámetro theta, la devianza sobre los grados de libertad y una tabla con el IRR de cada variable, su intervalo de confianza del 95 % (de perfil de verosimilitud, el que reporta el informe) y el valor p de Wald. Al final se imprimen el AIC de los tres modelos y los pseudo-R² de McFadden y Nagelkerke. Las filas de la Tabla 28 corresponden así: "% hombres" es male_cat, "% adultos más de 60 años" es age60_cat2, la fila del contaminante es el término catbajo y las filas de IPM son los terciles 2 y 3.

Los scripts traen además modelos exploratorios que no se reportan en el informe: M10 (interacción entre terciles de IPM y contaminante) y M11, M12 y M14 (estratificados por tercil de IPM). Con 19 localidades no se pueden estimar bien, y en varios estratos el script informa que el modelo no se pudo ajustar y sigue.
