import { router, promptAction } from '@kit.ArkUI'
import { ShareUtils } from '../utils/ShareUtils'

/**
 * 倒计时设置弹窗（名称 + 目标日期）
 * 对应 Android dialog_count_down_input.xml + showCountDownSettingDialog()
 */
@CustomDialog
struct CountDownDialog {
  controller: CustomDialogController
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  initName: string = ''
  initDateMs: number = 0
  @State cdName: string = ''
  @State selectedDate: Date = new Date()
  onConfirm: (name: string, dateMs: number) => void = () => {}
  onCancel: () => void = () => {}

  aboutToAppear(): void {
    this.cdName = this.initName
    if (this.initDateMs > 0) { this.selectedDate = new Date(this.initDateMs) }
  }

  build() {
    Column() {
      Text('添加倒计时')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.color_text_primary'))
        .margin({ top: 20, bottom: 20 })

      TextInput({ placeholder: '请输入倒计时名称', text: this.cdName })
        .maxLength(8)
        .height(52)
        .backgroundColor($r('app.color.color_bg_secondary'))
        .borderRadius(12)
        .margin({ left: 12, right: 12 })
        .onChange((v: string) => { this.cdName = v })

      DatePicker({ start: new Date(), selected: this.selectedDate })
        .margin({ top: 12, left: 12, right: 12 })
        .onDateChange((v: Date) => { this.selectedDate = v })

      Row() {
        Blank()
        Button('取消')
          .backgroundColor(Color.Transparent)
          .fontColor(this.themePrimary)
          .fontWeight(FontWeight.Bold)
          .onClick(() => { this.onCancel(); this.controller.close() })
        Button('确定')
          .backgroundColor(Color.Transparent)
          .fontColor(this.themePrimary)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 8 })
          .onClick(() => {
            const name: string = this.cdName.trim()
            if (name.length === 0) {
              promptAction.showToast({ message: '无效输入' })
              return
            }
            const d: Date = this.selectedDate
            const midnight: number = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime()
            this.onConfirm(name, midnight)
            this.controller.close()
          })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 20, bottom: 12 })
    }
    .width('90%')
    .backgroundColor($r('app.color.color_bg_primary'))
    .borderRadius(16)
  }
}

/**
 * 欢迎界面设置页面
 * 对应 Android fragment_settings_welcome_screen.xml
 */
@Entry
@Component
struct WelcomeScreenPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State countDownEnabled: boolean = false
  @State cdName: string = ''
  @State cdDateMs: number = 0
  @State suggestSearchEnabled: boolean = true
  @State wordListEnabled: boolean = true
  @State dailySentenceEnabled: boolean = true
  @State wordBookEnabled: boolean = true
  @State grammarCheckEnabled: boolean = true

  private countDownDialog: CustomDialogController = new CustomDialogController({
    builder: CountDownDialog({
      initName: this.cdName,
      initDateMs: this.cdDateMs,
      onConfirm: (name: string, dateMs: number): void => { this.onCountDownConfirm(name, dateMs) },
      onCancel: (): void => { this.onCountDownRevert() }
    }),
    customStyle: true,
    autoCancel: true,
    cancel: (): void => { this.onCountDownRevert() }
  })

  async onCountDownConfirm(name: string, dateMs: number): Promise<void> {
    await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_COUNTDOWN, true)
    await ShareUtils.putString(ShareUtils.KEY_COUNTDOWN_NAME, name)
    await ShareUtils.putNumber(ShareUtils.KEY_COUNTDOWN_DATE, dateMs)
    this.cdName = name
    this.cdDateMs = dateMs
    this.countDownEnabled = true
    promptAction.showToast({ message: '添加倒计时成功' })
  }

  // 关闭倒计时：清除持久值
  async onCountDownDisable(): Promise<void> {
    await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_COUNTDOWN, false)
    await ShareUtils.remove(ShareUtils.KEY_COUNTDOWN_NAME)
    await ShareUtils.remove(ShareUtils.KEY_COUNTDOWN_DATE)
    this.cdName = ''
    this.cdDateMs = 0
    this.countDownEnabled = false
  }

  // 取消弹窗：不清除既有倒计时，仅按已保存状态回退开关
  onCountDownRevert(): void {
    this.countDownEnabled = this.cdName.length > 0 && this.cdDateMs > 0
  }

  async aboutToAppear(): Promise<void> {
    const cdName: string = await ShareUtils.getString(ShareUtils.KEY_COUNTDOWN_NAME, '')
    const cdDate: number = await ShareUtils.getNumber(ShareUtils.KEY_COUNTDOWN_DATE, 0)
    this.cdName = cdName
    this.cdDateMs = cdDate
    this.countDownEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_COUNTDOWN, false)
      && cdName.length > 0 && cdDate > 0
    this.suggestSearchEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_SUGGEST, true)
    this.wordListEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_WORD_LIST, true)
    this.dailySentenceEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_DAILY_SENTENCE, true)
    this.wordBookEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_WORD_BOOK, true)
    this.grammarCheckEnabled = await ShareUtils.getBoolean(ShareUtils.KEY_WELCOME_GRAMMAR_CHECK, true)
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text('欢迎界面')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ left: 12 })
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })

      Scroll() {
        Column() {
          // === 功能管理 ===
          this.buildSectionHeader('功能管理')

          // 倒计时
          Row() {
            Text('倒计时').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.countDownEnabled })
              .selectedColor(this.themePrimary)
              .onChange(async (isOn: boolean) => {
                if (isOn) {
                  // 打开设置弹窗，预填已有名称/日期；确认后才写入，取消回退开关
                  this.countDownEnabled = true
                  this.countDownDialog.open()
                } else {
                  await this.onCountDownDisable()
                }
              })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          // 推荐搜索
          Row() {
            Text('推荐搜索').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.suggestSearchEnabled })
              .selectedColor(this.themePrimary)
              .onChange(async (isOn: boolean) => {
                this.suggestSearchEnabled = isOn
                await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_SUGGEST, isOn)
              })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          // 背单词
          Row() {
            Text('背单词').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.wordListEnabled })
              .selectedColor(this.themePrimary)
              .onChange(async (isOn: boolean) => {
                this.wordListEnabled = isOn
                await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_WORD_LIST, isOn)
              })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          // 每日一句
          Row() {
            Text('每日一句').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.dailySentenceEnabled })
              .selectedColor(this.themePrimary)
              .onChange(async (isOn: boolean) => {
                this.dailySentenceEnabled = isOn
                await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_DAILY_SENTENCE, isOn)
              })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          // 单词本
          Row() {
            Text('单词本').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.wordBookEnabled })
              .selectedColor(this.themePrimary)
              .onChange(async (isOn: boolean) => {
                this.wordBookEnabled = isOn
                await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_WORD_BOOK, isOn)
              })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          // 语法检查
          Row() {
            Text('语法检查').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.grammarCheckEnabled })
              .selectedColor(this.themePrimary)
              .onChange(async (isOn: boolean) => {
                this.grammarCheckEnabled = isOn
                await ShareUtils.putBoolean(ShareUtils.KEY_WELCOME_GRAMMAR_CHECK, isOn)
              })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Blank().height(40)
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }

  @Builder
  buildSectionHeader(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor(this.themePrimary)
      .fontWeight(FontWeight.Medium)
      .padding({ left: 16, top: 20, bottom: 6 })
      .width('100%')
  }
}
