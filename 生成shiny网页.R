
#shiny 发布部署 一共 3步


#运行之前，注意检查server 和Ui 两个文件,要和代码保持一致

#1.去 https://www.shinyapps.io/ 用google账号注册登录

#2.进入 https://www.shinyapps.io/admin/#/dashboard 个人主页面

#3.个人页面，查看token

#部署方法，在Rstudio
library(rsconnect)

# 自己的密钥

rsconnect::setAccountInfo(name='hjturology',
                          token='1D2E171A9E6989ABC2CAD74F4FD87C26',
                          secret='lcYIJYpG7P1qEHtLqI9JGPrQX22QDM3o0PnYUOS0')

options(encoding = "UTF-8")
#deployApp()

# 当前app的 名字
rsconnect::deployApp("D:\\R work\\TO\\TOshinyweb\\TextbookOutcome")#文件夹名称

