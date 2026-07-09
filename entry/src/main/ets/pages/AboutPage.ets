import { router } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { LinkUtils } from '../utils/LinkUtils'

interface OpenSourceItem {
  name: string
  desc: string
  url: string
  license: string
}

/**
 * 关于应用 页面
 * 对应 Android fragment_settings_about.xml
 */
@Entry
@Component
struct AboutPage {
  @StorageProp('themePrimary') themePrimary: ResourceColor = '#1E90FF'

  private openSourceItems: OpenSourceItem[] = [
    { name: 'Xhttp2 - xuexiangjys', desc: 'A powerful network request library, encapsulated using the RxJava2 + Retrofit2 + OKHttp combination.', url: 'https://github.com/xuexiangjys/XHttp2', license: 'Apache-2.0 License' },
    { name: 'Retrofit - square', desc: 'Type-safe HTTP client for Android and Java by Square, Inc.', url: 'https://github.com/square/retrofit', license: 'Apache-2.0 License' },
    { name: 'OkHttp - square', desc: 'An HTTP & HTTP/2 client for Android and Java applications.', url: 'https://github.com/square/okhttp', license: 'Apache-2.0 License' },
    { name: 'Gson - Google', desc: 'A Java serialization library that can convert Java Objects into JSON and back.', url: 'https://github.com/google/gson', license: 'Apache-2.0 License' },
    { name: 'flexbox-layout - Google', desc: 'Brings the similar capabilities of CSS Flexible Box Layout Module to Android.', url: 'https://github.com/google/flexbox-layout', license: 'Apache-2.0 License' },
    { name: 'RxJava - ReactiveX', desc: 'A library for composing asynchronous and event-based programs using observable sequences for the Java VM.', url: 'https://github.com/ReactiveX/RxJava', license: 'Apache-2.0 License' },
    { name: 'RxAndroid - ReactiveX', desc: 'RxJava bindings for Android.', url: 'https://github.com/ReactiveX/RxAndroid', license: 'Apache-2.0 License' },
    { name: 'PhotoView - Baseflow', desc: 'An easily usable implementation of a zooming Android ImageView.', url: 'https://github.com/Baseflow/PhotoView', license: 'Apache-2.0 License' },
    { name: 'coil - coil-kt', desc: 'Image loading for Android backed by Kotlin Coroutines.', url: 'https://github.com/coil-kt/coil', license: 'Apache-2.0 License' },
    { name: 'AndRatingBar - wdsqjq', desc: 'A RatingBar library for android, customizable size, color, spacing and image.', url: 'https://github.com/wdsqjq/AndRatingBar', license: 'Apache-2.0 License' },
    { name: 'WebProgress - youlookwhat', desc: 'An Android WebView progress bar display control.', url: 'https://github.com/youlookwhat/WebProgress', license: 'Apache-2.0 License' },
    { name: 'RikkaX - RikkaApps', desc: 'Libraries used in Rikka apps.', url: 'https://github.com/RikkaApps/RikkaX', license: 'MIT License' }
  ]

  private openLink(url: string): void {
    const ctx = getContext(this) as common.UIAbilityContext
    LinkUtils.open(ctx, url)
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(22).height(22)
          .fillColor($r('app.color.color_text_primary'))
          .onClick(() => router.back())
        Text('关于应用')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .margin({ left: 16 })
      }
      .width('100%').height(56).padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          // === 应用信息 ===
          this.Header('应用信息')

          // 应用包信息：图标 + 名称/版本 + 发现新版本
          Row() {
            Image($r('app.media.ic_app_icon'))
              .width(48).height(48)
              .borderRadius(12)
              .margin({ right: 16 })
            Column() {
              Row() {
                Text('易词典')
                  .fontSize(16)
                  .fontColor($r('app.color.color_text_primary'))
                Text('v1.1.3')
                  .fontSize(13)
                  .fontColor($r('app.color.color_text_secondary'))
                  .margin({ left: 6 })
              }
              Text('com.qxtao.easydict')
                .fontSize(13)
                .fontColor($r('app.color.color_text_secondary'))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Image($r('app.media.ic_right')).width(14).height(14)
              .fillColor($r('app.color.color_text_hint'))
          }
          .width('100%').padding(16).alignItems(VerticalAlign.Center)
          .onClick(() => { this.openLink('https://github.com/snc0238/EasyDict_HarmonyOS/releases') })

          // 开源仓库
          this.LinkItem($r('app.media.ic_github'), '开源仓库', 'https://github.com/snc0238/EasyDict_HarmonyOS', true, () => {
            this.openLink('https://github.com/snc0238/EasyDict_HarmonyOS')
          })
          // 图标素材
          this.LinkItem($r('app.media.ic_iconfont'), '图标素材', 'https://www.iconfont.cn', false, () => {
            this.openLink('https://www.iconfont.cn')
          })

          // === 开源相关 ===
          this.Header('开源相关')
          ForEach(this.openSourceItems, (item: OpenSourceItem) => {
            this.OpenSourceRow(item)
          }, (item: OpenSourceItem) => item.name)

          Blank().height(24)
        }
        .width('100%')
      }
      .scrollBar(BarState.Off).layoutWeight(1).align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor($r('app.color.color_bg_primary'))
  }

  @Builder
  Header(title: string) {
    Text(title)
      .fontSize(14).fontColor(this.themePrimary)
      .padding({ left: 16, top: 16, bottom: 6 }).width('100%')
  }

  @Builder
  LinkItem(icon: Resource, title: string, sub: string, tint: boolean, onClick: () => void) {
    Row() {
      if (tint) {
        Image(icon).width(20).height(20)
          .fillColor($r('app.color.color_text_primary')).margin({ right: 16 })
      } else {
        Image(icon).width(20).height(20).margin({ right: 16 })
      }
      Column() {
        Text(title).fontSize(16).fontColor($r('app.color.color_text_primary'))
        if (sub) {
          Text(sub).fontSize(13).fontColor($r('app.color.color_text_secondary')).margin({ top: 2 })
        }
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)
      Image($r('app.media.ic_right')).width(14).height(14)
        .fillColor($r('app.color.color_text_hint'))
    }
    .width('100%').padding(16).alignItems(VerticalAlign.Center)
    .onClick(onClick)
  }

  @Builder
  OpenSourceRow(item: OpenSourceItem) {
    Row() {
      Column() {
        Text(item.name)
          .fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .width('100%')
        Text(item.desc)
          .fontSize(13)
          .fontColor($r('app.color.color_text_secondary'))
          .width('100%')
          .margin({ top: 4 })
        Text(item.url)
          .fontSize(13)
          .fontColor($r('app.color.color_text_secondary'))
          .width('100%')
          .margin({ top: 4 })
        Text(item.license)
          .fontSize(13)
          .fontColor($r('app.color.color_text_secondary'))
          .width('100%')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Image($r('app.media.ic_right')).width(14).height(14)
        .fillColor($r('app.color.color_text_hint'))
        .margin({ left: 12 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .onClick(() => { this.openLink(item.url) })
  }
}
