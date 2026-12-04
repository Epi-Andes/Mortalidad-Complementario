##=========================================================================
# Actividad 1.2 proyecto Breathe Cities y SDS 2026, Universidad de los Andes
#EpiAndes
# Model binomial negativa
# proposito: evaluar la asociacion entre los contaminates del criterio del aire y
#la mortalidad natural, circulatoria y respiratoria Bogota 2010 a 2024, por localidad (19)
# Exposicion: O3 ponderado por la poblacion de 20 anios y mas, en dos categorias
# segun el punto de inflexion de la curva LOESS (mediana); referencia = categoria alta.
# Resultados: Tabla 28 del informe y Anexo 4.
# Marin et al Cad. Saúde Pública 2025; 41(4):e00071024 doi: 10.1590/0102-311XEN071024Cad.
# Analisis no incluye 2020 and 2021
# Autor: Astrid Herrera PhD
# las tasas bayesianas se estimaron en Stata Mepoisson ajustado segun el Script Stata  
# Profesores Laura A. Rodriguez, Victor Herrera y Diana Marin
# Nombre original: TercilesIPM_Model_ RBNIN_3_11_2026_P2010_2024_OZONO_ponderado_RIC_mayo18.R
###========================================================================
#Cargar paquetes instalados, necesarios
library(lmtest);library(MASS);library(car);library(MuMIn);library(phia);library(sandwich);
library(robustbase);library(psych);library(fit.models);library(foreach);library(tsModel);
library(nlme);library(readxl);library(dplyr);library(haven);library(stringr);library(readr);library(readxl);library(VGAM)
library(ggplot2);library(spdep);library(sf);library(patchwork);library(DescTools);library(openxlsx);library(writexl);library(readxl);
library(stringi);library(tidyr)

### cargue de datos

getwd()
# Carpeta donde esta la base de datos. Se deja vacia en el repositorio:
# escriba aqui la ruta de la carpeta donde guardo BDFIL_LOC_2010_2024_may18_ponderado.xlsx
setwd("")


####--------------------------------------------------------------------
#3-11-2026 modelo con la base enviada

bdf <- readxl::read_excel("BDFIL_LOC_2010_2024_may18_ponderado.xlsx")
names(bdf)




###
summary(bdf)

#Contaminante	Punto	Estadístico más cercano
#PM2.5	      16.2	P25 (16.1)
#PM10	        37.9	P25 (36.7)
#NO2	        30.4	mediana (30.6)
#Ozono	      74.1	mediana (75.0)
#CO	          936.9	mediana (911.3)
#SO2	        4.0	mínimo (3.97)



###
library(dplyr)

# 1. Contaminante ponderado: guía OMS (PM2.5, PM10, NO2) e IQR (los demás)
bdf$PM25_c  <- bdf$PM25  / 5        # OJO: bdf$PM25, no bdf$PM2.5
bdf$PM10_c  <- bdf$PM10  / 15
bdf$NO2_c   <- bdf$NO2   / 10
bdf$OZONO_c <- bdf$OZONO / IQR(bdf$OZONO, na.rm = TRUE)
bdf$SO2_c   <- bdf$SO2   / IQR(bdf$SO2,   na.rm = TRUE)
bdf$CO_c    <- bdf$CO    / IQR(bdf$CO,    na.rm = TRUE)

# 2. Categorización en dos grupos según el corte de cada contaminante
cat2 <- function(x, corte = c("p25", "mediana", "minimo")) {
  corte <- match.arg(corte)
  k <- switch(corte,
              p25     = quantile(x, 0.25, na.rm = TRUE),
              mediana = median(x, na.rm = TRUE),
              minimo  = min(x, na.rm = TRUE))
  factor(ifelse(x <= k, "bajo", "alto"), levels = c("bajo", "alto"))  # bajo = referencia
}

bdf$PM25_cat  <- cat2(bdf$PM25_c,  "p25")
bdf$PM10_cat  <- cat2(bdf$PM10_c,  "p25")
bdf$NO2_cat   <- cat2(bdf$NO2_c,   "mediana")
bdf$OZONO_cat <- cat2(bdf$OZONO_c, "mediana")
bdf$SO2_cat   <- cat2(bdf$SO2_c,   "minimo")
bdf$CO_cat    <- cat2(bdf$CO_c,    "mediana")

