@echo off
setlocal
cd /d C:\Users\34206\Desktop\EasyDictHarmonyOS
"D:\DevEco\jbr\bin\java.exe" -jar "D:\DevEco\sdk\default\openharmony\toolchains\lib\hap-sign-tool.jar" sign-app -mode localSign -keyAlias easydict -keyPwd 123456 -keystoreFile signature\ohtest.p12 -keystorePwd 123456 -appCertFile signature\easydict.cer -profileFile signature\easydict.p7b -inFile entry\build\default\outputs\default\entry-default-unsigned.hap -signAlg SHA256withECDSA -outFile signature\easydict-signed.hap
