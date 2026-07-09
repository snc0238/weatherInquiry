import { router } from '@kit.ArkUI'
import { DictViewModel } from '../viewmodel/DictViewModel'
import { AudioUtils } from '../utils/AudioUtils'
import { ShareUtils } from '../utils/ShareUtils'
import { LOAD_INIT, LOAD_LOADING, LOAD_SUCCESS, VOICE_TYPE_UK, VOICE_TYPE_US } from '../utils/Constants'
import {
  SentencePair, AuthSentence, WebTransItem, WebTransValue,
  Thesaurus, ThesaurusEntry, Rel, Word,
  NormPhrase, NormSyn, NormSpecial, NormEtym, NormBaike
} from '../model/DictData'

class DictPageParams {
  searchWord: string = ''

  constructor(word: string) {
    this.searchWord = word
  }
}

/**
 * 词典查词页面
 */
@Entry
@Component
struct DictPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State viewModel: DictViewModel = new DictViewModel(
    AppStorage.get('searchHistoryData')!,
    AppStorage.get('simpleDictData')!,
    AppStorage.get('wordBookData')!
  )
  @State searchText: string = ''
  @State selectedTabIndex: number = 0
  // 词典卡片各分栏显隐（对应 设置-词典卡片）
  @State cardBlng: boolean = true
  @State cardAuth: boolean = true
  @State cardWeb: boolean = true
  @State cardSpecial: boolean = true
  @State cardThesaurus: boolean = true
  @State cardPhrase: boolean = true
  @State cardRelWord: boolean = true
  @State cardEtym: boolean = true
  @State cardBaike: boolean = true
  // 各分栏"更多"展开状态
  @State moreBlng: boolean = false
  @State moreAuth: boolean = false
  @State moreSpecial: boolean = false
  @State moreSyno: boolean = false
  @State moreAnto: boolean = false
  @State morePhrs: boolean = false
  @State moreRel: boolean = false

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as DictPageParams
    if (params && params.searchWord) {
      this.searchText = params.searchWord
      this.viewModel.searchWord(params.searchWord)
      this.viewModel.loadWordBookList()
    }
    await this.loadCardConfig()
  }

  async onPageShow(): Promise<void> {
    await this.loadCardConfig()
  }

  async loadCardConfig(): Promise<void> {
    this.cardBlng = await ShareUtils.getBoolean('dict_blng_sents', true)
    this.cardAuth = await ShareUtils.getBoolean('dict_auth_sents', true)
    this.cardWeb = await ShareUtils.getBoolean('dict_web_trans', true)
    this.cardSpecial = await ShareUtils.getBoolean('dict_special', true)
    this.cardThesaurus = await ShareUtils.getBoolean('dict_thesaurus', true)
    this.cardPhrase = await ShareUtils.getBoolean('dict_phrase', true)
    this.cardRelWord = await ShareUtils.getBoolean('dict_rel_word', true)
    this.cardEtym = await ShareUtils.getBoolean('dict_etym', true)
    this.cardBaike = await ShareUtils.getBoolean('dict_baike', true)
  }

  build() {
    Column() {
      this.buildSearchBar()

      if (this.viewModel.dataLoadInfo === LOAD_INIT) {
        this.buildEmptyContent()
      } else if (this.viewModel.dataLoadInfo === LOAD_LOADING) {
        this.buildLoadingContent()
      } else if (this.viewModel.dataLoadInfo === LOAD_SUCCESS && this.viewModel.hasSearchResult) {
        Column() {
          this.buildWordHeader()
          Tabs({ index: this.selectedTabIndex }) {
            TabContent() { this.buildJianmingTab() }.tabBar('简明')
            TabContent() { this.buildCollinsTab() }.tabBar('柯林斯')
            TabContent() { this.buildEETab() }.tabBar('英英')
          }
          .barHeight(40)
          .barMode(BarMode.Scrollable)
          .onChange((index: number) => { this.selectedTabIndex = index })
          .layoutWeight(1)
        }
        .layoutWeight(1)
      } else {
        this.buildFailedContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }

  @Builder
  buildSearchBar() {
    Row() {
      Image($r('app.media.ic_back'))
        .width(24).height(24)
        .fillColor($r('app.color.color_text_primary'))
        .margin({ left: 12 })
        .onClick(() => { router.back() })

      TextInput({ text: this.searchText, placeholder: '输入单词或句子' })
        .height(40).layoutWeight(1)
        .backgroundColor(Color.Transparent)
        .fontSize(15)
        .margin({ left: 3, right: 3 })
        .onChange((value: string) => { this.searchText = value })
        .onSubmit(() => {
          if (this.searchText.trim()) {
            this.viewModel.searchWord(this.searchText.trim())
            this.viewModel.loadWordBookList()
          }
        })

      Text('✕')
        .fontSize(18)
        .fontColor($r('app.color.color_text_hint'))
        .padding(4)
        .visibility(this.searchText ? Visibility.Visible : Visibility.Hidden)
        .onClick(() => { this.searchText = ''; router.back() })

      Image($r('app.media.ic_search'))
        .width(22).height(22)
        .fillColor($r('app.color.color_text_primary'))
        .margin({ left: 6, right: 12 })
        .onClick(() => {
          if (this.searchText.trim()) {
            this.viewModel.searchWord(this.searchText.trim())
            this.viewModel.loadWordBookList()
          }
        })
    }
    .width('100%')
    .constraintSize({ minHeight: 62 })
    .padding({ top: 10, bottom: 10 })
    .backgroundColor($r('app.color.color_bg_primary'))
    .border({
      width: 2,
      color: $r('app.color.color_divider'),
      radius: 12
    })
    .margin({ left: 16, right: 16, top: 10, bottom: 10 })
  }

  @Builder
  buildEmptyContent() {
    Column() {
      Image($r('app.media.ic_search'))
        .width(56).height(56)
        .fillColor($r('app.color.color_text_hint'))
      Text('输入单词开始查询')
        .fontSize(15)
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ top: 12 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildLoadingContent() {
    Column() {
      LoadingProgress()
        .width(36).height(36)
        .color(this.themePrimary)
      Text('加载中...')
        .fontSize(14)
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ top: 12 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildFailedContent() {
    Column() {
      Image($r('app.media.ic_search'))
        .width(64).height(64)
        .fillColor($r('app.color.color_text_hint'))
      Text('查询失败，请检查网络')
        .fontSize(16)
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ top: 12 })
      Button('重试')
        .margin({ top: 16 })
        .fontSize(14)
        .onClick(() => {
          this.viewModel.searchWord(this.searchText)
        })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildWordHeader() {
    Column() {
      Row() {
        Text(this.viewModel.searchText.searchText ?? '')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.color_text_primary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        Image($r('app.media.ic_collect'))
          .width(28).height(28)
          .fillColor(this.viewModel.isSearchTextFavorite
            ? $r('app.color.color_collect')
            : $r('app.color.color_text_secondary'))
          .padding(5)
          .margin({ left: 8, top: 2 })
          .borderRadius(15)
          .onClick(() => { this.viewModel.toggleFavorite() })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      if (this.viewModel.ehResponse?.usphone || this.viewModel.ehResponse?.ukphone) {
        Row() {
          if (this.viewModel.ehResponse?.ukphone) {
            Row() {
              Text('英 ' + this.viewModel.ehResponse!.ukphone)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .padding({ left: 3, right: 3 })
              Image($r('app.media.ic_sound'))
                .width(28).height(28)
                .fillColor(this.themePrimary)
                .padding(5)
                .borderRadius(14)
                .onClick(() => {
                  const w: string = this.viewModel.getEhReturnPhrase()
                  AudioUtils.playWord(w.length > 0 ? w : (this.viewModel.searchText.searchText ?? ''), VOICE_TYPE_UK)
                })
            }
            .margin({ right: 16 })
          }
          if (this.viewModel.ehResponse?.usphone) {
            Row() {
              Text('美 ' + this.viewModel.ehResponse!.usphone)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .padding({ left: 3, right: 3 })
              Image($r('app.media.ic_sound'))
                .width(28).height(28)
                .fillColor(this.themePrimary)
                .padding(5)
                .borderRadius(14)
                .onClick(() => {
                  const w: string = this.viewModel.getEhReturnPhrase()
                  AudioUtils.playWord(w.length > 0 ? w : (this.viewModel.searchText.searchText ?? ''), VOICE_TYPE_US)
                })
            }
          }
        }
        .width('100%')
        .margin({ top: 16 })
      }

      if (this.viewModel.examTypeResponse?.types) {
        Row() {
          ForEach(this.viewModel.examTypeResponse.types,
            (type: string, _index: number) => {
              Text(type)
                .fontSize(11)
                .fontColor(this.themePrimary)
                .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                .border({ width: 1, color: this.themePrimary, radius: 8 })
                .margin({ right: 6, top: 8 })
            },
            (type: string) => type
          )
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 8 })
  }

  @Builder
  buildJianmingTab() {
    Scroll() {
      Column() {
        Column() {
        if (this.viewModel.ehResponse?.trs) {
          ForEach(this.viewModel.ehResponse.trs,
            (tr: import('../model/DictData').Trs, index: number) => {
              Row() {
                Text(tr.pos ?? '')
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_secondary'))
                  .margin({ right: 8 })
                Text(tr.tran ?? '')
                  .fontSize(15)
                  .fontColor($r('app.color.color_text_primary'))
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              .alignItems(VerticalAlign.Top)
              .borderWidth({ bottom: 0.5 })
              .borderColor($r('app.color.color_divider'))
            },
            (_tr: import('../model/DictData').Trs, index: number) => index.toString()
          )
        } else if (this.viewModel.heResponse?.trans) {
          ForEach(this.viewModel.heResponse.trans,
            (tran: import('../model/DictData').Trans, index: number) => {
              Column() {
                Text(tran.w ?? '')
                  .fontSize(17)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.themePrimary)
                  .onClick(() => {
                    const w = tran.w ?? ''
                    if (w) {
                      this.searchText = w
                      this.viewModel.searchWord(w)
                      this.viewModel.loadWordBookList()
                    }
                  })
                if (tran.trans) {
                  Text(tran.trans)
                    .fontSize(14)
                    .fontColor($r('app.color.color_text_secondary'))
                    .margin({ top: 4 })
                    .width('100%')
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              .borderWidth({ bottom: 0.5 })
              .borderColor($r('app.color.color_divider'))
            },
            (_tran: import('../model/DictData').Trans, index: number) => index.toString()
          )
        } else {
          Text('暂无简明释义')
            .fontSize(14)
            .fontColor($r('app.color.color_text_hint'))
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 40 })
        }

        if (this.viewModel.inflectionResponse?.word) {
          Text('词形变化')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_text_secondary'))
            .padding({ left: 16, top: 16, bottom: 8 })
          Row() {
            ForEach(this.viewModel.inflectionResponse.word,
              (item: import('../model/DictData').InflectionItem, _index: number) => {
                Text((item.name ?? '') + ': ' + (item.value ?? ''))
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_primary'))
                  .margin({ right: 16, bottom: 4 })
              },
              (item: import('../model/DictData').InflectionItem, index: number) => index.toString()
            )
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 8, bottom: 8 })
        .backgroundColor($r('app.color.color_bg_primary'))

        if (this.cardBlng) { this.buildBlngSents() }
        if (this.cardAuth) { this.buildAuthSents() }
        if (this.cardWeb) { this.buildWebTrans() }
        if (this.cardSpecial) { this.buildSpecial() }
        if (this.cardThesaurus) { this.buildThesaurus() }
        if (this.cardThesaurus) { this.buildSyno() }
        if (this.cardThesaurus) { this.buildAnto() }
        if (this.cardPhrase) { this.buildPhrs() }
        if (this.cardRelWord) { this.buildRelWord() }
        if (this.cardEtym) { this.buildEtym() }
        if (this.cardBaike) { this.buildBaike() }

        Blank().height(80)
      }
      .width('100%')
      .backgroundColor($r('app.color.color_bg_secondary'))
    }
    .scrollBar(BarState.Off)
  }

  @Builder
  SectionTitle(title: string) {
    Text(title)
      .fontSize(17)
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.color_text_primary'))
      .width('100%')
      .margin({ bottom: 12 })
  }

  // 带右上角"更多 >"/"收起"的分栏标题
  @Builder
  SectionTitleMore(title: string, hasMore: boolean, expanded: boolean, onMore: () => void) {
    Row() {
      Text(title)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_text_primary'))
        .layoutWeight(1)
      if (hasMore) {
        Row() {
          Text(expanded ? '收起' : '更多')
            .fontSize(13)
            .fontColor($r('app.color.color_text_secondary'))
          Text(expanded ? ' ∧' : ' >')
            .fontSize(13)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .onClick(onMore)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .margin({ bottom: 12 })
  }

  // 第三部分：双语例句
  @Builder
  buildBlngSents() {
    if (this.viewModel.getBlngSentencePairs().length > 0) {
      Column() {
        this.SectionTitleMore('双语例句', this.viewModel.getBlngSentencePairs().length > 3,
          this.moreBlng, () => { this.moreBlng = !this.moreBlng })
        ForEach(this.moreBlng ? this.viewModel.getBlngSentencePairs() : this.viewModel.getBlngSentencePairs().slice(0, 3),
          (item: SentencePair, index: number) => {
            Row() {
              Column() {
                Text((index + 1).toString() + '. ' + (item.sentence ?? ''))
                  .fontSize(15)
                  .fontColor($r('app.color.color_text_primary'))
                  .lineHeight(22)
                Text(item.translation ?? '')
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_secondary'))
                  .margin({ top: 4 })
                  .width('100%')
                if (item.source) {
                  Text(item.source)
                    .fontSize(11)
                    .fontColor($r('app.color.color_text_hint'))
                    .margin({ top: 2 })
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Image($r('app.media.ic_sound'))
                .width(26).height(26)
                .fillColor(this.themePrimary)
                .padding(4)
                .onClick(() => {
                  const sp: string = item.speech ?? ''
                  if (sp.length > 0) { AudioUtils.playSpeechToken(sp) }
                  else { AudioUtils.playSentence(item.sentence ?? '') }
                })
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 })
            .alignItems(VerticalAlign.Top)
          },
          (item: SentencePair, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 去除接口返回文本中的 HTML 标签（如 <b>...</b>）
  stripTags(text: string): string {
    return text.replace(/<[^>]+>/g, '')
  }

  // 第四部分：权威例句
  @Builder
  buildAuthSents() {
    if (this.viewModel.authSentenceResponse?.sent
      && this.viewModel.authSentenceResponse.sent.length > 0) {
      Column() {
        this.SectionTitleMore('权威例句', this.viewModel.authSentenceResponse.sent.length > 3,
          this.moreAuth, () => { this.moreAuth = !this.moreAuth })
        ForEach(this.moreAuth ? this.viewModel.authSentenceResponse.sent : this.viewModel.authSentenceResponse.sent.slice(0, 3),
          (item: AuthSentence, index: number) => {
            Row() {
              Column() {
                Text(this.stripTags(item.foreign ?? ''))
                  .fontSize(15)
                  .fontColor($r('app.color.color_text_primary'))
                  .lineHeight(22)
                if (item.source) {
                  Text(item.source)
                    .fontSize(11)
                    .fontColor($r('app.color.color_text_hint'))
                    .margin({ top: 2 })
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Image($r('app.media.ic_sound'))
                .width(26).height(26)
                .fillColor(this.themePrimary)
                .padding(4)
                .onClick(() => {
                  const sp: string = item.speech ?? ''
                  if (sp.length > 0) { AudioUtils.playSpeechToken(sp) }
                  else { AudioUtils.playSentence(this.stripTags(item.foreign ?? '')) }
                })
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 })
            .alignItems(VerticalAlign.Top)
          },
          (item: AuthSentence, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第五部分：网络释义
  @Builder
  buildWebTrans() {
    if (this.viewModel.getWebTranslations().length > 0) {
      Column() {
        this.SectionTitle('网络释义')
        ForEach(this.viewModel.getWebTranslations().slice(0, 1),
          (item: WebTransItem, index: number) => {
            Column() {
              Text(item.key ?? '')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.themePrimary)
              if (item.trans) {
                Text(item.trans.map((t: WebTransValue) => t.value ?? '').filter((v: string) => v.length > 0).join('；'))
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_secondary'))
                  .margin({ top: 4 })
                  .width('100%')
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 6, bottom: 6 })
          },
          (item: WebTransItem, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第六部分：专业释义
  @Builder
  buildSpecial() {
    if (this.viewModel.specials.length > 0) {
      Column() {
        this.SectionTitleMore('专业释义', this.viewModel.specials.length > 5,
          this.moreSpecial, () => { this.moreSpecial = !this.moreSpecial })
        ForEach(this.moreSpecial ? this.viewModel.specials : this.viewModel.specials.slice(0, 5),
          (sp: NormSpecial, index: number) => {
            Row() {
              Text(sp.major)
                .fontSize(13)
                .fontColor(this.themePrimary)
                .width(96)
              Text(sp.tran)
                .fontSize(14)
                .fontColor($r('app.color.color_text_primary'))
                .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
            .padding({ top: 6, bottom: 6 })
          },
          (sp: NormSpecial, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第七部分：同反义词
  @Builder
  buildThesaurus() {
    if (this.viewModel.thesaurusResponse?.thesauruses
      && this.viewModel.thesaurusResponse.thesauruses.length > 0) {
      Column() {
        this.SectionTitle('同反义词')
        ForEach(this.viewModel.thesaurusResponse.thesauruses.slice(0, 1),
          (th: Thesaurus, thIdx: number) => {
            Column() {
              Text(th.pos ?? '')
                .fontSize(13)
                .fontColor(this.themePrimary)
                .margin({ bottom: 4 })
              if (th.thesaurus) {
                ForEach(th.thesaurus,
                  (entry: ThesaurusEntry, eIdx: number) => {
                    Column() {
                      if (entry.tran) {
                        Text(entry.tran)
                          .fontSize(14)
                          .fontColor($r('app.color.color_text_secondary'))
                          .width('100%')
                      }
                      if (entry.syno && entry.syno.length > 0) {
                        Text('SYN  ' + entry.syno.map((w: Word) => w.w ?? '').join(', '))
                          .fontSize(14)
                          .fontColor($r('app.color.color_text_primary'))
                          .width('100%')
                          .margin({ top: 2 })
                      }
                      if (entry.anto && entry.anto.length > 0) {
                        Text('ANT  ' + entry.anto.map((w: Word) => w.w ?? '').join(', '))
                          .fontSize(14)
                          .fontColor($r('app.color.color_text_primary'))
                          .width('100%')
                          .margin({ top: 2 })
                      }
                    }
                    .width('100%')
                    .alignItems(HorizontalAlign.Start)
                    .padding({ top: 4, bottom: 4 })
                  },
                  (entry: ThesaurusEntry, eIdx: number) => eIdx.toString()
                )
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          },
          (th: Thesaurus, thIdx: number) => thIdx.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第八部分：同义词（无同反义词时显示）
  @Builder
  buildSyno() {
    if ((!this.viewModel.thesaurusResponse?.thesauruses
      || this.viewModel.thesaurusResponse.thesauruses.length === 0)
      && this.viewModel.synonyms.length > 0) {
      Column() {
        this.SectionTitleMore('同义词', this.viewModel.synonyms.length > 4,
          this.moreSyno, () => { this.moreSyno = !this.moreSyno })
        ForEach(this.moreSyno ? this.viewModel.synonyms : this.viewModel.synonyms.slice(0, 4),
          (syn: NormSyn, index: number) => {
            Column() {
              Text(syn.pos + '  ' + syn.tran)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .width('100%')
              if (syn.words.length > 0) {
                Text(syn.words)
                  .fontSize(15)
                  .fontColor(this.themePrimary)
                  .width('100%')
                  .margin({ top: 2 })
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 6, bottom: 6 })
          },
          (syn: NormSyn, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第九部分：反义词（无同反义词时显示）
  @Builder
  buildAnto() {
    if ((!this.viewModel.thesaurusResponse?.thesauruses
      || this.viewModel.thesaurusResponse.thesauruses.length === 0)
      && this.viewModel.antonyms.length > 0) {
      Column() {
        this.SectionTitleMore('反义词', this.viewModel.antonyms.length > 4,
          this.moreAnto, () => { this.moreAnto = !this.moreAnto })
        ForEach(this.moreAnto ? this.viewModel.antonyms : this.viewModel.antonyms.slice(0, 4),
          (ant: NormSyn, index: number) => {
            Column() {
              Text(ant.pos + '  ' + ant.tran)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .width('100%')
              if (ant.words.length > 0) {
                Text(ant.words)
                  .fontSize(15)
                  .fontColor(this.themePrimary)
                  .width('100%')
                  .margin({ top: 2 })
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 6, bottom: 6 })
          },
          (ant: NormSyn, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第十部分：短语词组
  @Builder
  buildPhrs() {
    if (this.viewModel.phrases.length > 0) {
      Column() {
        this.SectionTitleMore('词组', this.viewModel.phrases.length > 6,
          this.morePhrs, () => { this.morePhrs = !this.morePhrs })
        ForEach(this.morePhrs ? this.viewModel.phrases : this.viewModel.phrases.slice(0, 6),
          (p: NormPhrase, index: number) => {
            Column() {
              Text(p.head)
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.themePrimary)
                .width('100%')
              Text(p.tran)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .width('100%')
                .margin({ top: 2 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 6, bottom: 6 })
          },
          (p: NormPhrase, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第十一部分：同根词
  @Builder
  buildRelWord() {
    if (this.viewModel.relWordResponse?.rels
      && this.viewModel.relWordResponse.rels.length > 0) {
      Column() {
        this.SectionTitleMore('同根词', this.viewModel.relWordResponse.rels.length > 3,
          this.moreRel, () => { this.moreRel = !this.moreRel })
        if (this.viewModel.relWordResponse.stem) {
          Text('词根: ' + this.viewModel.relWordResponse.stem)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.themePrimary)
            .width('100%')
            .margin({ bottom: 6 })
        }
        ForEach(this.moreRel ? this.viewModel.relWordResponse.rels : this.viewModel.relWordResponse.rels.slice(0, 3),
          (r: Rel, index: number) => {
            Column() {
              Text(r.rel?.pos ?? '')
                .fontSize(13)
                .fontColor($r('app.color.color_text_secondary'))
                .width('100%')
              if (r.rel?.words) {
                Text(r.rel.words.map((w: import('../model/DictData').RelWord) => w.word ?? '').join(', '))
                  .fontSize(15)
                  .fontColor($r('app.color.color_text_primary'))
                  .width('100%')
                  .margin({ top: 2 })
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 6, bottom: 6 })
          },
          (r: Rel, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第十二部分：词源
  @Builder
  buildEtym() {
    if (this.viewModel.etyms.length > 0) {
      Column() {
        this.SectionTitle('词源')
        ForEach(this.viewModel.etyms.slice(0, 2),
          (e: NormEtym, index: number) => {
            Column() {
              if (e.title.length > 0) {
                Text(e.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.themePrimary)
                  .width('100%')
              }
              Text(e.value)
                .fontSize(14)
                .fontColor($r('app.color.color_text_primary'))
                .lineHeight(22)
                .width('100%')
                .margin({ top: 2 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 4, bottom: 4 })
          },
          (e: NormEtym, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  // 第十三部分：百科
  @Builder
  buildBaike() {
    if (this.viewModel.baikes.length > 0) {
      Column() {
        this.SectionTitle('百科')
        ForEach(this.viewModel.baikes.slice(0, 2),
          (b: NormBaike, index: number) => {
            Column() {
              if (b.key.length > 0) {
                Text(b.key)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.themePrimary)
                  .width('100%')
                  .margin({ bottom: 2 })
              }
              Text(b.summary)
                .fontSize(14)
                .fontColor($r('app.color.color_text_primary'))
                .lineHeight(22)
                .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding({ top: 4, bottom: 4 })
          },
          (b: NormBaike, index: number) => index.toString()
        )
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(16)
      .margin({ top: 8 })
      .backgroundColor($r('app.color.color_bg_primary'))
    }
  }

  @Builder
  buildCollinsTab() {
    Scroll() {
      Column() {
        if (this.viewModel.collinsResponse?.collins_entries) {
          Text('柯林斯高阶词典')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_text_primary'))
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 4 })
          ForEach(this.viewModel.collinsResponse.collins_entries,
            (entry: import('../model/DictData').CollinsEntry, _entryIndex: number) => {
              Column() {
                if ((entry.super_headword ?? '').length > 0) {
                  Text((entry.super_headword ?? '').toUpperCase())
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.color_text_secondary'))
                    .width('100%')
                    .margin({ top: 8, bottom: 4 })
                }
                ForEach(this.collinsSenses(entry),
                  (tran: import('../model/DictData').TranEntry, sIdx: number) => {
                    this.CollinsItem(sIdx + 1, tran)
                  },
                  (_t: import('../model/DictData').TranEntry, idx: number) => idx.toString()
                )
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 16, right: 16 })
            },
            (_entry: import('../model/DictData').CollinsEntry, idx: number) => idx.toString()
          )
        } else {
          Text('暂无柯林斯释义')
            .fontSize(14)
            .fontColor($r('app.color.color_text_hint'))
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 40 })
        }
        Blank().height(80)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .scrollBar(BarState.Off)
  }

  @Builder
  buildEETab() {
    Scroll() {
      Column() {
        if (this.viewModel.eeDictionaryResponse?.word?.trs) {
          Text('英英词典')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_text_primary'))
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 4 })
          ForEach(this.viewModel.eeDictionaryResponse.word.trs,
            (tr: import('../model/DictData').EETranslation, _trIdx: number) => {
              Column() {
                Text(tr.pos ?? '')
                  .fontSize(15)
                  .fontStyle(FontStyle.Italic)
                  .fontColor($r('app.color.color_text_primary'))
                  .width('100%')
                  .margin({ top: 8, bottom: 4 })
                if (tr.tr) {
                  ForEach(tr.tr,
                    (item: import('../model/DictData').EETranslationItem, itemIdx: number) => {
                      this.EEItem(itemIdx + 1, item)
                    },
                    (_it: import('../model/DictData').EETranslationItem, idx: number) => idx.toString()
                  )
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 16, right: 16 })
            },
            (_t: import('../model/DictData').EETranslation, idx: number) => idx.toString()
          )
        } else {
          Text('暂无英英释义')
            .fontSize(14)
            .fontColor($r('app.color.color_text_hint'))
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 40 })
        }
        Blank().height(80)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .scrollBar(BarState.Off)
  }

  private collinsSenses(entry: import('../model/DictData').CollinsEntry): import('../model/DictData').TranEntry[] {
    const out: import('../model/DictData').TranEntry[] = []
    const list: Array<import('../model/DictData').EntryItem> | undefined = entry.entries?.entry
    if (list) {
      for (const it of list) {
        if (it.tran_entry) {
          for (const t of it.tran_entry) { out.push(t) }
        }
      }
    }
    return out
  }

  private eeSyns(item: import('../model/DictData').EETranslationItem): string[] {
    const o: Object = item
    const rec: Record<string, Object> = o as Record<string, Object>
    const v: Object | undefined = rec['similar-words']
    const arr: string[] = []
    if (Array.isArray(v)) {
      for (const x of (v as Object[])) { if (typeof x === 'string') { arr.push(x) } }
    }
    return arr
  }

  @Builder
  CollinsItem(num: number, tran: import('../model/DictData').TranEntry) {
    Row() {
      Text(num.toString())
        .fontSize(14)
        .fontColor($r('app.color.color_text_hint'))
        .width(24)
      Column() {
        Text() {
          Span((tran.pos_entry?.pos?.value ?? '').length > 0 ? ((tran.pos_entry?.pos?.value ?? '') + '  ') : '')
            .fontColor(this.themePrimary)
            .fontStyle(FontStyle.Italic)
          Span(this.stripTags(tran.tran ?? ''))
            .fontColor($r('app.color.color_text_primary'))
        }
        .fontSize(15)
        .lineHeight(22)
        .width('100%')
        if (tran.example_sents?.sent) {
          ForEach(tran.example_sents.sent,
            (s: import('../model/DictData').CollinsSent, _si: number) => {
              Text('• ' + this.stripTags(s.eng_sent ?? ''))
                .fontSize(13)
                .fontColor($r('app.color.color_text_secondary'))
                .width('100%')
                .margin({ top: 4 })
            },
            (_s: import('../model/DictData').CollinsSent, i: number) => i.toString()
          )
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 8, bottom: 8 })
    .borderWidth({ bottom: 0.5 })
    .borderColor($r('app.color.color_divider'))
  }

  @Builder
  EEItem(num: number, item: import('../model/DictData').EETranslationItem) {
    Row() {
      Text(num.toString())
        .fontSize(14)
        .fontColor($r('app.color.color_text_hint'))
        .width(24)
      Column() {
        Text(this.stripTags(item.tran ?? ''))
          .fontSize(15)
          .fontColor($r('app.color.color_text_primary'))
          .lineHeight(22)
          .width('100%')
        if (item.examples) {
          ForEach(item.examples,
            (example: string, _exIdx: number) => {
              Text('• ' + example)
                .fontSize(13)
                .fontColor($r('app.color.color_text_secondary'))
                .width('100%')
                .margin({ top: 4 })
            },
            (_ex: string, idx: number) => idx.toString()
          )
        }
        if (this.eeSyns(item).length > 0) {
          Text() {
            Span('Synonyms: ')
              .fontColor($r('app.color.color_text_secondary'))
            Span(this.eeSyns(item).join(' / '))
              .fontColor(this.themePrimary)
          }
          .fontSize(13)
          .width('100%')
          .margin({ top: 4 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 8, bottom: 8 })
  }
}
