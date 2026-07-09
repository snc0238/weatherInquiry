import { preferences } from '@kit.ArkData'

const STORE_NAME = 'easydict_settings'

/**
 * 设置管理工具类 - 替代 Android SharedPreferences
 */
export class ShareUtils {
  private static dataPreferences: preferences.Preferences | null = null

  /**
   * 初始化 Preference 实例
   */
  static async init(context: Context): Promise<void> {
    ShareUtils.dataPreferences = await preferences.getPreferences(context, STORE_NAME)
  }

  /**
   * 存储字符串值
   */
  static async putString(key: string, value: string): Promise<void> {
    if (ShareUtils.dataPreferences) {
      await ShareUtils.dataPreferences.put(key, value)
      await ShareUtils.dataPreferences.flush()
    }
  }

  /**
   * 获取字符串值
   */
  static async getString(key: string, defaultValue: string = ''): Promise<string> {
    if (ShareUtils.dataPreferences) {
      return await ShareUtils.dataPreferences.get(key, defaultValue) as string
    }
    return defaultValue
  }

  /**
   * 存储布尔值
   */
  static async putBoolean(key: string, value: boolean): Promise<void> {
    if (ShareUtils.dataPreferences) {
      await ShareUtils.dataPreferences.put(key, value)
      await ShareUtils.dataPreferences.flush()
    }
  }

  /**
   * 获取布尔值
   */
  static async getBoolean(key: string, defaultValue: boolean = false): Promise<boolean> {
    if (ShareUtils.dataPreferences) {
      return await ShareUtils.dataPreferences.get(key, defaultValue) as boolean
    }
    return defaultValue
  }

  /**
   * 存储数字值
   */
  static async putNumber(key: string, value: number): Promise<void> {
    if (ShareUtils.dataPreferences) {
      await ShareUtils.dataPreferences.put(key, value)
      await ShareUtils.dataPreferences.flush()
    }
  }

  /**
   * 获取数字值
   */
  static async getNumber(key: string, defaultValue: number = 0): Promise<number> {
    if (ShareUtils.dataPreferences) {
      return await ShareUtils.dataPreferences.get(key, defaultValue) as number
    }
    return defaultValue
  }

  /**
   * 删除指定 key
   */
  static async remove(key: string): Promise<void> {
    if (ShareUtils.dataPreferences) {
      await ShareUtils.dataPreferences.delete(key)
      await ShareUtils.dataPreferences.flush()
    }
  }

  /**
   * 清空所有数据
   */
  static async clear(): Promise<void> {
    if (ShareUtils.dataPreferences) {
      await ShareUtils.dataPreferences.clear()
      await ShareUtils.dataPreferences.flush()
    }
  }

  // 常用设置 key
  static readonly KEY_DARK_MODE = 'dark_mode'
  static readonly KEY_THEME_COLOR = 'theme_color'
  static readonly KEY_DEFAULT_VOICE = 'default_voice'
  static readonly KEY_QUICK_SEARCH_ENABLED = 'quick_search_enabled'
  static readonly KEY_APP_BROWSER_ENABLED = 'app_browser_enabled'
  static readonly KEY_WELCOME_DAILY_SENTENCE = 'welcome_daily_sentence'
  static readonly KEY_WELCOME_WORD_LIST = 'welcome_word_list'
  static readonly KEY_WELCOME_GRAMMAR_CHECK = 'welcome_grammar_check'
  static readonly KEY_WELCOME_WORD_BOOK = 'welcome_word_book'
  static readonly KEY_WELCOME_SUGGEST = 'welcome_suggest'
  static readonly KEY_WELCOME_COUNTDOWN = 'welcome_countdown'
  static readonly KEY_COUNTDOWN_NAME = 'countdown_name'
  static readonly KEY_COUNTDOWN_DATE = 'countdown_date'
}
