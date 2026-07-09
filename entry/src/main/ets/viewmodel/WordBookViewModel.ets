import { WordBookWord } from '../model/DictData'
import { WordBookData } from '../database/WordBookData'

/**
 * 单词本 ViewModel
 */
@Observed
export class WordBookViewModel {
  wordBookList: string[] = []
  currentBookWords: WordBookWord[] = []
  currentBookName: string = ''
  isEditMode: boolean = false
  selectedWords: Set<string> = new Set()
  loading: boolean = false

  private wordBookData: WordBookData

  constructor(wordBookData: WordBookData) {
    this.wordBookData = wordBookData
  }

  /**
   * 加载单词本列表
   */
  async loadWordBookList(): Promise<void> {
    this.loading = true
    this.wordBookList = await this.wordBookData.getWordBookList()
    this.loading = false
  }

  /**
   * 加载单词本中的单词
   */
  async loadWordsInBook(bookName: string): Promise<void> {
    this.loading = true
    this.currentBookName = bookName
    this.currentBookWords = await this.wordBookData.getWordsInBook(bookName)
    this.selectedWords.clear()
    this.isEditMode = false
    this.loading = false
  }

  /**
   * 创建单词本
   */
  async createWordBook(name: string): Promise<boolean> {
    const result = await this.wordBookData.createWordBook(name)
    if (result) {
      await this.loadWordBookList()
    }
    return result
  }

  /**
   * 重命名单词本
   */
  async renameWordBook(oldName: string, newName: string): Promise<boolean> {
    const result = await this.wordBookData.renameWordBook(oldName, newName)
    if (result) {
      await this.loadWordBookList()
    }
    return result
  }

  /**
   * 删除单词本
   */
  async deleteWordBook(name: string): Promise<boolean> {
    const result = await this.wordBookData.deleteWordBook(name)
    if (result) {
      await this.loadWordBookList()
    }
    return result
  }

  /**
   * 删除单词
   */
  async deleteWord(word: string, bookName?: string): Promise<void> {
    await this.wordBookData.deleteWordFromBook(word, bookName ?? this.currentBookName)
    await this.loadWordsInBook(this.currentBookName)
  }

  /**
   * 切换编辑模式
   */
  toggleEditMode(): void {
    this.isEditMode = !this.isEditMode
    if (!this.isEditMode) {
      this.selectedWords.clear()
    }
  }

  /**
   * 切换选中
   */
  toggleSelectWord(word: string): void {
    if (this.selectedWords.has(word)) {
      this.selectedWords.delete(word)
    } else {
      this.selectedWords.add(word)
    }
  }

  /**
   * 全选
   */
  selectAll(): void {
    this.currentBookWords.forEach(item => {
      this.selectedWords.add(item.word)
    })
  }

  /**
   * 取消全选
   */
  deselectAll(): void {
    this.selectedWords.clear()
  }

  /**
   * 删除选中的单词
   */
  async deleteSelectedWords(): Promise<void> {
    for (const word of this.selectedWords) {
      await this.wordBookData.deleteWordFromBook(word, this.currentBookName)
    }
    this.selectedWords.clear()
    this.isEditMode = false
    await this.loadWordsInBook(this.currentBookName)
  }
}
