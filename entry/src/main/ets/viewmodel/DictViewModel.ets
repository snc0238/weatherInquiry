import {
  EhResponse, HeResponse, BilingualSentencesResponse, AuthSentencesResponse,
  CollinsResponse, EEDictionaryResponse, AntoResponse, SynoResponse,
  ThesaurusResponse, RelWordResponse, PhrsResponse, PicDictResponse,
  ExamTypeResponse, InflectionResponse, WebTransResponse, SpecialResponse,
  EtymResponse, BaikeDigest, TypoResponse, SearchInfoResponse,
  SearchHistory, SimpleDict, WordBookWord, SentencePair, WebTransItem,
  NormPhrase, NormSyn, NormSpecial, NormEtym, NormBaike
} from '../model/DictData'
import { SearchHistoryData } from '../database/SearchHistoryData'
import { SimpleDictData } from '../database/SimpleDictData'
import { WordBookData } from '../database/WordBookData'
import { DictApiService } from '../network/DictApiService'
import {
  LOAD_INIT, LOAD_LOADING, LOAD_SUCCESS, LOAD_FAILED,
  VOICE_AUTH_PART, VOICE_BLNG_PART, VOICE_EH_PART, VOICE_NORMAL
} from '../utils/Constants'

@Observed
export class SearchTextState {
  searchText: string | null = null
  editSearchText: string = ''
  selectionStart: number = 0
  selectionEnd: number = 0
}

@Observed
export class DictViewModel {
  searchHistory: SearchHistory[] = []
  searchSuggestions: SimpleDict[] = []
  suggestWords: SimpleDict[] = []
  dataLoadInfo: number = LOAD_INIT
  hasSearchResult: boolean = false
  isSearchTextFavorite: boolean = false
  searchText: SearchTextState = new SearchTextState()
  pasteDataShow: boolean = false
  pasteDataText: string | null = null
  wordBookList: string[] = []

  // 主搜索数据
  ehResponse: EhResponse | null = null
  heResponse: HeResponse | null = null
  antoResponse: AntoResponse | null = null
  synoResponse: SynoResponse | null = null
  thesaurusResponse: ThesaurusResponse | null = null
  bilingualSentencesResponse: BilingualSentencesResponse | null = null
  examTypeResponse: ExamTypeResponse | null = null
  eeDictionaryResponse: EEDictionaryResponse | null = null
  authSentenceResponse: AuthSentencesResponse | null = null
  relWordResponse: RelWordResponse | null = null
  phrsResponse: PhrsResponse | null = null
  collinsResponse: CollinsResponse | null = null
  inflectionResponse: InflectionResponse | null = null
  typoResponse: TypoResponse | null = null
  searchInfoResponse: SearchInfoResponse | null = null
  picDictResponse: PicDictResponse | null = null

  // 扩展搜索数据
  webTransResponse: WebTransResponse | null = null
  etymResponse: EtymResponse | null = null
  specialResponse: SpecialResponse | null = null
  baikeDigest: BaikeDigest | null = null

  // 归一化字段（连字符 key 无法在 ArkTS 中索引访问）
  ehReturnPhrase: string = ''
  blngSentencePairs: SentencePair[] = []
  webTranslations: WebTransItem[] = []
  phrases: NormPhrase[] = []
  synonyms: NormSyn[] = []
  antonyms: NormSyn[] = []
  specials: NormSpecial[] = []
  etyms: NormEtym[] = []
  baikes: NormBaike[] = []

  playPosition: Map<number, number> = new Map()

  private searchHistoryData: SearchHistoryData
  private simpleDictData: SimpleDictData
  private wordBookData: WordBookData

  constructor(
    searchHistoryData: SearchHistoryData,
    simpleDictData: SimpleDictData,
    wordBookData: WordBookData
  ) {
    this.searchHistoryData = searchHistoryData
    this.simpleDictData = simpleDictData
    this.wordBookData = wordBookData
    this.playPosition.set(VOICE_AUTH_PART, -1)
    this.playPosition.set(VOICE_BLNG_PART, -1)
    this.playPosition.set(VOICE_EH_PART, -1)
    this.playPosition.set(VOICE_NORMAL, -1)
  }

  async loadSearchHistory(): Promise<void> {
    try { this.searchHistory = await this.searchHistoryData.getSearchHistory() }
    catch (_e) { this.searchHistory = [] }
  }

  async loadSuggestWords(): Promise<void> {
    try { this.suggestWords = await this.simpleDictData.getRandomSimpleDictList(20) }
    catch (_e) { this.suggestWords = [] }
  }

