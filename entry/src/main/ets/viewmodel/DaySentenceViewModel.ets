import { DailySentenceData, DailySentence } from '../database/DailySentenceData'
import { DictApiService } from '../network/DictApiService'
import { TimeUtils } from '../utils/TimeUtils'
import { LOAD_INIT, LOAD_LOADING, LOAD_SUCCESS, LOAD_FAILED } from '../utils/Constants'

/**
 * 每日一句 ViewModel
 */
@Observed
export class DaySentenceViewModel {
  currentSentence: DailySentence | null = null
  loadState: number = LOAD_INIT
  currentDate: string = TimeUtils.getTodayDate()

  private dailySentenceData: DailySentenceData

  constructor(dailySentenceData: DailySentenceData) {
    this.dailySentenceData = dailySentenceData
  }

  /**
   * 加载指定日期的每日一句
   */
  async loadDailySentence(date?: string, force: boolean = false): Promise<void> {
    const targetDate = date ?? this.currentDate
    this.currentDate = targetDate
    this.loadState = LOAD_LOADING

    try {
      // 先尝试从缓存获取（重新加载时跳过缓存）
      if (!force) {
        const cached = await this.dailySentenceData.getDailySentence(targetDate)
        if (cached) {
          this.currentSentence = cached
          this.loadState = LOAD_SUCCESS
          return
        }
      }

      // 缓存未命中，发起网络请求
      const result = await DictApiService.getDailySentence(targetDate)
      if (result) {
        const sentence: DailySentence = {
          dateline: targetDate,
          content: result.content,
          note: result.note,
          picture: result.picture,
          picture2: result.picture2,
          picture3: result.picture3,
          picture4: result.picture4,
          title: result.title,
          tts: result.tts,
          fenxiang_img: result.fenxiang_img,
          caption: result.caption,
          cached_date: new Date().toISOString()
        }
        this.currentSentence = sentence
        // 缓存结果
        await this.dailySentenceData.cacheDailySentence(sentence)
        this.loadState = LOAD_SUCCESS
      } else {
        this.loadState = LOAD_FAILED
      }
    } catch {
      this.loadState = LOAD_FAILED
    }
  }

  /**
   * 切换到指定日期的每日一句
   */
  async goToDate(date: string): Promise<void> {
    await this.loadDailySentence(date)
  }

  /**
   * 上一天
   */
  async previousDay(): Promise<void> {
    const date = new Date(this.currentDate)
    date.setDate(date.getDate() - 1)
    const newDate = `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
    await this.loadDailySentence(newDate)
  }

  /**
   * 下一天
   */
  async nextDay(): Promise<void> {
    const date = new Date(this.currentDate)
    const today = new Date()
    date.setDate(date.getDate() + 1)
    // 不能超过今天
    if (date > today) return
    const newDate = `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
    await this.loadDailySentence(newDate)
  }

  /**
   * 获取图片URL
   */
  getImageUrl(): string {
    if (this.currentSentence?.picture) {
      return this.currentSentence.picture
    }
    return DictApiService.getDailySentenceImageUrl(this.currentDate)
  }
}

