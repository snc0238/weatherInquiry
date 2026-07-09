import { router } from '@kit.ArkUI'
import { webview } from '@kit.ArkWeb'
import { ClipboardUtils } from '../utils/ClipboardUtils'

/**
 * 应用内浏览器页面
 * 对应 Android activity_web.xml
 */
@Entry
@Component
struct WebPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State url: string = ''
  @State title: string = ''
  @State isLoading: boolean = false
  @State progress: number = 0
  private webController: webview.WebviewController = new webview.WebviewController()

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>
    if (params && params['url']) {
      this.url = params['url'] as string
    }
    if (params && params['title']) {
      this.title = params['title'] as string
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text(this.title || '浏览')
          .fontSize(16)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ left: 12 })
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Image($r('sys.symbol.doc'))
          .width(22).height(22)
          .fillColor($r('app.color.color_text_secondary'))
          .margin({ right: 16 })
          .onClick(() => {
            ClipboardUtils.copy(this.url)
          })
        Image($r('sys.symbol.share'))
          .width(22).height(22)
          .fillColor($r('app.color.color_text_secondary'))
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })

      if (this.isLoading) {
        Progress({ value: this.progress, total: 100, type: ProgressType.Linear })
          .width('100%')
          .height(2)
          .color(this.themePrimary)
      }

      Web({ src: this.url, controller: this.webController })
        .width('100%')
        .layoutWeight(1)
        .backgroundColor($r('app.color.color_bg_primary'))
        .onPageBegin(() => {
          this.isLoading = true
          this.progress = 0
        })
        .onProgressChange((event) => {
          if (event) {
            this.progress = event.newProgress
          }
        })
        .onPageEnd(() => {
          this.isLoading = false
          this.progress = 100
        })
        .onTitleReceive((event) => {
          if (event && event.title && !this.title) {
            this.title = event.title
          }
        })
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .overviewModeAccess(true)
        .fileAccess(true)
        .onlineImageAccess(true)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }
}