  /**
   * 搜索单词 — 调用 onlineSearch + onlineSearchMore
   * 对应 Android OnlineSearch.search()
   */
  async searchWord(word: string): Promise<void> {
    if (!word) return
    this.dataLoadInfo = LOAD_LOADING
    this.hasSearchResult = false
    this.clearResponseData()
    this.setSearchText(word)

    try {
      // 并行：主搜索 + 扩展搜索
      const results = await Promise.all([
        DictApiService.onlineSearch(word),
        DictApiService.onlineSearchMore(word)
      ])
      const mainRes = results[0]
      const moreRes = results[1]

      // 解析主搜索结果
      if (mainRes) {
        this.parseMainSearchResult(mainRes)
      }

      // 解析扩展搜索结果
      if (moreRes) {
        this.parseMoreSearchResult(moreRes)
      }

      // 至少有一个成功的响应且有内容就标记成功
      const hasContent = this.ehResponse !== null || this.collinsResponse !== null ||
        this.eeDictionaryResponse !== null || this.heResponse !== null
      this.hasSearchResult = hasContent
      this.dataLoadInfo = hasContent ? LOAD_SUCCESS : LOAD_FAILED

      // DB 操作独立 try
      try {
        const translation = this.getSearchTranslation(word)
        await this.searchHistoryData.setSearchRecord(word, translation)
        await this.loadSearchHistory()
        this.isSearchTextFavorite = await this.wordBookData.isWordInWordBooks(word)
      } catch (_dbErr) { /* ignore */ }
    } catch (_error) {
      this.dataLoadInfo = LOAD_FAILED
    }
  }

  private clearResponseData(): void {
    this.ehResponse = null
    this.heResponse = null
    this.antoResponse = null
    this.synoResponse = null
    this.thesaurusResponse = null
    this.bilingualSentencesResponse = null
    this.examTypeResponse = null
    this.eeDictionaryResponse = null
    this.authSentenceResponse = null
    this.relWordResponse = null
    this.phrsResponse = null
    this.collinsResponse = null
    this.inflectionResponse = null
    this.typoResponse = null
    this.searchInfoResponse = null
    this.picDictResponse = null
    this.webTransResponse = null
    this.ehReturnPhrase = ''
    this.blngSentencePairs = []
    this.webTranslations = []
    this.phrases = []
    this.synonyms = []
    this.antonyms = []
    this.specials = []
    this.etyms = []
    this.baikes = []
    this.etymResponse = null
    this.specialResponse = null
    this.baikeDigest = null
  }

  /**
   * 解析主搜索 JSON（来自 inter.youdao.com/intersearch POST）
   * 和 Android 的 onlineSearch() onSuccess 完全一致
   */
  private parseMainSearchResult(res: Record<string, Object>): void {
    // inter.youdao.com/intersearch 将词典数据包裹在顶层 data 字段中
    const data: Record<string, Object> = res['data']
      ? res['data'] as Record<string, Object>
      : res
    this.searchInfoResponse = this._tryParse(data['search-info'])
    this.eeDictionaryResponse = this._tryParse(data['ee'])
    this.collinsResponse = this._tryParse(data['collins'])
    this.ehResponse = this._tryParse(data['eh'])
    this.heResponse = this._tryParse(data['he'])
    this.typoResponse = this._tryParse(data['typos'])
    this.antoResponse = this._tryParse(data['anto'])
    this.synoResponse = this._tryParse(data['syno'])
    this.thesaurusResponse = this._tryParse(data['thesaurus'])
    this.bilingualSentencesResponse = this._tryParse(data['blng_sents_part'])
    this.examTypeResponse = this._tryParse(data['exam_type'])
    this.authSentenceResponse = this._tryParse(data['auth_sents_part'])
    this.relWordResponse = this._tryParse(data['rel_word'])
    this.phrsResponse = this._tryParse(data['phrs'])
    this.picDictResponse = this._tryParse(data['pic_dict'])
    this.inflectionResponse = this._tryParse(data['inflection'])

    // 归一化连字符/嵌套字段
    const eh: Record<string, Object> | undefined = this._rec(data['eh'])
    const rp: Object | undefined = eh ? eh['return-phrase'] : undefined
    this.ehReturnPhrase = typeof rp === 'string' ? rp : ''
    const blng: Record<string, Object> | undefined = this._rec(data['blng_sents_part'])
    const sp: Object | undefined = blng ? blng['sentence-pair'] : undefined
    this.blngSentencePairs = sp ? sp as SentencePair[] : []
    // 词组/同义词从 jsonapi（more）解析（含译文），反义词从 intersearch（main）解析
    this.antonyms = this._normSynos(data['anto'], 'antos', 'anto')
  }

  private _rec(o: Object | undefined): Record<string, Object> | undefined {
    return o ? o as Record<string, Object> : undefined
  }

