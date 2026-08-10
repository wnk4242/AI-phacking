#' ---
#' title: "Processing red color (study 3)"
#' author: Timo Gnambs
#' output:
#'    html_document:
#'       toc: true
#'       number_section: false
#' date: "`r Sys.time()`"
#' ---
#'


#' **Clear work space**
rm(list = ls())

#' **Load packages**
library(dplyr)
library(psych)
library(car)
library(sjstats)
library(TOSTER)

#' **Load rawdata**
dat <- read.csv("rawdata/Color red (study 3).csv")
str(dat)



#'
#' # Recode variables
#'

#' **Item difficulties**
apply(dat[, paste0("score", 1:36)], 2, table, useNA = "always")
round(colMeans(dat[, paste0("score", 1:36)]), 2)

#' **Knowledge scores**
dat$score1 <- rowSums(dat[, paste0("score", 1:18)])  # before experimental manipulation
dat$score2 <- rowSums(dat[, paste0("score", 19:36)]) # after experimental manipulation



#'
#' # Descriptive statistics
#'

#' **Sample size**
nrow(dat)

#' **Sex**
table(dat$SEX, useNA = "always")
round(prop.table(table(dat$SEX, useNA = "always")), 3)

#' **Age**
describe(dat$AGE)
table(dat$AGE)

#' **Test scores**
describe(dat$score1)
describe(dat$score2)

#' **Colors**
table(dat$COLOR)
round(prop.table(table(dat$COLOR)), 3)



#'
#' # Hypotheses tests
#'

#' **Effect-coding**
dat$SEX2 <- 3 - as.numeric(dat$SEX)
dat$SEX2[dat$SEX2 == 2] <- -1
dat$SEX2 <- dat$SEX2 / 2
dat$COLOR2 <- as.numeric(dat$COLOR) - 1
dat$COLOR2[dat$COLOR2 == 0] <- -1
dat$COLOR2 <- dat$COLOR2 / -2 # -0.5 = green, 0.5 = red

#' **Homogeneity of variances**
leveneTest(score2 ~ COLOR, data = dat)
leveneTest(score2 ~ SEX, data = dat)

#' **t-test for mean differences**
t.test(score2 ~ COLOR, data = dat, alternative = "great", var.equal = TRUE)

#' **Equivalence test for color**
TOSTtwo(m1  = mean(dat$score2[dat$COLOR == "green"]),
        m2  = mean(dat$score2[dat$COLOR == "red"]),
        sd1 = mean(dat$score2[dat$COLOR == "green"]),
        sd2 = mean(dat$score2[dat$COLOR == "red"]),
        n1  = sum(dat$COLOR == "green"),
        n2  = sum(dat$COLOR == "red"),
        low_eqbound_d = 0.47,
        high_eqbound_d = 1.00,
        var.equal = TRUE)

#' **2x2 ANOVA for color and sex**
(mod1 <- Anova(lm(score2 ~ COLOR2 * SEX2, data = dat), type = "III"))
eta_sq(mod1, partial = TRUE, ci.lvl = .95)
rm(mod1)

#' **2x2 ANCOVA for color and sex with basline scores as covariate**
(mod2 <- Anova(lm(score2 ~ COLOR2 * SEX2 + score1, data = dat), type = "III"))
eta_sq(mod2, partial = TRUE, ci.lvl = .95)
rm(mod2)

#' **Cohen's d**
cohen.d(select(dat, score2, COLOR2), "COLOR2")
cohen.d(select(dat, score2, SEX), "SEX")
coef(fit <- lm(scale(score2) ~ COLOR2 * SEX2, data = dat))
confint(fit)

#' **Descriptives**
group_by(dat, COLOR) %>% summarize(M = mean(score2), SD = sd(score2))
group_by(dat, SEX) %>% summarize(M = mean(score2), SD = sd(score2))

