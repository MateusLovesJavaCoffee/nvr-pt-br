<template>
  <div>
    <el-upload
      :action="uploadUrl"
      :before-upload="handleBeforeUpload"
      :on-success="handleUploadSuccess"
      :on-error="handleUploadError"
      name="file"
      :show-file-list="false"
      :headers="headers"
      class="editor-img-uploader"
      v-if="type == 'url'"
    >
      <i ref="uploadRef" class="editor-img-uploader"></i>
    </el-upload>
  </div>
  <div class="editor">
    <quill-editor
      ref="quillEditorRef"
      v-model:content="content"
      contentType="html"
      @textChange="(e: any) => $emit('update:modelValue', content)"
      :options="options"
      :style="styles"
    />
  </div>
</template>

<script setup lang="ts">
import axios from 'axios'
import { QuillEditor } from "@vueup/vue-quill"
import "@vueup/vue-quill/dist/vue-quill.snow.css"
import { getToken } from "@/utils/auth"
import type { UploadFileResult } from '@/types/api/common'

const { proxy } = getCurrentInstance()

const quillEditorRef = ref()
const uploadUrl = ref(import.meta.env.VITE_APP_BASE_API + "/file/upload") // Enviar imagem Servidor Endereço
const headers = ref({
  Authorization: "Bearer " + getToken()
})

const props = defineProps({
  /* Editar player Conteúdo */
  modelValue: {
    type: String,
  },
  /* Altura */
  height: {
    type: Number,
    default: null,
  },
  /* mais pequeno Altura */
  minHeight: {
    type: Number,
    default: null,
  },
  /* somente leitura */
  readOnly: {
    type: Boolean,
    default: false,
  },
  /* Enviar Tamanho do arquivo limite(MB) */
  fileSize: {
    type: Number,
    default: 5,
  },
  /* tipo (base64 formato 、url formato) */
  type: {
    type: String,
    default: "url",
  }
})

const options = ref({
  theme: "snow",
  bounds: document.body,
  debug: "warn",
  modules: {
    // barra de ferramentas configuração
    toolbar: [
      ["bold", "italic", "underline", "strike"],      // adiciona espesso inclinação corpo abaixo divisão linha Excluir linha
      ["blockquote", "code-block"],                   // referencia usa  código bloco
      [{ list: "ordered" }, { list: "bullet" }],      // tem ordem 、 sem ordem Lista
      [{ indent: "-1" }, { indent: "+1" }],           // reduz entra
      [{ size: ["small", false, "large", "huge"] }],  // texto corpo Tamanho
      [{ header: [1, 2, 3, 4, 5, 6, false] }],        // Título
      [{ color: [] }, { background: [] }],            // texto corpo cor 、 texto corpo fundo cenário cor
      [{ align: [] }],                                // para alinha Forma
      ["clean"],                                      // Limpar Texto formato
      ["link", "image", "video"]                      // link conecta 、 imagem 、 Vídeo
    ],
  },
  placeholder: "Digite o conteúdo",
  readOnly: props.readOnly
})

const styles = computed(() => {
  const style: Record<string, string> = {}
  if (props.minHeight) {
    style.minHeight = `${props.minHeight}px`
  }
  if (props.height) {
    style.height = `${props.height}px`
  }
  return style
})

const content = ref("")
watch(() => props.modelValue, (v: string) => {
  if (v !== content.value) {
    content.value = v == undefined ? "<p></p>" : v
  }
}, { immediate: true })

// se Configurações Enviar Endereço então personalizado Upload de imagem Evento
onMounted(() => {
  if (props.type == 'url') {
    let quill = quillEditorRef.value.getQuill()
    let toolbar = quill.getModule("toolbar")
    toolbar.addHandler("image", (value: boolean) => {
      if (value) {
        proxy.$refs.uploadRef.click()
      } else {
        quill.format("image", false)
      }
    })
    quill.root.addEventListener('paste', handlePasteCapture, true)
  }
})

