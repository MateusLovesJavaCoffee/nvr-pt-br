import defaultSettings from '@/settings'
import useSettingsStore from '@/store/modules/settings'

/**
 * dinâmico Editar Título
 */
export function useDynamicTitle(): void {
  const settingsStore = useSettingsStore()
  if (settingsStore.dynamicTitle) {
    document.title = settingsStore.title + ' - ' + defaultSettings.title
  } else {
    document.title = defaultSettings.title
  }
}
