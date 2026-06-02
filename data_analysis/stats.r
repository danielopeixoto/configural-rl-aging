library(parameters)
library(glmmTMB)
library(lmerTest)
library(mediation)
library(MASS)

setwd(getwd())

######################################## Main results ########################################

#################### Stimuli scores and hit rates ####################

clt_plot <- read.csv("data_analysis/data/clt_plot.csv")
clt_plot$target <- ifelse(clt_plot$features == "AB+" | clt_plot$features == "C+",1,-1)
clt_plot$nfeat <- ifelse(clt_plot$features == "AB+" | clt_plot$features == "AC-",1,-1)
clt_plot$age_group_q <- ifelse(clt_plot$age_group == "YA",0,1)

# Age group controlled
summary(model_parameters(rlm(z_response ~ target*nfeat + age_group_q, data=clt_plot)),digits=3) # Stimuli scores
summary(model_parameters(lmer(hr ~ target*nfeat + age_group_q + (1|participant_str),data=clt_plot)),digits=3) # Hit rates

# Age moderation
summary(model_parameters(rlm(z_response ~ target*nfeat*age_group_q, data=clt_plot)),digits=3) # Stimuli scores
summary(model_parameters(lmer(hr ~ target*nfeat*age_group_q + (1|participant_str), data=clt_plot)),digits=3) # Hit rates

#################### Learning rates ####################

df <- read.csv("data_analysis/data/data_ind.csv")
df$age_group_q <- ifelse(df$age_group == "YA",0,1)

# Configural
summary(model_parameters(rlm(t_alpha_c ~ age_group_q, data=df)),digits=3)

# Elemental
summary(model_parameters(rlm(t_alpha_f ~ age_group_q, data=df)),digits=3)

# Difference
summary(model_parameters(rlm(z_alpha_diff ~ age_group_q, data=df)),digits=3)

#################### Learning rates and lifelong cognitive stimulation ####################

df <- read.csv("data_analysis/data/data_ind.csv")
df <- df[df$age_group == "OA",]
df_c <- df[,c("t_alpha_c","participant_str","CRI")]
df_c$alpha <- df_c$t_alpha_c
df_c$model <- 1
df_c <- df_c[,c("alpha","participant_str","model","CRI")]
df_f <- df[,c("t_alpha_f","participant_str","CRI")]
df_f$alpha <- df_f$t_alpha_f
df_f$model <- -1
df_f <- df_f[,c("alpha","participant_str","model","CRI")]
df_m <- rbind(df_c,df_f)

summary(model_parameters(rlm(alpha ~ CRI*model, data=df_m)),digits=6)

df_corr <- df[,c("CRI","z_alpha_diff")]
df_corr <- na.omit(df_corr)
cor.test(df_corr$z_alpha_diff,df_corr$CRI, method='spearman')


#################### Mediation analysis lifelong cognitive stimulation ####################

df.med <- read.csv("data_analysis/data/data_ind.csv")
df.med$age_group_q <- ifelse(df.med$age_group == "YA",0,1)
df.med <- df.med[,c("age_group_q","CRI","z_alpha_diff")]
df.med <- na.omit(df.med)

fit.directeffect <- rlm(z_alpha_diff ~ age_group_q, df.med)
m.directeffect <- model_parameters(fit.directeffect)
summary(m.directeffect)

fit.mediator <- rlm(CRI ~ age_group_q, df.med)
m.mediator <- model_parameters(fit.mediator)
summary(m.mediator)

fit.dv <- rlm(z_alpha_diff ~ age_group_q + CRI, df.med)
m.dv <- model_parameters(fit.dv)
summary(m.dv)

med.results <- mediation::mediate(fit.mediator, fit.dv, treat="age_group_q", mediator="CRI", robustSE = TRUE, sims=10000)
summary(med.results,digits=6)

mediation.model <- data.frame(Path = c("a","b","c","c'"),
                              Coefficients = c(m.mediator$Coefficient[2],m.dv$Coefficient[3],m.directeffect$Coefficient[2],m.dv$Coefficient[2]),
                              CI_low = c(m.mediator$CI_low[2],m.dv$CI_low[3],m.directeffect$CI_low[2],m.dv$CI_low[2]),
                              CI_high = c(m.mediator$CI_high[2],m.dv$CI_high[3],m.directeffect$CI_high[2],m.dv$CI_high[2]),
                              p = c(m.mediator$p[2],m.dv$p[3],m.directeffect$p[2],m.dv$p[2]))

print(mediation.model)

######################################## Supplementary information ########################################

#################### Reaction times ####################

clt_plot <- read.csv("data_analysis/data/clt_plot.csv")
clt_plot$target <- ifelse(clt_plot$features == "AB+" | clt_plot$features == "C+",1,-1)
clt_plot$nfeat <- ifelse(clt_plot$features == "AB+" | clt_plot$features == "AC-",1,-1)
clt_plot$age_group_q <- ifelse(clt_plot$age_group == "YA",0,1)

# Age group controlled
summary(model_parameters(lmer(rts ~ target*nfeat + age_group_q + (1|participant_str),data=clt_plot)),digits=3) # Reaction times

# Age moderation
summary(model_parameters(lmer(rts ~ target*nfeat*age_group_q + (1|participant_str), data=clt_plot)),digits=3) # Reaction times

#################### Analyses initial threshold, task engagement, and task performance ####################

df <- read.csv("data_analysis/data/data_ind.csv")
df$age_group_q <- ifelse(df$age_group == "YA",0,1)

