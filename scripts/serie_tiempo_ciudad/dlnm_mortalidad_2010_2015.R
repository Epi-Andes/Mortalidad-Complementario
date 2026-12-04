#########################################################################
# Proyecto Breathe Cities y SDS 2026. EpiAndes, Universidad de los Andes
# Serie de tiempo a nivel de ciudad: efecto a corto plazo de la contaminacion
# del aire sobre la mortalidad natural, circulatoria y respiratoria en Bogota.
# Periodo: 2010-2015 (base all_bd1015ages)
# Modelo cuasi-Poisson con rezago distribuido no lineal (DLNM): un modelo por
# contaminante y rezago acumulado (0-3, 0-7, 0-15, 0-21 y 0-28 dias),
# ajustado por dia de la semana y tendencia (ns de tiempo, 7 gl por anio).
# Resultados: Anexo 4.
# Autora: Astrid Berena Herrera Lopez, PhD. Octubre 22 2026
#########################################################################

# Librerias a cargar
library(tidyverse);library(tidyr);library(plyr);library(dlnm);library(haven);library(rio)
library(reshape);library(readxl);library(splines);library(splines2);library(openxlsx)

####################################################################################
rm(list = setdiff(ls(), "all_bd1015ages"))

# ============================================================
# CARGA DE DATOS
# ============================================================

# Carpeta donde estan las bases de datos. Se deja vacia en el repositorio:
# escriba aqui la ruta de la carpeta donde guardo all_bd1015ages.xlsx.
# El Excel de resultados se guarda en esa misma carpeta.
setwd("")

all_bd1015ages <- readxl::read_excel("all_bd1015ages.xlsx")

# Desenlace a modelar: muertes_natural, casos_circul o casos_resp_tot
desenlace <- "muertes_natural"

# Anios con datos en el periodo; fija los gl de la tendencia, ns(tiempo, n_anios * 7).
# Se define despues del rm() para que no se borre.
n_anios <- 6

names(all_bd1015ages)

bdf=all_bd1015ages




###
summary(all_bd1015ages)


summary(all_bd1015ages$PM25)
#Min. 1st Qu.  Median    Mean 3rd Qu.    Max.    NA's 
#  3.067  13.208  17.971  19.414  24.488  56.509      11 
#IQR:56.509-13.208 = 43,3

summary(all_bd1015ages$PM10)
# Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#8.814  31.985  42.051  44.898  54.982 186.851 
#IQR:54.982-31.985 = 22.997

summary(all_bd1015ages$NO2)
#Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#8.694  25.259  31.120  31.819  37.789  76.550 
#IQR:37.789-25.259 = 12.53

summary(all_bd1015ages$OZONO)
#   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#10.61   29.05   37.19   39.54   47.58  117.15 
#IQR: 47.58-29.05 = 18.53

summary(all_bd1015ages$SO2)
# Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#1.072   3.978   5.415   6.079   7.462  26.411 
#IQR:7.462- 3.978 = 3.484

summary(all_bd1015ages$CO)
#Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#269.2   759.0   943.8   980.0  1176.3  2219.5 
#IQR: 1150.6-741.3  = 417.3

#Centrar los contaminantes en IDR

#Centrar los contaminantes en OMS
# RR por incremento de 5 (PM2.5), 15 (PM10) y 10 (NO2) ug/m3, valores guia OMS,
# y por un RIC fijo para O3 (19), SO2 (3.5) y CO (417); igual en los tres periodos.

all_bd1015ages$PM25C  <- (all_bd1015ages$PM25  / 5)
all_bd1015ages$PM10C  <- (all_bd1015ages$PM10  / 15)
all_bd1015ages$NO2C   <- (all_bd1015ages$NO2   / 10)
all_bd1015ages$ozonoC <- (all_bd1015ages$OZONO / 19)
all_bd1015ages$SO2C   <- (all_bd1015ages$SO2   / 3.5)
all_bd1015ages$COC    <- (all_bd1015ages$CO    / 417)




# ========================================================================
# matrices Lag 0-3
# ========================================================================

