import { WordListData, WordItem } from '../database/WordListData'
import { WORD_LIST_NAME_MAP } from '../utils/Constants'

export const WORDBOOK_TABLES: string[] = [
  'cet4', 'cet6', 'kaoyan', 'ielts', 'toefl',
  'xiaoxue', 'chuzhong', 'gaokao', 'tem4', 'tem8'
]
export const CATEGORY_NAMES: string[] = ['全部单词', '在学单词', '已学单词', '收藏单词']

/**
 * 背单词 / 单词列表 ViewModel — 对齐 Android WordListViewModel
 * 分类(category): 0 全部  1 在学(is_learned==0)  2 已学(is_learned!=0)  3 收藏
 */
@Observed
export class WordListViewModel {
  wordbookIndex: number = 0
  category: number = 1
  allWords: WordItem[] = []
  words: WordItem[] = []
  loading: boolean = false
  loadFailed: boolean = false

  private wordListData: WordListData

  constructor(d: WordListData) {
    this.wordListData = d
  }

  get wordbookTable(): string {
    return WORDBOOK_TABLES[this.wordbookIndex]
  }

  get wordbookName(): string {
    return WORD_LIST_NAME_MAP[this.wordbookTable] ?? this.wordbookTable
  }

  get categoryName(): string {
    return CATEGORY_NAMES[this.category]
  }

  get subtitle(): string {
    return `${this.categoryName}: ${this.words.length}`
  }

  async init(): Promise<void> {
    this.loading = true
    this.loadFailed = false
    try {
      const selected = await this.wordListData.getSelectedTable()
      const idx = WORDBOOK_TABLES.indexOf(selected)
      this.wordbookIndex = idx >= 0 ? idx : 0
      await this.reload()
    } catch (e) {
      this.loadFailed = true
    }
    this.loading = false
  }

  async reload(): Promise<void> {
    this.allWords = await this.wordListData.getWords(this.wordbookTable)
    this.applyFilter()
  }

  applyFilter(): void {
    let list: WordItem[]
    if (this.category === 1) {
      list = this.allWords.filter((w: WordItem) => w.status === 0)
    } else if (this.category === 2) {
      list = this.allWords.filter((w: WordItem) => w.status !== 0)
    } else if (this.category === 3) {
      list = this.allWords.filter((w: WordItem) => w.isCollected !== 0)
    } else {
      list = this.allWords.slice()
    }
    this.words = list
  }

  selectCategory(idx: number): void {
    this.category = idx
    this.applyFilter()
  }

  async selectWordbook(idx: number): Promise<void> {
    if (idx === this.wordbookIndex) return
    this.wordbookIndex = idx
    this.category = 1
    this.loading = true
    await this.wordListData.updateSelected(this.wordbookTable)
    await this.reload()
    this.loading = false
  }

  /** 左滑：在学->标记已学 / 已学->标记在学 / 收藏->取消收藏 */
  async swipeLeftAction(word: WordItem): Promise<void> {
    if (this.category === 1) {
      await this.wordListData.setLearned(this.wordbookTable, word.word, true)
      word.status = 2
    } else if (this.category === 2) {
      await this.wordListData.setLearned(this.wordbookTable, word.word, false)
      word.status = 0
    } else if (this.category === 3) {
      await this.wordListData.setCollected(this.wordbookTable, word.word, false)
      word.isCollected = 0
    } else {
      return
    }
    this.words = this.words.filter((w: WordItem) => w.word !== word.word)
  }

  /** 右滑：收藏（分类 0/1/2 有效） */
  async swipeRightAction(word: WordItem): Promise<void> {
    if (this.category === 3) return
    await this.wordListData.setCollected(this.wordbookTable, word.word, true)
    word.isCollected = Date.now()
    // 收藏后从当前列表移除该词条（对齐原版）
    this.words = this.words.filter((w: WordItem) => w.word !== word.word)
  }

  async resetWordList(): Promise<void> {
    await this.wordListData.resetWordList(this.wordbookTable)
    await this.reload()
  }
}
