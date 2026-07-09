import { notificationManager } from '@kit.NotificationKit'
import { wantAgent, common } from '@kit.AbilityKit'

const QUICK_SEARCH_NOTIFICATION_ID = 1

/**
 * 通知工具类
 * 对应 Android QuickSearchReceiver：常驻（ongoing）通知，点击拉起查词输入页面。
 */
export class NotificationUtils {
  /**
   * 请求通知授权
   */
  static async requestEnable(context: common.UIAbilityContext): Promise<void> {
    try {
      await notificationManager.requestEnableNotification(context)
    } catch (e) {
      console.error(`requestEnableNotification failed: ${JSON.stringify(e)}`)
    }
  }

  /**
   * 发布常驻的快速查词通知，点击跳转 QuickSearchPage
   */
  static async publishQuickSearch(context: common.UIAbilityContext): Promise<void> {
    try {
      const wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [{
          bundleName: context.abilityInfo.bundleName,
          abilityName: context.abilityInfo.name,
          parameters: { targetPage: 'pages/QuickSearchPage' }
        }],
        actionType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0,
        actionFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      }
      const agent = await wantAgent.getWantAgent(wantAgentInfo)
      const request: notificationManager.NotificationRequest = {
        id: QUICK_SEARCH_NOTIFICATION_ID,
        isOngoing: true,
        isUnremovable: true,
        tapDismissed: false,
        wantAgent: agent,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: '易词典',
            text: '点击快速查词'
          }
        }
      }
      await notificationManager.publish(request)
    } catch (e) {
      console.error(`publishQuickSearch failed: ${JSON.stringify(e)}`)
    }
  }

  /**
   * 取消快速查词通知
   */
  static async cancelQuickSearch(): Promise<void> {
    try {
      await notificationManager.cancel(QUICK_SEARCH_NOTIFICATION_ID)
    } catch (e) {
      console.error(`cancelQuickSearch failed: ${JSON.stringify(e)}`)
    }
  }
}
