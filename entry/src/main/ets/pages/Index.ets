import { router } from '@kit.ArkUI'
import { speechRecognizer } from '@kit.CoreSpeechKit'
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit'
import { DaySentenceViewModel } from '../viewmodel/DaySentenceViewModel'
import { WordListConfig } from '../model/DictData'
import { SimpleDictData } from '../database/SimpleDictData'
import { DailySentenceData } from '../database/DailySentenceData'
import { WordListData } from '../database/WordListData'
import { SimpleDict } from '../model/DictData'
import { ShareUtils } from '../utils/ShareUtils'

class SuggestWordItem {
  word: string = ''
  translation: string = ''

  constructor(word: string, translation: string) {
    this.word = word
    this.translation = translation
  }
}

class DictRouterParams {
  searchWord: string = ''

  constructor(word: string) {
    this.searchWord = word
  }
}

/**
 * 语音输入弹窗（对应 Android showVoiceInputDialog）
 * 点击主页搜索框右侧麦克风后弹出，调用 CoreSpeechKit 语音识别，
 * 识别结果自动跳转查词详情页。
 */
@CustomDialog
struct VoiceInputDialog {
  controller: CustomDialogController
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State statusText: string = '请说话…'
  @State recognized: string = ''
  @State listening: boolean = true
  onDone: (text: string) => void = () => {}
  private asrEngine: speechRecognizer.SpeechRecognitionEngine | null = null
  private sessionId: string = 'asr_' + Date.now().toString()

  async aboutToAppear(): Promise<void> {
    try {
      const ctx = getContext(this) as common.UIAbilityContext
      const atManager = abilityAccessCtrl.createAtManager()
      const perms: Array<Permissions> = ['ohos.permission.MICROPHONE']
      const res = await atManager.requestPermissionsFromUser(ctx, perms)
      const granted: boolean = res.authResults.length > 0 && res.authResults[0] === 0
      if (!granted) { this.statusText = '未授予麦克风权限'; this.listening = false; return }
      await this.startAsr()
    } catch (e) {
      this.statusText = '当前设备不支持语音识别'
      this.listening = false
    }
  }

  aboutToDisappear(): void {
    this.releaseEngine()
  }

  private releaseEngine(): void {
    try {
      if (this.asrEngine) {
        this.asrEngine.finish(this.sessionId)
        this.asrEngine.shutdown()
        this.asrEngine = null
      }
    } catch (e) {
      // ignore
    }
  }

  async startAsr(): Promise<void> {
    const emptyParams: Record<string, Object> = {}
    const createParams: speechRecognizer.CreateEngineParams = { language: 'zh-CN', online: 1, extraParams: emptyParams }
    this.asrEngine = await speechRecognizer.createEngine(createParams)
    const listener: speechRecognizer.RecognitionListener = {
      onStart: (_sid: string, _msg: string): void => {},
      onEvent: (_sid: string, _code: number, _msg: string): void => {},
      onResult: (_sid: string, result: speechRecognizer.SpeechRecognitionResult): void => {
        if (result.result.length > 0) { this.recognized = result.result }
        if (result.isFinal || result.isLast) {
          this.listening = false
          const text: string = this.recognized.trim()
          if (text.length > 0) { this.confirm(text) }
          else { this.statusText = '未识别到内容，请重试' }
        }
      },
      onComplete: (_sid: string, _msg: string): void => { this.listening = false },
      onError: (_sid: string, _code: number, msg: string): void => {
        this.listening = false
        this.statusText = '识别失败：' + msg
      }
    }
    this.asrEngine.setListener(listener)
    const audioInfo: speechRecognizer.AudioInfo = { audioType: 'pcm', sampleRate: 16000, soundChannel: 1, sampleBit: 16 }
    const extra: Record<string, Object> = {
      'recognitionMode': 0, 'vadBegin': 2000, 'vadEnd': 3000, 'maxAudioDuration': 20000
    }
    const startParams: speechRecognizer.StartParams = {
      sessionId: this.sessionId, audioInfo: audioInfo, extraParams: extra
    }
    this.asrEngine.startListening(startParams)
  }

