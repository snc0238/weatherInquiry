/**
 * 时间工具类
 */
export class TimeUtils {
  /**
   * 格式化时间戳为可读字符串
   */
  static formatTimestamp(timestamp: number): string {
    const date = new Date(timestamp)
    const now = new Date()
    const diff = now.getTime() - date.getTime()
    const minute = 60 * 1000
    const hour = 60 * minute
    const day = 24 * hour

    if (diff < minute) {
      return '刚刚'
    } else if (diff < hour) {
      return `${Math.floor(diff / minute)}分钟前`
    } else if (diff < day) {
      const hours = date.getHours().toString().padStart(2, '0')
      const minutes = date.getMinutes().toString().padStart(2, '0')
      return `${hours}:${minutes}`
    } else if (diff < 2 * day) {
      return '昨天'
    } else if (diff < 7 * day) {
      const days = ['日', '一', '二', '三', '四', '五', '六']
      return `周${days[date.getDay()]}`
    } else {
      return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
    }
  }

  /**
   * 获取今天的日期字符串 YYYY-MM-DD
   */
  static getTodayDate(): string {
    const now = new Date()
    return `${now.getFullYear()}-${(now.getMonth() + 1).toString().padStart(2, '0')}-${now.getDate().toString().padStart(2, '0')}`
  }

  /**
   * 获取指定偏移天数的日期字符串
   */
  static getDateWithOffset(offsetDays: number): string {
    const date = new Date()
    date.setDate(date.getDate() + offsetDays)
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`
  }

  /**
   * 计算倒计时天数
   */
  static getCountdownDays(targetDate: string): number {
    const target = new Date(targetDate)
    const now = new Date()
    const diff = target.getTime() - now.getTime()
    return Math.ceil(diff / (24 * 60 * 60 * 1000))
  }
}