  private _arr(o: Object | undefined): Object[] {
    return o ? o as Object[] : []
  }

  private _str(o: Object | undefined): string {
    return typeof o === 'string' ? o : ''
  }

  // phrs -> [{head, tran}]（youdao 结构：phrs.phrs[].phr.headword.l.i / trs[].tr.l.i）
  private _normPhrases(raw: Object | undefined): void {
    const root: Record<string, Object> | undefined = this._rec(raw)
    if (!root) return
    const list: Object[] = this._arr(root['phrs'])
    const out: NormPhrase[] = []
    for (const it of list) {
      const phr: Record<string, Object> | undefined = this._rec(this._rec(it)?.['phr'])
      if (!phr) continue
      const hw: Record<string, Object> | undefined = this._rec(phr['headword'])
      const hwl: Record<string, Object> | undefined = this._rec(hw?.['l'])
      const head: string = this._str(hwl?.['i'])
      const trs: Object[] = this._arr(phr['trs'])
      const trans: string[] = []
      for (const t of trs) {
        const tr: Record<string, Object> | undefined = this._rec(this._rec(t)?.['tr'])
        const trl: Record<string, Object> | undefined = this._rec(tr?.['l'])
        const v: string = this._str(trl?.['i'])
        if (v.length > 0) trans.push(v)
      }
      if (head.length > 0) out.push({ head: head, tran: trans.join('；') } as NormPhrase)
    }
    this.phrases = out
  }

  // syno/anto -> [{pos, tran, words}]（youdao：{listKey}[].{itemKey}.{pos, tran, ws[].w}）
  private _normSynos(raw: Object | undefined, listKey: string, itemKey: string): NormSyn[] {
    const root: Record<string, Object> | undefined = this._rec(raw)
    if (!root) return []
    const list: Object[] = this._arr(root[listKey])
    const out: NormSyn[] = []
    for (const it of list) {
      const rec: Record<string, Object> | undefined = this._rec(it)
      // 兼容嵌套（synos[].syno）与扁平结构
      const syno: Record<string, Object> | undefined = this._rec(rec?.[itemKey]) ?? rec
      if (!syno) continue
      const ws: Object[] = this._arr(syno['ws'])
      const words: string[] = []
      for (const w of ws) {
        // ws 可能是字符串数组（intersearch）或 [{w}]（jsonapi）
        const wv: string = typeof w === 'string' ? w : this._str(this._rec(w)?.['w'])
        if (wv.length > 0) words.push(wv)
      }
      out.push({
        pos: this._str(syno['pos']),
        tran: this._str(syno['tran']),
        words: words.join(', ')
      } as NormSyn)
    }
    return out
  }

  private parseMoreSearchResult(res: Record<string, Object>): void {
    // jsonapi 的 phrs/syno 含译文，优先使用
    this._normPhrases(res['phrs'])
    this.synonyms = this._normSynos(res['syno'], 'synos', 'syno')
    const rawWebTrans = res['web_trans']
    if (rawWebTrans) {
      const s = typeof rawWebTrans === 'string' ? rawWebTrans : JSON.stringify(rawWebTrans)
      if (s && s !== '""') {
        try {
          this.webTransResponse = JSON.parse(s) as WebTransResponse
          const wt: Record<string, Object> = JSON.parse(s) as Record<string, Object>
          const wtl: Object | undefined = wt['web-translation']
          this.webTranslations = wtl ? wtl as WebTransItem[] : []
        } catch (_) {}
      }
    }
    const rawEtym = res['etym']
    if (rawEtym) {
      const s = typeof rawEtym === 'string' ? rawEtym : JSON.stringify(rawEtym)
      if (s && s !== '""') {
        try {
          this.etymResponse = JSON.parse(s) as EtymResponse
          this._normEtyms(JSON.parse(s) as Object)
        } catch (_) {}
      }
    }
    const rawSpecial = res['special']
    if (rawSpecial) {
      const s = typeof rawSpecial === 'string' ? rawSpecial : JSON.stringify(rawSpecial)
      if (s && s !== '""') {
        try {
          this.specialResponse = JSON.parse(s) as SpecialResponse
          this._normSpecials(JSON.parse(s) as Object)
        } catch (_) {}
      }
    }
    const rawBaike = (res['wikipedia_digest'] ?? res['baike'])
    if (rawBaike) {
      const s = typeof rawBaike === 'string' ? rawBaike : JSON.stringify(rawBaike)
      if (s && s !== '""') {
        try {
          this.baikeDigest = JSON.parse(s) as BaikeDigest
          this._normBaikes(JSON.parse(s) as Object)
        } catch (_) {}
      }
    }
  }

