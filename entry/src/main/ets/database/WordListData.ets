import { relationalStore } from '@kit.ArkData'
import { WordListConfig } from '../model/DictData'
import { SimpleDictData } from './SimpleDictData'

const WORD_LIST_TABLES: string[] = [
  'cet4', 'cet6', 'kaoyan', 'ielts', 'toefl',
  'xiaoxue', 'chuzhong', 'gaokao', 'tem4', 'tem8'
]

export interface WordItem {
  word: string
  translation: string
  status: number
  isCollected: number
  expanded: boolean
}

/**
 * 背单词数据库
 * 对应 Android WordListData.kt
 */
export class WordListData {
  private store: relationalStore.RdbStore | null = null
  private _importInProgress: boolean = false

  async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: 'word_list.db',
      securityLevel: relationalStore.SecurityLevel.S1
    }
    this.store = await relationalStore.getRdbStore(context, config)

    await this.store.executeSql(`
      CREATE TABLE IF NOT EXISTS config (
        id INTEGER PRIMARY KEY,
        selected TEXT,
        is_confirmed INTEGER DEFAULT 0
      )
    `)

    for (const tableName of WORD_LIST_TABLES) {
      await this.store.executeSql(`
        CREATE TABLE IF NOT EXISTS ${tableName} (
          word TEXT PRIMARY KEY,
          translation TEXT DEFAULT '',
          is_collected INTEGER DEFAULT 0,
          is_learned INTEGER DEFAULT 0
        )
      `)
    }
  }

  get importInProgress(): boolean {
    return this._importInProgress
  }

  private async _isConfirmed(): Promise<boolean> {
    if (!this.store) return false
    const predicates = new relationalStore.RdbPredicates('config')
    predicates.equalTo('id', 1)
    const resultSet = await this.store.query(predicates)
    let confirmed = false
    if (resultSet.goToFirstRow()) {
      confirmed = resultSet.getLong(resultSet.getColumnIndex('is_confirmed')) === 1
    }
    resultSet.close()
    return confirmed
  }

  async getSelectedTable(): Promise<string> {
    if (!this.store) return 'cet4'
    const predicates = new relationalStore.RdbPredicates('config')
    predicates.equalTo('id', 1)
    const resultSet = await this.store.query(predicates)
    let selected = 'cet4'
    if (resultSet.goToFirstRow()) {
      selected = resultSet.getString(resultSet.getColumnIndex('selected')) ?? 'cet4'
    }
    resultSet.close()
    return selected
  }

  /**
   * 首次启动时从 rawfile txt 文件导入单词列表
   * 对应 Android configAllWord()
   */
  async importWordListsIfNeeded(
    context: Context,
    simpleDictData: SimpleDictData
  ): Promise<boolean> {
    if (this._importInProgress) return false
    if (await this._isConfirmed()) return true

    this._importInProgress = true
    try {
      await this._clearAllTables()
      const mgr = context.resourceManager

      for (const tableName of WORD_LIST_TABLES) {
        const rawData = await mgr.getRawFileContent(`txt/${tableName}.txt`)
        const text = this._decodeBuffer(rawData)
        const words = text.split(/[\r\n]+/)
          .map((w: string) => w.trim())
          .filter((w: string) => w.length > 0)

        // 批量查询离线词典获取翻译
        const translations = await simpleDictData.getTranslationsByOriginList(words)

        if (this.store && words.length > 0) {
          await this.store.beginTransaction()
          try {
            for (const word of words) {
              const translation = translations.get(word) ?? ''
              const bucket: relationalStore.ValuesBucket = {
                'word': word,
                'translation': translation,
                'is_collected': 0,
                'is_learned': 0
              }
              try {
                await this.store.insert(tableName, bucket)
              } catch (_insertErr) {
                // 忽略重复
              }
            }
            await this.store.commit()
          } catch (txErr) {
            await this.store.rollBack()
          }
        }
      }

      await this._updateConfig('cet4', true)
      this._importInProgress = false
      return true
    } catch (e) {
      this._importInProgress = false
      return false
    }
  }

  private _decodeBuffer(data: Uint8Array): string {
    const arr: number[] = []
    for (let i = 0; i < data.length; i++) {
      arr.push(data[i])
    }
    // Simple UTF-8 decode: trust the bytes are ASCII/UTF-8 in the basic range
    let result = ''
    let i = 0
    while (i < arr.length) {
      const b = arr[i]
      if (b < 0x80) {
        result += String.fromCharCode(b)
        i += 1
      } else if (b < 0xE0) {
        result += String.fromCharCode(((b & 0x1F) << 6) | (arr[i + 1] & 0x3F))
        i += 2
      } else if (b < 0xF0) {
        result += String.fromCharCode(
          ((b & 0x0F) << 12) | ((arr[i + 1] & 0x3F) << 6) | (arr[i + 2] & 0x3F))
        i += 3
      } else {
        i += 1
      }
    }
    return result
  }

  private async _updateConfig(selected: string, isConfirmed: boolean): Promise<void> {
    if (!this.store) return
    const bucket: relationalStore.ValuesBucket = {
      'id': 1,
      'selected': selected,
      'is_confirmed': isConfirmed ? 1 : 0
    }
    const predicates = new relationalStore.RdbPredicates('config')
    predicates.equalTo('id', 1)
    const resultSet = await this.store.query(predicates)
    if (resultSet.rowCount > 0) {
      await this.store.update(bucket, predicates)
    } else {
      await this.store.insert('config', bucket)
    }
    resultSet.close()
  }

  private async _clearAllTables(): Promise<void> {
    if (!this.store) return
    await this.store.executeSql('DELETE FROM config')
    for (const tableName of WORD_LIST_TABLES) {
      await this.store.executeSql(`DELETE FROM ${tableName}`)
    }
  }

  async getAllWordListConfigs(): Promise<WordListConfig[]> {
    if (!this.store) return []
    const list: WordListConfig[] = []
    for (const tableName of WORD_LIST_TABLES) {
      const total = await this._getTableCount(tableName)
      const learned = await this._getLearnedCount(tableName)
      list.push({ tableName: tableName, totalCount: total, learnedCount: learned })
    }
    return list
  }

  private async _getTableCount(tableName: string): Promise<number> {
    if (!this.store) return 0
    const sql = `SELECT COUNT(*) as cnt FROM ${tableName}`
    const rs = await this.store.querySql(sql)
    let count = 0
    if (rs.goToFirstRow()) count = rs.getLong(rs.getColumnIndex('cnt'))
    rs.close()
    return count
  }

  private async _getLearnedCount(tableName: string): Promise<number> {
    if (!this.store) return 0
    const sql = `SELECT COUNT(*) as cnt FROM ${tableName} WHERE is_learned != 0`
    const rs = await this.store.querySql(sql)
    let count = 0
    if (rs.goToFirstRow()) count = rs.getLong(rs.getColumnIndex('cnt'))
    rs.close()
    return count
  }

  async getWords(tableName: string): Promise<Array<WordItem>> {
    if (!this.store) return []
    const predicates = new relationalStore.RdbPredicates(tableName)
    const resultSet = await this.store.query(predicates)
    const list: Array<WordItem> = []
    while (resultSet.goToNextRow()) {
      list.push({
        word: resultSet.getString(resultSet.getColumnIndex('word')),
        translation: resultSet.getString(resultSet.getColumnIndex('translation')) ?? '',
        status: resultSet.getLong(resultSet.getColumnIndex('is_learned')) === 0 ? 0 : 2,
        isCollected: resultSet.getLong(resultSet.getColumnIndex('is_collected')),
        expanded: false
      })
    }
    resultSet.close()
    return list
  }

  async updateWordStatus(tableName: string, word: string, status: number): Promise<void> {
    if (!this.store) return
    const bucket: relationalStore.ValuesBucket = {
      'is_learned': status === 0 ? 0 : Date.now()
    }
    const predicates = new relationalStore.RdbPredicates(tableName)
    predicates.equalTo('word', word)
    await this.store.update(bucket, predicates)
  }

  async resetWordList(tableName: string): Promise<void> {
    if (!this.store) return
    const bucket: relationalStore.ValuesBucket = { 'is_learned': 0, 'is_collected': 0 }
    const predicates = new relationalStore.RdbPredicates(tableName)
    await this.store.update(bucket, predicates)
  }

  /**
   * 重置背单词：清空所有单词书数据并清除已选配置
   * 对应 Android WordListData.updateConfig(isConfig = false)
   */
  async resetAllWordLists(): Promise<boolean> {
    if (!this.store) return false
    try {
      await this._clearAllTables()
      return true
    } catch {
      return false
    }
  }

  /** 持久化当前选中的单词书 */
  async updateSelected(tableName: string): Promise<void> {
    await this._updateConfig(tableName, true)
  }

  /** 标记/取消收藏 */
  async setCollected(tableName: string, word: string, collected: boolean): Promise<void> {
    if (!this.store) return
    const bucket: relationalStore.ValuesBucket = { 'is_collected': collected ? Date.now() : 0 }
    const predicates = new relationalStore.RdbPredicates(tableName)
    predicates.equalTo('word', word)
    await this.store.update(bucket, predicates)
  }

  /** 标记/取消已学 */
  async setLearned(tableName: string, word: string, learned: boolean): Promise<void> {
    if (!this.store) return
    const bucket: relationalStore.ValuesBucket = { 'is_learned': learned ? Date.now() : 0 }
    const predicates = new relationalStore.RdbPredicates(tableName)
    predicates.equalTo('word', word)
    await this.store.update(bucket, predicates)
  }
}