# 3. Verificar tamaño de los grupos
sapply(c("PM25", "PM10", "NO2", "OZONO", "SO2", "CO"),
       function(v) table(bdf[[paste0(v, "_cat")]]))

# PM25 PM10 NO2 OZONO SO2 CO
#alto   14   14   9     9  18  9
#bajo    5    5  10    10   1 10

####

cat2 <- function(x, corte = c("p25", "mediana", "minimo"),
                 ref = c("alto", "bajo")) {
  corte <- match.arg(corte)
  ref   <- match.arg(ref)
  k <- switch(corte,
              p25     = quantile(x, 0.25, na.rm = TRUE),
              mediana = median(x, na.rm = TRUE),
              minimo  = min(x, na.rm = TRUE))
  g <- ifelse(x <= k, "bajo", "alto")
  factor(g, levels = if (ref == "alto") c("alto", "bajo") else c("bajo", "alto"))
}

bdf$PM25_cat  <- cat2(bdf$PM25_c,  corte = "p25",     ref = "alto")
bdf$PM10_cat  <- cat2(bdf$PM10_c,  corte = "p25",     ref = "alto")
bdf$NO2_cat   <- cat2(bdf$NO2_c,   corte = "mediana", ref = "alto")
bdf$OZONO_cat <- cat2(bdf$OZONO_c, corte = "mediana", ref = "alto")
bdf$SO2_cat   <- cat2(bdf$SO2_c,   corte = "minimo",  ref = "alto")
bdf$CO_cat    <- cat2(bdf$CO_c,    corte = "mediana", ref = "alto")

# Verificar: todos deben imprimir "alto" como primer nivel
sapply(paste0(c("PM25", "PM10", "NO2", "OZONO", "SO2", "CO"), "_cat"),
       function(v) levels(bdf[[v]])[1])




# Para ver un panel específico en pantalla, por ejemplo:
# resultados_deciles$casos_resp_tot$PM10
# ------------------------------------------------------------
#terciles de IPM 2018
names(bdf)

bdf$TERCIPM <- cut(bdf$IPM_PROMEDIO_simple, breaks = unique(quantile(bdf$IPM_PROMEDIO_simple, probs = seq(0, 1, 1/3), na.rm = TRUE)),
                   include.lowest = TRUE)

class(bdf$TERCIPM)

hist(bdf$IPM_PROMEDIO_simple)
hist(bdf$prop_age60)
hist(bdf$prop_male)

tapply(bdf$muertes_natural, bdf$TERCIPM, summary)

table(bdf$muertes_natural, bdf$TERCIPM)


tapply(bdf$TERCIPM, bdf$muertes_natural,  summary)


####Final AED-----------------------------------------------------------------
### Inicia modelacion
###----------------------------------------------------------------------------
###----------------------------------------------------------------------------
# male_cat y age60_cat2 vienen en la base; mas abajo (M11) se recalculan con
# los mismos cortes, por lo que los resultados no cambian.
M9 <- glm.nb(
 muertes_natural ~ male_cat  + age60_cat2 + OZONO_cat  + TERCIPM +  offset(log(MAYORES_20AÑOS)),  
  data  = bdf,
  maxit = 200
)


cat("Convergió:", M9$converged, "\n")
cat("Theta:    ", round(M9$theta, 4), "\n")
cat("Dev/gl:   ", round(deviance(M9)/df.residual(M9), 3), "\n")
summary(M9)

# ------------------------------------------------------------
# TABLA IDR FINAL
# ------------------------------------------------------------
coeff      <- coef(M9)
coeff.95ci <- cbind(coeff, confint(M9))
IDR.95ci   <- round(exp(coeff.95ci), 4)[-1, ]
IDR.95ci   <- IDR.95ci[!is.na(coeff[-1]), , drop = FALSE]  # quita coeficientes NA (celdas sin datos)
colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")

# Agregar p-valores
IDR.95ci <- data.frame(
  IDR.95ci,
  p_valor = round(summary(M9)$coefficients[-1, 4], 4),
  sig     = ifelse(summary(M9)$coefficients[-1, 4] < 0.001, "***",
                   ifelse(summary(M9)$coefficients[-1, 4] < 0.01,  "**",
                          ifelse(summary(M9)$coefficients[-1, 4] < 0.05,  "*",  "")))
)
print(IDR.95ci)


###----------------------------------------------------------------------------

# ============================================================
# M10 — interaccion entre terciles de IPM y O3 (categorico)
# ============================================================

