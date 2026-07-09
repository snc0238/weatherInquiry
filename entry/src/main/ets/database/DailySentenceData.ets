import { relationalStore } from '@kit.ArkData'

export interface DailySentence {
  note?: string
  content?: string
  picture?: string
  picture2?: string
  picture3?: string
  picture4?: string
  title?: string
  tts?: string
  fenxiang_img?: string
  caption?: string
  dateline?: string
  cached_date?: string
}

/**
 * 每日一句数据库
 */
export class DailySentenceData {
  private store: relationalStore.RdbStore | null = null

  async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: 'daily_sentence.db',
      securityLevel: relationalStore.SecurityLevel.S1
    }
    this.store = await relationalStore.getRdbStore(context, config)
    await this.store.executeSql(`
      CREATE TABLE IF NOT EXISTS daily_sentence (
        dateline TEXT PRIMARY KEY,
        content TEXT,
        note TEXT,
        picture TEXT,
        picture2 TEXT,
        picture3 TEXT,
        picture4 TEXT,
        title TEXT,
        tts TEXT,
        fenxiang_img TEXT,
        caption TEXT,
        cached_date TEXT
      )
    `)
  }

  /**
   * 获取指定日期的每日一句
   */
  async getDailySentence(date: string): Promise<DailySentence | null> {
    if (!this.store) return null
    const predicates = new relationalStore.RdbPredicates('daily_sentence')
    predicates.equalTo('dateline', date)
    const resultSet = await this.store.query(predicates)
    let sentence: DailySentence | null = null
    if (resultSet.goToFirstRow()) {
      sentence = {
        dateline: resultSet.getString(resultSet.getColumnIndex('dateline')),
        content: resultSet.getString(resultSet.getColumnIndex('content')),
        note: resultSet.getString(resultSet.getColumnIndex('note')),
        picture: resultSet.getString(resultSet.getColumnIndex('picture')),
        picture2: resultSet.getString(resultSet.getColumnIndex('picture2')),
        picture3: resultSet.getString(resultSet.getColumnIndex('picture3')),
        picture4: resultSet.getString(resultSet.getColumnIndex('picture4')),
        title: resultSet.getString(resultSet.getColumnIndex('title')),
        tts: resultSet.getString(resultSet.getColumnIndex('tts')),
        fenxiang_img: resultSet.getString(resultSet.getColumnIndex('fenxiang_img')),
        caption: resultSet.getString(resultSet.getColumnIndex('caption')),
        cached_date: resultSet.getString(resultSet.getColumnIndex('cached_date'))
      }
    }
    resultSet.close()
    return sentence
  }

  /**
   * 缓存每日一句
   */
  async cacheDailySentence(sentence: DailySentence): Promise<void> {
    if (!this.store || !sentence.dateline) return
    const valueBucket: relationalStore.ValuesBucket = {
      'dateline': sentence.dateline,
      'content': sentence.content ?? '',
      'note': sentence.note ?? '',
      'picture': sentence.picture ?? '',
      'picture2': sentence.picture2 ?? '',
      'picture3': sentence.picture3 ?? '',
      'picture4': sentence.picture4 ?? '',
      'title': sentence.title ?? '',
      'tts': sentence.tts ?? '',
      'fenxiang_img': sentence.fenxiang_img ?? '',
      'caption': sentence.caption ?? '',
      'cached_date': new Date().toISOString()
    }
    const predicates = new relationalStore.RdbPredicates('daily_sentence')
    predicates.equalTo('dateline', sentence.dateline)
    const resultSet = await this.store.query(predicates)
    if (resultSet.rowCount > 0) {
      await this.store.update(valueBucket, predicates)
    } else {
      await this.store.insert('daily_sentence', valueBucket)
    }
    resultSet.close()
  }
}