summary(model_parameters(rlm(clt_fscore ~ clt_att + age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(clt_fscore ~ clt_ithresh + age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(clt_att ~ age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(clt_ithresh ~ age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(clt_att ~ clt_ithresh + age_group_q, data=df)),digits=3)

#################### Analyses learning rate differences and cognition ####################

df <- read.csv("data_analysis/data/data_ind.csv")
df$age_group_q <- ifelse(df$age_group == "YA",0,1)

summary(model_parameters(rlm(t_alpha_c ~ t_alpha_f + age_group_q, data=df)),digits=3)


summary(model_parameters(rlm(wmt_score ~ age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(rmet_cvrt ~ age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(rmrt_hch ~ age_group_q, data=df)),digits=3)

summary(model_parameters(rlm(z_alpha_diff ~ age_group_q + wmt_score, data=df)),digits=3)
summary(model_parameters(rlm(z_alpha_diff ~ age_group_q + rmet_cvrt, data=df)),digits=3)
summary(model_parameters(rlm(z_alpha_diff ~ age_group_q + rmrt_hch, data=df)),digits=3)

summary(model_parameters(rlm(t_alpha_c ~ age_group_q + wmt_score, data=df)),digits=3)
summary(model_parameters(rlm(t_alpha_c ~ age_group_q + rmet_cvrt, data=df)),digits=3)
summary(model_parameters(rlm(t_alpha_c ~ age_group_q + rmrt_hch, data=df)),digits=3)

summary(model_parameters(rlm(t_alpha_f ~ age_group_q + wmt_score, data=df)),digits=3)
summary(model_parameters(rlm(t_alpha_f ~ age_group_q + rmet_cvrt, data=df)),digits=3)
summary(model_parameters(rlm(t_alpha_f ~ age_group_q + rmrt_hch, data=df)),digits=3)

#################### Analyses learning rate differences and demographics ####################

df <- read.csv("data_analysis/data/data_ind.csv")
df$age_group_q <- ifelse(df$age_group == "YA",0,1)

summary(model_parameters(rlm(PC1 ~ age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(PC2 ~ age_group_q, data=df)),digits=3)
summary(model_parameters(rlm(PC3 ~ age_group_q, data=df)),digits=3)

summary(model_parameters(rlm(z_alpha_diff ~ age_group_q + PC1, data=df)),digits=3)
summary(model_parameters(rlm(z_alpha_diff ~ age_group_q + PC2, data=df)),digits=3)
summary(model_parameters(rlm(z_alpha_diff ~ age_group_q + PC3, data=df)),digits=3)

#################### Analyses learning rate differences and demographics ####################

df <- read.csv("data_analysis/data/data_ind.csv")
df <- df[df$age_group == "OA",]
df_c <- df[,c("t_alpha_c","participant_str","GDS_score")]
df_c$alpha <- df_c$t_alpha_c
df_c$model <- 1
df_c <- df_c[,c("alpha","participant_str","model","GDS_score")]
df_f <- df[,c("t_alpha_f","participant_str","GDS_score")]
df_f$alpha <- df_f$t_alpha_f
df_f$model <- -1
df_f <- df_f[,c("alpha","participant_str","model","GDS_score")]
df_m <- rbind(df_c,df_f)

summary(model_parameters(rlm(alpha ~ GDS_score*model, data=df_m)),digits=6)

df_corr <- df[,c("GDS_score","z_alpha_diff")]
df_corr <- na.omit(df_corr)
cor.test(df_corr$z_alpha_diff,df_corr$GDS_score, method='spearman')

#################### Mediation analysis cognitive stimulation ####################

df.med <- read.csv("data_analysis/data/data_ind.csv")
df.med$age_group_q <- ifelse(df.med$age_group == "YA",0,1)
df.med <- df.med[,c("age_group_q","CRI","t_alpha_f")]
df.med <- na.omit(df.med)

fit.directeffect <- rlm(t_alpha_f ~ age_group_q, df.med)
m.directeffect <- model_parameters(fit.directeffect)
summary(m.directeffect)

fit.mediator <- rlm(CRI ~ age_group_q, df.med)
m.mediator <- model_parameters(fit.mediator)
summary(m.mediator)

fit.dv <- rlm(t_alpha_f ~ age_group_q + CRI, df.med)
m.dv <- model_parameters(fit.dv)
summary(m.dv)

med.results <- mediation::mediate(fit.mediator, fit.dv, treat="age_group_q", mediator="CRI", robustSE = TRUE, sims=10000)
summary(med.results)

mediation.model <- data.frame(Path = c("a","b","c","c'"),
                              Coefficients = c(m.mediator$Coefficient[2],m.dv$Coefficient[3],m.directeffect$Coefficient[2],m.dv$Coefficient[2]),
                              CI_low = c(m.mediator$CI_low[2],m.dv$CI_low[3],m.directeffect$CI_low[2],m.dv$CI_low[2]),
                              CI_high = c(m.mediator$CI_high[2],m.dv$CI_high[3],m.directeffect$CI_high[2],m.dv$CI_high[2]),
                              p = c(m.mediator$p[2],m.dv$p[3],m.directeffect$p[2],m.dv$p[2]))

print(mediation.model)

#################### Target duration rationale for modeling ####################

df <- read.csv("data_analysis/data/data_clt.csv")
df <- df[df$car == 1,]
summary(model_parameters(glmmTMB(rew ~ log(threshold) + (1|participant_str),data=df,family='binomial')))