M10 <- glm.nb(
 muertes_natural ~  male_cat + age60_cat2 + OZONO_cat  +  TERCIPM*OZONO_cat  +  offset(log(MAYORES_20AÑOS)), 
  data  = bdf,
  maxit = 200
)

cat("Convergió:", M10$converged, "\n")
cat("Theta:    ", round(M10$theta, 4), "\n")
cat("Dev/gl:   ", round(deviance(M10)/df.residual(M10), 3), "\n")
summary(M10)

# ------------------------------------------------------------
# TABLA IDR FINAL
# ------------------------------------------------------------
coeff      <- coef(M10)
coeff.95ci <- cbind(coeff, confint(M10))
IDR.95ci   <- round(exp(coeff.95ci), 4)[-1, ]
IDR.95ci   <- IDR.95ci[!is.na(coeff[-1]), , drop = FALSE]  # quita coeficientes NA (celdas sin datos)
colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")

# Agregar p-valores
IDR.95ci <- data.frame(
  IDR.95ci,
  p_valor = round(summary(M10)$coefficients[-1, 4], 4),
  sig     = ifelse(summary(M10)$coefficients[-1, 4] < 0.001, "***",
                   ifelse(summary(M10)$coefficients[-1, 4] < 0.01,  "**",
                          ifelse(summary(M10)$coefficients[-1, 4] < 0.05,  "*",  "")))
)
print(IDR.95ci)



##-------------------------------------------------------------------------F-----
# ============================================================
# M11 — MODELOS ESTRATIFICADOS POR IPM
# ============================================================

class(bdf$TERCIPM)

bdf$male_cat <- ifelse(bdf$prop_male >= 0.45, 1, 0)
bdf$age60_cat2 <- ifelse(bdf$prop_age60 >= 0.20, 1, 0)

bdf$TERCIPM<- factor(bdf$TERCIPM)
bdf$age60_cat2 <- factor(bdf$age60_cat2)


niveles_estratos    <- levels(bdf$TERCIPM)


table(bdf$TERCIPM)
niveles_estratos    <- levels(bdf$TERCIPM)
M11_estratos    <- list()
resultados_PM2.5 <- list()
for (nivel in niveles_estratos) {
  
  sub <- bdf[bdf$TERCIPM== nivel, ]
  cat(sprintf("\n--- Estrato IPM: %s  (n = %d) ---\n", nivel, nrow(sub)))
  
  mod11 <- tryCatch(glm.nb(
   muertes_natural ~ male_cat  + age60_cat2 + OZONO_cat  +  offset(log(MAYORES_20AÑOS)) , 
    data  = sub,
    maxit = 200
  ), error = function(e) NULL)
  if (is.null(mod11)) {
    cat("No se pudo estimar en este estrato: la exposicion o una covariable no varia\n")
    next
  }
  
  cat("Convergió:", mod11$converged, 
      "| Theta:", round(mod11$theta, 4),
      "| Dev/gl:", round(deviance(mod11)/df.residual(mod11), 3), "\n")
  
  M11_estratos[[nivel]] <- mod11
  
  # IDR completo por estrato
  coeff      <- coef(mod11)
  coeff.95ci <- cbind(coeff, confint(mod11))
  IDR.95ci   <- round(exp(coeff.95ci), 4)[-1, ]
  IDR.95ci   <- IDR.95ci[!is.na(coeff[-1]), , drop = FALSE]  # quita coeficientes NA (celdas sin datos)
  colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")
  IDR.95ci <- data.frame(
    IDR.95ci,
    p_valor = round(summary(mod11)$coefficients[-1, 4], 4),
    sig     = ifelse(summary(mod11)$coefficients[-1, 4] < 0.001, "***",
                     ifelse(summary(mod11)$coefficients[-1, 4] < 0.01,  "**",
                            ifelse(summary(mod11)$coefficients[-1, 4] < 0.05,  "*", "")))
  )
  cat(sprintf("\n===== TABLA IDR — IPM: %s =====\n", nivel))
  print(IDR.95ci)
}

#no convergue el modelo al estratificar por IPM

table(bdf$TERCIPM, bdf$muertes_natural)

###-------------------------------------------------------------------------------


# ============================================================
# M12 — MODELOS ESTRATIFICADOS POR IPM circulatorias 
# ============================================================


