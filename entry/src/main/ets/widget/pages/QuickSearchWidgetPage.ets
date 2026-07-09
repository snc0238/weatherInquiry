/**
 * 快速查词桌面卡片 UI
 */
@Entry
@Component
struct QuickSearchWidgetPage {
  @LocalStorageProp('title') title: string = '快速查词'
  @LocalStorageProp('hint') hint: string = '点击查词'

  build() {
    Stack() {
      Column() {
        Text(this.title)
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
        Text(this.hint)
          .fontSize(12)
          .fontColor(Color.White)
          .opacity(0.7)
          .margin({ top: 8 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .borderRadius(16)
    .linearGradient({
      angle: 135,
      colors: [['#1E90FF', 0], ['#1565C0', 1]]
    })
  }
}
