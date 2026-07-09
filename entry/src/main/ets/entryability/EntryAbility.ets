import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit'
import { window } from '@kit.ArkUI'
import { SearchHistoryData } from '../database/SearchHistoryData'
import { SimpleDictData } from '../database/SimpleDictData'
import { WordBookData } from '../database/WordBookData'
import { DailySentenceData } from '../database/DailySentenceData'
import { WordListData } from '../database/WordListData'
import { ShareUtils } from '../utils/ShareUtils'
import { ThemeManager } from '../utils/ThemeManager'

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    const ctx = this.context
    // 先写入默认主题色，保证首帧有值
    ThemeManager.initDefault()
    const searchHistoryData = new SearchHistoryData()
    const simpleDictData = new SimpleDictData()
    const wordBookData = new WordBookData()
    const dailySentenceData = new DailySentenceData()
    const wordListData = new WordListData()

    // 独立加载主题色：不依赖数据库初始化结果，避免任一 DB 失败时主题不生效
    ShareUtils.init(ctx).then(() => {
      return ThemeManager.load()
    }).catch((err: Error) => {
      console.error(`Theme load failed: ${err.message}`)
    })

    // 异步初始化所有数据库
    Promise.all([
      searchHistoryData.init(ctx),
      simpleDictData.init(ctx),
      wordBookData.init(ctx),
      dailySentenceData.init(ctx),
      wordListData.init(ctx),
      ShareUtils.init(ctx)
    ]).then(async () => {
      console.info('All databases initialized')

      // 导入单词列表（依赖离线词典提供翻译，在 simpleDictData 初始化后执行）
      const wlImported = await wordListData.importWordListsIfNeeded(ctx, simpleDictData)
      console.info(`Word list import: ${wlImported}`)
    }).catch((err: Error) => {
      console.error(`Database init failed: ${err.message}`)
    })

    // 立即存入 AppStorage
    AppStorage.setOrCreate('searchHistoryData', searchHistoryData)
    AppStorage.setOrCreate('simpleDictData', simpleDictData)
    AppStorage.setOrCreate('wordBookData', wordBookData)
    AppStorage.setOrCreate('dailySentenceData', dailySentenceData)
    AppStorage.setOrCreate('wordListData', wordListData)

    this.handleWant(want)
  }

  // 处理通知点击等外部拉起，携带 targetPage 参数时记录待跳转页面
  private handleWant(want: Want): void {
    const target = want?.parameters?.targetPage
    if (typeof target === 'string' && target.length > 0) {
      AppStorage.setOrCreate('pendingRoute', target)
    }
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.handleWant(want)
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error(`Failed to load content: ${JSON.stringify(err)}`)
      }
    })
  }

  onWindowStageDestroy(): void {}
  onForeground(): void {}
  onBackground(): void {}
}
