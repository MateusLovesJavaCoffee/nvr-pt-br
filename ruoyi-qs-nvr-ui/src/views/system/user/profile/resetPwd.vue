<template>
  <el-form ref="pwdRef" :model="form" :rules="rules" label-width="136px">
    <el-row :gutter="24">
      <el-col :span="12">
        <el-form-item label="Senha atual" prop="oldPassword">
          <el-input v-model="form.oldPassword" placeholder="Digite a senha atual" type="password" show-password />
        </el-form-item>
      </el-col>
    </el-row>
    <el-row :gutter="24">
      <el-col :span="12">
        <el-form-item label="Nova senha" prop="newPassword">
          <el-input v-model="form.newPassword" placeholder="Digite a nova senha" type="password" show-password />
        </el-form-item>
      </el-col>
    </el-row>
    <el-row :gutter="24">
      <el-col :span="12">
        <el-form-item label="Confirme a senha" prop="confirmPassword">
          <el-input v-model="form.confirmPassword" placeholder="Confirme a nova senha" type="password" show-password />
        </el-form-item>
      </el-col>
    </el-row>
    <el-form-item class="form-actions">
      <el-button type="primary" :icon="Check" @click="submit">Salvar</el-button>
      <el-button :icon="Close" @click="close">Fechar</el-button>
    </el-form-item>
  </el-form>
</template>

<script setup lang="ts">
import { getCurrentInstance, reactive, ref } from 'vue'
import { updateUserPwd } from '@/api/system/user'
import { ElMessage } from 'element-plus'
import { Check, Close } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance() as any

const pwdRef = ref<any>(null)
const form = reactive({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const equalToPassword = (rule: any, value: any, callback: any) => {
  if (form.newPassword !== value) {
    callback(new Error('As senhas não coincidem'))
  } else {
    callback()
  }
}

const rules = reactive({
  oldPassword: [
    { required: true, message: 'A senha atual é obrigatória', trigger: 'blur' }
  ],
  newPassword: [
    { required: true, message: 'A nova senha é obrigatória', trigger: 'blur' },
    { min: 6, max: 20, message: 'Entre 6 e 20 caracteres', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: 'A confirmação de senha é obrigatória', trigger: 'blur' },
    { required: true, validator: equalToPassword, trigger: 'blur' }
  ]
})

/** botão Enviar */
function submit() {
  pwdRef.value?.validate((valid: boolean) => {
    if (valid) {
      updateUserPwd(form.oldPassword, form.newPassword).then(() => {
        ElMessage.success('Alterado com sucesso')
        form.oldPassword = ''
        form.newPassword = ''
        form.confirmPassword = ''
      })
    }
  })
}
/** botão Fechar */
function close() {
  proxy.$tab.closePage()
}
</script>

<style scoped lang="scss">
.form-actions {
  margin-top: 10px;
  margin-bottom: 0;

  :deep(.el-form-item__content) {
    gap: 10px;
  }
}
</style>
