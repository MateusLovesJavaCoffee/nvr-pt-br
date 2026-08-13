import { createApp } from 'vue'

import Cookies from 'js-cookie'

import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import 'element-plus/theme-chalk/dark/css-vars.css'
import locale from 'element-plus/es/locale/lang/pt-br'

// Locale pt-BR do moment — independente do dayjs interno do Element Plus (D-003)
import moment from 'moment'
import 'moment/dist/locale/pt-br'
moment.locale('pt-br')

import '@/assets/styles/index.scss' // global css

import '@/assets/styles/index.scss' // global css
import '@/assets/css/iconfont.css' // global css
import App from './App.vue'
import store from './store'
import router from './router'
import directive from './directive' // directive

// registra indica comando
import plugins from './plugins' // plugins
import { download } from '@/utils/request'

import '@imengyu/vue3-context-menu/lib/vue3-context-menu.css'

// svg Ícone
import 'virtual:svg-icons-register'
import SvgIcon from '@/components/SvgIcon/index.vue'
import elementIcons from '@/components/SvgIcon/svgicon'

import './permission' // permission control

import { useDict } from '@/utils/dict'
import { getConfigKey } from "@/api/system/config"
import { parseTime, resetForm, addDateRange, handleTree, selectDictLabel, selectDictLabels } from '@/utils/ruoyi'

// componente de paginação
import Pagination from '@/components/Pagination/index.vue'
// personalizado tabela ferramenta ferramenta componente
import RightToolbar from '@/components/RightToolbar/index.vue'
// rico Texto componente
import Editor from "@/components/Editor/index.vue"
// Upload de arquivo componente
import FileUpload from "@/components/FileUpload/index.vue"
// Upload de imagem componente
import ImageUpload from "@/components/ImageUpload/index.vue"
// imagem Ao vivo componente
import ImagePreview from "@/components/ImagePreview/index.vue"
// Rótulo componente
import DictTag from '@/components/DictTag/index.vue'

const app = createApp(App)

// todo escopo método monta carrega
app.config.globalProperties.useDict = useDict
app.config.globalProperties.download = download
app.config.globalProperties.parseTime = parseTime
app.config.globalProperties.resetForm = resetForm
app.config.globalProperties.handleTree = handleTree
app.config.globalProperties.addDateRange = addDateRange
app.config.globalProperties.getConfigKey = getConfigKey
app.config.globalProperties.selectDictLabel = selectDictLabel
app.config.globalProperties.selectDictLabels = selectDictLabels

// todo escopo componente montado
app.component('DictTag', DictTag)
app.component('Pagination', Pagination)
app.component('FileUpload', FileUpload)
app.component('ImageUpload', ImageUpload)
app.component('ImagePreview', ImagePreview)
app.component('RightToolbar', RightToolbar)
app.component('Editor', Editor)

app.use(router)
app.use(store)
app.use(plugins)
app.use(elementIcons)
app.component('svg-icon', SvgIcon)

directive(app)

// usa element-plus e e Configurações todo escopo Tamanho
// @ts-ignore
app.use(ElementPlus, {
  locale: locale,
  // Sim large、default、small
  size: Cookies.get('size') || 'default'
})

app.mount('#app')
