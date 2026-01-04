


library(gbm)
#
library(glmnet)
library(caret)
library(ggplot2)
library(pROC)
library(ggforce)
library(shiny)
library(gridExtra)

setwd("D:\\R work\\TO\\TOshinyweb")

var=c("Result","GHypertension","GAnumber","GScr","HLB","HLDR","FSDM","SNGWHFS","GICUTIME","CIT","firstorderMaximum", "glszmLowGrayLevelZoneEmphasis.2","glcmAutocorrelation.6", "glcmJointAverage.6",  "glcmSumAverage.6", "glcmIdmn.7", "firstorderMaximum.9","firstorderRange.9","firstorderMaximum.13"  )


data=read.csv("data.csv",header = T,encoding = "GBK")
colnames(data)

data$Result = factor(data$Result,levels = c(0,1),labels = c('No','Yes'))

set.seed(62)
inTrain = createDataPartition(y=data[,"Result"], p=0.70, list=F)
traindata = data[inTrain,]
testdata = data[-inTrain,]


dev = traindata[,var]


set.seed(520)
train.control <- trainControl(method = 'repeatedcv',
                              number = 10, 
                              repeats = 5, 
                              classProbs = TRUE, 
                              summaryFunction = twoClassSummary)

#此部分修改自己模型的参数
gbm.tune.grid = expand.grid(n.trees = 100, interaction.depth = 2,shrinkage = 0.01, n.minobsinnode = 5)



# set.seed(52)
# model = train(Result~.,
#             data = dev,
#             tuneGrid = gbm.tune.grid,  #修改自己模型的参数  也就是————.tune.grid
#             metric='ROC',
#             method= "gbm",            #修改自己模型的算法
#             trControl=train.control)

# save(model,file = "model.RData")
load("model.RData")

###############################################################
vaddata = data.frame(
  GHypertension = input$GHypertension,
  GAnumber = input$GAnumber,
  GScr = input$GScr,
  HLB = input$HLB,
  HLDR = input$HLDR,
  FSDM = input$FSDM,
  SNGWHFS = input$SNGWHFS,
  GICUTIME = input$GICUTIME,
  CIT = input$CIT,
  firstorderMaximum = input$firstorderMaximum,
  glszmLowGrayLevelZoneEmphasis.2 = input$glszmLowGrayLevelZoneEmphasis.2,
  glcmAutocorrelation.6 = input$glcmAutocorrelation.6,
  glcmJointAverage.6 = input$glcmJointAverage.6,
  glcmSumAverage.6 = input$glcmSumAverage.6,
  glcmIdmn.7 = input$glcmIdmn.7,
  firstorderMaximum.9 = input$firstorderMaximum.9,
  firstorderRange.9 = input$firstorderRange.9,
  firstorderMaximum.13 = input$firstorderMaximum.13)

vaddata <- as.data.frame(lapply(vaddata, function(x) {
  if (is.character(x)) {
    return(as.numeric(x))
  }
  return(x)
}))
#######################################################

# vaddata=data.frame(GHypertension = 0, GAnumber = 1, GScr = 55, HLB = 2, HLDR = 2, FSDM = 0, SNGWHFS = 2, GICUTIME = 186, CIT = 6.2, firstorderMaximum = 194.00, glszmLowGrayLevelZoneEmphasis.2 = 0.161464, glcmAutocorrelation.6 = 41.99141, glcmJointAverage.6 = 6.474609, glcmSumAverage.6 = 12.949220, glcmIdmn.7 = 0.984791, firstorderMaximum.9 = 105.30560, firstorderRange.9 = 226.6240, firstorderMaximum.13 = 454.5167)  

test_pro = predict(model, newdata = vaddata, type = 'prob')[2]
test_pro = as.numeric(test_pro[,1])


ratio = c(test_pro*100,(1-test_pro)*100)
disease = c("Textbook Outcome", "non-Textbook Outcome")

A = data.frame(ratio, disease)
A$ratio=round(A$ratio)
ggplot(A)+
  geom_arc_bar(data=A,
               stat = "pie",
               aes(x0=0,y0=0,r0=1,r=2,
                   amount=ratio,fill=disease
               ))+
  theme_bw()+
  theme(
    axis.text = element_blank(),
    axis.title.x = element_blank(),
    axis.title.y = element_blank(),
    panel.background = element_blank(),
    panel.grid.minor.y = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.major = element_blank(),
    plot.background = element_blank(),
    panel.border = element_blank(),
    legend.position = "top",
    legend.text = element_text(size = 25),
    legend.spacing.x = unit(1,"cm"),
    legend.key.width = unit(1, "cm"),
    plot.title = element_text(hjust=0.5,face = "bold",size = 8),
    legend.title = element_blank()
  )+
  #labs(title = "Male individuals")+
  scale_x_continuous(breaks = NULL)+
  scale_y_continuous(breaks = NULL)+
  scale_fill_manual(values=c("#BE1E2D", "#0077B6"),
                    breaks=c("Textbook Outcome", "non-Textbook Outcome"))+
  geom_text(x=0.1, y=0.3, label ="Risk", fontface=2,size=9)+
  geom_text(x=0.1, y=-0.3, label =scales::percent(test_pro, 0.01),
            fontface=2,size=9)
