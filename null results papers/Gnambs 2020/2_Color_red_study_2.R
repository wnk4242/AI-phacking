#' ---
#' title: "Processing red color (study 2)"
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
dat <- read.csv("rawdata/Color red (study 2).csv")
str(dat)

#' **Select cases**
# 1 = short sighted, 2 = far sighted, 3 = color deficiency, 4 = nothing
table(dat$VISION, useNA = "always")
dat <- filter(dat, !is.na(VISION) & VISION != 3)



#'
#' # Recode variables
#'

#' **Analogies**

# Response distributions
apply(dat[, paste0("I", 1:20)], 2, table, useNA = "always")

# Scoring
dat$score1 <- as.numeric(dat$I1 %in% 1)
dat$score2 <- as.numeric(dat$I2 %in% 2)
dat$score3 <- as.numeric(dat$I3 %in% 3)
dat$score4 <- as.numeric(dat$I4 %in% 4)
dat$score5 <- as.numeric(dat$I5 %in% 3)
dat$score6 <- as.numeric(dat$I6 %in% 5)
dat$score7 <- as.numeric(dat$I7 %in% 5)
dat$score8 <- as.numeric(dat$I8 %in% 2)
dat$score9 <- as.numeric(dat$I9 %in% 4)
dat$score10 <- as.numeric(dat$I10 %in% 3)
dat$score11 <- as.numeric(dat$I11 %in% 1)
dat$score12 <- as.numeric(dat$I12 %in% 3)
dat$score13 <- as.numeric(dat$I13 %in% 1)
dat$score14 <- as.numeric(dat$I14 %in% 2)
dat$score15 <- as.numeric(dat$I15 %in% 5)
dat$score16 <- as.numeric(dat$I16 %in% 3)
dat$score17 <- as.numeric(dat$I17 %in% 2)
dat$score18 <- as.numeric(dat$I18 %in% 4)
dat$score19 <- as.numeric(dat$I19 %in% 2)
dat$score20 <- as.numeric(dat$I20 %in% 3)
dat$score <- rowSums(dat[, paste0("score", 1:20)])

# Item difficulties
apply(dat[, paste0("score", 1:20)], 2, table, useNA = "always")
round(colMeans(dat[, paste0("score", 1:20)]), 2)



#'
#' # Descriptive statistics
#'

#' **Sample size**
nrow(dat)

#' **Sex**
dat$SEX <- factor(dat$SEX, levels = 1:2, labels = c("F", "M"))
table(dat$SEX, useNA = "always")
round(prop.table(table(dat$SEX, useNA = "always")), 3)

#' **Age**
describe(dat$AGE)
table(dat$AGE)

#' **German proficiency** (1 = very bad, 4 = very good)
table(dat$GERMAN)
round(prop.table(table(dat$GERMAN)), 3)

#' **Analogies**
describe(dat$score)

#' **Color deficiency**
# 1 = short sighted, 2 = far sighted, 3 = color deficiency, 4 = nothing
table(dat$VISION, useNA = "always")

#' **Colors**
dat$COLOR <- factor(dat$COLOR, levels = 0:1, labels = c("gray", "red"))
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
dat$COLOR2 <- dat$COLOR2 / -2 # -0.5 = gray, 0.5 = red

#' **Homogeneity of variances**
leveneTest(score ~ COLOR, data = dat)
leveneTest(score ~ SEX, data = dat)

#' **t-tests for mean differences**
t.test(score ~ COLOR, data = dat, alternative = "greater", var.equal = TRUE)

#' **Equivalence test for color**
TOSTtwo(m1  = mean(dat$score[dat$COLOR == "gray"]),
        m2  = mean(dat$score[dat$COLOR == "red"]),
        sd1 = mean(dat$score[dat$COLOR == "gray"]),
        sd2 = mean(dat$score[dat$COLOR == "red"]),
        n1  = sum(dat$COLOR == "gray"),
        n2  = sum(dat$COLOR == "red"),
        low_eqbound_d = 0.47,
        high_eqbound_d = 1.00,
        var.equal = TRUE)

#' **2x2 ANOVA for color and sex**
(mod1 <- Anova(lm(score ~ COLOR2 * SEX2, data = dat), type = "III"))
eta_sq(mod1, partial = TRUE, ci.lvl = .95)
rm(mod1)

#' **Cohen's d**
cohen.d(select(dat, score, COLOR2), "COLOR2")
cohen.d(select(dat, score, SEX), "SEX")
coef(fit <- lm(scale(score) ~ COLOR2 * SEX2, data = dat))
confint(fit)

#' **Descriptives**
group_by(dat, COLOR) %>%
        summarize(M = mean(score), SD = sd(score))
filter(dat, !is.na(SEX)) %>% group_by(SEX) %>%
        summarize(M = mean(score), SD = sd(score))

