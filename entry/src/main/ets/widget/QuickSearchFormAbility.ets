import { formInfo, formBindingData, FormExtensionAbility } from '@kit.FormKit'
import { Want } from '@kit.AbilityKit'

/**
 * 快速查词卡片 ExtensionAbility
 */
export default class QuickSearchFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formData: Record<string, string> = {
      'title': '快速查词',
      'hint': '点击查词'
    }
    return formBindingData.createFormBindingData(formData)
  }

  onCastToNormalForm(formId: string): void {
    // 卡片转换为普通卡片
  }

  onUpdateForm(formId: string): void {
    const formData: Record<string, string> = {
      'title': '快速查词',
      'hint': '点击查词'
    }
    const bindingData = formBindingData.createFormBindingData(formData)
    this.context.formHost.updateForm(formId, bindingData)
  }

  onFormEvent(formId: string, message: string): void {
    // 处理卡片事件
  }

  onRemoveForm(formId: string): void {
    // 卡片被移除
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    return formInfo.FormState.READY
  }
}
