import { http, connection } from '@kit.NetworkKit'

const MAX_RETRY_COUNT = 3
const USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/80.0.3987.149 Safari/537.36'

export class HttpUtils {

  static async requestResult(url: string): Promise<string> {
    return HttpUtils.executeGet(url, async (response) => {
      return response.result as string
    })
  }

  static async requestBytes(url: string): Promise<ArrayBuffer> {
    return HttpUtils.executeGet(url, async (response) => {
      return response.result as ArrayBuffer
    })
  }

  private static async executeGet<T>(
    url: string,
    handler: (response: http.HttpResponse) => Promise<T>
  ): Promise<T> {
    let lastError: Error | null = null
    for (let retry = 0; retry < MAX_RETRY_COUNT; retry++) {
      try {
        const resolved = await HttpUtils.resolveUrlForIPv4(url)
        const resolvedUrl: string = resolved[0]
        const extraHeaders: Record<string, string> = resolved[1]
        const requestHeaders: Record<string, string> = {
          'User-Agent': USER_AGENT,
          'Content-Type': 'application/json'
        }
        for (const k of Object.keys(extraHeaders)) {
          requestHeaders[k] = extraHeaders[k]
        }

        const httpRequest = http.createHttp()
        const response = await httpRequest.request(resolvedUrl, {
          method: http.RequestMethod.GET,
          header: requestHeaders,
          connectTimeout: 15000,
          readTimeout: 15000,
          expectDataType: http.HttpDataType.STRING
        })
        if (response.responseCode === 200) {
          return await handler(response)
        }
        throw new Error(`HTTP ${response.responseCode}`)
      } catch (err) {
        lastError = err as Error
        if (retry < MAX_RETRY_COUNT - 1) {
          await new Promise<void>((r) => setTimeout(() => r(), 1000 * (retry + 1)))
        }
      }
    }
    throw lastError || new Error('GET request failed')
  }

  static async requestPostForm(url: string, params: Record<string, string>): Promise<string> {
    const body = Object.keys(params)
      .map(k => encodeURIComponent(k) + '=' + encodeURIComponent(params[k]))
      .join('&')

    let lastError: Error | null = null
    for (let retry = 0; retry < MAX_RETRY_COUNT; retry++) {
      try {
        const resolved = await HttpUtils.resolveUrlForIPv4(url)
        const resolvedUrl: string = resolved[0]
        const extraHeaders: Record<string, string> = resolved[1]
        const requestHeaders: Record<string, string> = {
          'User-Agent': USER_AGENT,
          'Content-Type': 'application/x-www-form-urlencoded'
        }
        for (const k of Object.keys(extraHeaders)) {
          requestHeaders[k] = extraHeaders[k]
        }

        const httpRequest = http.createHttp()
        const response = await httpRequest.request(resolvedUrl, {
          method: http.RequestMethod.POST,
          header: requestHeaders,
          extraData: body,
          connectTimeout: 15000,
          readTimeout: 15000,
          expectDataType: http.HttpDataType.STRING
        })
        if (response.responseCode === 200) {
          return response.result as string
        }
        throw new Error(`HTTP ${response.responseCode}`)
      } catch (err) {
        lastError = err as Error
        if (retry < MAX_RETRY_COUNT - 1) {
          await new Promise<void>((r) => setTimeout(() => r(), 1000 * (retry + 1)))
        }
      }
    }
    throw lastError || new Error('POST request failed')
  }

  /**
   * 解析 URL 的域名到 IPv4 地址，避免 IPv6 连接问题
   * 返回 [resolvedUrl, extraHeaders]
   */
  private static async resolveUrlForIPv4(rawUrl: string): Promise<[string, Record<string, string>]> {
    try {
      const urlMatch = rawUrl.match(/^(https?):\/\/([^/:]+)(:\d+)?(\/.*)?$/)
      if (!urlMatch) return [rawUrl, {}]
      const protocol = urlMatch[1]
      const hostname = urlMatch[2]
      const port = urlMatch[3] ?? ''
      const path = urlMatch[4] ?? '/'

      // 已经是 IP 地址，直接返回
      if (/^\d+\.\d+\.\d+\.\d+$/.test(hostname)) return [rawUrl, {}]

      // 尝试 DNS 解析
      const netHandle = await connection.getDefaultNet()
      const addresses = await netHandle.getAddressesByName(hostname)

      // 优先用 IPv4
      let ipv4Addr = ''
      for (const addr of addresses) {
        if (addr.address.includes('.')) {
          ipv4Addr = addr.address
          break
        }
      }
      if (!ipv4Addr) return [rawUrl, {}]

      const resolvedUrl = `${protocol}://${ipv4Addr}${port}${path}`
      const hostHeader: Record<string, string> = { 'Host': hostname }
      return [resolvedUrl, hostHeader]
    } catch (_e) {
      // DNS 解析失败，回退到原始 URL
      return [rawUrl, {}]
    }
  }

  static async requestJson<T>(url: string): Promise<T> {
    const result = await HttpUtils.requestResult(url)
    return JSON.parse(result) as T
  }

  static isHttpUrl(urlStr: string): boolean {
    return urlStr.startsWith('http://') || urlStr.startsWith('https://')
  }
}
