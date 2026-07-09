import { THEME_COLORS } from './Constants'
import { ShareUtils } from './ShareUtils'

/**
 * 全局主题色管理
 * 把用户选择的主题色（或系统主题色开关）写入 AppStorage，
 * 页面通过 @StorageProp('themePrimary') / @StorageProp('themePrimaryContainer') 取色，
 * 从而实现运行时动态换色。
 */
export class ThemeManager {
  static readonly KEY_PRIMARY = 'themePrimary'
  static readonly KEY_PRIMARY_CONTAINER = 'themePrimaryContainer'
  static readonly DEFAULT = '#1E90FF'

  /**
   * 立即写入默认色，避免页面首帧取不到值
   */
  static initDefault(): void {
    if (AppStorage.get<string>(ThemeManager.KEY_PRIMARY) === undefined) {
      ThemeManager.apply(ThemeManager.DEFAULT)
    }
  }

  /**
   * 从持久化设置读取并应用（异步）
   */
  static async load(): Promise<void> {
    const useSystem: boolean = await ShareUtils.getBoolean('is_use_system_theme', false)
    const colorKey: string = await ShareUtils.getString(ShareUtils.KEY_THEME_COLOR, 'DodgerBlue')
    let hex: string = THEME_COLORS[colorKey] ?? ThemeManager.DEFAULT
    // 系统主题色开关（鸿蒙无公开取系统强调色接口，回退到默认道奇蓝）
    if (useSystem) hex = ThemeManager.DEFAULT
    ThemeManager.apply(hex)
  }

  /**
   * 应用某个主题色（同时计算浅色容器色）
   */
  static apply(hex: string): void {
    AppStorage.setOrCreate(ThemeManager.KEY_PRIMARY, hex)
    AppStorage.setOrCreate(ThemeManager.KEY_PRIMARY_CONTAINER, ThemeManager.container(hex))
  }

  /**
   * 根据主题色计算容器背景色（20% 透明度）
   */
  static container(hex: string): string {
    const h: string = hex.replace('#', '')
    const six: string = h.length === 8 ? h.substring(2) : h
    return '#33' + six
  }
}
