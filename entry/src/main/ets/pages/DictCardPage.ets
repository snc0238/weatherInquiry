import { router } from '@kit.ArkUI'
import { ShareUtils } from '../utils/ShareUtils'

/**
 * 词典卡片设置页面
 * 对应 Android fragment_settings_dict_card.xml
 */
@Entry
@Component
struct DictCardPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'
  @State blngSentsEnabled: boolean = true
  @State authSentsEnabled: boolean = true
  @State webTransEnabled: boolean = true
  @State specialEnabled: boolean = true
  @State thesaurusEnabled: boolean = true
  @State phraseEnabled: boolean = true
  @State relWordEnabled: boolean = true
  @State etymEnabled: boolean = true
  @State baikeEnabled: boolean = true
  @State externalEnabled: boolean = true

  async aboutToAppear(): Promise<void> {
    this.blngSentsEnabled = await ShareUtils.getBoolean('dict_blng_sents', true)
    this.authSentsEnabled = await ShareUtils.getBoolean('dict_auth_sents', true)
    this.webTransEnabled = await ShareUtils.getBoolean('dict_web_trans', true)
    this.specialEnabled = await ShareUtils.getBoolean('dict_special', true)
    this.thesaurusEnabled = await ShareUtils.getBoolean('dict_thesaurus', true)
    this.phraseEnabled = await ShareUtils.getBoolean('dict_phrase', true)
    this.relWordEnabled = await ShareUtils.getBoolean('dict_rel_word', true)
    this.etymEnabled = await ShareUtils.getBoolean('dict_etym', true)
    this.baikeEnabled = await ShareUtils.getBoolean('dict_baike', true)
    this.externalEnabled = await ShareUtils.getBoolean('dict_external', true)
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left'))
          .width(24).height(24)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text('词典卡片')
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

          Row() {
            Text('双语例句').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.blngSentsEnabled })
              .onChange(async (v: boolean) => { this.blngSentsEnabled = v; await ShareUtils.putBoolean('dict_blng_sents', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('权威例句').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.authSentsEnabled })
              .onChange(async (v: boolean) => { this.authSentsEnabled = v; await ShareUtils.putBoolean('dict_auth_sents', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('网络释义').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.webTransEnabled })
              .onChange(async (v: boolean) => { this.webTransEnabled = v; await ShareUtils.putBoolean('dict_web_trans', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('专业释义').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.specialEnabled })
              .onChange(async (v: boolean) => { this.specialEnabled = v; await ShareUtils.putBoolean('dict_special', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('同反义词').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.thesaurusEnabled })
              .onChange(async (v: boolean) => { this.thesaurusEnabled = v; await ShareUtils.putBoolean('dict_thesaurus', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('词组短语').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.phraseEnabled })
              .onChange(async (v: boolean) => { this.phraseEnabled = v; await ShareUtils.putBoolean('dict_phrase', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('同根词').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.relWordEnabled })
              .onChange(async (v: boolean) => { this.relWordEnabled = v; await ShareUtils.putBoolean('dict_rel_word', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('词源').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.etymEnabled })
              .onChange(async (v: boolean) => { this.etymEnabled = v; await ShareUtils.putBoolean('dict_etym', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('百科').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.baikeEnabled })
              .onChange(async (v: boolean) => { this.baikeEnabled = v; await ShareUtils.putBoolean('dict_baike', v) })
          }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })

          Row() {
            Text('词典翻译').fontSize(15).fontColor($r('app.color.color_text_primary')).layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.externalEnabled })
              .onChange(async (v: boolean) => { this.externalEnabled = v; await ShareUtils.putBoolean('dict_external', v) })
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