  private confirm(text: string): void {
    this.releaseEngine()
    this.onDone(text)
    this.controller.close()
  }

  build() {
    Column() {
      Text('语音输入')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.color_text_primary'))
        .margin({ top: 20 })

      Column() {
        Image($r('app.media.ic_voice2'))
          .width(48).height(48)
          .fillColor(this.listening ? this.themePrimary : $r('app.color.color_text_hint'))
      }
      .width(88).height(88)
      .borderRadius(44)
      .backgroundColor(this.themePrimaryContainer())
      .justifyContent(FlexAlign.Center)
      .margin({ top: 24 })

      Text(this.recognized.length > 0 ? this.recognized : this.statusText)
        .fontSize(15)
        .fontColor(this.recognized.length > 0
          ? $r('app.color.color_text_primary')
          : $r('app.color.color_text_secondary'))
        .textAlign(TextAlign.Center)
        .margin({ top: 24, left: 24, right: 24 })

      Row() {
        Button('取消')
          .backgroundColor(Color.Transparent)
          .fontColor(this.themePrimary)
          .layoutWeight(1)
          .onClick(() => { this.releaseEngine(); this.controller.close() })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 20, bottom: 12 })
    }
    .width('86%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(16)
  }

  private themePrimaryContainer(): ResourceColor {
    return $r('app.color.color_bg_secondary')
  }
}

/**
 * 主页 - 易词典首页
 * 对应 Android fragment_dict_welcome.xml
 */
@Entry
@Component
struct Index {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @StorageProp('themePrimaryContainer') themePrimaryContainer: ResourceColor = '#331E90FF'
  @State searchText: string = ''
  @State suggestWords: SuggestWordItem[] = []
  @State suggestLoading: boolean = false
  @State dsSentence: string = ''
  @State dsNote: string = ''
  @State dsImgUrl: string = ''
  @State dsDate: string = ''
  @State dsLoading: boolean = false
  @State dsLoadFailed: boolean = false
  @State wordListLearned: number = 0
  @State wordListProgress: number = 0
  @State wordListNoBook: boolean = true
  // 欢迎界面各卡片显隐（对应设置-欢迎界面）
  @State showSuggest: boolean = true
  @State showWordList: boolean = true
  @State showDailySentence: boolean = true
  @State showWordBook: boolean = true
  @State showGrammarCheck: boolean = true
  // 折叠标题栏：0=完全展开(大标题在下方) 1=完全折叠(小标题收进工具栏)
  @State collapseProgress: number = 0
  // 主页标题（默认 易词典；开启倒计时后显示 "名称: N天"）
  @State homeTitle: string = '易词典'
  // 通知点击跳转：EntryAbility 收到 targetPage 时更新此值，热启动也能响应
  @StorageLink('pendingRoute') @Watch('onPendingRoute') pendingRoute: string = ''

  private voiceDialog: CustomDialogController = new CustomDialogController({
    builder: VoiceInputDialog({ onDone: (text: string): void => { this.onVoiceResult(text) } }),
    customStyle: true,
    autoCancel: true
  })

  private onVoiceResult(text: string): void {
    const q: string = text.trim()
    if (q.length === 0) return
    router.pushUrl({ url: 'pages/DictPage', params: new DictRouterParams(q) })
  }
  private scroller: Scroller = new Scroller()

  onPendingRoute(): void {
    this.checkPendingRoute()
  }

  async aboutToAppear(): Promise<void> {
    await this.loadWelcomeConfig()
    await this.loadSuggestWords()
    await this.loadDailySentence()
    await this.loadWordListStats()
  }

  async onPageShow(): Promise<void> {
    await this.loadWelcomeConfig()
    this.checkPendingRoute()
  }

  checkPendingRoute(): void {
    const target = this.pendingRoute
    if (target && target.length > 0) {
      this.pendingRoute = ''
      router.pushUrl({ url: target })
    }
  }