cb_lag3.PM25 <- crossbasis(all_bd1015ages$PM25C, lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.PM10 <- crossbasis(all_bd1015ages$PM10C, lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.SO2  <- crossbasis(all_bd1015ages$SO2C,  lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.CO   <- crossbasis(all_bd1015ages$COC,   lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.NO   <- crossbasis(all_bd1015ages$NO2C,  lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))

cb_lag3.OZ   <- crossbasis(all_bd1015ages$ozonoC, lag = c(0, 3),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 3))


summary(cb_lag3.PM25); summary(cb_lag3.PM10); summary(cb_lag3.SO2)
summary(cb_lag3.CO);   summary(cb_lag3.NO);   summary(cb_lag3.OZ)


# ========================================================================
# matrices Lag 0-7
# ========================================================================
cb_lag7.PM25 <- crossbasis(all_bd1015ages$PM25C, lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.PM10 <- crossbasis(all_bd1015ages$PM10C, lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.SO2  <- crossbasis(all_bd1015ages$SO2C,  lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.CO   <- crossbasis(all_bd1015ages$COC,   lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.NO   <- crossbasis(all_bd1015ages$NO2C,  lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag7.OZ   <- crossbasis(all_bd1015ages$ozonoC, lag = c(0, 7),
                           argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))




summary(cb_lag7.PM25); summary(cb_lag7.PM10); summary(cb_lag7.SO2)
summary(cb_lag7.CO);   summary(cb_lag7.NO);   summary(cb_lag7.OZ)


# ========================================================================
# matrices Lag 0-15
# ========================================================================

cb_lag15.PM25 <- crossbasis(all_bd1015ages$PM25C, lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.PM10 <- crossbasis(all_bd1015ages$PM10C, lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.SO2  <- crossbasis(all_bd1015ages$SO2C,  lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.CO   <- crossbasis(all_bd1015ages$COC,   lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.NO   <- crossbasis(all_bd1015ages$NO2C,  lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag15.OZ   <- crossbasis(all_bd1015ages$ozonoC, lag = c(0, 15),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))



summary(cb_lag15.PM25); summary(cb_lag15.PM10); summary(cb_lag15.SO2)
summary(cb_lag15.CO);   summary(cb_lag15.NO);   summary(cb_lag15.OZ)


# ========================================================================
# matrices Lag 0-21
# ========================================================================


cb_lag21.PM25 <- crossbasis(all_bd1015ages$PM25C, lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.PM10 <- crossbasis(all_bd1015ages$PM10C, lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.SO2  <- crossbasis(all_bd1015ages$SO2C,  lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.CO   <- crossbasis(all_bd1015ages$COC,   lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.NO   <- crossbasis(all_bd1015ages$NO2C,  lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag21.OZ   <- crossbasis(all_bd1015ages$ozonoC, lag = c(0, 21),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))



summary(cb_lag21.PM25); summary(cb_lag21.PM10); summary(cb_lag21.SO2)
summary(cb_lag21.CO);   summary(cb_lag21.NO);   summary(cb_lag21.OZ)

# ========================================================================
# matrices Lag 0-28
# ========================================================================


cb_lag28.PM25 <- crossbasis(all_bd1015ages$PM25C, lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.PM10 <- crossbasis(all_bd1015ages$PM10C, lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.SO2  <- crossbasis(all_bd1015ages$SO2C,  lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.CO   <- crossbasis(all_bd1015ages$COC,   lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.NO   <- crossbasis(all_bd1015ages$NO2C,  lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))

cb_lag28.OZ   <- crossbasis(all_bd1015ages$ozonoC, lag = c(0, 28),
                            argvar = list(fun = "lin"), arglag = list(fun = "ns", df = 5))


summary(cb_lag28.PM25); summary(cb_lag28.PM10); summary(cb_lag28.SO2)
summary(cb_lag28.CO);   summary(cb_lag28.NO);   summary(cb_lag28.OZ)


# ========================================================================
# MODELOS: un modelo por contaminante y por rezago (Modelo 1 y Modelo 2)
# ========================================================================

library(shiny)

# FUNCTION TO COMPUTE THE Q-AIC IN QUASI-POISSON MODELS

fqaic <- function(model) {
  loglik <- sum(dpois(model$y, model$fitted.values, log = TRUE))
  phi <- summary(model)$dispersion
  qaic <- -2 * loglik + 2 * summary(model)$df[3] * phi
  return(qaic)
  
}

# FUNCTION TO BUILD A RESULTS DATA FRAME (RR, IC 95%) PARA EXPORTAR

fresults <- function(RR, lower, upper) {
  data.frame(RR = as.numeric(RR), IC95_inf = as.numeric(lower),
             IC95_sup = as.numeric(upper), row.names = NULL)
  
}

# FUNCTION TO EXTRACT RR/IC95% FOR A FACTOR COVARIATE (e.g. dia_semana)

ffactor_results <- function(model, pattern) {
  coefs <- summary(model)$coefficients
  idx <- grep(pattern, rownames(coefs))
  if (length(idx) == 0) {
    return(data.frame(Predictor = character(), RR = numeric(),
                      IC95_inf = numeric(), IC95_sup = numeric()))
  }
  
  est <- coefs[idx, "Estimate"]; se <- coefs[idx, "Std. Error"]
  data.frame(Predictor = rownames(coefs)[idx], RR = exp(est),
             IC95_inf = exp(est - 1.96 * se), IC95_sup = exp(est + 1.96 * se),
             row.names = NULL)
  
}



lags_info <- list(
  "0-3"  = list(bylag = 3,  
                cb = list(PM25 = cb_lag3.PM25,  PM10 = cb_lag3.PM10,
                          SO2  = cb_lag3.SO2,   CO   = cb_lag3.CO,
                          NO2  = cb_lag3.NO,    OZONO = cb_lag3.OZ)),
  "0-7"  = list(bylag = 7,  
                cb = list(PM25 = cb_lag7.PM25,  PM10 = cb_lag7.PM10,
                          SO2  = cb_lag7.SO2,   CO   = cb_lag7.CO,
                          NO2  = cb_lag7.NO,    OZONO = cb_lag7.OZ)),
  "0-15" = list(bylag = 15, 
                cb = list(PM25 = cb_lag15.PM25, PM10 = cb_lag15.PM10,
                          SO2  = cb_lag15.SO2,  CO   = cb_lag15.CO,
                          NO2  = cb_lag15.NO,   OZONO = cb_lag15.OZ)),
  "0-21" = list(bylag = 21, 
                cb = list(PM25 = cb_lag21.PM25, PM10 = cb_lag21.PM10,
                          SO2  = cb_lag21.SO2,  CO   = cb_lag21.CO,
                          NO2  = cb_lag21.NO,   OZONO = cb_lag21.OZ)),
  "0-28" = list(bylag = 28, 
                cb = list(PM25 = cb_lag28.PM25, PM10 = cb_lag28.PM10,
                          SO2  = cb_lag28.SO2,  CO   = cb_lag28.CO,
                          NO2  = cb_lag28.NO,   OZONO = cb_lag28.OZ))
)

resultados_modelos <- list()   # RR globales de cada contaminante (Modelo 1 y 2)
resultados_dow     <- list()   # RR del dia de la semana
modelos_lista       <- list()  # modelos glm guardados, para graficar despues
combos_fallidos     <- character(0)  # registro de combinaciones poll/lag que fallaron

for (lag_name in names(lags_info)) {
  li <- lags_info[[lag_name]]
  for (poll in names(li$cb)) {
    cb_curr <- li$cb[[poll]]
    
   
    resultado_iter <- tryCatch({
      
      ## Modelo 1: las bases no traen temperatura ni humedad, por lo que queda
      ## igual al Modelo 2. En el informe se reportan las filas Modelo2_sin_meteo.
      model1 <- glm(all_bd1015ages[[desenlace]] ~ cb_curr +  dia_semana
                    + ns(tiempo, n_anios * 7),
                    family = quasipoisson(), all_bd1015ages)
      # bylag = 1 (paso diario) en vez de li$bylag (ancho del bloque),
      # para que la reduccion "overall" integre TODOS los dias del rezago
      # y no solo los extremos (0 y li$bylag).
      red1 <- crossreduce(cb_curr, model1, type = "overall", bylag = 1)
      coef1 <- coef(red1); vcov_1 <- vcov(red1)
      RR1 <- exp(coef1); SE1 <- sqrt(diag(vcov_1))
      tab1 <- fresults(RR1, exp(coef1 - 1.96 * SE1), exp(coef1 + 1.96 * SE1))
      tab1$Contaminante <- poll; tab1$Rezago <- lag_name; tab1$Modelo <- "Modelo1_ajustado"
      tab1$QAIC <- fqaic(model1)
      
      ## Modelo 2: contaminante + dia_semana (sin variables meteorologicas, sin localidad)
      model2 <- glm(all_bd1015ages[[desenlace]] ~ cb_curr + dia_semana
                    + ns(tiempo, n_anios * 7),
                    family = quasipoisson(), all_bd1015ages)
      red2 <- crossreduce(cb_curr, model2, type = "overall", bylag = 1)
      coef2 <- coef(red2); vcov_2 <- vcov(red2)
      RR2 <- exp(coef2); SE2 <- sqrt(diag(vcov_2))
      tab2 <- fresults(RR2, exp(coef2 - 1.96 * SE2), exp(coef2 + 1.96 * SE2))
      tab2$Contaminante <- poll; tab2$Rezago <- lag_name; tab2$Modelo <- "Modelo2_sin_meteo"
      tab2$QAIC <- fqaic(model2)
      
      ## RR del dia de la semana en cada modelo
      dow1 <- ffactor_results(model1, "dia_semana")
      dow1$Contaminante <- poll; dow1$Rezago <- lag_name; dow1$Modelo <- "Modelo1_ajustado"
      dow2 <- ffactor_results(model2, "dia_semana")
      dow2$Contaminante <- poll; dow2$Rezago <- lag_name; dow2$Modelo <- "Modelo2_sin_meteo"
      
      list(model1 = model1, model2 = model2, tab1 = tab1, tab2 = tab2,
           dow1 = dow1, dow2 = dow2)
      
    }, error = function(e) {
      cat("FALLO en", poll, lag_name, "->", conditionMessage(e), "\n")
      combos_fallidos <<- c(combos_fallidos, paste(poll, lag_name))
      NULL
    })
    
    if (is.null(resultado_iter)) next  # combinacion fallida, se salta
    
    resultados_modelos[[paste(poll, lag_name, "M1")]] <- resultado_iter$tab1
    resultados_modelos[[paste(poll, lag_name, "M2")]] <- resultado_iter$tab2
    

    modelos_lista[[paste(poll, lag_name, "M1")]] <- list(model = resultado_iter$model1, cb = cb_curr, bylag = li$bylag)
    modelos_lista[[paste(poll, lag_name, "M2")]] <- list(model = resultado_iter$model2, cb = cb_curr, bylag = li$bylag)
    
    resultados_dow[[paste(poll, lag_name, "M1")]] <- resultado_iter$dow1
    resultados_dow[[paste(poll, lag_name, "M2")]] <- resultado_iter$dow2
  }
  
  cat("Listo:", lag_name, "\n")
}

if (length(combos_fallidos) > 0) {
  cat("\nCombinaciones que fallaron y se omitieron:\n")
  print(combos_fallidos)
}

resumen_general <- do.call(rbind, resultados_modelos)
resumen_dow     <- do.call(rbind, resultados_dow)
resumen_general <- resumen_general[, c("Contaminante", "Rezago", "Modelo",
                                       "RR", "IC95_inf", "IC95_sup", "QAIC")]
resumen_dow <- resumen_dow[, c("Contaminante", "Rezago", "Modelo",
                               "Predictor", "RR", "IC95_inf", "IC95_sup")]



# ========================================================================
# Exportar resultados a Excel
# ========================================================================
library(openxlsx)

wb <- createWorkbook()
addWorksheet(wb, "Resumen_general")
writeData(wb, "Resumen_general", resumen_general)
addWorksheet(wb, "Resumen_dia_semana")
writeData(wb, "Resumen_dia_semana", resumen_dow)

# Una hoja por contaminante (todos los rezagos y modelos juntos)
for (poll in unique(resumen_general$Contaminante)) {
  hoja <- paste0("Cont_", poll)
  addWorksheet(wb, hoja)
  writeData(wb, hoja, resumen_general[resumen_general$Contaminante == poll, ])
}

for (hoja in names(wb)) {
  setColWidths(wb, hoja, cols = 1:8, widths = "auto")
  
}
saveWorkbook(wb, paste0("resultados_DLNM_all_mortalidad_", desenlace, "_OMS_SIN_LOC_2010_2015.xlsx"),
             overwrite = TRUE)

# ========================================================================



### Astrid Herrera PhD --------------------------------------------------------

