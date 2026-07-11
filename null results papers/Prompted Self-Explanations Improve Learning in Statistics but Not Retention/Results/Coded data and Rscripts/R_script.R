# Create a new R project in a directory of your choice.

# Set your working directory.

# If necessary, install the packages "psych" and "multcomp".

# Activate "psych" and "multcomp".

library(psych)

library(multcomp)

# Get the data as a .csv file and put it in your working directory.

# Read the .csv file.

data <- read.csv("./data.csv")

# Look at the data.

View(data)


# If you wish to create an output file, then send the output to "Statistics_(SE)_output.txt", or to a filename of your 
# choice with the sink() command. If you wish to see the output in the console, then remove or 
# comment out the sink() command.

sink("./Statistics_(SE)_output.txt")

# Check the structure of the data - at this point the variable "sub" will be integer.
str(data)

# Change the variable "sub" to a factor.
data$sub <- factor(data$sub)

# Check the structure of the data again - now "sub" should be a factor.
str(data)


# Create the condition by time interaction variable "ct".
data$ct <- with(data,interaction(cond, time))

# Look at the data again - now "ct" should be there.
View(data)

# Attach the data to do the analyses.
attach(data)

# CHECKING FOR ANY ORDER EFFECTS
# Check for any order effects with a three factor anova.
# If there is a main effect of order, or any interaction involving order, then just report those effects,
# but leave any further investigation of them to future research. 
# Regardless of whether or not there are such effects, continue with the following analyses.
three_factor_anova <- aov(pa_test ~ order*cond*time + Error(sub/time))
summary(three_factor_anova)



# CHECKING FOR AN EFFECT OF TIME OR CONDITION BY TIME INTERACTION TO JUSTIFY THE CONTRASTS TO FOLLOW
# First, look at the means, sd's, and n's of the condition by time cells.

aggregate(pa_test ~ ct, data, mean)
aggregate(pa_test ~ ct, data, sd)
aggregate(pa_test ~ ct, data, length)

# Do an omnibus test for the two factor anova to follow.
# If there are no significant differences, then all of the analyses that follow are exploratory.
# If there are significant differences, then continue with the following analyses to attempt to test 
# the primary confirmatory hypothesis.
omnibus_test <- aov(pa_test ~ ct)
summary(omnibus_test)


# Do the two factor anova.
two_factor_anova <- aov(pa_test ~ cond*time + Error(sub/time))
summary(two_factor_anova)


# CHECKING FOR LEARNING TO JUSTIFY CHECKING FOR RETENTION
# If there is only a main effect of time, but no interaction, then check for learning with one contrast between pretest
# and posttest, and it is not necessary to consider the results of the multiple contrasts for learning below.
# Start by getting the means for each level of time.
levels(time)
aggregate(pa_test ~ time, data, mean)

# Do the one contrast to check for learning.
contrast_learning_both_conds <- c(-1, 1, 0)
output_learn_both <- lm(pa_test ~ time -1, data=data)
summary(glht(output_learn_both, linfct = mcp(time = contrast_learning_both_conds)))



# If there is a cond by time interaction (regardless of whether there is also a main effect of time or not), then
# it is necessary to consider the results of the following multiple contrasts to test for learning.
# Start by getting the means for the condition by time cells
levels(ct)
aggregate(pa_test ~ cond + time, data, mean)


# Do two multiple contrasts to check for learning separately in each condition
contrast_learning_RS <- c(-1,0,1,0,0,0)
contrast_learning_SE <- c(0,-1,0,1,0,0)
contrasts_learning_each_cond <- rbind(contrast_learning_RS, contrast_learning_SE)
output_learn_each <- lm(pa_test ~ ct -1, data=data)
summary(glht(output_learn_each, linfct = mcp(ct = contrasts_learning_each_cond)))


# CHECKING FOR RETENTION
# If there is only a main effect of time, but no interaction, check for retention with one contrast.
# Start by getting the means for each level of time again.
levels(time)
aggregate(pa_test ~ time, data, mean)


# Do the one contrast to check for retention.
contrast_retention_both_conds <- c(0, 1, -1)
output_retain_both <- lm(pa_test ~ time -1, data=data)
summary(glht(output_retain_both, linfct = mcp(time = contrast_retention_both_conds)))


# If there were a cond by time interaction, and the previous contrast(s) showed learning in both conditions,
# then do one contrast to test the primary confirmatory hypothesis
# by comparing the performance between the two conditions just at the retention test level of time.
# Start by getting the means for the condition by time cells again.
levels(ct)
aggregate(pa_test ~ cond + time, data, mean)


# Do a contrast comparing conditions only at the retention test level of time.
contrast_between_conds_at_retention <- c(0, 0, 0, 0, -1, 1)
output_conds_at_retention <- lm(pa_test ~ ct -1, data=data)
summary(glht(output_conds_at_retention, linfct = mcp(ct = contrast_between_conds_at_retention)))


sink()
