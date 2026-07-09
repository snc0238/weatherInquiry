/**
 * 通用 UI 组件
 * 对应 Android 自定义组件：LoadingView, LoadFailedView, ExpandableTextView, ProgressView
 */

/**
 * 加载中组件 - 对应 LoadingView
 */
@Component
export struct LoadingView {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @Prop message: string = '加载中...'
  @Prop size: number = 36

  build() {
    Column() {
      LoadingProgress()
        .width(this.size)
        .height(this.size)
        .color(this.themePrimary)
      Text(this.message)
        .fontSize(14)
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ top: 12 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * 加载失败组件 - 对应 LoadFailedView
 */
@Component
export struct LoadFailedView {
  @Prop message: string = '加载失败，点击重试'
  onRetry?: () => void

  build() {
    Column() {
      Image($r('sys.symbol.exclamationmark_triangle'))
        .width(48)
        .height(48)
        .fillColor($r('app.color.color_text_hint'))
      Text(this.message)
        .fontSize(15)
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ top: 12 })
      Button('重试')
        .margin({ top: 16 })
        .fontSize(14)
        .onClick(() => {
          if (this.onRetry) {
            this.onRetry()
          }
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (this.onRetry) {
        this.onRetry()
      }
    })
  }
}

/**
 * 空数据组件 - 对应空状态视图
 */
@Component
export struct EmptyView {
  @Prop message: string = '暂无数据'
  @Prop icon: Resource = $r('sys.symbol.tray')
  @Prop iconSize: number = 64

  build() {
    Column() {
      Image(this.icon)
        .width(this.iconSize)
        .height(this.iconSize)
        .fillColor($r('app.color.color_text_hint'))
      Text(this.message)
        .fontSize(15)
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ top: 12 })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }
}

/**
 * 可展开文本组件 - 对应 Android ExpandableTextView
 */
@Component
export struct ExpandableTextView {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @Prop text: string = ''
  @Prop maxLines: number = 3
  @State isExpanded: boolean = false

  build() {
    Column() {
      Text(this.text)
        .fontSize(14)
        .fontColor($r('app.color.color_text_primary'))
        .maxLines(this.isExpanded ? undefined : this.maxLines)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(22)

      if (this.text.length > 100) {
        Text(this.isExpanded ? '收起' : '展开全部')
          .fontSize(13)
          .fontColor(this.themePrimary)
          .margin({ top: 4 })
          .onClick(() => {
            this.isExpanded = !this.isExpanded
          })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

/**
 * 进度条组件 - 对应 ProgressView
 */
@Component
export struct ProgressViewComponent {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @Prop current: number = 0
  @Prop total: number = 100
  @Prop showText: boolean = true

  build() {
    Row() {
      Progress({ value: this.current, total: this.total, type: ProgressType.Linear })
        .layoutWeight(1)
        .color(this.themePrimary)
      if (this.showText) {
        Text(`${this.current}/${this.total}`)
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
          .margin({ left: 8 })
      }
    }
    .width('100%')
  }
}

/**
 * 垂直滚动文本视图 - 对应 VerticalScrollTextView
 */
@Component
export struct VerticalScrollTextView {
  @Prop text: string = ''
  @Prop maxLines: number = 6

  build() {
    Scroll() {
      Text(this.text)
        .fontSize(15)
        .fontColor($r('app.color.color_text_primary'))
        .lineHeight(22)
        .width('100%')
    }
    .height(140)
    .scrollBar(BarState.Off)
    .clip(true)
  }
}
