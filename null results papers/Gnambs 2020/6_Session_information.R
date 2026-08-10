#' ---
#' title: "Session information"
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

#' **Session information**
sessionInfo()
