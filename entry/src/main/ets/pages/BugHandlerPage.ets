import { router } from '@kit.ArkUI'
import { ClipboardUtils } from '../utils/ClipboardUtils'

/**
 * 错误信息展示页面
 * 对应 Android activity_bug_handler.xml
 */
@Entry
@Component
struct BugHandlerPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State errorMessage: string = ''
  @State deviceInfo: string = ''

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>
    if (params && params['error']) {
      this.errorMessage = params['error'] as string
    }
    if (params && params['deviceInfo']) {
      this.deviceInfo = params['deviceInfo'] as string
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text('崩溃日志')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ left: 12 })
          .layoutWeight(1)
        Image($r('sys.symbol.share'))
          .width(22).height(22)
          .fillColor($r('app.color.color_text_secondary'))
          .margin({ right: 16 })
          .onClick(() => {
            ClipboardUtils.copy(this.errorMessage)
          })
        Text('复制')
          .fontSize(14)
          .fontColor(this.themePrimary)
          .onClick(() => {
            ClipboardUtils.copy(this.errorMessage)
          })
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })

      Divider()

      Scroll() {
        Column() {
          Text('⚠️')
            .fontSize(48)
            .margin({ top: 24 })

          Text('应用遇到了一个错误')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_text_primary'))
            .margin({ top: 12 })

          Text('请将以下错误信息复制并发送给开发者')
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 8 })

          if (this.deviceInfo) {
            Text(this.deviceInfo)
              .fontSize(12)
              .fontColor($r('app.color.color_text_hint'))
              .margin({ top: 16 })
              .width('90%')
              .textAlign(TextAlign.Center)
          }

          Text(this.errorMessage)
            .fontSize(12)
            .fontColor($r('app.color.color_text_primary'))
            .fontFamily('monospace')
            .padding({ top: 16, bottom: 16, left: 20, right: 20 })
            .width('100%')
            .textAlign(TextAlign.Start)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)

      Row() {
        Button('复制错误信息')
          .fontSize(14)
          .height(40)
          .layoutWeight(1)
          .backgroundColor($r('app.color.color_bg_secondary'))
          .fontColor($r('app.color.color_text_primary'))
          .onClick(() => {
            ClipboardUtils.copy(this.errorMessage)
          })
        Button('重新启动')
          .fontSize(14)
          .height(40)
          .layoutWeight(1)
          .margin({ left: 12 })
          .backgroundColor(this.themePrimary)
          .fontColor(Color.White)
          .onClick(() => {
            router.clear()
            router.replaceUrl({ url: 'pages/Index' })
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }
}