table(bdf$TERCIPM)
niveles_estratos    <- levels(bdf$TERCIPM)
M12_estratos    <- list()
resultados_PM2.5 <- list()
for (nivel in niveles_estratos) {
  
  sub <- bdf[bdf$TERCIPM== nivel, ]
  cat(sprintf("\n--- Estrato IPM: %s  (n = %d) ---\n", nivel, nrow(sub)))
  
  mod12 <- tryCatch(glm.nb(
    casos_circul ~ male_cat  + age60_cat2 + OZONO_cat  + offset(log(MAYORES_20AÑOS)) , 
    data  = sub,
    maxit = 200
  ), error = function(e) NULL)
  if (is.null(mod12)) {
    cat("No se pudo estimar en este estrato: la exposicion o una covariable no varia\n")
    next
  }
  
  cat("Convergió:", mod12$converged, 
      "| Theta:", round(mod12$theta, 4),
      "| Dev/gl:", round(deviance(mod12)/df.residual(mod12), 3), "\n")
  
  M12_estratos[[nivel]] <- mod12
  
  # IDR completo por estrato
  coeff      <- coef(mod12)
  coeff.95ci <- cbind(coeff, confint(mod12))
  IDR.95ci   <- round(exp(coeff.95ci), 4)[-1, ]
  IDR.95ci   <- IDR.95ci[!is.na(coeff[-1]), , drop = FALSE]  # quita coeficientes NA (celdas sin datos)
  colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")
  IDR.95ci <- data.frame(
    IDR.95ci,
    p_valor = round(summary(mod12)$coefficients[-1, 4], 4),
    sig     = ifelse(summary(mod12)$coefficients[-1, 4] < 0.001, "***",
                     ifelse(summary(mod12)$coefficients[-1, 4] < 0.01,  "**",
                            ifelse(summary(mod12)$coefficients[-1, 4] < 0.05,  "*", "")))
  )
  cat(sprintf("\n===== TABLA IDR — IPM: %s =====\n", nivel))
  print(IDR.95ci)
}

#no convergue el modelo al estratificar por IPM
# ============================================================
# M13 — mortalidad circulatoria ajustada por terciles de IPM
# ============================================================

# ------------------------------------------------------------
# (sin filtro espacial)
# ------------------------------------------------------------

M13 <- glm.nb(
  casos_circul ~ male_cat  + age60_cat2 + OZONO_cat  + TERCIPM+  offset(log(MAYORES_20AÑOS)),  
  data  = bdf,
  maxit = 200
)


cat("Convergió:", M13$converged, "\n")
cat("Theta:    ", round(M13$theta, 4), "\n")
cat("Dev/gl:   ", round(deviance(M13)/df.residual(M13), 3), "\n")
summary(M13)

# ------------------------------------------------------------
# TABLA IDR FINAL
# ------------------------------------------------------------
coeff      <- coef(M13)
coeff.95ci <- cbind(coeff, confint(M13))
IDR.95ci   <- round(exp(coeff.95ci), 4)[-1, ]
IDR.95ci   <- IDR.95ci[!is.na(coeff[-1]), , drop = FALSE]  # quita coeficientes NA (celdas sin datos)
colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")

# Agregar p-valores
IDR.95ci <- data.frame(
  IDR.95ci,
  p_valor = round(summary(M13)$coefficients[-1, 4], 4),
  sig     = ifelse(summary(M13)$coefficients[-1, 4] < 0.001, "***",
                   ifelse(summary(M13)$coefficients[-1, 4] < 0.01,  "**",
                          ifelse(summary(M13)$coefficients[-1, 4] < 0.05,  "*",  "")))
)
print(IDR.95ci)


###---------------------------------------------------------------------------
# ============================================================
# M14 — MODELOS ESTRATIFICADOS POR IPM Respiratorias
# ============================================================


table(bdf$TERCIPM)
niveles_estratos    <- levels(bdf$TERCIPM)
M14_estratos    <- list()
resultados_PM2.5 <- list()

