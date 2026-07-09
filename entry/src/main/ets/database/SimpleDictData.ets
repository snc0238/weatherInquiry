import { relationalStore } from '@kit.ArkData'
import { resourceManager } from '@kit.LocalizationKit'
import { fileIo } from '@kit.CoreFileKit'
import { util } from '@kit.ArkTS'
import { SimpleDict } from '../model/DictData'

const DB_NAME = 'simple_dict.db'
const TABLE_NAME = 'dict'

/**
 * 离线词典数据库
 * 对应 Android SimpleDictData.kt
 * 表结构: dict(origin TEXT PRIMARY KEY, translation TEXT)
 *
 * 启动时从 rawfile 复制预置的明文 DB 文件
 * 明文 DB 由 tools/decrypt_dict.py 从 Android SQLCipher DB 转换生成
 */
export class SimpleDictData {
  private store: relationalStore.RdbStore | null = null

  async init(context: Context): Promise<void> {
    // 尝试从 rawfile 复制预置的明文词典数据库
    await this.copyDictDbFromRawfile(context)

    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    }
    this.store = await relationalStore.getRdbStore(context, config)
    await this.store.executeSql(`
      CREATE TABLE IF NOT EXISTS ${TABLE_NAME} (
        origin TEXT PRIMARY KEY,
        translation TEXT
      )
    `)
  }

  /**
   * 从 rawfile 复制预置的明文 simple_dict_plain.db 到数据库目录
   */
  private async copyDictDbFromRawfile(context: Context): Promise<void> {
    try {
      // relationalStore 实际把数据库文件放在 databaseDir/rdb/ 下，
      // 预置的明文 DB 必须复制到该目录，getRdbStore 才能读到数据。
      const rdbDir = context.databaseDir + '/rdb'
      try {
        fileIo.mkdirSync(rdbDir)
      } catch (_e) {
        // 目录已存在
      }
      const targetPath = rdbDir + '/' + DB_NAME

      // 若已存在且非空(>64KB)则跳过；空壳(仅 schema, 4KB)则覆盖
      try {
        const st = fileIo.statSync(targetPath)
        if (st.size > 65536) {
          return
        }
      } catch (_e) {
        // 不存在，继续复制
      }

      const mgr = context.resourceManager
      const rawData = await mgr.getRawFileContent('simple_dict_plain.db')
      // 清理可能存在的空壳 DB 及其 WAL/SHM，避免 relationalStore 打开旧空库
      for (const suffix of ['', '-wal', '-shm', '-dwr', '-compare']) {
        try {
          fileIo.unlinkSync(targetPath + suffix)
        } catch (_e) {
        }
      }
      const target = fileIo.openSync(targetPath,
        fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY)
      fileIo.writeSync(target.fd, rawData.buffer as ArrayBuffer)
      fileIo.closeSync(target.fd)
      console.info('Copied plain dict DB from rawfile to rdb dir')
    } catch (_e) {
      console.info('No plain dict DB in rawfile, will use empty DB')
    }
  }

  async getWordCount(): Promise<number> {
    if (!this.store) return 0
    const sql = `SELECT COUNT(*) as cnt FROM ${TABLE_NAME}`
    const resultSet = await this.store.querySql(sql)
    let count = 0
    if (resultSet.goToFirstRow()) {
      count = resultSet.getLong(resultSet.getColumnIndex('cnt'))
    }
    resultSet.close()
    return count
  }

  async searchSuggestions(query: string, limit: number = 10): Promise<SimpleDict[]> {
    if (!this.store || !query) return []
    const likeQuery = query + '%'
    const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
    predicates.like('origin', likeQuery)
    predicates.limitAs(limit)
    const resultSet = await this.store.query(predicates)
    const list: SimpleDict[] = []
    while (resultSet.goToNextRow()) {
      list.push({
        origin: resultSet.getString(resultSet.getColumnIndex('origin')),
        translation: resultSet.getString(resultSet.getColumnIndex('translation'))
      })
    }
    resultSet.close()
    return list
  }

  async queryWord(word: string): Promise<SimpleDict | null> {
    if (!this.store) return null
    const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
    predicates.equalTo('origin', word)
    const resultSet = await this.store.query(predicates)
    let result: SimpleDict | null = null
    if (resultSet.goToFirstRow()) {
      result = {
        origin: resultSet.getString(resultSet.getColumnIndex('origin')),
        translation: resultSet.getString(resultSet.getColumnIndex('translation'))
      }
    }
    resultSet.close()
    return result
  }

  /**
   * 批量查询单词翻译（用于单词列表导入）
   * 对应 Android getDictListByOriginList()
   */
  async getTranslationsByOriginList(originList: string[]): Promise<Map<string, string>> {
    const result = new Map<string, string>()
    if (!this.store || originList.length === 0) return result
    const batchSize = 100
    for (let i = 0; i < originList.length; i += batchSize) {
      const batch = originList.slice(i, i + batchSize)
      const placeholders = batch.map(() => '?').join(',')
      const sql =
        `SELECT origin, translation FROM ${TABLE_NAME} WHERE origin IN (${placeholders})`
      try {
        const resultSet = await this.store.querySql(sql, batch)
        while (resultSet.goToNextRow()) {
          const key = resultSet.getString(resultSet.getColumnIndex('origin'))
          const val = resultSet.getString(resultSet.getColumnIndex('translation'))
          if (key) result.set(key, val ?? '')
        }
        resultSet.close()
      } catch (_e) {
        // skip batch errors
      }
    }
    return result
  }

  async getRandomSimpleDictList(limit: number = 20): Promise<SimpleDict[]> {
    if (!this.store) return []
    const sql = `SELECT * FROM ${TABLE_NAME} ORDER BY RANDOM() LIMIT ?`
    const resultSet = await this.store.querySql(sql, [limit.toString()])
    const list: SimpleDict[] = []
    while (resultSet.goToNextRow()) {
      list.push({
        origin: resultSet.getString(resultSet.getColumnIndex('origin')),
        translation: resultSet.getString(resultSet.getColumnIndex('translation'))
      })
    }
    resultSet.close()
    return list
  }

  /**
   * 插入或更新单词翻译（在线查词后缓存）
   */
  async upsertWord(origin: string, translation: string): Promise<void> {
    if (!this.store) return
    const bucket: relationalStore.ValuesBucket = {
      'origin': origin,
      'translation': translation
    }
    try {
      await this.store.insert(TABLE_NAME, bucket)
    } catch (_e) {
      const predicates = new relationalStore.RdbPredicates(TABLE_NAME)
      predicates.equalTo('origin', origin)
      await this.store.update(bucket, predicates)
    }
  }
}

