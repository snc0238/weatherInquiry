import { HttpUtils } from './HttpUtils'
import { Md5Utils } from '../utils/Md5Utils'
import {
  DICT_BASE, DICT_MORE, DAILY_SENTENCE_API, IMG_API,
  GRAMMAR_CHECK_API, APP_UPDATE
} from '../utils/Constants'
import {
  EhResponse, HeResponse, BilingualSentencesResponse, AuthSentencesResponse,
  CollinsResponse, EEDictionaryResponse, AntoResponse, SynoResponse,
  ThesaurusResponse, RelWordResponse, PhrsResponse, PicDictResponse,
  ExamTypeResponse, InflectionResponse, WebTransResponse, SpecialResponse,
  EtymResponse, BaikeDigest, TypoResponse, SearchInfoResponse,
  GrammarCheckResponse, DailySentenceResponse, AppUpdateResponse
} from '../model/DictData'

export class DictApiService {

  /**
   * 主搜索 — 对应 Android onlineSearch()
   * POST to inter.youdao.com/intersearch
   */
  static async onlineSearch(word: string): Promise<Record<string, Object> | null> {
    try {
      const result = await HttpUtils.requestPostForm(DICT_BASE, {
        'q': word,
        'jsonversion': '2',
        'tag': 'detail-eh',
        'from': 'en',
        'to': 'zh-CN'
      })
      return JSON.parse(result) as Record<string, Object>
    } catch {
      return null
    }
  }

  /**
   * 扩展搜索 — 对应 Android onlineSearchMore()
   * GET dict.youdao.com/jsonapi?q=word&jsonversion=2&client=mobile
   */
  static async onlineSearchMore(word: string): Promise<Record<string, Object> | null> {
    try {
      const url = `${DICT_MORE}?q=${encodeURIComponent(word)}&jsonversion=2&client=mobile`
      const result = await HttpUtils.requestResult(url)
      return JSON.parse(result) as Record<string, Object>
    } catch {
      return null
    }
  }

  /**
   * 每日一句
   */
  static async getDailySentence(date: string): Promise<DailySentenceResponse | null> {
    try {
      const result = await HttpUtils.requestResult(`${DAILY_SENTENCE_API}${date}`)
      return JSON.parse(result) as DailySentenceResponse
    } catch {
      return null
    }
  }

  static getDailySentenceImageUrl(date: string): string {
    return `${IMG_API}${date}`
  }

  /**
   * 语法检查 — 对齐 Android GrammarCheckViewModel.check()
   * POST inter.youdao.com/grammarCheck，参数 keyid=23 / comcontext / sign(MD5)
   */
  static async checkGrammar(text: string): Promise<GrammarCheckResponse | null> {
    try {
      const comContext = text.replace(/\n/g, ' ')
      const signSrc =
        (comContext.length > 30 ? comContext.substring(0, 30) : comContext) +
        'l9CYii83SlZsEwqW#W6r'
      const sign = await Md5Utils.md5Hex(signSrc)
      const params: Record<string, string> = {
        'keyid': '23',
        'comcontext': comContext,
        'sign': sign
      }
      const result = await HttpUtils.requestPostForm(GRAMMAR_CHECK_API, params)
      const raw = JSON.parse(result) as Record<string, Object>
      // 兼容可能存在的 data 包裹层
      const root: Record<string, Object> =
        (raw['essayFeedback'] === undefined && raw['data'] !== undefined)
          ? raw['data'] as Record<string, Object>
          : raw
      return root as object as GrammarCheckResponse
    } catch {
      return null
    }
  }

  /**
   * 检查应用更新
   */
  static async checkAppUpdate(): Promise<AppUpdateResponse[]> {
    try {
      const result = await HttpUtils.requestResult(APP_UPDATE)
      return JSON.parse(result) as AppUpdateResponse[]
    } catch {
      return []
    }
  }

  static getVoiceUrl(word: string, type: number = 0): string {
    return `https://dict.youdao.com/dictvoice?type=${type}&audio=${encodeURIComponent(word)}`
  }
}

