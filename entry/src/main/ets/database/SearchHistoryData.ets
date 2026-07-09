import { relationalStore } from '@kit.ArkData'
import { SearchHistory, SimpleDict, WordBook, WordBookWord, WordListConfig, WordListItem } from '../model/DictData'

/**
 * 搜索历史数据库
 */
export class SearchHistoryData {
  private store: relationalStore.RdbStore | null = null
  private static readonly TABLE_NAME = 'dict'
  private static readonly SQL_CREATE_TABLE = `
    CREATE TABLE IF NOT EXISTS dict (
      origin TEXT PRIMARY KEY,
      translation TEXT,
      timestamp INTEGER
    )
  `

  async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: 'search_history.db',
      securityLevel: relationalStore.SecurityLevel.S1
    }
    this.store = await relationalStore.getRdbStore(context, config)
    await this.store.executeSql(SearchHistoryData.SQL_CREATE_TABLE)
  }

  async getSearchHistory(): Promise<SearchHistory[]> {
    if (!this.store) return []
    const predicates = new relationalStore.RdbPredicates(SearchHistoryData.TABLE_NAME)
    predicates.orderByDesc('timestamp')
    const resultSet = await this.store.query(predicates)
    const list: SearchHistory[] = []
    while (resultSet.goToNextRow()) {
      list.push({
        origin: resultSet.getString(resultSet.getColumnIndex('origin')),
        translation: resultSet.getString(resultSet.getColumnIndex('translation')),
        timestamp: resultSet.getLong(resultSet.getColumnIndex('timestamp'))
      })
    }
    resultSet.close()
    return list
  }

  async setSearchRecord(origin: string, translation: string): Promise<void> {
    if (!this.store) return
    const valueBucket: relationalStore.ValuesBucket = {
      'origin': origin,
      'translation': translation,
      'timestamp': Date.now()
    }
    // 先查询是否存在
    const predicates = new relationalStore.RdbPredicates(SearchHistoryData.TABLE_NAME)
    predicates.equalTo('origin', origin)
    const resultSet = await this.store.query(predicates)
    if (resultSet.rowCount > 0) {
      // 更新
      const updatePredicates = new relationalStore.RdbPredicates(SearchHistoryData.TABLE_NAME)
      updatePredicates.equalTo('origin', origin)
      await this.store.update(valueBucket, updatePredicates)
    } else {
      // 插入
      await this.store.insert(SearchHistoryData.TABLE_NAME, valueBucket)
    }
    resultSet.close()
  }

  async deleteSearchRecord(origin: string): Promise<void> {
    if (!this.store) return
    const predicates = new relationalStore.RdbPredicates(SearchHistoryData.TABLE_NAME)
    predicates.equalTo('origin', origin)
    await this.store.delete(predicates)
  }

  async deleteAllSearchRecords(): Promise<boolean> {
    if (!this.store) return false
    try {
      const predicates = new relationalStore.RdbPredicates(SearchHistoryData.TABLE_NAME)
      await this.store.delete(predicates)
      return true
    } catch {
      return false
    }
  }

  async updateTranslation(origin: string, newTranslation: string, updateTimestamp: boolean): Promise<void> {
    if (!this.store) return
    const valueBucket: relationalStore.ValuesBucket = {
      'translation': newTranslation
    }
    if (updateTimestamp) {
      valueBucket['timestamp'] = Date.now()
    }
    const predicates = new relationalStore.RdbPredicates(SearchHistoryData.TABLE_NAME)
    predicates.equalTo('origin', origin)
    await this.store.update(valueBucket, predicates)
  }
}
