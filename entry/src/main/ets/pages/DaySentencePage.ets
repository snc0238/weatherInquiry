import { router } from '@kit.ArkUI'
import { AudioUtils } from '../utils/AudioUtils'
import { DailySentenceData } from '../database/DailySentenceData'
import { DaySentenceViewModel } from '../viewmodel/DaySentenceViewModel'
import { TimeUtils } from '../utils/TimeUtils'
import { LOAD_LOADING, LOAD_SUCCESS, LOAD_FAILED } from '../utils/Constants'

const MONTHS: string[] = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC']

/**
 * 每日一句页面
 * 对应 Android activity_day_sentence.xml + fragment_day_sentence.xml
 * 顶部右上角菜单：回到今天 / 日期跳转 / 重新加载；左右滑动切换日期
 */
@Entry
@Component
struct DaySentencePage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State viewModel: DaySentenceViewModel = new DaySentenceViewModel(new DailySentenceData())
  @State showFull: boolean = false

  async aboutToAppear(): Promise<void> {
    const dsd = AppStorage.get<DailySentenceData>('dailySentenceData')
    if (dsd) {
      this.viewModel = new DaySentenceViewModel(dsd)
    }
    await this.viewModel.loadDailySentence()
  }

  private dayNum(): string {
    return this.viewModel.currentDate.split('-')[2] ?? ''
  }

  private yearNum(): string {
    return this.viewModel.currentDate.split('-')[0] ?? ''
  }

  private monthName(): string {
    const m = parseInt(this.viewModel.currentDate.split('-')[1] ?? '1')
    return MONTHS[m - 1] ?? ''
  }

  private showDatePicker(): void {
    const parts = this.viewModel.currentDate.split('-')
    const selected = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]))
    DatePickerDialog.show({
      start: new Date(2015, 0, 1),
      end: new Date(),
      selected: selected,
      onDateAccept: (value: Date) => {
        const d = `${value.getFullYear()}-${(value.getMonth() + 1).toString().padStart(2, '0')}-${value.getDate().toString().padStart(2, '0')}`
        this.viewModel.goToDate(d)
      }
    })
  }

  @Builder
  MoreMenu() {
    Menu() {
      MenuItem({ content: '回到今天' })
        .onClick(() => {
          this.viewModel.loadDailySentence(TimeUtils.getTodayDate())
        })
      MenuItem({ content: '日期跳转' })
        .onClick(() => {
          this.showDatePicker()
        })
      MenuItem({ content: '重新加载' })
        .onClick(() => {
          this.viewModel.loadDailySentence(this.viewModel.currentDate, true)
        })
    }
  }

  build() {
    Stack() {
      Column() {
        // 工具栏
        Row() {
          Image($r('app.media.ic_back'))
            .width(24).height(24)
            .fillColor($r('app.color.color_text_primary'))
            .onClick(() => router.back())
          Text('每日一句')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_text_primary'))
            .margin({ left: 12 })
            .layoutWeight(1)
          Image($r('app.media.ic_more'))
            .width(22).height(22)
            .fillColor($r('app.color.color_text_primary'))
            .bindMenu(this.MoreMenu)
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        if (this.viewModel.loadState === LOAD_LOADING) {
          Column() {
            LoadingProgress()
              .width(36).height(36)
              .color(this.themePrimary)
          }
          .width('100%').layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.viewModel.loadState === LOAD_FAILED) {
          Column() {
            Text('加载失败，点击屏幕重试')
              .fontSize(15)
              .fontColor($r('app.color.color_text_secondary'))
          }
          .width('100%').layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.viewModel.loadDailySentence(this.viewModel.currentDate, true)
          })
        } else if (this.viewModel.loadState === LOAD_SUCCESS && this.viewModel.currentSentence) {
          Column() {
            // 图片卡片（填充上方剩余空间）
            Stack({ alignContent: Alignment.BottomEnd }) {
              Image(this.viewModel.getImageUrl())
                .width('100%').height('100%')
                .objectFit(ImageFit.Cover)
                .backgroundColor($r('app.color.color_bg_secondary'))

              Image($r('app.media.ic_unfold'))
                .width(20).height(20)
                .fillColor(Color.White)
                .margin({ right: 16, bottom: 16 })
                .onClick(() => {
                  this.showFull = true
                })
            }
            .layoutWeight(1)
            .width('100%')
            .borderRadius(16)
            .clip(true)
            .margin({ left: 16, right: 16, top: 16 })

            // 内容卡片
            Column() {
              Row() {
                Text(this.dayNum())
                  .fontSize(40)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.color_text_primary'))
                Column() {
                  Text(this.yearNum())
                    .fontSize(13)
                    .fontColor($r('app.color.color_text_primary'))
                  Text(this.monthName())
                    .fontSize(13)
                    .fontColor($r('app.color.color_text_primary'))
                }
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 6, bottom: 4 })

                Blank()

                Image($r('app.media.ic_sound'))
                  .width(24).height(24)
                  .fillColor($r('app.color.color_text_primary'))
                  .onClick(() => {
                    const tts: string = this.viewModel.currentSentence?.tts ?? ''
                    if (tts.length > 0) { AudioUtils.playUrl(tts) }
                    else { AudioUtils.playSentence(this.viewModel.currentSentence?.content ?? '') }
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Bottom)

              Text(this.viewModel.currentSentence.content ?? '')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.color_text_primary'))
                .lineHeight(26)
                .width('100%')
                .margin({ top: 16 })

              if (this.viewModel.currentSentence.note) {
                Text(this.viewModel.currentSentence.note)
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_secondary'))
                  .lineHeight(22)
                  .width('100%')
                  .margin({ top: 8 })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.color_card_bg'))
            .borderRadius(16)
            .margin(16)
          }
          .width('100%')
          .layoutWeight(1)
          .gesture(
            PanGesture({ direction: PanDirection.Horizontal, distance: 30 })
              .onActionEnd((event: GestureEvent) => {
                if (event.offsetX > 60) {
                  this.viewModel.previousDay()
                } else if (event.offsetX < -60) {
                  this.viewModel.nextDay()
                }
              })
          )
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.color_bg_primary'))

      // 全屏图片预览
      if (this.showFull) {
        Column() {
          Image(this.viewModel.getImageUrl())
            .width('100%')
            .objectFit(ImageFit.Contain)
        }
        .width('100%').height('100%')
        .backgroundColor(Color.Black)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.showFull = false
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
