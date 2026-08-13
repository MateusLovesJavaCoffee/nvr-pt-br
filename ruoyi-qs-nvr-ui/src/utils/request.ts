import axios from 'axios'
import { ElNotification , ElMessageBox, ElMessage, ElLoading } from 'element-plus'
import { getToken } from '@/utils/auth'
import errorCode from '@/utils/errorCode'
import { tansParams, blobValidate } from '@/utils/ruoyi'
import cache from '@/plugins/cache'
import { saveAs } from 'file-saver'
import useUserStore from '@/store/modules/user'

let downloadLoadingInstance: ReturnType<typeof ElLoading.service>
// define se exibe Entrar novamente
export const isRelogin = { show: false }

axios.defaults.headers['Content-Type'] = 'application/json;charset=utf-8'
// cria axios instância
const service = axios.create({
  // axios requisição configuração tem baseURL Opção ， indica requisição URL público total parte min
  baseURL: import.meta.env.VITE_APP_BASE_API,
  // excede h
  timeout: 10000
})

// request intercepta intercepta player
service.interceptors.request.use((config: any) => {
  // define se precisa de Configurações token
  const isToken = (config.headers || {}).isToken === false
  // define se precisa de armamento fim dados novamente copia Enviar
  const isRepeatSubmit = (config.headers || {}).repeatSubmit === false
  // intervalo separa Horário(ms)， pequeno em este Horário vídeo para novamente copia Enviar
  const interval = (config.headers || {}).interval || 1000
  if (getToken() && !isToken) {
    config.headers['Authorization'] = 'Bearer ' + getToken() // deixa a cada requisição carrega personalizado token solicita conforme real real situação situação próprio linha Editar
  }
  // get requisição mapeamento params Parâmetro
  if (config.method === 'get' && config.params) {
    let url = config.url + '?' + tansParams(config.params)
    url = url.slice(0, -1)
    config.params = {}
    config.url = url
  }
  if (!isRepeatSubmit && (config.method === 'post' || config.method === 'put')) {
    const requestObj = {
      url: config.url,
      data: typeof config.data === 'object' ? JSON.stringify(config.data) : config.data,
      time: new Date().getTime()
    }
    const requestSize = Object.keys(JSON.stringify(requestObj)).length // dados da requisição Tamanho
    const limitSize = 5 * 1024 * 1024 // limite armazena coloca dados 5M
    if (requestSize >= limitSize) {
      console.warn(`[${config.url}]: ` + 'O tamanho da requisição excede o limite de 5M. A verificação de envio duplicado foi ignorada.')
      return config
    }
    const sessionObj = cache.session.getJSON('sessionObj')
    if (sessionObj === undefined || sessionObj === null || sessionObj === '') {
      cache.session.setJSON('sessionObj', requestObj)
    } else {
      const s_url = sessionObj.url                // Endereço da requisição
      const s_data = sessionObj.data              // dados da requisição
      const s_time = sessionObj.time              // requisição Horário
      if (s_data === requestObj.data && requestObj.time - s_time < interval && s_url === requestObj.url) {
        const message = 'Processando. Não envie novamente.'
        console.warn(`[${s_url}]: ` + message)
        return Promise.reject(new Error(message))
      } else {
        cache.session.setJSON('sessionObj', requestObj)
      }
    }
  }
  return config
}, (error: any) => {
    console.log(error)
    Promise.reject(error)
})

// resposta intercepta intercepta player
service.interceptors.response.use((res: any) => {
    // não Configurações Status código então Padrão Sucesso Status
    const code = res.data.code || 200
    // Obter Erro Informações
    const msg = errorCode[code] || res.data.msg || errorCode['default']
    // 2 entra controla dados então direto Voltar
    if (res.request.responseType ===  'blob' || res.request.responseType ===  'arraybuffer') {
      return res.data
    }
    if (code === 401) {
      if (!isRelogin.show) {
        isRelogin.show = true
        ElMessageBox.confirm('Sua sessão expirou. Você pode continuar nesta página ou entrar novamente.', 'Aviso do sistema', { confirmButtonText: 'Entrar novamente', cancelButtonText: 'Cancelar', type: 'warning' }).then(() => {
          isRelogin.show = false
          useUserStore().logOut().then(() => {
            location.href = '/index'
          })
      }).catch(() => {
        isRelogin.show = false
      })
    }
      return Promise.reject('Sessão inválida ou expirada. Entre novamente.')
    } else if (code === 500) {
      ElMessage({ message: msg, type: 'error' })
      return Promise.reject(new Error(msg))
    } else if (code === 601) {
      ElMessage({ message: msg, type: 'warning' })
      return Promise.reject(new Error(msg))
    } else if (code !== 200) {
      ElNotification.error({ title: msg })
      return Promise.reject('error')
    } else {
      return  Promise.resolve(res.data)
    }
  },
  (error: any) => {
    console.log('err' + error)
    let { message } = error
    if (message == "Network Error") {
      message = "Falha de conexão com o servidor"
    } else if (message.includes("timeout")) {
      message = "Tempo de resposta do servidor esgotado"
    } else if (message.includes("Request failed with status code")) {
      message = "Erro " + message.slice(-3) + " no servidor"
    }
    ElMessage({ message: message, type: 'error', duration: 5 * 1000 })
    return Promise.reject(error)
  }
)

// genérico Baixar método
export function download(url: string, params: any, filename: string, config?: any) {
  downloadLoadingInstance = ElLoading.service({ text: "Baixando os dados, aguarde", background: "rgba(0, 0, 0, 0.7)", })
  return service.post(url, params, {
    transformRequest: [(params: any) => { return tansParams(params) }],
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    responseType: 'blob',
    ...config
  }).then(async (data: any) => {
    const isBlob = blobValidate(data)
    if (isBlob) {
      const blob = new Blob([data])
      saveAs(blob, filename)
    } else {
      const resText = await data.text()
      const rspObj = JSON.parse(resText)
      const errMsg = errorCode[rspObj.code] || rspObj.msg || errorCode['default']
      ElMessage.error(errMsg)
    }
    downloadLoadingInstance.close()
  }).catch((r: any) => {
    console.error(r)
    ElMessage.error('Erro ao baixar o arquivo. Contate o administrador.')
    downloadLoadingInstance.close()
  })
}

export default service
