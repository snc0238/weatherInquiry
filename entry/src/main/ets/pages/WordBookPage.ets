import { router } from '@kit.ArkUI'
import { WordBookData } from '../database/WordBookData'
import { WordBookViewModel } from '../viewmodel/WordBookViewModel'
import { WordBookWord } from '../model/DictData'

class DictRouterParams {
  searchWord: string = ''

  constructor(word: string) {
    this.searchWord = word
  }
}

/**
 * 单词本页面
 * 对应 Android activity_word_book.xml + fragment_word_book_classification.xml + fragment_word_book_detail.xml
 */
@Entry
@Component
struct WordBookPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State viewModel: WordBookViewModel = new WordBookViewModel(new WordBookData())
  @State showCreateDialog: boolean = false
  @State newBookName: string = ''
  @State showWordDetail: boolean = false

  async aboutToAppear(): Promise<void> {
    const wbd = AppStorage.get<WordBookData>('wordBookData')
    if (wbd) {
      this.viewModel = new WordBookViewModel(wbd)
    }
    await this.viewModel.loadWordBookList()
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Image($r('sys.symbol.chevron_left'))
            .width(24).height(24)
            .fillColor($r('app.color.color_text_primary'))
            .onClick(() => {
              if (this.showWordDetail) {
                this.showWordDetail = false
              } else {
                router.back()
              }
            })
          Text(this.showWordDetail ? this.viewModel.currentBookName : '我的单词本')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_text_primary'))
            .margin({ left: 12 })
            .layoutWeight(1)

          Image($r('sys.symbol.plus'))
            .width(24).height(24)
            .fillColor(this.themePrimary)
            .visibility(this.showWordDetail ? Visibility.Hidden : Visibility.Visible)
            .onClick(() => {
              this.showCreateDialog = true
            })
        }
        .width('100%')
        .height(48)
        .padding({ left: 16, right: 16 })

        Divider()

        if (this.viewModel.loading) {
          Column() {
            LoadingProgress()
              .width(36).height(36)
              .color(this.themePrimary)
            Text('加载中...')
              .fontSize(14)
              .fontColor($r('app.color.color_text_secondary'))
              .margin({ top: 8 })
          }
          .width('100%').layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.showWordDetail) {
          this.buildWordDetailView()
        } else {
          this.buildWordBookListView()
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.color_bg_primary'))

      if (this.showCreateDialog) {
        Column() {
          Column()
            .width('100%').height('100%')
            .backgroundColor('#000000').opacity(0.4)
            .onClick(() => { this.showCreateDialog = false })
        }
        .width('100%').height('100%')
        .position({ x: 0, y: 0 })

        Column() {
          Text('新建单词本')
            .fontSize(16).fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_text_primary'))
            .margin({ bottom: 16 })
          TextInput({ text: this.newBookName, placeholder: '请输入单词本名称' })
            .width('100%').height(44)
            .fontSize(14).borderRadius(8)
            .backgroundColor($r('app.color.color_bg_secondary'))
            .padding({ left: 12, right: 12 })
            .onChange((value: string) => { this.newBookName = value })
          Row() {
            Button('取消')
              .fontSize(14).height(36)
              .backgroundColor($r('app.color.color_bg_secondary'))
              .fontColor($r('app.color.color_text_primary'))
              .onClick(() => {
                this.showCreateDialog = false
                this.newBookName = ''
              })
            Button('确定')
              .fontSize(14).height(36)
              .backgroundColor(this.themePrimary)
              .fontColor(Color.White)
              .margin({ left: 12 })
              .onClick(async () => {
                if (this.newBookName.trim()) {
                  await this.viewModel.createWordBook(this.newBookName.trim())
                  this.newBookName = ''
                  this.showCreateDialog = false
                  await this.viewModel.loadWordBookList()
                }
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
          .margin({ top: 16 })
        }
        .width('80%')
        .padding(20)
        .backgroundColor($r('app.color.color_bg_primary'))
        .borderRadius(16)
        .position({ x: '10%', y: '30%' })
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildWordBookListView() {
    List() {
      ForEach(this.viewModel.wordBookList, (bookName: string, index: number) => {
        ListItem() {
          Row() {
            Row() {
              Text('📖').fontSize(24)
            }
            .width(40).height(40)
            .backgroundColor($r('app.color.color_bg_secondary'))
            .borderRadius(8)
            .justifyContent(FlexAlign.Center)

            Text(bookName)
              .fontSize(16)
              .fontColor($r('app.color.color_text_primary'))
              .margin({ left: 12 })
              .layoutWeight(1)

            Image($r('sys.symbol.chevron_right'))
              .width(20).height(20)
              .fillColor($r('app.color.color_text_hint'))
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .onClick(async () => {
            await this.viewModel.loadWordsInBook(bookName)
            this.showWordDetail = true
          })
        }
      }, (bookName: string, index: number) => bookName + index.toString())
    }
    .layoutWeight(1)
    .divider({ strokeWidth: 0.5, color: $r('app.color.color_divider') })
  }

  @Builder
  buildWordDetailView() {
    Column() {
      if (this.viewModel.currentBookWords.length === 0) {
        Column() {
          Text('📭').fontSize(48)
          Text('此分类暂无单词')
            .fontSize(15)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 12 })
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.viewModel.currentBookWords, (word: WordBookWord, index: number) => {
            ListItem() {
              Row() {
                Column() {
                  Text(word.word)
                    .fontSize(15)
                    .fontColor($r('app.color.color_text_primary'))
                  Text(word.translation)
                    .fontSize(13)
                    .fontColor($r('app.color.color_text_secondary'))
                    .maxLines(1)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Image($r('sys.symbol.chevron_right'))
                  .width(18).height(18)
                  .fillColor($r('app.color.color_text_hint'))
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/DictPage',
                  params: new DictRouterParams(word.word) })
              })
            }
          }, (word: WordBookWord, index: number) => word.word + index.toString())
        }
        .layoutWeight(1)
        .divider({ strokeWidth: 0.5, color: $r('app.color.color_divider') })
      }

    }
    .width('100%')
    .layoutWeight(1)
  }
}
