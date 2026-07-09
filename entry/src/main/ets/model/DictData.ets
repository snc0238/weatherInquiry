// 归一化后的简单结构（用于 UI 渲染，规避 youdao 嵌套/连字符字段）
export interface NormPhrase { head: string; tran: string }
export interface NormSyn { pos: string; tran: string; words: string }
export interface NormSpecial { major: string; tran: string }
export interface NormEtym { title: string; value: string }
export interface NormBaike { key: string; summary: string }

// 单词基础信息 - 英译中
export interface EhResponse {
  usphone?: string
  ukphone?: string
  ukspeech?: string
  trs?: Array<Trs>
  'return-phrase'?: string
  'query-roman'?: string
  from?: string
  to?: string
  isTran?: boolean
  usspeech?: string
}

export interface Trs {
  pos?: string
  tran?: string
  'tran-roman'?: string
}

// 单词基础信息 - 中译英
export interface HeResponse {
  from?: string
  to?: string
  word?: string
  isTran?: boolean
  trans?: Array<Trans>
  'return-phrase'?: ReturnPhrase
}

export interface Trans {
  w?: string
  type?: string
  trans?: string
  'tran-roman'?: string
}

export interface ReturnPhrase {
  'query-roman'?: string
  word?: string
}

// 图片词典
export interface PicDictResponse {
  pic?: Array<Pic>
}

export interface Pic {
  image?: string
  host?: string
  url?: string
}

// 反义词
export interface AntoResponse {
  antos?: Array<Antonym>
  word?: string
}

export interface Antonym {
  pos?: string
  ws?: Array<string>
  tran?: string
}

// 同义词
export interface SynoResponse {
  synos?: Array<Synonym>
  word?: string
}

export interface Synonym {
  pos?: string
  ws?: Array<string>
  tran?: string
}

// 同反义词
export interface ThesaurusResponse {
  word?: string
  thesauruses?: Array<Thesaurus>
}

export interface Thesaurus {
  pos?: string
  thesaurus?: Array<ThesaurusEntry>
}

export interface ThesaurusEntry {
  syno?: Array<Word>
  anto?: Array<Word>
  tran?: string
}

export interface Word {
  w?: string
}

// 双语例句
export interface BilingualSentencesResponse {
  'sentence-count'?: number
  'sentence-pair'?: Array<SentencePair>
  'sentence-multi'?: Array<SentenceMulti>
}

export interface SentencePair {
  sentence?: string
  'taged-sentence'?: string
  'taged-translation'?: string
  speech?: string
  translation?: string
  'sentence-score'?: number
  'speech-size'?: string
  id?: string
  source?: string
  'speech-text'?: string
  url?: string
}

export interface SentenceMulti {
  'sentence-count'?: number
  'sentence-pair'?: Array<SentencePair>
  tran?: string
}

// 权威例句
export interface AuthSentencesResponse {
  'sentence-count'?: number
  more?: string
  sent?: Array<AuthSentence>
}

export interface AuthSentence {
  score?: number
  speech?: string
  id?: string
  source?: string
  url?: string
  foreign?: string
}

// 考试分类
export interface ExamTypeResponse {
  types?: Array<string>
}

// 英英词典
export interface EEDictionaryResponse {
  word?: EEWord
  source?: Source
}

export interface EEWord {
  trs?: Array<EETranslation>
  phone?: string
  speech?: string
  'return-phrase'?: string
}

export interface EETranslation {
  pos?: string
  tr?: Array<EETranslationItem>
}

export interface EETranslationItem {
  examples?: Array<string>
  tran?: string
  'similar-words'?: Array<string>
}

export interface Source {
  name?: string
}

// 同根词
export interface RelWordResponse {
  word?: string
  rels?: Array<Rel>
  stem?: string
}

export interface Rel {
  rel?: RelInfo
}

export interface RelInfo {
  pos?: string
  words?: Array<RelWord>
}

export interface RelWord {
  word?: string
}

// 词组短语
export interface PhrsResponse {
  word?: string
  phrs?: Array<Phr>
}

export interface Phr {
  phr?: PhrInfo
}

export interface PhrInfo {
  headword?: Headword
  trs?: Array<PhrTr>
  source?: string
}

export interface Headword {
  l?: string
}

export interface PhrTr {
  tr?: Array<TrItem>
}

export interface TrItem {
  l?: Array<Ls>
}

export interface Ls {
  i?: string
}

// 柯林斯词典
export interface CollinsResponse {
  collins_entries?: Array<CollinsEntry>
}

export interface CollinsEntry {
  entries?: Entry
  super_headword?: string
  phonetic?: string
  basic_entries?: BasicEntries
}

export interface BasicEntries {
  basic_entry?: Array<BasicEntry>
}

export interface BasicEntry {
  cet?: string
  headword?: string
  homograph?: string
}