for (nivel in niveles_estratos) {
  
  sub <- droplevels(bdf[bdf$TERCIPM== nivel, ])
  cat(sprintf("\n--- Estrato IPM: %s  (n = %d) ---\n", nivel, nrow(sub)))
  
  mod14 <- tryCatch(glm.nb(
    casos_resp_tot ~ male_cat + age60_cat2 + OZONO_cat  +
      offset(log(MAYORES_20AÑOS)),
    data  = sub,
    maxit = 200
  ), error = function(e) NULL)
  if (is.null(mod14)) {
    cat("No se pudo estimar en este estrato: la exposicion o una covariable no varia\n")
    next
  }
  
  cat("Convergió:", mod14$converged,
      "| Theta:", round(mod14$theta, 4),
      "| Dev/gl:", round(deviance(mod14)/df.residual(mod14), 3), "\n")
  
  M14_estratos[[nivel]] <- mod14
  
  # Coeficientes que SÍ fueron estimados por el modelo (excluye aliased/NA)
  s <- summary(mod14)$coefficients
  nombres_validos <- setdiff(rownames(s), "(Intercept)")
  
  if (length(nombres_validos) < length(coef(mod14)) - 1) {
    cat("⚠ Aviso: hay coeficientes no estimables (aliased) en este estrato:\n")
    print(setdiff(names(coef(mod14))[-1], nombres_validos))
  }
  
  coeff      <- coef(mod14)[nombres_validos]
  ci         <- confint(mod14)[nombres_validos, , drop = FALSE]
  coeff.95ci <- cbind(coeff, ci)
  IDR.95ci   <- round(exp(coeff.95ci), 4)
  colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")
  
  IDR.95ci <- data.frame(
    IDR.95ci,
    p_valor = round(s[nombres_validos, 4], 4),
    sig     = ifelse(s[nombres_validos, 4] < 0.001, "***",
                     ifelse(s[nombres_validos, 4] < 0.01,  "**",
                            ifelse(s[nombres_validos, 4] < 0.05,  "*", "")))
  )
  
  cat(sprintf("\n===== TABLA IDR — IPM: %s =====\n", nivel))
  print(IDR.95ci)
}

#no convergue el modelo al estratificar por IPM
# ============================================================
# M15 — mortalidad respiratoria ajustada por terciles de IPM
# ============================================================

# ------------------------------------------------------------
# (sin filtro espacial)
# ------------------------------------------------------------

M15 <- glm.nb(
  casos_resp_tot ~ male_cat  + age60_cat2 + OZONO_cat  + TERCIPM+  offset(log(MAYORES_20AÑOS)),  
  data  = bdf,
  maxit = 200
)


cat("Convergió:", M15$converged, "\n")
cat("Theta:    ", round(M15$theta, 4), "\n")
cat("Dev/gl:   ", round(deviance(M15)/df.residual(M15), 3), "\n")
summary(M15)

# ------------------------------------------------------------
# TABLA IDR FINAL
# ------------------------------------------------------------
coeff      <- coef(M15)
coeff.95ci <- cbind(coeff, confint(M15))
IDR.95ci   <- round(exp(coeff.95ci), 4)[-1, ]
IDR.95ci   <- IDR.95ci[!is.na(coeff[-1]), , drop = FALSE]  # quita coeficientes NA (celdas sin datos)
colnames(IDR.95ci) <- c("IDR", "lower95ci", "upper95ci")

# Agregar p-valores
IDR.95ci <- data.frame(
  IDR.95ci,
  p_valor = round(summary(M15)$coefficients[-1, 4], 4),
  sig     = ifelse(summary(M15)$coefficients[-1, 4] < 0.001, "***",
                   ifelse(summary(M15)$coefficients[-1, 4] < 0.01,  "**",
                          ifelse(summary(M15)$coefficients[-1, 4] < 0.05,  "*",  "")))
)
print(IDR.95ci)



###----------------------------------------------------------------------------


#Deviance, log-likelihood y AIC
VGAM::AIC(M9, M13, M15)
#VGAM::AIC(M9, M10, mod11,  mod12, M13) # no convergue el Modelo 10
##------------------------------------------------------------------------------


##Bondad de ajuste del modelo
#R2 de McFadden and Nagelkerke

PseudoR2(M9, c("McFadden","Nagelkerke")) #
PseudoR2(M10, c("McFadden","Nagelkerke")) # 
#PseudoR2(mod11, c("McFadden","Nagelkerke")) # 
#PseudoR2(mod12, c("McFadden","Nagelkerke")) # 
PseudoR2(M13, c("McFadden","Nagelkerke")) # 
#PseudoR2(mod14, c("McFadden","Nagelkerke")) # 
PseudoR2(M15, c("McFadden","Nagelkerke")) # 

###---------------------------------------------------------------------------
###---------------------------------------------------------------------------

#-----------------------------------------------------------------------------

##-----------------------------------------Astrid Herrera PhD-------------F-----