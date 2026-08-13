<template>
  <el-dialog v-model="open" width="500px" title="Selecione o tipo de geração" @open="onOpen" @close="onClose"
    class="code-type-dialog" :close-on-click-modal="false">
    <el-form ref="codeTypeForm" :model="formData" :rules="rules" label-width="150px">
      <el-form-item label="Tipo de geração" prop="type">
        <el-radio-group v-model="formData.type">
          <el-radio-button v-for="(item, index) in typeOptions" :key="index" :label="item.value">
            {{ item.label }}
          </el-radio-button>
        </el-radio-group>
      </el-form-item>
      <el-form-item v-if="showFileName" label="Nome do arquivo" prop="fileName">
        <el-input v-model="formData.fileName" placeholder="Digite o nome do arquivo" clearable />
      </el-form-item>
    </el-form>

    <template #footer>
      <el-button @click="onClose">Cancelar</el-button>
      <el-button type="primary" @click="handelConfirm">Confirmar</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
const open = defineModel()
const props = defineProps({
  showFileName: Boolean
})
const emit = defineEmits(['confirm'])
const formData = ref({
  fileName: undefined,
  type: 'file'
})
const codeTypeForm = ref()
const rules = {
  fileName: [{
    required: true,
    message: 'Digite o nome do arquivo',
    trigger: 'blur'
  }],
  type: [{
    required: true,
    message: 'O tipo de geração é obrigatório',
    trigger: 'change'
  }]
}
const typeOptions = ref([
  {
    label: 'Página',
    value: 'file'
  },
  {
    label: 'Modal',
    value: 'dialog'
  }
])
function onOpen(): void {
  if (props.showFileName) {
    formData.value.fileName = `${+new Date()}.vue`
  }
}
function onClose(): void {
  open.value = false
}
function handelConfirm(): void {
  codeTypeForm.value?.validate((valid: boolean) => {
    if (!valid) return
    emit('confirm', { ...formData.value })
    onClose()
  })
}
</script>

<style lang="scss" scoped>
.code-type-dialog {
  :deep(.el-dialog) {
    border-radius: 12px;
    background: var(--el-bg-color-overlay);
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);

    .el-dialog__header {
      margin-right: 0;
      padding-bottom: 16px;
      border-bottom: 1px solid var(--el-border-color-extra-light);
    }

    .el-dialog__footer {
      padding-top: 16px;
      border-top: 1px solid var(--el-border-color-extra-light);
    }
  }
}
</style>
