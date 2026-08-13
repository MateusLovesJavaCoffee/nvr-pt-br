import { App } from 'vue'
import tab from './tab'
import auth from './auth'
import cache from './cache'
import modal from './modal'
import download from './download'

export default function installPlugins(app: App){
  // aba Ações
  app.config.globalProperties.$tab = tab
  // Autenticação objeto
  app.config.globalProperties.$auth = auth
  // Em cache objeto
  app.config.globalProperties.$cache = cache
  // modo estado campo objeto
  app.config.globalProperties.$modal = modal
  // Baixar Arquivo
  app.config.globalProperties.$download = download
}
