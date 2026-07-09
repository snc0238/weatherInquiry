import { pasteboard } from '@kit.BasicServicesKit'

/**
 * 剪贴板工具类
 */
export class ClipboardUtils {
  /**
   * 复制文本到剪贴板
   */
  static copy(text: string): void {
    const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text)
    pasteboard.getSystemPasteboard().setData(pasteboardData)
  }

  /**
   * 从剪贴板获取文本
   */
  static async paste(): Promise<string> {
    const systemPasteboard = pasteboard.getSystemPasteboard()
    const pasteData = await systemPasteboard.getData()
    const text = pasteData.getPrimaryText()
    return text ?? ''
  }
}
