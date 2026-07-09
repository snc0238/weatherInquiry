import { router, promptAction } from '@kit.ArkUI'
import { common, ConfigurationConstant } from '@kit.AbilityKit'
import { fileIo } from '@kit.CoreFileKit'
import { ShareUtils } from '../utils/ShareUtils'
import { THEME_COLORS, THEME_COLOR_NAMES } from '../utils/Constants'
import { ThemeManager } from '../utils/ThemeManager'
import { NotificationUtils } from '../utils/NotificationUtils'
import { WordListData } from '../database/WordListData'
import { WordBookData } from '../database/WordBookData'
import { SearchHistoryData } from '../database/SearchHistoryData'

interface VoiceOpt { key: number, label: string }
interface DarkOpt { key: number, label: string }

const VOICE_OPTS: VoiceOpt[] = [{ key: 0, label: '美' }, { key: 1, label: '英' }]
// 0=跟随系统 1=始终开启(深色) 2=始终关闭(浅色)，与 Android darkModeMap 对齐
const DARK_OPTS: DarkOpt[] = [
  { key: 0, label: '跟随系统' },
  { key: 1, label: '始终开启' },
  { key: 2, label: '始终关闭' }
]
const THEME_KEYS: string[] = Object.keys(THEME_COLORS)

/**
 * 设置页面
 * 对应 Android activity_settings.xml + fragment_settings_main.xml
 */
@Entry
@Component
struct SettingsPage {
  @State darkMode: number = 0
  @State defaultVoice: number = 0
  @State selectedThemeColor: string = 'DodgerBlue'
  @State quickSearchEnabled: boolean = false
  @State appBrowserEnabled: boolean = true
  @State systemThemeColor: boolean = false
  @State cacheText: string = ''
  @StorageProp('themePrimary') themePrimary: ResourceColor = ThemeManager.DEFAULT

