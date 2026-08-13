<template>
  <div class="upload-file">
    <el-upload
      multiple
      :action="uploadFileUrl"
      :before-upload="handleBeforeUpload"
      :file-list="fileList"
      :data="data"
      :limit="limit"
      :on-error="handleUploadError"
      :on-exceed="handleExceed"
      :on-success="handleUploadSuccess"
      :show-file-list="false"
      :headers="headers"
      class="upload-file-uploader"
      ref="fileUpload"
      v-if="!disabled"
    >
      <!-- Enviar Botão -->
      <el-button type="primary">Escolher arquivo</el-button>
    </el-upload>
    <!-- mensagem de upload -->
    <div class="el-upload__tip" v-if="showTip && !disabled">
      Envie 
      <template v-if="fileSize"> com tamanho de até  <b style="color: #f56c6c">{{ fileSize }}MB</b> </template>
      <template v-if="fileType"> no formato  <b style="color: #f56c6c">{{ fileType.join("/") }}</b> </template>
       
    </div>
    <!-- Arquivo Lista -->
    <transition-group ref="uploadFileList" class="upload-file-list el-upload-list el-upload-list--text" name="el-fade-in-linear" tag="ul">
      <li :key="file.uid" class="el-upload-list__item ele-upload-list__item-content" v-for="(file, index) in fileList">
        <el-link :href="file.url" underline="never" target="_blank">
          <span class="el-icon-document"> {{ getFileName(file.name) }} </span>
        </el-link>
        <div class="ele-upload-list__item-content-action">
          <el-link underline="never" @click="handleDelete(index)" type="danger" v-if="!disabled">&nbsp;Excluir</el-link>
        </div>
      </li>
    </transition-group>
  </div>
</template>

<script setup lang="ts">
import { getToken } from "@/utils/auth"
import Sortable from 'sortablejs'
import type { UploadFileResult } from '@/types/api/common'

interface UploadFileItem {
  uid?: number | string;
  name: string;
  url: string;
}

const props = defineProps({
  modelValue: [String, Object, Array],
  // Enviar endpoint Endereço
  action: {
    type: String,
    default: "/file/upload"
  },
  // parâmetros enviados no upload
  data: {
    type: Object
  },
  // Quantidade limite
  limit: {
    type: Number,
    default: 5
  },
  // Tamanho limite(MB)
  fileSize: {
    type: Number,
    default: 5
  },
  // Tipo de arquivo, por exemplo['png', 'jpg', 'jpeg']
  fileType: {
    type: Array as () => string[],
    default: () => ["doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt", "pdf"]
  },
  // define se exibe a mensagem
  isShowTip: {
    type: Boolean,
    default: true
  },
  // Inativo componente （ apenas Ver Arquivo ）
  disabled: {
    type: Boolean,
    default: false
  },
  // ordenação por arraste
  drag: {
    type: Boolean,
    default: true
  }
})

const { proxy } = getCurrentInstance()
const emit = defineEmits()
const number = ref(0)
const uploadList = ref<UploadFileItem[]>([])
const uploadFileUrl = ref(import.meta.env.VITE_APP_BASE_API + props.action) // Enviar Arquivo Servidor Endereço
const headers = ref({ Authorization: "Bearer " + getToken() })
const fileList = ref<UploadFileItem[]>([])
const showTip = computed(
  () => props.isShowTip && (props.fileType || props.fileSize)
)

watch(() => props.modelValue, (val: any) => {
  if (val) {
    let temp = 1
    // primeiro converte o valor em array
    const list = Array.isArray(val) ? val : props.modelValue.split(',')
    // e converte o array em array de objetos
    fileList.value = list.map((item: any) => {
      if (typeof item === "string") {
        item = { name: item, url: item }
      }
      item.uid = item.uid || new Date().getTime() + temp++
      return item
    })
  } else {
    fileList.value = []
    return []
  }
},{ deep: true, immediate: true })

