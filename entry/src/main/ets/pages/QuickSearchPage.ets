import { router } from '@kit.ArkUI'
import { SearchHistoryData } from '../database/SearchHistoryData'
import { SimpleDictData } from '../database/SimpleDictData'
import { WordBookData } from '../database/WordBookData'
import { DictViewModel } from '../viewmodel/DictViewModel'
import { ClipboardUtils } from '../utils/ClipboardUtils'
import { SimpleDict, SearchHistory } from '../model/DictData'
import { LOAD_SUCCESS } from '../utils/Constants'

class DictPageParams {
  searchWord: string = ''

  constructor(word: string) {
    this.searchWord = word
  }
}

/**
 * 快速查词页面
 */
@Entry
@Component
struct QuickSearchPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State searchText: string = ''
  @State viewModel: DictViewModel = new DictViewModel(
    new SearchHistoryData(), new SimpleDictData(), new WordBookData()
  )
  @State showClearBtn: boolean = false
  @State showPasteBtn: boolean = false
  @State hasText: boolean = false
  @State searching: boolean = false

  async aboutToAppear(): Promise<void> {
    const shd = AppStorage.get<SearchHistoryData>('searchHistoryData')
    const sdd = AppStorage.get<SimpleDictData>('simpleDictData')
    const wbd = AppStorage.get<WordBookData>('wordBookData')
    if (shd && sdd && wbd) {
      this.viewModel = new DictViewModel(shd, sdd, wbd)
    }
    await this.viewModel.loadSearchHistory()
    await this.viewModel.loadSuggestWords()
    const clipText = await ClipboardUtils.paste()
    if (clipText) {
      this.viewModel.setPasteData(true, clipText)
      this.showPasteBtn = true
    }
  }

  async doSearch(word: string): Promise<void> {
    if (!word.trim()) return
    this.searching = true
    await this.viewModel.searchWord(word.trim())
    this.searching = false
    // 搜索成功后跳转到 DictPage 展示结果
    if (this.viewModel.dataLoadInfo === LOAD_SUCCESS && this.viewModel.hasSearchResult) {
      router.pushUrl({
        url: 'pages/DictPage',
        params: new DictPageParams(word.trim())
      })
    }
  }

  build() {
    Column() {
      Row() {
        Row() {
          Image($r('sys.symbol.chevron_left'))
            .width(30).height(30)
            .fillColor($r('app.color.color_text_primary'))
            .padding(3)
            .margin({ left: 6, top: 16 })
            .borderRadius(15)
            .onClick(() => router.back())

          TextInput({ text: this.searchText, placeholder: '输入单词或句子' })
            .height(40).layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .fontSize(15).maxLines(3)
            .margin({ left: 3, right: 3 })
            .onChange((value: string) => {
              this.searchText = value
              this.hasText = value.length > 0
              this.showClearBtn = value.length > 0
            })
            .onSubmit(async () => {
              await this.doSearch(this.searchText)
            })

          Image($r('sys.symbol.xmark_circle_fill'))
            .width(30).height(30)
            .fillColor($r('app.color.color_text_hint'))
            .padding(4)
            .visibility(this.showClearBtn ? Visibility.Visible : Visibility.Hidden)
            .onClick(() => {
              this.searchText = ''
              this.showClearBtn = false
              this.hasText = false
            })

          Image($r('sys.symbol.magnifyingglass'))
            .width(30).height(30)
            .fillColor($r('app.color.color_text_primary'))
            .padding(2)
            .margin({ right: 6 })
            .onClick(async () => {
              await this.doSearch(this.searchText)
            })
        }
        .width('100%')
        .constraintSize({ minHeight: 62 })
        .padding({ top: 10, bottom: 10 })
        .border({
          width: 2,
          color: $r('app.color.color_divider'),
          radius: 12
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.color_bg_primary'))

      if (this.searching) {
        Column() {
          LoadingProgress()
            .width(36).height(36)
            .color(this.themePrimary)
          Text('搜索中...')
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 8 })
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        if (this.viewModel.pasteDataShow && this.viewModel.pasteDataText) {
          Row() {
            Text('剪贴板: ' + this.viewModel.pasteDataText)
              .fontSize(13)
              .fontColor($r('app.color.color_text_secondary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
            Text('粘贴')
              .fontSize(13)
              .fontColor(this.themePrimary)
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                this.searchText = this.viewModel.pasteDataText ?? ''
                this.showClearBtn = true
                this.hasText = true
                this.viewModel.setPasteData(false)
                this.showPasteBtn = false
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .backgroundColor($r('app.color.color_bg_secondary'))
        }

        List() {
          if (this.searchText && this.viewModel.searchSuggestions.length > 0) {
            ForEach(this.viewModel.searchSuggestions,
              (item: SimpleDict) => {
                ListItem() {
                  Row() {
                    Image($r('sys.symbol.magnifyingglass'))
                      .width(16).height(16)
                      .fillColor($r('app.color.color_text_hint'))
                      .margin({ right: 12 })
                    Text(item.origin)
                      .fontSize(15)
                      .fontColor($r('app.color.color_text_primary'))
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 14, bottom: 14 })
                  .onClick(async () => {
                    await this.doSearch(item.origin)
                  })
                }
              },
              (item: SimpleDict) => item.origin
            )
          }

          if (!this.searchText) {
            ForEach(this.viewModel.searchHistory,
              (item: SearchHistory) => {
                ListItem() {
                  Row() {
                    Image($r('sys.symbol.clock'))
                      .width(16).height(16)
                      .fillColor($r('app.color.color_text_hint'))
                      .margin({ right: 12 })
                    Column() {
                      Text(item.origin)
                        .fontSize(15)
                        .fontColor($r('app.color.color_text_primary'))
                        .width('100%')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      if (item.translation && item.translation.length > 0) {
                        Text(item.translation)
                          .fontSize(12)
                          .fontColor($r('app.color.color_text_secondary'))
                          .width('100%')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 2 })
                      }
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                  .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                  .onClick(async () => {
                    await this.doSearch(item.origin)
                  })
                }
              },
              (_item: SearchHistory, index: number) => index.toString()
            )
          }
        }
        .layoutWeight(1)
        .divider({ strokeWidth: 0.5, color: $r('app.color.color_divider') })

        if (this.hasText) {
          Column() {
            Divider().height(1).color($r('app.color.color_divider'))
            Row() {
              if (this.showClearBtn) {
                Row() {
                  Image($r('sys.symbol.xmark'))
                    .width(24).height(24)
                    .fillColor($r('app.color.color_text_primary'))
                    .padding(6).margin({ left: 4 })
                  Text('清除')
                    .fontSize(14)
                    .fontColor($r('app.color.color_text_primary'))
                    .padding({ left: 2, right: 12, top: 4, bottom: 4 })
                }
                .backgroundColor($r('app.color.color_bg_secondary'))
                .borderRadius(12)
                .margin({ left: 16 })
                .onClick(() => {
                  this.searchText = ''
                  this.showClearBtn = false
                  this.hasText = false
                })
              }
              if (this.showPasteBtn) {
                Row() {
                  Image($r('sys.symbol.doc'))
                    .width(24).height(24)
                    .fillColor($r('app.color.color_text_primary'))
                    .padding(6).margin({ left: 4 })
                  Text('粘贴')
                    .fontSize(14)
                    .fontColor($r('app.color.color_text_primary'))
                    .padding({ left: 2, right: 12, top: 4, bottom: 4 })
                }
                .backgroundColor($r('app.color.color_bg_secondary'))
                .borderRadius(12)
                .margin({ left: 16 })
                .onClick(() => {
                  this.searchText = this.viewModel.pasteDataText ?? ''
                  this.showClearBtn = true
                  this.hasText = true
                  this.viewModel.setPasteData(false)
                  this.showPasteBtn = false
                })
              }
              Blank()
              Row() {
                Image($r('sys.symbol.magnifyingglass'))
                  .width(24).height(24)
                  .fillColor($r('app.color.color_text_primary'))
                  .padding(6).margin({ left: 4 })
                Text('搜索')
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_primary'))
                  .padding({ left: 2, right: 12, top: 4, bottom: 4 })
              }
              .backgroundColor($r('app.color.color_bg_secondary'))
              .borderRadius(12)
              .margin({ right: 16 })
              .onClick(async () => {
                await this.doSearch(this.searchText)
              })
            }
            .width('100%')
            .padding({ top: 10, bottom: 10 })
          }
          .width('100%')
          .backgroundColor($r('app.color.color_bg_primary'))
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }
}
