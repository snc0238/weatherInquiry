import { relationalStore } from '@kit.ArkData'
import { WordBook, WordBookWord } from '../model/DictData'

/**
 * 单词本数据库
 */
export class WordBookData {
  private store: relationalStore.RdbStore | null = null
  private static readonly TABLE_WORD_BOOK = 'word_book'
  private static readonly TABLE_WORD = 'word'
  private static readonly SQL_CREATE_WORD_BOOK = `
    CREATE TABLE IF NOT EXISTS word_book (
      name TEXT PRIMARY KEY
    )
  `
  private static readonly SQL_CREATE_WORD = `
    CREATE TABLE IF NOT EXISTS word (
      word TEXT NOT NULL,
      translation TEXT,
      book_name TEXT NOT NULL,
      timestamp INTEGER,
      PRIMARY KEY (word, book_name)
    )
  `

  async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: 'word_book.db',
      securityLevel: relationalStore.SecurityLevel.S1
    }
    this.store = await relationalStore.getRdbStore(context, config)
    await this.store.executeSql(WordBookData.SQL_CREATE_WORD_BOOK)
    await this.store.executeSql(WordBookData.SQL_CREATE_WORD)

    // 初始化默认的"我的收藏"单词本
    const predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD_BOOK)
    predicates.equalTo('name', '我的收藏')
    const resultSet = await this.store.query(predicates)
    if (resultSet.rowCount === 0) {
      await this.store.insert(WordBookData.TABLE_WORD_BOOK, { 'name': '我的收藏' })
    }
    resultSet.close()
  }

  /**
   * 获取所有单词本列表
   */
  async getWordBookList(): Promise<string[]> {
    if (!this.store) return []
    const predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD_BOOK)
    const resultSet = await this.store.query(predicates)
    const list: string[] = []
    while (resultSet.goToNextRow()) {
      list.push(resultSet.getString(resultSet.getColumnIndex('name')))
    }
    resultSet.close()
    return list
  }

  /**
   * 创建单词本
   */
  async createWordBook(name: string): Promise<boolean> {
    if (!this.store) return false
    try {
      await this.store.insert(WordBookData.TABLE_WORD_BOOK, { 'name': name })
      return true
    } catch {
      return false
    }
  }

  /**
   * 重命名单词本
   */
  async renameWordBook(oldName: string, newName: string): Promise<boolean> {
    if (!this.store) return false
    try {
      // 重命名单词本
      let valueBucket: relationalStore.ValuesBucket = { 'name': newName }
      let predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD_BOOK)
      predicates.equalTo('name', oldName)
      await this.store.update(valueBucket, predicates)

      // 更新单词表中的关联
      valueBucket = { 'book_name': newName }
      predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
      predicates.equalTo('book_name', oldName)
      await this.store.update(valueBucket, predicates)
      return true
    } catch {
      return false
    }
  }

  /**
   * 删除单词本
   */
  async deleteWordBook(name: string): Promise<boolean> {
    if (!this.store) return false
    try {
      // 删除单词本中的单词
      let predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
      predicates.equalTo('book_name', name)
      await this.store.delete(predicates)

      // 删除单词本
      predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD_BOOK)
      predicates.equalTo('name', name)
      await this.store.delete(predicates)
      return true
    } catch {
      return false
    }
  }

  /**
   * 向单词本添加单词
   */
  async addWordToBook(word: string, translation: string, bookName: string): Promise<void> {
    if (!this.store) return
    const valueBucket: relationalStore.ValuesBucket = {
      'word': word,
      'translation': translation,
      'book_name': bookName,
      'timestamp': Date.now()
    }
    // 先查询是否存在
    const predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
    predicates.equalTo('word', word).and().equalTo('book_name', bookName)
    const resultSet = await this.store.query(predicates)
    if (resultSet.rowCount > 0) {
      const updatePredicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
      updatePredicates.equalTo('word', word).and().equalTo('book_name', bookName)
      await this.store.update(valueBucket, updatePredicates)
    } else {
      await this.store.insert(WordBookData.TABLE_WORD, valueBucket)
    }
    resultSet.close()
  }

  /**
   * 从单词本删除单词
   */
  async deleteWordFromBook(word: string, bookName?: string): Promise<void> {
    if (!this.store) return
    const predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
    predicates.equalTo('word', word)
    if (bookName) {
      predicates.and().equalTo('book_name', bookName)
    }
    await this.store.delete(predicates)
  }

  /**
   * 获取单词本中的所有单词
   */
  async getWordsInBook(bookName: string): Promise<WordBookWord[]> {
    if (!this.store) return []
    const predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
    predicates.equalTo('book_name', bookName)
    predicates.orderByDesc('timestamp')
    const resultSet = await this.store.query(predicates)
    const list: WordBookWord[] = []
    while (resultSet.goToNextRow()) {
      list.push({
        word: resultSet.getString(resultSet.getColumnIndex('word')),
        translation: resultSet.getString(resultSet.getColumnIndex('translation')),
        bookName: resultSet.getString(resultSet.getColumnIndex('book_name')),
        timestamp: resultSet.getLong(resultSet.getColumnIndex('timestamp'))
      })
    }
    resultSet.close()
    return list
  }

  /**
   * 检查单词是否在任意单词本中
   */
  async isWordInWordBooks(word: string): Promise<boolean> {
    if (!this.store) return false
    const predicates = new relationalStore.RdbPredicates(WordBookData.TABLE_WORD)
    predicates.equalTo('word', word)
    const resultSet = await this.store.query(predicates)
    const exists = resultSet.rowCount > 0
    resultSet.close()
    return exists
  }

  /**
   * 移动单词到另一个单词本
   */
  async moveWordToBook(word: string, fromBook: string, toBook: string, translation: string): Promise<void> {
    await this.addWordToBook(word, translation, toBook)
    await this.deleteWordFromBook(word, fromBook)
  }

  /**
   * 清空并删除所有单词本（含其中单词）
   * 对应 Android WordBookData.deleteAllWordBooks()
   */
  async deleteAllWordBooks(): Promise<boolean> {
    if (!this.store) return false
    try {
      await this.store.executeSql(`DELETE FROM ${WordBookData.TABLE_WORD}`)
      await this.store.executeSql(`DELETE FROM ${WordBookData.TABLE_WORD_BOOK}`)
      return true
    } catch {
      return false
    }
  }
}

