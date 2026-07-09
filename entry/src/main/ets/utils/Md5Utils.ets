import { cryptoFramework } from '@kit.CryptoArchitectureKit'
import { buffer } from '@kit.ArkTS'

/**
 * MD5 工具，对齐 Android EncryptUtils.encryptMD5ToString（小写十六进制）
 */
export class Md5Utils {
  static async md5Hex(input: string): Promise<string> {
    const md = cryptoFramework.createMd('MD5')
    const data = new Uint8Array(buffer.from(input, 'utf-8').buffer)
    await md.update({ data: data })
    const digest = await md.digest()
    const bytes = digest.data
    let hex = ''
    for (let i = 0; i < bytes.length; i++) {
      hex += bytes[i].toString(16).padStart(2, '0')
    }
    return hex
  }
}