// Enviar valida o formato antes e Tamanho
function handleBeforeUpload(file: File): boolean {
  // validação Tipo de arquivo
  if (props.fileType.length > 0) {
    const fileName = file.name.split('.')
    const fileExt = fileName[fileName.length - 1]
    const isTypeOk = props.fileType.indexOf(fileExt) >= 0
    if (!isTypeOk) {
      proxy.$modal.msgError(`Formato inválido. Envie ${props.fileType.join("/")} !`)
      return false
    }
  }
  // validação Nome do arquivo define se pacote contém especial especial caractere
  if (file.name.includes(',')) {
    proxy.$modal.msgError('Nome de arquivo inválido: não pode conter vírgula!')
    return false
  }
  // validação Tamanho do arquivo
  if (props.fileSize) {
    const isLt = file.size / 1024 / 1024 < props.fileSize
    if (!isLt) {
      proxy.$modal.msgError(`O arquivo não pode passar de  ${props.fileSize} MB!`)
      return false
    }
  }
  proxy.$modal.loading("Enviando o arquivo, aguarde...")
  number.value++
  return true
}

// quantidade de arquivos excedida
function handleExceed(): void {
  proxy.$modal.msgError(`Não é possível enviar mais de  ${props.limit} !`)
}

// Enviar Falha
function handleUploadError(err: Error): void {
  proxy.$modal.msgError("Falha ao enviar o arquivo")
  proxy.$modal.closeLoading()
}

// Enviar Sucesso callback
function handleUploadSuccess(res: UploadFileResult, file: any): void {
  if (res.code === 200) {
    uploadList.value.push({ name: res.data.url, url: res.data.url })
    uploadedSuccessfully()
  } else {
    number.value--
    proxy.$modal.closeLoading()
    proxy.$modal.msgError(res.msg)
    proxy.$refs.fileUpload.handleRemove(file)
    uploadedSuccessfully()
  }
}

// Excluir Arquivo
function handleDelete(index: number): void {
  fileList.value.splice(index, 1)
  emit("update:modelValue", listToString(fileList.value))
}

// tratamento do fim do upload
function uploadedSuccessfully(): void {
  if (number.value > 0 && uploadList.value.length === number.value) {
    fileList.value = fileList.value.filter((f: UploadFileItem) => f.url !== undefined).concat(uploadList.value)
    uploadList.value = []
    number.value = 0
    emit("update:modelValue", listToString(fileList.value))
    proxy.$modal.closeLoading()
  }
}

// Obter Nome do arquivo
function getFileName(name: string): string {
  // se for url aquele que obtém mais depois nome se não for direto Voltar
  if (name.lastIndexOf("/") > -1) {
    return name.slice(name.lastIndexOf("/") + 1)
  } else {
    return name
  }
}

// converte o objeto em texto com o separador indicado
function listToString(list: UploadFileItem[], separator?: string): string {
  let strs = ""
  separator = separator || ","
  for (let i in list) {
    if (list[i].url) {
      strs += list[i].url + separator
    }
  }
  return strs != '' ? strs.substr(0, strs.length - 1) : ''
}

// inicializa a ordenação por arraste
onMounted(() => {
  if (props.drag && !props.disabled) {
    nextTick(() => {
      const element = proxy.$refs.uploadFileList?.$el || proxy.$refs.uploadFileList as HTMLElement
      if (element) {
        Sortable.create(element, {
          ghostClass: 'file-upload-darg',
          onEnd: (evt) => {
            const movedItem = fileList.value.splice(evt.oldIndex, 1)[0]
            fileList.value.splice(evt.newIndex, 0, movedItem)
            emit('update:modelValue', listToString(fileList.value))
          }
        })
      }
    })
  }
})
</script>
<style scoped lang="scss">
.file-upload-darg {
  opacity: 0.5;
  background: #c8ebfb;
}
.upload-file-uploader {
  margin-bottom: 5px;
}
.upload-file-list .el-upload-list__item {
  border: 1px solid #e4e7ed;
  line-height: 2;
  margin-bottom: 10px;
  position: relative;
  transition: none !important;
}
.upload-file-list .ele-upload-list__item-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
  color: inherit;
}
.ele-upload-list__item-content-action .el-link {
  margin-right: 10px;
}
</style>