  async aboutToAppear(): Promise<void> {
    this.darkMode = await ShareUtils.getNumber(ShareUtils.KEY_DARK_MODE, 0)
    this.defaultVoice = await ShareUtils.getNumber(ShareUtils.KEY_DEFAULT_VOICE, 0)
    this.selectedThemeColor = await ShareUtils.getString(ShareUtils.KEY_THEME_COLOR, 'DodgerBlue')
    this.quickSearchEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_QUICK_SEARCH_ENABLED, false)
    this.appBrowserEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_APP_BROWSER_ENABLED, true)
    this.systemThemeColor = await ShareUtils.getBoolean('is_use_system_theme', false)
    this.calcCacheSize()
  }

  build() {
    Column() {
      // 顶部工具栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(22).height(22)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          // ===== 单词学习 =====
          this.SectionHeader('单词学习')
          Row() {
            this.RowIcon($r('app.media.ic_quick_search'))
            Column() {
              Text('快速查词').fontSize(16).fontColor($r('app.color.color_text_primary'))
              Text('通知栏快速查词').fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.quickSearchEnabled })
              .selectedColor(this.themePrimary)
              .onChange((v: boolean) => { this.onQuickSearch(v) })
          }
          .width('100%').padding(16).alignItems(VerticalAlign.Center)
          this.VoiceItem()
          this.ActionItem($r('app.media.ic_clear_history'), '清除搜索记录', '清除搜索框下全部历史记录',
            () => { this.onClearHistory() })
          this.ActionItem($r('app.media.ic_clear_word_book'), '清空单词本', '清空并删除所有单词本',
            () => { this.onClearWordBook() })
          this.ActionItem($r('app.media.ic_clear_word_list'), '重置背单词', '重置所有单词书并清空背单词数据',
            () => { this.onResetWordList() })

          // ===== 界面外观 =====
          this.SectionHeader('界面外观')
          this.NavItem($r('app.media.ic_welcome_screen'), '欢迎界面',
            () => { router.pushUrl({ url: 'pages/WelcomeScreenPage' }) })
          this.NavItem($r('app.media.ic_dict_card'), '词典卡片',
            () => { router.pushUrl({ url: 'pages/DictCardPage' }) })

          // ===== 主题 =====
          this.SectionHeader('主题')
          Row() {
            this.RowIcon($r('app.media.ic_system_theme_color'))
            Column() {
              Text('系统主题色').fontSize(16).fontColor($r('app.color.color_text_primary'))
              Text('使用系统主题颜色作为应用主题颜色').fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.systemThemeColor })
              .selectedColor(this.themePrimary)
              .onChange((v: boolean) => { this.onSystemTheme(v) })
          }
          .width('100%').padding(16).alignItems(VerticalAlign.Center)
          this.ThemeColorItem()
          this.DarkModeItem()

          // ===== 其它 =====
          this.SectionHeader('其它')
          Row() {
            this.RowIcon($r('app.media.ic_app_browser'))
            Column() {
              Text('应用内浏览器').fontSize(16).fontColor($r('app.color.color_text_primary'))
              Text('打开外部链接时，不使用外部浏览器，而是在应用内查看').fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.appBrowserEnabled })
              .selectedColor(this.themePrimary)
              .onChange((v: boolean) => { this.onAppBrowser(v) })
          }
          .width('100%').padding(16).alignItems(VerticalAlign.Center)
          this.CacheItem()
          this.NavItem($r('app.media.ic_about'), '关于应用',
            () => { router.pushUrl({ url: 'pages/AboutPage' }) })

          Blank().height(24)
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }

  // ---------- 通用行控件 ----------
  @Builder
  SectionHeader(title: string) {
    Text(title)
      .fontSize(14)
      .fontColor(this.themePrimary)
      .padding({ left: 16, top: 16, bottom: 6 })
      .width('100%')
  }

  @Builder
  RowIcon(icon: Resource) {
    Image(icon)
      .width(20).height(20)
      .fillColor($r('app.color.color_text_primary'))
      .margin({ right: 16 })
  }

  @Builder
  ActionItem(icon: Resource, title: string, desc: string, onClick: () => void) {
    Row() {
      this.RowIcon(icon)
      Column() {
        Text(title).fontSize(16).fontColor($r('app.color.color_text_primary'))
        Text(desc).fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
    .onClick(onClick)
  }

  @Builder
  NavItem(icon: Resource, title: string, onClick: () => void) {
    Row() {
      this.RowIcon(icon)
      Text(title).fontSize(16).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
      Image($r('app.media.ic_right'))
        .width(14).height(14)
        .fillColor($r('app.color.color_text_hint'))
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
    .onClick(onClick)
  }

  @Builder
  ValueRow(icon: Resource, title: string, value: string) {
    Row() {
      this.RowIcon(icon)
      Text(title).fontSize(16).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
      Text(value).fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ right: 8 })
      Image($r('app.media.ic_unfold_up_and_down'))
        .width(14).height(14)
        .fillColor($r('app.color.color_text_hint'))
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
  }

  // ---------- 默认发音 ----------
  @Builder
  VoiceMenu() {
    Menu() {
      ForEach(VOICE_OPTS, (o: VoiceOpt) => {
        MenuItem({ content: o.label })
          .selected(this.defaultVoice === o.key)
          .onClick(() => {
            this.defaultVoice = o.key
            ShareUtils.putNumber(ShareUtils.KEY_DEFAULT_VOICE, o.key)
          })
      }, (o: VoiceOpt) => o.key.toString())
    }
  }

  @Builder
  VoiceItem() {
    Row() {
      this.RowIcon($r('app.media.ic_def_voice'))
      Text('默认发音').fontSize(16).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
      Row() {
        Text(this.defaultVoice === 0 ? '美' : '英')
          .fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ right: 8 })
        Image($r('app.media.ic_unfold_up_and_down')).width(14).height(14)
          .fillColor($r('app.color.color_text_hint'))
      }
      .alignItems(VerticalAlign.Center)
      .bindMenu(this.VoiceMenu(), { placement: Placement.BottomRight })
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
  }

  // ---------- 主题颜色 ----------
  @Builder
  ThemeMenu() {
    Menu() {
      ForEach(THEME_KEYS, (k: string) => {
        MenuItem({ content: THEME_COLOR_NAMES[k] ?? k })
          .selected(this.selectedThemeColor === k)
          .onClick(() => {
            this.selectedThemeColor = k
            ShareUtils.putString(ShareUtils.KEY_THEME_COLOR, k)
            if (!this.systemThemeColor) {
              ThemeManager.apply(THEME_COLORS[k] ?? ThemeManager.DEFAULT)
            }
          })
      }, (k: string) => k)
    }
  }

  @Builder
  ThemeColorItem() {
    Row() {
      this.RowIcon($r('app.media.ic_theme_color'))
      Text('主题颜色').fontSize(16).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
      Row() {
        Text(THEME_COLOR_NAMES[this.selectedThemeColor] ?? this.selectedThemeColor)
          .fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ right: 8 })
        Image($r('app.media.ic_unfold_up_and_down')).width(14).height(14)
          .fillColor($r('app.color.color_text_hint'))
      }
      .alignItems(VerticalAlign.Center)
      .bindMenu(this.ThemeMenu(), { placement: Placement.BottomRight })
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
  }

  // ---------- 深色模式 ----------
  @Builder
  DarkMenu() {
    Menu() {
      ForEach(DARK_OPTS, (o: DarkOpt) => {
        MenuItem({ content: o.label })
          .selected(this.darkMode === o.key)
          .onClick(() => {
            this.darkMode = o.key
            ShareUtils.putNumber(ShareUtils.KEY_DARK_MODE, o.key)
            this.applyDarkMode(o.key)
          })
      }, (o: DarkOpt) => o.key.toString())
    }
  }

  @Builder
  DarkModeItem() {
    Row() {
      this.RowIcon($r('app.media.ic_dark_mode'))
      Text('深色模式').fontSize(16).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
      Row() {
        Text(this.darkModeLabel())
          .fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ right: 8 })
        Image($r('app.media.ic_unfold_up_and_down')).width(14).height(14)
          .fillColor($r('app.color.color_text_hint'))
      }
      .alignItems(VerticalAlign.Center)
      .bindMenu(this.DarkMenu(), { placement: Placement.BottomRight })
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
  }

  // ---------- 清除缓存 ----------
  @Builder
  CacheItem() {
    Row() {
      this.RowIcon($r('app.media.ic_clear_cache'))
      Column() {
        Text('清除缓存').fontSize(16).fontColor($r('app.color.color_text_primary'))
        Text('清除应用程序在使用中产生的缓存文件')
          .fontSize(14).fontColor($r('app.color.color_text_secondary')).margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text(this.cacheText).fontSize(14).fontColor($r('app.color.color_text_secondary'))
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
    .onClick(() => { this.onClearCache() })
  }

  // ---------- 逻辑 ----------
  darkModeLabel(): string {
    const found = DARK_OPTS.find((o: DarkOpt) => o.key === this.darkMode)
    return found ? found.label : '跟随系统'
  }

  applyDarkMode(mode: number): void {
    const ctx = getContext(this) as common.UIAbilityContext
    const appCtx = ctx.getApplicationContext()
    let cm: ConfigurationConstant.ColorMode = ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET
    if (mode === 1) cm = ConfigurationConstant.ColorMode.COLOR_MODE_DARK
    else if (mode === 2) cm = ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
    appCtx.setColorMode(cm)
  }

  onQuickSearch(v: boolean): void {
    this.quickSearchEnabled = v
    ShareUtils.putBoolean(ShareUtils.KEY_QUICK_SEARCH_ENABLED, v)
    const ctx = getContext(this) as common.UIAbilityContext
    if (v) {
      NotificationUtils.requestEnable(ctx).then(() => {
        NotificationUtils.publishQuickSearch(ctx)
      })
    } else {
      NotificationUtils.cancelQuickSearch()
    }
  }

  onAppBrowser(v: boolean): void {
    this.appBrowserEnabled = v
    ShareUtils.putBoolean(ShareUtils.KEY_APP_BROWSER_ENABLED, v)
  }

  onSystemTheme(v: boolean): void {
    this.systemThemeColor = v
    ShareUtils.putBoolean('is_use_system_theme', v)
    if (v) {
      ThemeManager.apply(ThemeManager.DEFAULT)
    } else {
      ThemeManager.apply(THEME_COLORS[this.selectedThemeColor] ?? ThemeManager.DEFAULT)
    }
  }

  confirmDialog(message: string, onOk: () => void): void {
    AlertDialog.show({
      title: '提示',
      message: message,
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确认',
        fontColor: this.themePrimary,
        action: () => { onOk() }
      }
    })
  }

  toast(msg: string): void {
    promptAction.showToast({ message: msg, duration: 1800 })
  }

  onClearHistory(): void {
    this.confirmDialog('这将会清除所有的单词搜索记录，且无法撤销，确认继续吗？', async () => {
      const db = AppStorage.get<SearchHistoryData>('searchHistoryData')
      let ok = false
      if (db) ok = await db.deleteAllSearchRecords()
      this.toast(ok ? '清除搜索记录成功' : '操作失败')
    })
  }

  onClearWordBook(): void {
    this.confirmDialog('这将会删除所有单词本，单词本中的单词也将一并删除，且无法撤销，确认继续吗？', async () => {
      const db = AppStorage.get<WordBookData>('wordBookData')
      let ok = false
      if (db) ok = await db.deleteAllWordBooks()
      this.toast(ok ? '清空单词本成功' : '操作失败')
    })
  }

  onResetWordList(): void {
    this.confirmDialog('是否重置背单词，这将会重置所有单词书并清空背单词数据，且无法撤销，确认继续吗？', async () => {
      const db = AppStorage.get<WordListData>('wordListData')
      let ok = false
      if (db) ok = await db.resetAllWordLists()
      this.toast(ok ? '重置背单词成功' : '操作失败')
    })
  }

  async calcCacheSize(): Promise<void> {
    try {
      const ctx = getContext(this) as common.UIAbilityContext
      const size = await this.dirSize(ctx.cacheDir)
      this.cacheText = this.formatSize(size)
    } catch (e) {
      this.cacheText = '0B'
    }
  }

  onClearCache(): void {
    try {
      const ctx = getContext(this) as common.UIAbilityContext
      this.clearDir(ctx.cacheDir)
      this.calcCacheSize()
      this.toast('清除缓存成功')
    } catch (e) {
      this.toast('操作失败')
    }
  }

  async dirSize(dir: string): Promise<number> {
    let total = 0
    let names: string[] = []
    try {
      names = fileIo.listFileSync(dir)
    } catch (e) {
      return 0
    }
    for (const name of names) {
      const p = `${dir}/${name}`
      const st = fileIo.statSync(p)
      if (st.isDirectory()) {
        total += await this.dirSize(p)
      } else {
        total += st.size
      }
    }
    return total
  }

  clearDir(dir: string): void {
    let names: string[] = []
    try {
      names = fileIo.listFileSync(dir)
    } catch (e) {
      return
    }
    for (const name of names) {
      const p = `${dir}/${name}`
      const st = fileIo.statSync(p)
      if (st.isDirectory()) {
        try { fileIo.rmdirSync(p) } catch (e) {}
      } else {
        try { fileIo.unlinkSync(p) } catch (e) {}
      }
    }
  }

  formatSize(bytes: number): string {
    if (bytes <= 0) return '0B'
    const kb = bytes / 1024
    if (kb < 1024) return `${kb.toFixed(2)}KB`
    const mb = kb / 1024
    if (mb < 1024) return `${mb.toFixed(2)}MB`
    return `${(mb / 1024).toFixed(2)}GB`
  }
}
