import { router } from '@kit.ArkUI'
import { WordListData, WordItem } from '../database/WordListData'
import { WordListViewModel, WORDBOOK_TABLES, CATEGORY_NAMES } from '../viewmodel/WordListViewModel'
import { WORD_LIST_NAME_MAP } from '../utils/Constants'

class DictNavParams {
  searchWord: string = ''
  constructor(word: string) {
    this.searchWord = word
  }
}

class WordDataSource implements IDataSource {
  private data: WordItem[] = []
  private listeners: DataChangeListener[] = []

  totalCount(): number {
    return this.data.length
  }

  getData(index: number): WordItem {
    return this.data[index]
  }

  setData(d: WordItem[]): void {
    this.data = d
  }

  reload(): void {
    this.listeners.forEach((l: DataChangeListener) => l.onDataReloaded())
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener)
    if (pos >= 0) {
      this.listeners.splice(pos, 1)
    }
  }
}

/**
 * 单词列表页（背单词）- 对齐 Android WordListActivity
 * 顶部工具栏右侧按钮：单击=切换分类，长按=切换单词书
 * 列表项左滑=标记/取消，右滑=收藏
 */
@Entry
@Component
struct WordListPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State viewModel: WordListViewModel = new WordListViewModel(new WordListData())
  private dataSource: WordDataSource = new WordDataSource()

  async aboutToAppear(): Promise<void> {
    const wld = AppStorage.get<WordListData>('wordListData')
    if (wld) {
      this.viewModel = new WordListViewModel(wld)
    }
    await this.viewModel.init()
    this.syncData()
  }

  syncData(): void {
    this.dataSource.setData(this.viewModel.words)
    this.dataSource.reload()
  }

  @Builder
  CategoryMenu() {
    Menu() {
      ForEach(CATEGORY_NAMES, (name: string, i: number) => {
        MenuItem({ content: name })
          .selectIcon(true)
          .selected(this.viewModel.category === i)
          .onClick(() => {
            this.viewModel.selectCategory(i)
            this.syncData()
          })
      }, (name: string) => name)
    }
  }

  @Builder
  WordbookMenu() {
    Menu() {
      ForEach(WORDBOOK_TABLES, (table: string, i: number) => {
        MenuItem({ content: WORD_LIST_NAME_MAP[table] ?? table })
          .selectIcon(true)
          .selected(this.viewModel.wordbookIndex === i)
          .onClick(async () => {
            await this.viewModel.selectWordbook(i)
            this.syncData()
          })
      }, (table: string) => table)
    }
  }

  @Builder
  DeleteSwipe(item: WordItem) {
    Column() {
      Image($r('app.media.ic_delete'))
        .width(22).height(22)
        .fillColor(Color.White)
    }
    .width(72).height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.color_error'))
    .onClick(async () => {
      await this.viewModel.swipeLeftAction(item)
      this.syncData()
    })
  }

  @Builder
  CollectSwipe(item: WordItem) {
    Column() {
      Image($r('app.media.ic_collect'))
        .width(22).height(22)
        .fillColor(Color.White)
    }
    .width(72).height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.themePrimary)
    .onClick(async () => {
      await this.viewModel.swipeRightAction(item)
      this.syncData()
    })
  }

  toggleExpand(item: WordItem): void {
    item.expanded = !item.expanded
    this.dataSource.reload()
  }

  @Builder
  WordItemView(item: WordItem) {
    Row() {
      Text(item.word)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_text_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .padding({ left: 14, right: 10, top: 14, bottom: 14 })
        .layoutWeight(1)

      Row() {
        Text(item.expanded ? item.translation.replace(/\\\|/g, '\n') : '')
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
          .lineHeight(21)
          .layoutWeight(1)
          .padding({ left: 12, top: 12, bottom: 12 })
        if (item.expanded) {
          Image($r('app.media.ic_search'))
            .width(20).height(20)
            .fillColor($r('app.color.color_text_hint'))
            .margin({ left: 8, right: 12 })
            .onClick(() => {
              router.pushUrl({ url: 'pages/DictPage', params: new DictNavParams(item.word) })
            })
        }
      }
      .layoutWeight(3)
      .alignSelf(ItemAlign.Stretch)
      .alignItems(VerticalAlign.Center)
      .backgroundColor($r('app.color.color_bg_secondary'))
      .onClick(() => {
        this.toggleExpand(item)
      })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .backgroundColor($r('app.color.color_card_bg'))
    .borderRadius(12)
    .clip(true)
  }

  build() {
    Column() {
      // 工具栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Column() {
          Text(this.viewModel.wordbookName)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_text_primary'))
          if (!this.viewModel.loading && !this.viewModel.loadFailed) {
            Text(this.viewModel.subtitle)
              .fontSize(12)
              .fontColor($r('app.color.color_text_secondary'))
              .margin({ top: 2 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })

        Image($r('app.media.ic_switch_list'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .bindMenu(this.CategoryMenu)
          .bindContextMenu(this.WordbookMenu, ResponseType.LongPress)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      if (this.viewModel.loading) {
        Column() {
          LoadingProgress()
            .width(36).height(36)
            .color(this.themePrimary)
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.viewModel.loadFailed) {
        Column() {
          Text('加载失败，点击屏幕重试')
            .fontSize(15)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .onClick(async () => {
          await this.viewModel.init()
          this.syncData()
        })
      } else if (this.viewModel.words.length === 0) {
        Column() {
          Image($r('app.media.ic_word_list'))
            .width(72).height(72)
            .fillColor($r('app.color.color_text_hint'))
          Text('此分类下暂时没有单词')
            .fontSize(15)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 16 })
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          LazyForEach(this.dataSource, (item: WordItem) => {
            ListItem() {
              this.WordItemView(item)
            }
            .swipeAction({
              start: {
                builder: () => { this.CollectSwipe(item) },
                actionAreaDistance: 56,
                onAction: () => {
                  this.viewModel.swipeRightAction(item).then(() => { this.syncData() })
                }
              },
              end: {
                builder: () => { this.DeleteSwipe(item) },
                actionAreaDistance: 56,
                onAction: () => {
                  this.viewModel.swipeLeftAction(item).then(() => { this.syncData() })
                }
              }
            })
          }, (item: WordItem) => item.word + (item.expanded ? '_1' : '_0'))
        }
        .width('100%')
        .layoutWeight(1)
        .padding(16)
        .scrollBar(BarState.Off)
        .cachedCount(6)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }
}