// Enviar valida o formato antes e Tamanho
function handleBeforeUpload(file: File) {
  const type = ["image/jpeg", "image/jpg", "image/png", "image/svg"]
  const isJPG = type.includes(file.type)
  //verifica valida Arquivo formato
  if (!isJPG) {
    proxy.$modal.msgError(`Formato de imagem inválido!`)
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
  return true
}

// Enviar Sucesso Tratar
function handleUploadSuccess(res: UploadFileResult, file: File) {
  // se Enviar Sucesso
  if (res.code == 200) {
    // Obter rico Texto instância
    let quill = toRaw(quillEditorRef.value).getQuill()
    // Obter luz rótulo Localização
    let length = quill.selection.savedRange.index
    // Inserir imagem ，res.url para Servidor Voltar imagem link conecta Endereço
    quill.insertEmbed(length, "image", res.data.url)
    // chama inteiro luz rótulo e mais depois
    quill.setSelection(length + 1)
  } else {
    proxy.$modal.msgError("Falha ao inserir a imagem")
  }
}

// Enviar Falha Tratar
function handleUploadError() {
  proxy.$modal.msgError("Falha ao inserir a imagem")
}

// Copiar cola cola imagem Tratar
function handlePasteCapture(e: ClipboardEvent) {
  const clipboard = e.clipboardData || (window as any).clipboardData
  if (clipboard && clipboard.items) {
    for (let i = 0; i < clipboard.items.length; i++) {
      const item = clipboard.items[i]
      if (item.type.indexOf('image') !== -1) {
        e.preventDefault()
        const file = item.getAsFile()
        insertImage(file)
      }
    }
  }
}

function insertImage(file: File) {
  const formData = new FormData()
  formData.append("file", file)
  axios.post(uploadUrl.value, formData, { headers: { "Content-Type": "multipart/form-data", Authorization: headers.value.Authorization } }).then((res: { data: UploadFileResult }) => {
    handleUploadSuccess(res.data as UploadFileResult, file)
  })
}
</script>

<style>
.editor-img-uploader {
  display: none;
}

/* Editar contêiner do player animação de entrada */
.editor {
  animation: editorFadeIn 0.4s ease-out;
  border-radius: 10px;
  overflow: hidden;
  box-shadow: 0 2px 12px rgba(0,0,0,0.06);
  transition: box-shadow 0.3s ease;
}

.editor:hover {
  box-shadow: 0 4px 20px rgba(0,0,0,0.1);
}

@keyframes editorFadeIn {
  from {
    opacity: 0;
    transform: translateY(8px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* barra de ferramentas Botão hover animação */
.ql-toolbar button {
  transition: all 0.2s ease;
  border-radius: 4px;
}

.ql-toolbar button:hover {
  background: rgba(64, 158, 255, 0.08);
  transform: scale(1.1);
}

.ql-toolbar .ql-picker {
  transition: color 0.2s ease;
}

.ql-toolbar .ql-picker:hover {
  color: var(--el-color-primary);
}

/* Editar player focus envia luz */
.ql-container.ql-snow {
  transition: border-color 0.3s ease, box-shadow 0.3s ease;
  border-color: #e0e0e0;
}

.ql-container.ql-snow:focus-within {
  border-color: var(--el-color-primary);
  box-shadow: 0 0 0 3px rgba(64, 158, 255, 0.08);
}

/* escuro cor modo */
html.dark .editor {
  box-shadow: 0 2px 12px rgba(0,0,0,0.2);
}

html.dark .editor:hover {
  box-shadow: 0 4px 20px rgba(0,0,0,0.35);
}

/* barra de ferramentas */
html.dark .ql-toolbar.ql-snow {
  background: #1e1e1e;
  border-color: #333;
}

html.dark .ql-toolbar button:hover {
  background: rgba(64, 158, 255, 0.15);
}

html.dark .ql-toolbar button:hover .ql-stroke {
  stroke: var(--el-color-primary);
}

html.dark .ql-toolbar button:hover .ql-fill {
  fill: var(--el-color-primary);
}

/* Ícone cor */
html.dark .ql-snow .ql-stroke {
  stroke: #aaa;
}

html.dark .ql-snow .ql-fill {
  fill: #aaa;
}

html.dark .ql-snow .ql-picker {
  color: #ccc;
}

html.dark .ql-snow .ql-picker:hover {
  color: var(--el-color-primary);
}

/* lista suspensa Menu */
html.dark .ql-snow .ql-picker-options {
  background: #2a2a2a;
  border-color: #444;
}

html.dark .ql-snow .ql-picker-item:hover {
  color: var(--el-color-primary);
}

/* Editar player área de conteúdo */
html.dark .ql-container.ql-snow {
  background: #1e1e1e;
  border-color: #333;
  color: #e2e8f0;
}

html.dark .ql-editor {
  color: #e2e8f0;
}

html.dark .ql-editor.ql-blank::before {
  color: #666;
}

html.dark .ql-container.ql-snow:focus-within {
  border-color: var(--el-color-primary);
  box-shadow: 0 0 0 3px rgba(64, 158, 255, 0.12);
}

/* tooltip Modal */
html.dark .ql-snow .ql-tooltip {
  background: #2a2a2a;
  border-color: #444;
  color: #e2e8f0;
  box-shadow: 0 4px 12px rgba(0,0,0,0.4);
}

html.dark .ql-snow .ql-tooltip input[type=text] {
  background: #1e1e1e;
  border-color: #444;
  color: #e2e8f0;
}

/* código bloco estilo */
html.dark .ql-editor pre.ql-syntax {
  background: #2d2d2d;
  color: #e2e8f0;
}

/* referencia usa bloco */
html.dark .ql-editor blockquote {
  border-left-color: #444;
  color: #aaa;
}

/* min linha divisória */
html.dark .ql-editor hr {
  border-color: #444;
}

.editor, .ql-toolbar {
  white-space: pre-wrap !important;
  line-height: normal !important;
}
.quill-img {
  display: none;
}
.ql-snow .ql-tooltip[data-mode="link"]::before {
  content: "Digite o endereço do link:";
}
.ql-snow .ql-tooltip.ql-editing a.ql-action::after {
  border-right: 0px;
  content: "Salvar";
  padding-right: 0px;
}
.ql-snow .ql-tooltip[data-mode="video"]::before {
  content: "Digite o endereço do vídeo:";
}
.ql-snow .ql-picker.ql-size .ql-picker-label::before,
.ql-snow .ql-picker.ql-size .ql-picker-item::before {
  content: "14px";
}
.ql-snow .ql-picker.ql-size .ql-picker-label[data-value="small"]::before,
.ql-snow .ql-picker.ql-size .ql-picker-item[data-value="small"]::before {
  content: "10px";
}
.ql-snow .ql-picker.ql-size .ql-picker-label[data-value="large"]::before,
.ql-snow .ql-picker.ql-size .ql-picker-item[data-value="large"]::before {
  content: "18px";
}
.ql-snow .ql-picker.ql-size .ql-picker-label[data-value="huge"]::before,
.ql-snow .ql-picker.ql-size .ql-picker-item[data-value="huge"]::before {
  content: "32px";
}
.ql-snow .ql-picker.ql-header .ql-picker-label::before,
.ql-snow .ql-picker.ql-header .ql-picker-item::before {
  content: "Texto";
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value="1"]::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value="1"]::before {
  content: "Título 1";
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value="2"]::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value="2"]::before {
  content: "Título 2";
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value="3"]::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value="3"]::before {
  content: "Título 3";
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value="4"]::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value="4"]::before {
  content: "Título 4";
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value="5"]::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value="5"]::before {
  content: "Título 5";
}
.ql-snow .ql-picker.ql-header .ql-picker-label[data-value="6"]::before,
.ql-snow .ql-picker.ql-header .ql-picker-item[data-value="6"]::before {
  content: "Título 6";
}
.ql-snow .ql-picker.ql-font .ql-picker-label::before,
.ql-snow .ql-picker.ql-font .ql-picker-item::before {
  content: "Fonte padrão";
}
.ql-snow .ql-picker.ql-font .ql-picker-label[data-value="serif"]::before,
.ql-snow .ql-picker.ql-font .ql-picker-item[data-value="serif"]::before {
  content: "Fonte serifada";
}
.ql-snow .ql-picker.ql-font .ql-picker-label[data-value="monospace"]::before,
.ql-snow .ql-picker.ql-font .ql-picker-item[data-value="monospace"]::before {
  content: "Fonte monoespaçada";
}
</style>
