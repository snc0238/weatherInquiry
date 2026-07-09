// 网络请求基地址
export const BASE_SERVICE = 'https://dict.youdao.com'

// 每日一句
export const IMG_API = 'https://api.ee123.net/img/jump.php?day='
export const DAILY_SENTENCE_API = 'https://sentence.iciba.com/?c=dailysentence&m=getdetail&title='

// 语法检查
export const GRAMMAR_CHECK_API = 'https://inter.youdao.com/grammarCheck'

// 在线词典
export const DICT_BASE = 'https://inter.youdao.com/intersearch'
export const DICT_MORE = 'https://dict.youdao.com/jsonapi'
export const DICT_VOICE = 'https://dict.youdao.com/dictvoice'
export const VOICE_UK = 'https://dict.youdao.com/dictvoice?type=1&audio='
export const VOICE_US = 'https://dict.youdao.com/dictvoice?type=0&audio='

// 应用更新
export const APP_UPDATE = 'https://api.github.com/repos/QX-Tao/EasyDict/releases'

// 发音类型
export const VOICE_TYPE_UK = 1
export const VOICE_TYPE_US = 0

// Fragment 标签
export const FRAGMENT_WELCOME = 'welcome'
export const FRAGMENT_SEARCH = 'search'
export const FRAGMENT_HAS = 'has'
export const FRAGMENT_DETAIL = 'detail'
export const FRAGMENT_DEFINITION = 'definition'
export const FRAGMENT_EXTRA = 'extra'

// 词典详情模式
export const DICT_DETAIL_MODE_NORMAL = 0
export const DICT_DETAIL_MODE_COLLINS = 1
export const DICT_DETAIL_MODE_EE = 2

// 搜索结果状态
export const DICT_RV_HISTORY = 0
export const DICT_RV_SUGGESTION = 1

// 发音位置
export const VOICE_NORMAL = 0
export const VOICE_EH_PART = 1
export const VOICE_BLNG_PART = 2
export const VOICE_AUTH_PART = 3

// 加载状态
export const LOAD_INIT = -1
export const LOAD_LOADING = 0
export const LOAD_SUCCESS = 1
export const LOAD_FAILED = 2

// 单词学习状态
export const WORD_STATUS_UNLEARNED = 0
export const WORD_STATUS_LEARNING = 1
export const WORD_STATUS_MASTERED = 2

// 主题颜色
export const THEME_COLORS: Record<string, string> = {
  'DodgerBlue': '#1E90FF',
  'SakuraPink': '#FFB7C5',
  'AmberGold': '#FFC107',
  'PeruBrown': '#CD853F',
  'VioletPurple': '#9C27B0',
  'TealGreen': '#009688',
  'HawthornRed': '#F44336',
  'LimeGreen': '#4CAF50',
  'SkyBlue': '#03A9F4'
}

export const THEME_COLOR_NAMES: Record<string, string> = {
  'DodgerBlue': '道奇蓝',
  'SakuraPink': '樱花粉',
  'AmberGold': '琥珀金',
  'PeruBrown': '秘鲁棕',
  'VioletPurple': '罗兰紫',
  'TealGreen': '水鸭绿',
  'HawthornRed': '山楂红',
  'LimeGreen': '青柠绿',
  'SkyBlue': '天空蓝'
}

// 单词列表名称映射
export const WORD_LIST_NAME_MAP: Record<string, string> = {
  'cet4': '四级大纲',
  'cet6': '六级大纲',
  'kaoyan': '考研词汇',
  'ielts': '雅思词汇',
  'toefl': '托福词汇',
  'xiaoxue': '小学词汇',
  'chuzhong': '初中大纲',
  'gaokao': '高考大纲',
  'tem4': '专四大纲',
  'tem8': '专八大纲'
}

// 数据库密码
export const DB_PASSWORD = 'easyenglish'
export const DB_PASSWORD_DICT = 'easydict'

