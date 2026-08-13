<template>
  <div class="component-upload-image">
    <el-upload
      multiple
      :disabled="disabled"
      :action="uploadImgUrl"
      list-type="picture-card"
      :on-success="handleUploadSuccess"
      :before-upload="handleBeforeUpload"
      :data="data"
      :limit="limit"
      :on-error="handleUploadError"
      :on-exceed="handleExceed"
      ref="imageUpload"
      :before-remove="handleDelete"
      :show-file-list="true"
      :headers="headers"
      :file-list="fileList"
      :on-preview="handlePictureCardPreview"
      :class="{ hide: fileList.length >= limit }"
    >
      <el-icon class="avatar-uploader-icon"><plus /></el-icon>
    </el-upload>
    <!-- mensagem de upload -->
    <div class="el-upload__tip" v-if="showTip && !disabled">
      Envie 
      <template v-if="fileSize">
        com tamanho de até  <b style="color: #f56c6c">{{ fileSize }}MB</b>
      </template>
      <template v-if="fileType">
        no formato  <b style="color: #f56c6c">{{ fileType.join("/") }}</b>
      </template>
       
    </div>

    <el-dialog
      v-model="dialogVisible"
      title="Ao vivo"
      width="800px"
      append-to-body
    >
      <img
        :src="dialogImageUrl"
        style="display: block; max-width: 100%; margin: 0 auto"
      />
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { getToken } from "@/utils/auth"
import Sortable from 'sortablejs'
import type { UploadFileResult } from '@/types/api/common'

interface UploadImageItem {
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
  // imagem Quantidade limite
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
    default: () => ["png", "jpg", "jpeg"]
  },
  // define se exibe a mensagem
  isShowTip: {
    type: Boolean,
    default: true
  },
  // Inativo componente （ apenas Ver imagem ）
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
const uploadList = ref<UploadImageItem[]>([])
const dialogImageUrl = ref("")
const dialogVisible = ref(false)
const baseUrl = import.meta.env.VITE_APP_BASE_API
const uploadImgUrl = ref(baseUrl + props.action)
const headers = ref({ Authorization: "Bearer " + getToken() })
const fileList = ref<UploadImageItem[]>([])
const showTip = computed(
  () => props.isShowTip && (props.fileType || props.fileSize)
)

watch(() => props.modelValue, (val: any) => {
  if (val) {
    // primeiro converte o valor em array
    const list = Array.isArray(val) ? val : (props.modelValue as string).split(",")
    // e converte o array em array de objetos
    fileList.value = list.map((item: any) => {
      if (typeof item === "string") {
        item = { name: item, url: item }
      }
      return item
    })
  } else {
    fileList.value = []
    return []
  }
},{ deep: true, immediate: true })

// Enviar antes loading carrega
function handleBeforeUpload(file: File): boolean {
  let isImg = false
  if (props.fileType.length) {
    let fileExtension = ""
    if (file.name.lastIndexOf(".") > -1) {
      fileExtension = file.name.slice(file.name.lastIndexOf(".") + 1)
    }
    isImg = props.fileType.some((type: string) => {
      if (file.type.indexOf(type) > -1) return true
      if (fileExtension && fileExtension.indexOf(type) > -1) return true
      return false
    })
  } else {
    isImg = file.type.indexOf("image") > -1
  }
  if (!isImg) {
    proxy.$modal.msgError(`Formato inválido. Envie ${props.fileType.join("/")}arquivo de imagem!`)
    return false
  }
  if (file.name.includes(',')) {
    proxy.$modal.msgError('Nome de arquivo inválido: não pode conter vírgula!')
    return false
  }
  if (props.fileSize) {
    const isLt = file.size / 1024 / 1024 < props.fileSize
    if (!isLt) {
      proxy.$modal.msgError(`A foto de perfil não pode passar de  ${props.fileSize} MB!`)
      return false
    }
  }
  proxy.$modal.loading("Enviando a imagem, aguarde...")
  number.value++
  return true
}

// quantidade de arquivos excedida
function handleExceed(): void {
  proxy.$modal.msgError(`Não é possível enviar mais de  ${props.limit} !`)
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
    proxy.$refs.imageUpload.handleRemove(file)
    uploadedSuccessfully()
  }
}

// Excluir imagem
function handleDelete(file: any): boolean {
  const findex = fileList.value.map((f: UploadImageItem) => f.name).indexOf(file.name)
  if (findex > -1 && uploadList.value.length === number.value) {
    fileList.value.splice(findex, 1)
    emit("update:modelValue", listToString(fileList.value))
    return false
  }
  return true
}

// tratamento do fim do upload
function uploadedSuccessfully(): void {
  if (number.value > 0 && uploadList.value.length === number.value) {
    fileList.value = fileList.value.filter((f: UploadImageItem) => f.url !== undefined).concat(uploadList.value)
    uploadList.value = []
    number.value = 0
    emit("update:modelValue", listToString(fileList.value))
    proxy.$modal.closeLoading()
  }
}

// Enviar Falha
function handleUploadError(): void {
  proxy.$modal.msgError("Falha ao enviar a imagem")
  proxy.$modal.closeLoading()
}

// Ao vivo
function handlePictureCardPreview(file: any): void {
  dialogImageUrl.value = file.url || ''
  dialogVisible.value = true
}

// converte o objeto em texto com o separador indicado
function listToString(list: UploadImageItem[], separator?: string): string {
  let strs = ""
  separator = separator || ","
  for (let i in list) {
    if (undefined !== list[i].url && list[i].url.indexOf("blob:") !== 0) {
      strs += list[i].url.replace(baseUrl, "") + separator
    }
  }
  return strs != "" ? strs.substr(0, strs.length - 1) : ""
}

// inicializa a ordenação por arraste
onMounted(() => {
  if (props.drag && !props.disabled) {
    nextTick(() => {
      const element = proxy.$refs.imageUpload?.$el?.querySelector('.el-upload-list') as HTMLElement
      if (element) {
        Sortable.create(element, {
          onEnd: (evt: any) => {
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
// .el-upload--picture-card controle adiciona número parte min
:deep(.hide .el-upload--picture-card) {
    display: none;
}

:deep(.el-upload.el-upload--picture-card.is-disabled) {
  display: none !important;
} 
</style>
