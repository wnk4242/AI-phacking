#' ---
#' title: "Processing red color (study 4)"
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
dat <- read.csv("rawdata/Color red (study 4).csv")
str(dat)



#'
#' # Recode variables
#'

#' **Knowledge test**

# Response distributions
apply(dat[, paste0("I", 1:12)], 2, table, useNA = "always")

# Scoring
dat$score1 <- ifelse(dat$I1 %in% 2, 1, 0)
dat$score2 <- ifelse(dat$I2 %in% 4, 1, 0)
dat$score3 <- ifelse(dat$I3 %in% 2, 1, 0)
dat$score4 <- ifelse(dat$I4 %in% 3, 1, 0)
dat$score5 <- ifelse(dat$I5 %in% 4, 1, 0)
dat$score6 <- ifelse(dat$I6 %in% 2, 1, 0)
dat$score7 <- ifelse(dat$I7 %in% 3, 1, 0)
dat$score8 <- ifelse(dat$I8 %in% 1, 1, 0)
dat$score9 <- ifelse(dat$I9 %in% 4, 1, 0)
dat$score10 <- ifelse(dat$I10 %in% 1, 1, 0)
dat$score11 <- ifelse(dat$I11 %in% 1, 1, 0)
dat$score12 <- ifelse(dat$I12 %in% 3, 1, 0)
dat$score <- rowSums(dat[, paste0("score", 1:12)])

#' **Item difficulties**
apply(dat[, paste0("score", 1:12)], 2, table, useNA = "always")
round(colMeans(dat[, paste0("score", 1:12)]), 2)

#' **Worries**
apply(dat[, paste0("WORRY", 1:3)], 2, table, useNA = "always")
dat$worry <- rowMeans(dat[, paste0("WORRY", 1:3)])



#'
#' # Filter respondents
#'

#' **Full sample size**
nrow(dat)

#' **Response duration**
dat$dur <- rowSums(dat[, paste0("TIME", 1:12)])
(perc <- quantile(dat$dur / 12, probs = c(.01, .05, .25, .50, .75, .95, .99)))
sum(dat$dur/12 < perc["5%"])

#' **German proficiency**
table(dat$GERMAN, useNA = "always")

#' **Seriousness check**
table(dat$SERIOUS, useNA = "always")

#' **Color vision impairment**
table(dat$ISHIGARA, useNA = "always")
sum((!dat$ISHIGARA %in% c(74, 71)))

#' **Filter cases**
dat$f <- dat$GERMAN %in% c(3, 4) &        # German proficiency
         dat$SERIOUS >= 4 &               # seriousness check
         dat$ISHIGARA %in% c(74, 71) &    # color blindness
         dat$dur / 12 >= perc["5%"]       # response time
rm(perc)
table(dat$f)
round(prop.table(table(dat$f)), 3)
dat <- filter(dat, f)



#'
#' # Descriptive statistics
#'

#' **Sample size**
nrow(dat)

#' **Sex** (1 = male, 2 = female, 3 = other)
table(dat$SEX, useNA = "always")
round(prop.table(table(dat$SEX, useNA = "always")), 3)

#' **Age**
describe(dat$AGE)

#' **Education** (1 = Hauptschule, 2 = Realschule, 3 = Abitur, 4 = anderes)
table(dat$EDUC, useNA = "always")
round(prop.table(table(dat$EDUC)), 3)

#' **German proficiency** (1 = very bad, 4 = very good)
table(dat$GERMAN)
round(prop.table(table(dat$GERMAN)), 3)

#' **Seriousness check** (1 = not true at all, 5 = completely true)
table(dat$SERIOUS)
round(prop.table(table(dat$SERIOUS)), 3)

#' **Ishigara's test** (correct: 74, red-blue weakness: 21)
table(dat$ISHIGARA)
round(prop.table(table(dat$ISHIGARA)), 3)

#' **Worries**
describe(dat$worry)

#' **Knowledge test**
describe(dat$score)

#' **Colors** (0 = red, 1 = gray)
dat$COLOR <- factor(1 - dat$COLOR, levels = 0:1, labels = c("gray", "red"))
table(dat$COLOR)
round(prop.table(table(dat$COLOR)), 3)



#'
#' # Hypotheses tests for knowledge test
#'

#' **Effect-coding**
dat$SEX2 <- 3 - as.numeric(dat$SEX)
dat$SEX2[dat$SEX2 == 2] <- -1
dat$SEX2 <- dat$SEX2 / 2
dat$SEX2[dat$SEX2 == 0] <- NA
dat$COLOR2 <- as.numeric(dat$COLOR) - 1
dat$COLOR2[dat$COLOR2 == 0] <- -1
dat$COLOR2 <- dat$COLOR2 / -2 # -0.5 = gray, 0.5 = red

#' **Homogeneity tests**
leveneTest(score ~ COLOR, data = dat)
leveneTest(score ~ as.factor(SEX), data = dat)

#' **t-test for mean differences**
t.test(score ~ COLOR, data = dat, alternative = "great", var.equal = TRUE)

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
summary(fit <- lm(scale(score) ~ COLOR2 * SEX2, data = dat))
confint(fit)

#' **Descriptives**
group_by(dat, COLOR) %>%
    summarize(M = mean(score), SD = sd(score))
filter(dat, !is.na(SEX2)) %>% group_by(SEX2) %>%
    summarize(M = mean(score), SD = sd(score))




#'
#' # Hypotheses tests for worries
#'

#' **Homogeneity of variances**
leveneTest(worry ~ COLOR, data = dat)
leveneTest(worry ~ as.factor(SEX), data = dat)

#' **t-test for mean differences**
t.test(worry ~ COLOR, data = dat, alternative = "great", var.equal = TRUE)

#' **2x2 ANOVA for color and sex**
(mod1 <- Anova(lm(worry ~ COLOR2 * SEX2, data = dat), type = "III"))
eta_sq(mod1, partial = TRUE, ci.lvl = .95)
rm(mod1)

#' **Cohen's d**
cohen.d(select(dat, worry, COLOR2), "COLOR2")
cohen.d(select(dat, worry, SEX2), "SEX2")
summary(fit <- lm(scale(worry) ~ COLOR2 * SEX2, data = dat))
confint(fit)

#' **Descriptives**
group_by(dat, COLOR) %>%
    summarize(M = mean(worry, na.rm = TRUE),
             SD = sd(worry, na.rm = TRUE))
filter(dat, !is.na(SEX2)) %>% group_by(SEX2) %>%
    summarize(M = mean(worry, na.rm = TRUE),
              SD = sd(worry, na.rm = TRUE))
