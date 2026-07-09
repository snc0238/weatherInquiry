import { router, promptAction } from '@kit.ArkUI'
import { GrammarCheckViewModel } from '../viewmodel/GrammarCheckViewModel'
import { LOAD_INIT, LOAD_LOADING, LOAD_SUCCESS, LOAD_FAILED } from '../utils/Constants'
import { GrammarSentFeedback, GrammarErrorPosInfo } from '../model/DictData'

class SegPart {
  text: string = ''
  err: boolean = false

  constructor(text: string, err: boolean) {
    this.text = text
    this.err = err
  }
}

/**
 * 语法检查页面
 */
@Entry
@Component
struct GrammarCheckPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State viewModel: GrammarCheckViewModel = new GrammarCheckViewModel()
  @State inputText: string = ''
  @State showResult: boolean = false

  async doCheck(): Promise<void> {
    if (!this.inputText.trim()) return
    this.viewModel.inputText = this.inputText
    this.showResult = true
    await this.viewModel.checkGrammar()
    if (this.viewModel.loadState === LOAD_FAILED) {
      // 对齐 Android：失败弹 toast 并退回输入界面
      promptAction.showToast({ message: '加载失败', duration: 2000 })
      this.showResult = false
    }
  }

  /**
   * 将 rawSent 按 errorPosInfos 切分为普通段 / 错误段，用于高亮错误块
   */
  buildSegments(item: GrammarSentFeedback): SegPart[] {
    const raw: string = item.rawSent ?? ''
    const infos: GrammarErrorPosInfo[] = (item.errorPosInfos ?? []).slice()
      .filter((e: GrammarErrorPosInfo) => e.startPos !== undefined && e.endPos !== undefined)
      .sort((a: GrammarErrorPosInfo, b: GrammarErrorPosInfo) => (a.startPos ?? 0) - (b.startPos ?? 0))
    const parts: SegPart[] = []
    let cursor = 0
    for (const info of infos) {
      const start = info.startPos ?? 0
      const end = info.endPos ?? 0
      if (start < cursor || start > raw.length || end > raw.length || end <= start) {
        continue
      }
      if (start > cursor) {
        parts.push(new SegPart(raw.substring(cursor, start), false))
      }
      parts.push(new SegPart(raw.substring(start, end), true))
      cursor = end
    }
    if (cursor < raw.length) {
      parts.push(new SegPart(raw.substring(cursor), false))
    }
    if (parts.length === 0) {
      parts.push(new SegPart(raw, false))
    }
    return parts
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text('语法检查')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ left: 12 })
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })

      if (this.showResult) {
        this.buildResultView()
      } else {
        this.buildInputView()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }

  @Builder
  buildInputView() {
    Column() {
      Column() {
        TextArea({ text: this.inputText, placeholder: '输入要检查的文本' })
          .width('100%')
          .layoutWeight(1)
          .fontSize(15)
          .padding(16)
          .backgroundColor(Color.Transparent)
          .onChange((value: string) => {
            this.inputText = value
          })

        Column() {
          Divider()
            .height(0.5)
            .color($r('app.color.color_divider'))
            .margin({ left: 16, right: 16 })

          Row() {
            Blank()

            Button() {
              Row() {
                Text('检查')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
              }
            }
            .height(48)
            .padding({ left: 20, right: 20 })
            .backgroundColor(this.themePrimary)
            .borderRadius(24)
            .margin({ right: 16 })
            .onClick(async () => {
              await this.doCheck()
            })
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor($r('app.color.color_bg_secondary'))
      .borderRadius(12)
      .margin({ left: 16, right: 16 })
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  buildResultView() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
      if (this.viewModel.loadState === LOAD_LOADING) {
        Column() {
          LoadingProgress()
            .width(36).height(36)
            .color(this.themePrimary)
          Text('检查中...')
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 8 })
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // 原文
            Column() {
              Text(this.viewModel.inputText)
                .fontSize(15)
                .fontColor($r('app.color.color_text_primary'))
                .lineHeight(22)
                .padding(16)
                .width('100%')
            }
            .width('100%')
            .backgroundColor($r('app.color.color_bg_secondary'))
            .borderRadius(12)
            .margin({ bottom: 12 })

            // 错误句子列表 / 无错误提示
            if (this.viewModel.errorSentFeedback.length > 0) {
              ForEach(this.viewModel.errorSentFeedback,
                (item: GrammarSentFeedback, _idx: number) => {
                  this.ErrorSentCard(item)
                },
                (_item: GrammarSentFeedback, idx: number) => idx.toString()
              )
            } else {
              Row() {
                Image($r('app.media.ic_suggest_search'))
                  .width(20).height(20)
                  .fillColor(this.themePrimary)
                  .margin({ right: 10 })
                Text('未发现语法错误')
                  .fontSize(15)
                  .fontColor($r('app.color.color_text_primary'))
              }
              .width('100%')
              .padding(16)
              .backgroundColor($r('app.color.color_bg_secondary'))
              .borderRadius(12)
              .margin({ bottom: 12 })
              .justifyContent(FlexAlign.Center)
            }

            // 修改后的完整文本
            if (this.viewModel.correctedEssay) {
              Column() {
                Text(this.viewModel.correctedEssay)
                  .fontSize(15)
                  .fontColor($r('app.color.color_text_primary'))
                  .lineHeight(22)
                  .padding(16)
                  .width('100%')
              }
              .width('100%')
              .backgroundColor($r('app.color.color_bg_secondary'))
              .borderRadius(12)
              .margin({ bottom: 12 })
            }

            Blank().height(80)
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      }
      .width('100%')
      .height('100%')

      // 「重新输入」按钮移到右下角
      Button() {
        Row() {
          Image($r('sys.symbol.chevron_left'))
            .width(16).height(16)
            .fillColor(Color.White)
          Text('重新输入')
            .fontSize(14)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 4 })
        }
      }
      .height(44)
      .padding({ left: 18, right: 18 })
      .backgroundColor(this.themePrimary)
      .borderRadius(22)
      .shadow({ radius: 8, color: '#33000000', offsetY: 2 })
      .margin({ right: 16, bottom: 24 })
      .onClick(() => { this.showResult = false })
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  ErrorSentCard(item: GrammarSentFeedback) {
    Column() {
      // 原句（错误块高亮）
      Text() {
        ForEach(this.buildSegments(item), (seg: SegPart, _i: number) => {
          Span(seg.text)
            .fontColor(seg.err
              ? this.themePrimary
              : $r('app.color.color_text_primary'))
        }, (seg: SegPart, i: number) => i.toString() + seg.text)
      }
      .fontSize(15)
      .lineHeight(22)
      .width('100%')

      // 正确用法
      Text(`正确用法：${item.correctedSent ?? ''}`)
        .fontSize(14)
        .fontColor($r('app.color.color_text_primary'))
        .lineHeight(20)
        .width('100%')
        .margin({ top: 10 })

      // 原因
      if (item.errorPosInfos && item.errorPosInfos.length > 0 && item.errorPosInfos[0].reason) {
        Text(`原因：${item.errorPosInfos[0].reason}`)
          .fontSize(13)
          .fontColor($r('app.color.color_text_secondary'))
          .lineHeight(19)
          .width('100%')
          .margin({ top: 8 })
      }

      // 修改建议
      if (item.errorPosInfos && item.errorPosInfos.length > 0) {
        Text(`修改建议：${item.errorPosInfos[0].orgChunk ?? ''} → ${item.errorPosInfos[0].correctChunk ?? ''}`)
          .fontSize(13)
          .fontColor($r('app.color.color_text_secondary'))
          .lineHeight(19)
          .width('100%')
          .margin({ top: 6 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .backgroundColor($r('app.color.color_bg_secondary'))
    .borderRadius(12)
    .margin({ bottom: 12 })
  }
}

