import { formInfo, formBindingData, FormExtensionAbility } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'
import { DictApiService } from '../../network/DictApiService'
import { TimeUtils } from '../../utils/TimeUtils'

/**
 * 每日一句卡片 ExtensionAbility
 */
export default class DaySentenceFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formData: Record<string, string> = {
      'content': 'Loading...',
      'note': '',
      'date': TimeUtils.getTodayDate()
    }
    this.loadDailySentence()
    return formBindingData.createFormBindingData(formData)
  }

  onCastToNormalForm(formId: string): void {
    // 卡片转换为普通卡片
  }

  async onUpdateForm(formId: string): Promise<void> {
    await this.loadDailySentence()
  }

  async loadDailySentence(): Promise<void> {
    try {
      const date = TimeUtils.getTodayDate()
      const result = await DictApiService.getDailySentence(date)
      const formData: Record<string, string> = {
        'content': result?.content ?? '每日一句',
        'note': result?.note ?? '',
        'date': date
      }
      // 更新所有卡片
      const formIds = await this.context.formHost.getRunningFormInfos()
      for (const info of formIds) {
        const bindingData = formBindingData.createFormBindingData(formData)
        this.context.formHost.updateForm(info.formId, bindingData)
      }
    } catch {
      // 加载失败
    }
  }

  onFormEvent(formId: string, message: string): void {
    // 点击卡片事件 - 打开每日一句页面
  }

  onRemoveForm(formId: string): void {
    // 卡片被移除
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    return formInfo.FormState.READY
  }
}
