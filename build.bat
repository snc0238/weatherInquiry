@echo off
setlocal
set NODE_HOME=D:\DevEco\tools\node
set DEVECO_SDK_HOME=D:\DevEco\sdk
set PATH=%NODE_HOME%;%PATH%
cd /d C:\Users\34206\Desktop\EasyDictHarmonyOS
call D:\DevEco\tools\hvigor\bin\hvigorw.bat assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
