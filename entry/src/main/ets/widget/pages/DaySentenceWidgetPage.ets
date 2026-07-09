/**
 * 每日一句桌面卡片 UI
 */
@Entry
@Component
struct DaySentenceWidgetPage {
  @LocalStorageProp('content') content: string = '每日一句'
  @LocalStorageProp('note') note: string = ''
  @LocalStorageProp('date') date: string = ''

  build() {
    Stack() {
      Column() {
        Text(this.content)
          .fontSize(14)
          .fontColor(Color.White)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('90%')

        if (this.note) {
          Text(this.note)
            .fontSize(11)
            .fontColor(Color.White)
            .opacity(0.8)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('90%')
            .margin({ top: 6 })
        }

        Text(this.date)
          .fontSize(10)
          .fontColor(Color.White)
          .opacity(0.5)
          .margin({ top: 8 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .padding(12)
    }
    .width('100%')
    .height('100%')
    .borderRadius(16)
    .linearGradient({
      angle: 135,
      colors: [['#FF6B6B', 0], ['#EE5A24', 1]]
    })
  }
}