  // etym -> [{title, value}]（youdao：etyms.zh[].{word, value}）
  private _normEtyms(raw: Object | undefined): void {
    const root: Record<string, Object> | undefined = this._rec(raw)
    const etyms: Record<string, Object> | undefined = this._rec(root?.['etyms'])
    const list: Object[] = this._arr(etyms?.['zh'])
    const out: NormEtym[] = []
    for (const it of list) {
      const o: Record<string, Object> | undefined = this._rec(it)
      if (!o) continue
      out.push({ title: this._str(o['word']), value: this._str(o['value']) } as NormEtym)
    }
    this.etyms = out
  }

  // special -> [{major, tran}]（youdao：special.entries[].entry.{major, trs[].tr.nat}）
  private _normSpecials(raw: Object | undefined): void {
    const root: Record<string, Object> | undefined = this._rec(raw)
    const list: Object[] = this._arr(root?.['entries'])
    const out: NormSpecial[] = []
    for (const it of list) {
      const entry: Record<string, Object> | undefined = this._rec(this._rec(it)?.['entry'])
      if (!entry) continue
      const trs: Object[] = this._arr(entry['trs'])
      const trans: string[] = []
      for (const t of trs) {
        const tr: Record<string, Object> | undefined = this._rec(this._rec(t)?.['tr'])
        const nat: string = this._str(tr?.['nat'])
        if (nat.length > 0) trans.push(nat)
      }
      const major: string = this._str(entry['major'])
      if (major.length > 0 || trans.length > 0) {
        out.push({ major: major, tran: trans.join('；') } as NormSpecial)
      }
    }
    this.specials = out
  }

  // wikipedia_digest -> [{key, summary}]（youdao：summarys[].{key, summary}）
  private _normBaikes(raw: Object | undefined): void {
    const root: Record<string, Object> | undefined = this._rec(raw)
    const list: Object[] = this._arr(root?.['summarys'])
    const out: NormBaike[] = []
    for (const it of list) {
      const o: Record<string, Object> | undefined = this._rec(it)
      if (!o) continue
      out.push({ key: this._str(o['key']), summary: this._str(o['summary']) } as NormBaike)
    }
    this.baikes = out
  }

  private _tryParse(value: Object | undefined): ESObject | null {
    if (!value) return null
    try { return JSON.parse(JSON.stringify(value)) as ESObject } catch (_e) { return null }
  }

  // 连字符字段无法直接索引访问（ArkTS 限制），解析时归一化到以下字段
  getEhReturnPhrase(): string {
    return this.ehReturnPhrase
  }

  getBlngSentencePairs(): SentencePair[] {
    return this.blngSentencePairs
  }

  getWebTranslations(): WebTransItem[] {
    return this.webTranslations
  }

  getSearchTranslation(word: string): string {
    if (this.ehResponse?.trs && this.ehResponse.trs.length > 0) {
      return this.ehResponse.trs.map(t => `${t.pos ?? ''} ${t.tran ?? ''}`.trim()).join('; ')
    }
    if (this.heResponse?.trans && this.heResponse.trans.length > 0) {
      return this.heResponse.trans.map(t => `${t.type ?? ''} ${t.w ?? ''}`.trim()).join('; ')
    }
    return ''
  }

  async toggleFavorite(): Promise<void> {
    const word = this.searchText.searchText
    if (!word) return
    try {
      if (this.isSearchTextFavorite) {
        await this.wordBookData.deleteWordFromBook(word)
        this.isSearchTextFavorite = false
      } else {
        const translation = this.getSearchTranslation(word)
        const bookList = await this.wordBookData.getWordBookList()
        if (bookList.length > 0) {
          await this.wordBookData.addWordToBook(word, translation, bookList[0])
          this.isSearchTextFavorite = true
        }
      }
    } catch (_e) { /* DB not ready */ }
  }

  async loadWordBookList(): Promise<void> {
    try { this.wordBookList = await this.wordBookData.getWordBookList() }
    catch (_e) { this.wordBookList = [] }
  }

  setSearchText(text: string): void {
    this.searchText.searchText = text
    this.searchText.editSearchText = text
    this.searchText.selectionStart = text.length
    this.searchText.selectionEnd = text.length
  }

  setPasteData(show: boolean, data?: string): void {
    this.pasteDataShow = show
    this.pasteDataText = data ?? this.pasteDataText
  }

  async deleteSearchRecord(origin: string): Promise<void> {
    try {
      await this.searchHistoryData.deleteSearchRecord(origin)
      await this.loadSearchHistory()
    } catch (_e) { /* ignore */ }
  }

  async clearAllSearchRecords(): Promise<boolean> {
    try {
      const result = await this.searchHistoryData.deleteAllSearchRecords()
      if (result) await this.loadSearchHistory()
      return result
    } catch (_e) { return false }
  }
}
