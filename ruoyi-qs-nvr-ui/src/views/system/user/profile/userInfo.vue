<template>
  <el-form ref="userRef" :model="form" :rules="rules" label-width="136px">
    <el-row :gutter="24">
      <el-col :span="12">
        <el-form-item label="Nome de exibição" prop="nickName">
          <el-input v-model="form.nickName" placeholder="Digite o nome de exibição" maxlength="30" clearable />
        </el-form-item>
      </el-col>
      <el-col :span="12">
        <el-form-item label="Telefone" prop="phonenumber">
          <el-input v-model="form.phonenumber" placeholder="Digite o telefone" maxlength="11" clearable />
        </el-form-item>
      </el-col>
      <el-col :span="12">
        <el-form-item label="E-mail" prop="email">
          <el-input v-model="form.email" placeholder="Digite o e-mail" maxlength="50" clearable />
        </el-form-item>
      </el-col>
      <el-col :span="12">
        <el-form-item label="Sexo">
          <el-radio-group v-model="form.sex">
            <el-radio label="0">Masculino</el-radio>
            <el-radio label="1">Feminino</el-radio>
          </el-radio-group>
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
import { getCurrentInstance, reactive, ref, watch } from 'vue'
import { updateUserProfile } from '@/api/system/user'
import { ElMessage } from 'element-plus'
import { Check, Close } from '@element-plus/icons-vue'

const props = defineProps({
  user: {
    type: Object
  }
})

const { proxy } = getCurrentInstance() as any

const form = ref<any>({})
const rules = reactive({
  nickName: [
    { required: true, message: 'O nome de exibição é obrigatório', trigger: 'blur' }
  ],
  email: [
    { required: true, message: 'O e-mail é obrigatório', trigger: 'blur' },
    { type: 'email', message: 'Digite um e-mail válido', trigger: ['blur', 'change'] }
  ],
  phonenumber: [
    { required: true, message: 'O telefone é obrigatório', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: 'Digite um telefone válido', trigger: 'blur' }
  ]
})

/** botão Enviar */
function submit() {
  proxy.$refs.userRef.validate((valid: boolean) => {
    if (valid) {
      updateUserProfile(form.value).then(() => {
        ElMessage.success('Alterado com sucesso')
      })
    }
  })
}
/** botão Fechar */
function close() {
  proxy.$tab.closePage()
}

// Escuta pai componente envia vem user objeto
watch(() => props.user, (val: any) => {
  if (val) {
    form.value = {
      nickName: val.nickName,
      phonenumber: val.phonenumber,
      email: val.email,
      sex: val.sex
    }
  }
}, { immediate: true })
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
