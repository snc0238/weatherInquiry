import json, os, shutil, subprocess, sys

DEVECO = r"D:\DevEco"
JAVA = DEVECO + r"\jbr\bin\java.exe"
KEYTOOL = DEVECO + r"\jbr\bin\keytool.exe"
LIB = DEVECO + r"\sdk\default\openharmony\toolchains\lib"
TOOL = LIB + r"\hap-sign-tool.jar"
PROJ = r"C:\Users\34206\Desktop\EasyDictHarmonyOS"
SIGN = PROJ + r"\signature"
UDID = "454D55057494E058383608C2C736522F649EBA16C495CEB12BB9600000000000"
BUNDLE = "com.qxtao.easydict"
PWD = "123456"

os.makedirs(SIGN, exist_ok=True)
ohtest = SIGN + r"\ohtest.p12"
shutil.copy(LIB + r"\OpenHarmony.p12", ohtest)

def run(args, label):
    print("\n=== " + label + " ===")
    p = subprocess.run(args, capture_output=True, text=True)
    print("EXIT", p.returncode)
    if p.stdout: print(p.stdout[-2000:])
    if p.returncode != 0 and p.stderr: print("STDERR", p.stderr[-2000:])
    return p.returncode

def jar(*a): return [JAVA, "-jar", TOOL, *a]

# 1. app keypair
run(jar("generate-keypair", "-keyAlias", "easydict", "-keyAlg", "ECC",
        "-keySize", "NIST-P-256", "-keyPwd", PWD,
        "-keystoreFile", ohtest, "-keystorePwd", PWD), "generate-keypair")

# 2. export CA cert chain to PEM
run([KEYTOOL, "-exportcert", "-rfc", "-alias", "openharmony application root ca",
     "-keystore", ohtest, "-storepass", PWD, "-file", SIGN + r"\rootca.cer"], "export rootca")
run([KEYTOOL, "-exportcert", "-rfc", "-alias", "openharmony application ca",
     "-keystore", ohtest, "-storepass", PWD, "-file", SIGN + r"\subca.cer"], "export subca")

# 3. app cert chain issued by OpenHarmony Application CA
appcert = SIGN + r"\easydict.cer"
run(jar("generate-app-cert", "-keyAlias", "easydict", "-keyPwd", PWD,
        "-issuer", "C=CN,O=OpenHarmony,OU=OpenHarmony Team,CN=OpenHarmony Application CA",
        "-issuerKeyAlias", "openharmony application ca", "-issuerKeyPwd", PWD,
        "-subject", "C=CN,O=OpenHarmony,OU=OpenHarmony Team,CN=EasyDict Debug",
        "-keystoreFile", ohtest, "-keystorePwd", PWD,
        "-signAlg", "SHA256withECDSA", "-outForm", "certChain",
        "-rootCaCertFile", SIGN + r"\rootca.cer", "-subCaCertFile", SIGN + r"\subca.cer",
        "-validity", "3650", "-outFile", appcert), "generate-app-cert")

# 4. build debug profile from template
with open(LIB + r"\UnsgnedDebugProfileTemplate.json", "r", encoding="utf-8") as f:
    prof = json.load(f)
with open(appcert, "r", encoding="utf-8") as f:
    chain = f.read()
# leaf (app) certificate = first cert block
begin = chain.index("-----BEGIN CERTIFICATE-----")
end = chain.index("-----END CERTIFICATE-----") + len("-----END CERTIFICATE-----")
leaf = chain[begin:end] + "\n"
prof["bundle-info"]["bundle-name"] = BUNDLE
prof["bundle-info"]["developer-id"] = "OpenHarmony"
prof["bundle-info"]["development-certificate"] = leaf
prof["bundle-info"]["apl"] = "normal"
prof["bundle-info"]["app-feature"] = "hos_normal_app"
prof["validity"] = {"not-before": 1610519532, "not-after": 2547283532}
prof["debug-info"]["device-ids"] = [UDID]
prof["debug-info"]["device-id-type"] = "udid"
profjson = SIGN + r"\easydict_profile.json"
with open(profjson, "w", encoding="utf-8") as f:
    json.dump(prof, f, ensure_ascii=False, indent=2)
print("\nprofile written", profjson)

# 5. sign profile -> p7b
p7b = SIGN + r"\easydict.p7b"
run(jar("sign-profile", "-keyAlias", "openharmony application profile debug",
        "-signAlg", "SHA256withECDSA", "-mode", "localSign",
        "-profileCertFile", LIB + r"\OpenHarmonyProfileDebug.pem",
        "-inFile", profjson,
        "-keystoreFile", LIB + r"\OpenHarmony.p12", "-keystorePwd", PWD, "-keyPwd", PWD,
        "-outFile", p7b), "sign-profile")

print("\nDONE. Artifacts in", SIGN)
for fn in os.listdir(SIGN):
    print("  ", fn, os.path.getsize(os.path.join(SIGN, fn)))
