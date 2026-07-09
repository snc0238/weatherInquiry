import { GrammarCheckResponse, GrammarSentFeedback } from '../model/DictData'
import { DictApiService } from '../network/DictApiService'
import { LOAD_INIT, LOAD_LOADING, LOAD_SUCCESS, LOAD_FAILED } from '../utils/Constants'

/**
 * 语法检查 ViewModel
 */
@Observed
export class GrammarCheckViewModel {
  // 输入的文本
  inputText: string = ''
  // 检查结果
  checkResult: GrammarCheckResponse | null = null
  // 修正后的完整文本
  correctedEssay: string = ''
  // 含错误的句子（语法/拼写错误）
  errorSentFeedback: GrammarSentFeedback[] = []
  // 加载状态
  loadState: number = LOAD_INIT
  // 错误信息
  errorMessage: string = ''

  // 撤销/重做栈
  private undoStack: string[] = []
  private redoStack: string[] = []

  /**
   * 执行语法检查
   */
  async checkGrammar(): Promise<void> {
    if (!this.inputText.trim()) return

    this.loadState = LOAD_LOADING
    this.checkResult = null
    this.correctedEssay = ''
    this.errorSentFeedback = []
    this.errorMessage = ''

    try {
      const result = await DictApiService.checkGrammar(this.inputText)
      if (!result || !result.essayFeedback) {
        this.loadState = LOAD_FAILED
        return
      }
      this.checkResult = result
      this.correctedEssay = result.correctedEssay ?? ''
      const sents: GrammarSentFeedback[] = result.essayFeedback.sentsFeedback ?? []
      // 仅保留包含语法或拼写错误的句子（对齐 Android 过滤逻辑）
      this.errorSentFeedback = sents.filter((s: GrammarSentFeedback) =>
        (s.isContainGrammarError === true || s.isContainTypoError === true) &&
        (s.errorPosInfos !== undefined && s.errorPosInfos.length > 0)
      )
      this.loadState = LOAD_SUCCESS
    } catch (error) {
      this.loadState = LOAD_FAILED
      this.errorMessage = '语法检查失败，请重试'
    }
  }

  /**
   * 设置输入文本
   */
  setInputText(text: string): void {
    this.undoStack.push(this.inputText)
    this.inputText = text
    this.redoStack = []
  }

  /**
   * 撤销
   */
  undo(): boolean {
    if (this.undoStack.length === 0) return false
    this.redoStack.push(this.inputText)
    this.inputText = this.undoStack.pop()!
    return true
  }

  /**
   * 重做
   */
  redo(): boolean {
    if (this.redoStack.length === 0) return false
    this.undoStack.push(this.inputText)
    this.inputText = this.redoStack.pop()!
    return true
  }

  /**
   * 清空
   */
  clear(): void {
    this.undoStack = []
    this.redoStack = []
    this.inputText = ''
    this.checkResult = null
    this.loadState = LOAD_INIT
    this.errorMessage = ''
  }
}