export interface Entry {
  entry?: Array<EntryItem>
}

export interface EntryItem {
  tran_entry?: Array<TranEntry>
  pos_entry?: PosEntry
  exam_sentence?: ExamSentence
}

export interface TranEntry {
  pos_entry?: PosEntry
  exam_sentence?: ExamSentence
  tran?: string
  gram?: string
  see_ref?: SeeRef
  example_sents?: SimpleSents
}

export interface PosEntry {
  pos?: Pos
  pos_tips?: string
}

export interface Pos {
  value?: string
  type?: string
}

export interface ExamSentence {
  sent?: Array<Sent>
}

export interface Sent {
  eng_sent?: string
  chn_sent?: string
  us_sent?: string
}

export interface SeeRef {
  seealso?: SeeAlso
}

export interface SeeAlso {
  seetype?: string
  seeRefTran?: string
  seeWord?: string
}

export interface SimpleSents {
  sent?: Array<CollinsSent>
}

export interface CollinsSent {
  eng_sent?: string
  chn_sent?: string
}

// 百科摘要
export interface BaikeDigest {
  summary?: string
  summarys?: Array<Summary>
}

export interface Summary {
  summary?: string
  source?: string
}

// 词形变化
export interface InflectionResponse {
  word?: Array<InflectionItem>
}

export interface InflectionItem {
  name?: string
  value?: string
}

// 网络释义
export interface WebTransResponse {
  'web-translation'?: Array<WebTransItem>
}

export interface WebTransItem {
  key?: string
  trans?: Array<WebTransValue>
}

export interface WebTransValue {
  value?: string
}

// 专业释义
export interface SpecialResponse {
  summary?: SpecialSummary
  coe?: SpecialCoe
}

export interface SpecialSummary {
  sources?: Sources
  trs?: Array<SpecialTr>
}

export interface Sources {
  source?: Source
}

export interface SpecialTr {
  tr?: Array<TrItem>
}

export interface SpecialCoe {
  trs?: Array<SpecialCoeTr>
  exam_type?: Array<string>
}

export interface SpecialCoeTr {
  tr?: Array<CoeTrDetail>
}

export interface CoeTrDetail {
  l?: Array<Ls>
}

// 词源
export interface EtymResponse {
  etyms?: Etyms
  word?: string
}

export interface Etyms {
  zh?: Array<string>
  source?: Source
}

// 拼写纠错
export interface TypoResponse {
  typo?: Typo
}

export interface Typo {
  type?: string
  holdItems?: string
  engine?: TypoEngine
}

export interface TypoEngine {
  word?: string
  tr?: string
}

// 语言检测
export interface LanMatchResponse {
  to?: string
  from?: string
  type?: string
  input?: string
}

// 搜索信息
export interface SearchInfoResponse {
  isChinese?: boolean
  isEnglish?: boolean
  isWord?: boolean
  translate?: string
  input?: string
  type?: string
}

// 外部词典
export interface DictsResponse {
  dicts?: Array<DictItem>
}

export interface DictItem {
  name?: string
  url?: string
}

// 话题
export interface TopicResponse {
  topic?: TopicData
}

export interface TopicData {
  title?: string
  desc?: string
  url?: string
  image?: string
}

// 语法检查相关（对齐 Android 有道 grammarCheck 接口结构）
export interface GrammarCheckResponse {
  correctedEssay?: string
  essayFeedback?: GrammarEssayFeedback
}

export interface GrammarEssayFeedback {
  sentsFeedback?: Array<GrammarSentFeedback>
}

export interface GrammarSentFeedback {
  rawSent?: string
  correctedSent?: string
  errorPosInfos?: Array<GrammarErrorPosInfo>
  isContainGrammarError?: boolean
  isContainTypoError?: boolean
}

export interface GrammarErrorPosInfo {
  reason?: string
  orgChunk?: string
  correctChunk?: string
  startPos?: number
  endPos?: number
  type?: string
}

// 每日一句
export interface DailySentenceResponse {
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
}

// 应用更新
export interface AppUpdateResponse {
  tag_name?: string
  name?: string
  body?: string
  html_url?: string
  assets?: Array<AppUpdateAsset>
}

export interface AppUpdateAsset {
  name?: string
  browser_download_url?: string
  size?: number
}

// 搜索历史
export interface SearchHistory {
  origin: string
  translation: string
  timestamp: number
}

// 简单词典条目
export interface SimpleDict {
  origin: string
  translation: string
}

// 单词本
export interface WordBook {
  name: string
}

// 单词本中的单词
export interface WordBookWord {
  word: string
  translation: string
  bookName: string
  timestamp: number
}

// 单词列表配置
export interface WordListConfig {
  tableName: string
  totalCount: number
  learnedCount: number
}

// 单词列表项
export interface WordListItem {
  word: string
  status: number // 0=未学习, 1=学习中, 2=已掌握
}

