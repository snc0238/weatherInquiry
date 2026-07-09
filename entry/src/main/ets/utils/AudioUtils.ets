import { media } from '@kit.MediaKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { BusinessError } from '@kit.BasicServicesKit'
import { DICT_VOICE, VOICE_UK, VOICE_US } from './Constants'

const AUDIO_TAG: string = 'EasyDictAudio'

/**
 * 音频播放工具：播放有道 TTS 发音（单词/句子）。
 * 对应 Android DictViewModel.startPlaySound + MediaPlayer。
 * - 单词英式：type=1；美式：type=0
 * - 例句：dictvoice?audio=<句子>&le=en
 */
export class AudioUtils {
  private static player: media.AVPlayer | null = null
  private static preparing: boolean = false

  /** 单词发音：type 0=美式 1=英式 */
  static playWord(word: string, type: number): void {
    if (!word) return
    const base: string = type === 1 ? VOICE_UK : VOICE_US
    AudioUtils.play(`${base}${encodeURIComponent(word)}&le=en`)
  }

  /** 例句/普通发音（纯文本，需自行编码） */
  static playSentence(text: string): void {
    if (!text) return
    AudioUtils.play(`${DICT_VOICE}?audio=${encodeURIComponent(text)}&le=en`)
  }

  /**
   * 例句发音：token 为接口返回的 speech 字段（已是拼好的 audio 参数，
   * 含 + 号编码、可能已带 &le=xx），不能再次 encodeURIComponent，否则 500。
   */
  static playSpeechToken(token: string): void {
    if (!token) return
    const t: string = token.trim()
    const url: string = t.indexOf('le=') >= 0
      ? `${DICT_VOICE}?audio=${t}`
      : `${DICT_VOICE}?audio=${t}&le=en`
    AudioUtils.play(url)
  }

  /** 直接播放完整音频 URL（如每日一句 tts 直链） */
  static playUrl(url: string): void {
    if (!url) return
    AudioUtils.play(url)
  }

  static async play(url: string): Promise<void> {
    hilog.info(0x0000, AUDIO_TAG, 'play url=%{public}s', url)
    try {
      if (!AudioUtils.player) {
        AudioUtils.player = await media.createAVPlayer()
        AudioUtils.player.on('stateChange', (state: string) => {
          hilog.info(0x0000, AUDIO_TAG, 'state=%{public}s', state)
          const p: media.AVPlayer | null = AudioUtils.player
          if (!p) return
          if (state === 'initialized') {
            p.prepare()
          } else if (state === 'prepared') {
            AudioUtils.preparing = false
            p.play()
          } else if (state === 'completed') {
            p.reset()
          }
        })
        AudioUtils.player.on('error', (err: BusinessError) => {
          hilog.error(0x0000, AUDIO_TAG, 'error code=%{public}d msg=%{public}s', err.code, err.message)
          AudioUtils.preparing = false
          const p: media.AVPlayer | null = AudioUtils.player
          if (p) { p.reset() }
        })
      } else {
        await AudioUtils.player.reset()
      }
      AudioUtils.preparing = true
      AudioUtils.player.url = url
    } catch (e) {
      const err = e as BusinessError
      hilog.error(0x0000, AUDIO_TAG, 'play exception code=%{public}d msg=%{public}s', err.code, err.message)
      AudioUtils.preparing = false
    }
  }
}