  async loadWelcomeConfig(): Promise<void> {
    this.showSuggest = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_SUGGEST, true)
    this.showWordList = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_WORD_LIST, true)
    this.showDailySentence = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_DAILY_SENTENCE, true)
    this.showWordBook = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_WORD_BOOK, true)
    this.showGrammarCheck = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_GRAMMAR_CHECK, true)
    await this.computeHomeTitle()
  }

  // 计算主页标题：对应 Android DictWelcomeFragment.getMtTitle()
  async computeHomeTitle(): Promise<void> {
    const enabled: boolean = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_COUNTDOWN, false)
    const name: string = await ShareUtils.getString(ShareUtils.KEY_COUNTDOWN_NAME, '')
    const date: number = await ShareUtils.getNumber(ShareUtils.KEY_COUNTDOWN_DATE, 0)
    if (enabled && name.length > 0 && date > 0) {
      const now: number = Date.now()
      if (date < now) {
        if (this.isSameDay(date, now)) {
          this.homeTitle = `${name}: 今天`
        } else {
          // 已过期：重置倒计时，恢复默认标题
          await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_COUNTDOWN, false)
          await ShareUtils.remove(ShareUtils.KEY_COUNTDOWN_NAME)
          await ShareUtils.remove(ShareUtils.KEY_COUNTDOWN_DATE)
          this.homeTitle = '易词典'
        }
      } else {
        const diffDays: number = Math.floor((date - now) / 86400000) + 1
        if (diffDays <= 1) {
          this.homeTitle = `${name}: 明天`
        } else {
          this.homeTitle = `${name}: ${diffDays}天`
        }
      }
    } else {
      this.homeTitle = '易词典'
    }
  }

  isSameDay(a: number, b: number): boolean {
    const da: Date = new Date(a)
    const db: Date = new Date(b)
    return da.getFullYear() === db.getFullYear() && da.getMonth() === db.getMonth() && da.getDate() === db.getDate()
  }

  async loadSuggestWords(): Promise<void> {
    this.suggestLoading = true
    try {
      // 离线词典在 EntryAbility 中异步初始化，首页可能先于其就绪，
      // 因此重试若干次直到取到数据。
      for (let attempt = 0; attempt < 10; attempt++) {
        const sdd = AppStorage.get<SimpleDictData>('simpleDictData')
        if (sdd) {
          const list: SimpleDict[] = await sdd.getRandomSimpleDictList(10)
          if (list.length > 0) {
            this.suggestWords = list.map((item: SimpleDict) =>
              new SuggestWordItem(item.origin, item.translation)
            )
            break
          }
        }
        await new Promise<void>((resolve: () => void) => setTimeout(resolve, 400))
      }
    } catch (_e) {
      // ignore
    }
    this.suggestLoading = false
  }

  async loadDailySentence(): Promise<void> {
    this.dsLoading = true
    this.dsLoadFailed = false
    try {
      // 优先取 AppStorage 中的实例，否则新建（DB 未初始化的新实例仍可通过网络 API 获取数据）
      let dsd = AppStorage.get<DailySentenceData>('dailySentenceData')
      if (!dsd) {
        dsd = new DailySentenceData()
      }
      const vm = new DaySentenceViewModel(dsd)
      await vm.loadDailySentence()
      if (vm.currentSentence) {
        this.dsSentence = vm.currentSentence.content ?? ''
        this.dsNote = vm.currentSentence.note ?? ''
        this.dsImgUrl = vm.getImageUrl()
        this.dsDate = vm.currentDate
      } else {
        this.dsLoadFailed = true
      }
    } catch (_e) {
      this.dsLoadFailed = true
    }
    this.dsLoading = false
  }

  async loadWordListStats(): Promise<void> {
    try {
      const wld = AppStorage.get<WordListData>('wordListData')
      if (wld) {
        const selected = await wld.getSelectedTable()
        const configs = await wld.getAllWordListConfigs()
        const config = configs.find((c: WordListConfig) => c.tableName === selected)
        if (config) {
          this.wordListLearned = config.learnedCount
          this.wordListProgress = config.totalCount > 0
            ? Math.round((config.learnedCount / config.totalCount) * 100)
            : 0
          this.wordListNoBook = false
        }
      }
    } catch (_e) {
      // ignore
    }
  }

  build() {
    Column() {
      // 顶部：标题栏 + 搜索栏
      Column() {
        // 工具栏：右侧齿轮固定
        Row() {
          Blank()
          Image($r('app.media.ic_settings'))
            .width(22)
            .height(22)
            .fillColor($r('app.color.color_text_primary'))
            .margin({ right: 8 })
            .onClick(() => {
              router.pushUrl({ url: 'pages/SettingsPage' })
            })
        }
        .width('100%')
        .height(48)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)

        // 标题：随滚动进度在 30 → 19 之间连续缩放（无突变），行高同步收缩
        Row() {
          Text(this.homeTitle)
            .fontSize(30 - 11 * this.collapseProgress)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_text_primary'))
            .margin({ left: 8 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .height(52 - 22 * this.collapseProgress)
        .padding({ left: 16, right: 16 })
        .clip(true)
        .alignItems(VerticalAlign.Center)

        // 搜索栏卡片
        Row() {
          Text('点击这里搜索')
            .fontSize(15)
            .fontColor($r('app.color.color_text_hint'))
            .layoutWeight(1)
            .padding({ left: 17, top: 17, bottom: 17 })

          Image($r('app.media.ic_voice2'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_text_secondary'))
            .margin({ right: 15 })
            .onClick(() => { this.voiceDialog.open() })
        }
        .width('100%')
        .borderRadius(16)
        .backgroundColor($r('app.color.color_bg_secondary'))
        .margin({ left: 16, right: 16, top: 8, bottom: 8 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/QuickSearchPage' })
        })
      }
      .width('100%')
      .backgroundColor($r('app.color.color_bg_primary'))

      // 主内容区
      Scroll(this.scroller) {
        Column() {
          if (this.showSuggest) { this.buildSuggestSearchCard() }
          if (this.showWordList) { this.buildWordListCard() }
          if (this.showDailySentence) { this.buildDaySentenceCard() }
          if (this.showWordBook) { this.buildWordBookCard() }
          if (this.showGrammarCheck) { this.buildGrammarCheckCard() }
          Blank().height(24)
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .edgeEffect(EdgeEffect.Spring)
      .onDidScroll(() => {
        const y: number = this.scroller.currentOffset().yOffset
        const clamped: number = y < 0 ? 0 : (y > 52 ? 52 : y)
        this.collapseProgress = clamped / 52
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_secondary'))
  }

  @Builder
  buildSuggestSearchCard() {
    Column() {
      Row() {
        Image($r('app.media.ic_suggest_search'))
          .width(18)
          .height(18)
          .fillColor(this.themePrimary)
          .margin({ right: 6 })
        Text('推荐搜索')
          .fontSize(14)
          .fontColor($r('app.color.color_text_primary'))
        Blank()
        Image($r('app.media.ic_refresh'))
          .width(18)
          .height(18)
          .fillColor($r('app.color.color_text_secondary'))
          .onClick(async () => {
            await this.loadSuggestWords()
          })
      }
      .width('100%')
      .padding({ left: 14, right: 13, top: 12 })
      .alignItems(VerticalAlign.Center)

      if (this.suggestLoading) {
        Row() {
          LoadingProgress()
            .width(24).height(24)
            .color(this.themePrimary)
        }
        .width('100%')
        .height(60)
        .justifyContent(FlexAlign.Center)
      } else {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.suggestWords, (item: SuggestWordItem, index: number) => {
            Text(item.word)
              .fontSize(15)
              .fontColor($r('app.color.color_text_primary'))
              .padding({ left: 16, right: 16, top: 9, bottom: 9 })
              .backgroundColor($r('app.color.color_bg_primary'))
              .borderRadius(22)
              .shadow({ radius: 6, color: '#14000000', offsetY: 1 })
              .margin({ right: 10, bottom: 10 })
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/DictPage',
                  params: new DictRouterParams(item.word)
                })
              })
          }, (item: SuggestWordItem, index: number) => index.toString())
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 4, bottom: 12 })
      }
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder
  buildWordListCard() {
    Column() {
      Row() {
        Image($r('app.media.ic_word_list'))
          .width(18).height(18)
          .fillColor(this.themePrimary)
          .margin({ right: 6 })
        Text('背单词')
          .fontSize(14)
          .fontColor($r('app.color.color_text_primary'))
          .layoutWeight(1)
        Image($r('app.media.ic_refresh'))
          .width(18).height(18)
          .fillColor($r('app.color.color_text_secondary'))
          .onClick(async () => {
            await this.loadWordListStats()
          })
      }
      .width('100%')
      .padding({ left: 14, right: 13, top: 12, bottom: 8 })
      .alignItems(VerticalAlign.Center)

      if (this.wordListNoBook) {
        Text('您还没有选择单词书')
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 12, bottom: 12 })
      } else {
        Row() {
          Column() {
            Text('已学习')
              .fontSize(14)
              .fontColor($r('app.color.color_text_secondary'))
              .margin({ bottom: 4 })
            Row() {
              Text(this.wordListLearned.toString())
                .fontSize(38)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.color_text_primary'))
              Text('词')
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .margin({ left: 10 })
            }
          }
          .layoutWeight(1)
          .padding(12)
          .alignItems(HorizontalAlign.Center)

          Divider()
            .vertical(true)
            .height(32)
            .color($r('app.color.color_divider'))

          Column() {
            Text('进度')
              .fontSize(14)
              .fontColor($r('app.color.color_text_secondary'))
              .margin({ bottom: 4 })
            Row() {
              Text(this.wordListProgress.toString())
                .fontSize(38)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.color_text_primary'))
              Text('%')
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .margin({ left: 10 })
            }
          }
          .layoutWeight(1)
          .padding(12)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
      }
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/WordListPage' })
    })
  }

  @Builder
  buildDaySentenceCard() {
    Column() {
      Stack({ alignContent: Alignment.Bottom }) {
        if (this.dsImgUrl) {
          Image(this.dsImgUrl)
            .width('100%')
            .height(160)
            .objectFit(ImageFit.Cover)
            .borderRadius({ topLeft: 12, topRight: 12 })
        } else {
          Column()
            .width('100%')
            .height(160)
            .backgroundColor($r('app.color.color_bg_secondary'))
            .borderRadius({ topLeft: 12, topRight: 12 })
        }
        Text(this.dsDate)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .padding({ left: 12, right: 12, bottom: 8 })
          .width('100%')
      }

      if (this.dsLoading) {
        Row() {
          LoadingProgress()
            .width(24).height(24)
            .color(this.themePrimary)
        }
        .width('100%')
        .height(60)
        .justifyContent(FlexAlign.Center)
      } else if (this.dsLoadFailed) {
        Row() {
          Text('加载失败，点击重试')
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .width('100%')
        .height(60)
        .justifyContent(FlexAlign.Center)
        .onClick(async () => {
          await this.loadDailySentence()
        })
      } else {
        Text(this.dsSentence)
          .fontSize(16)
          .fontColor($r('app.color.color_text_primary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .padding({ left: 12, right: 12, top: 8, bottom: 2 })
          .width('100%')
        Text(this.dsNote)
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .padding({ left: 12, right: 12, bottom: 12 })
          .width('100%')
      }
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/DaySentencePage' })
    })
  }

  @Builder
  buildWordBookCard() {
    Row() {
      Column() {
        Text('单词本')
          .fontSize(15)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ bottom: 2 })
        Text('管理你的生词本')
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .padding({ left: 16, top: 16, bottom: 16 })

      Row() {
        Image($r('app.media.ic_word_book'))
          .width(26).height(26)
          .fillColor(this.themePrimary)
      }
      .width(48).height(48)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.themePrimaryContainer)
      .borderRadius(12)
      .margin({ right: 16 })
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/WordBookPage' })
    })
  }

  @Builder
  buildGrammarCheckCard() {
    Row() {
      Column() {
        Text('语法检查')
          .fontSize(15)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ bottom: 2 })
        Text('检查英语语法错误')
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .padding({ left: 16, top: 16, bottom: 16 })

      Row() {
        Image($r('app.media.ic_grammar_check'))
          .width(26).height(26)
          .fillColor(this.themePrimary)
      }
      .width(48).height(48)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.themePrimaryContainer)
      .borderRadius(12)
      .margin({ right: 16 })
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/GrammarCheckPage' })
    })
  }
}
