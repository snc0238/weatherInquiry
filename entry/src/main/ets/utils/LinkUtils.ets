import { common, Want } from '@kit.AbilityKit'
import { router } from '@kit.ArkUI'
import { ShareUtils } from './ShareUtils'

/**
 * 链接打开工具：
 * - 开启"应用内浏览器" -> 应用内 WebPage
 * - 关闭 -> 调用系统浏览器打开
 */
export class LinkUtils {
  static async open(context: common.UIAbilityContext, url: string): Promise<void> {
    const inApp: boolean = await ShareUtils.getBoolean(ShareUtils.KEY_APP_BROWSER_ENABLED, true)
    if (inApp) {
      router.pushUrl({ url: 'pages/WebPage', params: { url: url } })
    } else {
      const want: Want = {
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: url
      }
      try {
        await context.startAbility(want)
      } catch (e) {
        // 无系统浏览器时兜底：应用内打开
        router.pushUrl({ url: 'pages/WebPage', params: { url: url } })
      }
    }
  }
}
