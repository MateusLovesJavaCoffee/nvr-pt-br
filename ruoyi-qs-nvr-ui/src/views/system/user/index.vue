<template>
  <div class="app-container">
    <el-row :gutter="20">
      <splitpanes :horizontal="appStore.device === 'mobile'" class="default-theme">
        <!--Departamento dados-->
        <pane size="16">
          <el-col>
            <div class="dept-tree-container">
              <!-- área de busca -->
              <div class="search-area">
                <el-input
                  v-model="deptName"
                  placeholder="Digite o nome do departamento"
                  clearable
                  class="search-input"
                  :prefix-icon="Search"
                >
                  <template #prepend>
                    <el-button @click="getDeptTree" class="refresh-btn" :icon="Refresh" title="Atualizar" />
                  </template>
                </el-input>
              </div>

              <!-- componente de árvore -->
              <el-tree
                :data="deptOptions"
                :props="{ label: 'label', children: 'children' }"
                :expand-on-click-node="false"
                :filter-node-method="filterNode"
                ref="deptTreeRef"
                node-key="id"
                highlight-current
                default-expand-all
                @node-click="handleNodeClick"
                class="custom-tree"
              >
                <template #default="{ node, data }">
                  <div class="custom-tree-node" :class="{ 'is-active': currentDeptId === data.id }">
                    <div class="node-icon-wrap">
                      <el-icon class="node-icon folder-icon">
                        <FolderOpened />
                      </el-icon>
                    </div>
                    <div class="node-label">{{ node.label }}</div>
                  </div>
                </template>
              </el-tree>
            </div>
          </el-col>
        </pane>
        <!--Usuário dados-->
        <pane size="84">
          <el-col>
            <div class="search-box">
              <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="108px" class="query-form">
                <el-form-item label="Usuário" prop="userName">
                  <el-input v-model="queryParams.userName" placeholder="Digite o usuário" clearable @keyup.enter="handleQuery" />
                </el-form-item>
                <el-form-item label="Telefone" prop="phonenumber">
                  <el-input v-model="queryParams.phonenumber" placeholder="Digite o telefone" clearable @keyup.enter="handleQuery" />
                </el-form-item>
                <el-form-item label="Status" prop="status">
                  <el-select v-model="queryParams.status" placeholder="Situação" clearable style="width: 240px">
                    <el-option v-for="dict in sys_normal_disable" :key="dict.value" :label="dict.label" :value="dict.value" />
                  </el-select>
                </el-form-item>
                <el-form-item label="Criado em">
                  <el-date-picker v-model="dateRange" value-format="YYYY-MM-DD" type="daterange" range-separator="-" start-placeholder="Data inicial" end-placeholder="Data final"></el-date-picker>
                </el-form-item>
                <el-form-item class="form-actions">
                  <div class="button-group">
                    <el-button type="primary" icon="Search" @click="handleQuery" class="search-btn">Buscar</el-button>
                    <el-button icon="Refresh" @click="resetQuery" class="reset-btn">Redefinir</el-button>
                  </div>
                </el-form-item>
              </el-form>

              <el-row :gutter="10" class="mb8 toolbar-row action-buttons">
                <el-col :span="1.5">
                  <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['system:user:add']">Novo</el-button>
                </el-col>
                <el-col :span="1.5">
                  <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['system:user:edit']">Editar</el-button>
                </el-col>
                <el-col :span="1.5">
                  <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['system:user:remove']" class="action-btn delete-btn">Excluir</el-button>
                </el-col>
                <el-col :span="1.5">
                  <el-button type="info" plain icon="Upload" @click="handleImport" v-hasPermi="['system:user:import']">Importar</el-button>
                </el-col>
                <el-col :span="1.5">
                  <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['system:user:export']">Exportar</el-button>
                </el-col>
                <right-toolbar v-model:showSearch="showSearch" @queryTable="getList" :columns="columns"></right-toolbar>
              </el-row>
            </div>

            <div class="table-wrapper">
              <el-table v-loading="loading" :data="userList" @selection-change="handleSelectionChange" class="custom-table" highlight-current-row>
              <el-table-column type="selection" width="55" align="center" fixed />
              <el-table-column label="Código" align="center" prop="userId" width="70" v-if="columns.userId.visible">
                <template #default="scope">
                  <span class="id-badge">{{ scope.row.userId }}</span>
                </template>
              </el-table-column>
              <el-table-column label="Usuário" align="center" key="userName" prop="userName" v-if="columns.userName.visible" :show-overflow-tooltip="true" />
              <el-table-column label="Nome de exibição" align="center" key="nickName" prop="nickName" v-if="columns.nickName.visible" :show-overflow-tooltip="true" />
              <el-table-column label="Departamento" align="center" key="deptName" prop="dept.deptName" v-if="columns.deptName.visible" :show-overflow-tooltip="true" />
              <el-table-column label="Telefone" align="center" key="phonenumber" prop="phonenumber" v-if="columns.phonenumber.visible" width="120" show-overflow-tooltip />
              <el-table-column label="Status" align="center" key="status" v-if="columns.status.visible">
                <template #default="scope">
                  <el-switch
                    v-model="scope.row.status"
                    active-value="0"
                    inactive-value="1"
                    @change="handleStatusChange(scope.row)"
                  ></el-switch>
                </template>
              </el-table-column>
              <el-table-column label="Criado em" align="center" prop="createTime" v-if="columns.createTime.visible" width="160">
                <template #default="scope">
                  <span>{{ parseTime(scope.row.createTime) }}</span>
                </template>
              </el-table-column>
              <el-table-column label="Ações" align="center" width="200" class-name="small-padding fixed-width">
                <template #default="scope">
                  <div class="table-actions">
                     <el-tooltip content="Editar" v-if="scope.row.userId !== 1">
                        <el-button type="primary" text bg size="small" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['system:user:edit']"></el-button>
                     </el-tooltip>
                     <el-tooltip content="Excluir" v-if="scope.row.userId !== 1">
                        <el-button type="danger" text bg size="small" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['system:user:remove']"></el-button>
                     </el-tooltip>
                     <el-tooltip content="Redefinir senha" v-if="scope.row.userId !== 1">
                        <el-button type="warning" text bg size="small" icon="Key" @click="handleResetPwd(scope.row)" v-hasPermi="['system:user:resetPwd']"></el-button>
                     </el-tooltip>
                     <el-tooltip content="Atribuir perfis" v-if="scope.row.userId !== 1">
                        <el-button type="success" text bg size="small" icon="CircleCheck" @click="handleAuthRole(scope.row)" v-hasPermi="['system:user:edit']"></el-button>
                     </el-tooltip>
                  </div>
                </template>
              </el-table-column>
            </el-table>
            <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />
          
           </div>
          </el-col>
        </pane>
      </splitpanes>
    </el-row>

    <!-- Adicionar ou Editar usuário diálogo de configuração -->
    <el-dialog :title="title" v-model="open" width="600px" append-to-body>
      <el-form :model="form" :rules="rules" ref="userRef" label-width="120px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="Nome de exibição" prop="nickName">
              <el-input v-model="form.nickName" placeholder="Digite o nome de exibição" maxlength="30" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="Departamento" prop="deptId">
              <el-tree-select v-model="form.deptId" :data="enabledDeptOptions" :props="{ value: 'id', label: 'label', children: 'children' }" value-key="id" placeholder="Selecione o departamento" clearable check-strictly />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="Telefone" prop="phonenumber">
              <el-input v-model="form.phonenumber" placeholder="Digite o telefone" maxlength="11" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="E-mail" prop="email">
              <el-input v-model="form.email" placeholder="Digite o e-mail" maxlength="50" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item v-if="form.userId == undefined" label="Usuário" prop="userName">
              <el-input v-model="form.userName" placeholder="Digite o usuário" maxlength="30" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item v-if="form.userId == undefined" label="Senha" prop="password">
              <el-input v-model="form.password" placeholder="Digite a senha" type="password" maxlength="20" show-password />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="Sexo">
              <el-select v-model="form.sex" placeholder="Selecione">
                <el-option v-for="dict in sys_user_sex" :key="dict.value" :label="dict.label" :value="dict.value"></el-option>
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="Status">
              <el-radio-group v-model="form.status">
                <el-radio v-for="dict in sys_normal_disable" :key="dict.value" :value="dict.value">{{ dict.label }}</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="Cargo">
              <el-select v-model="form.postIds" multiple placeholder="Selecione">
                <el-option v-for="item in postOptions" :key="item.postId" :label="item.postName" :value="item.postId" :disabled="item.status == 1"></el-option>
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="Perfil">
              <el-select v-model="form.roleIds" multiple placeholder="Selecione">
                <el-option v-for="item in roleOptions" :key="item.roleId" :label="item.roleName" :value="item.roleId" :disabled="item.status == 1"></el-option>
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="24">
            <el-form-item label="Observação">
              <el-input v-model="form.remark" type="textarea" placeholder="Digite o conteúdo"></el-input>
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">Confirmar</el-button>
          <el-button @click="cancel">Cancelar</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- Importar usuários diálogo -->
    <el-dialog :title="upload.title" v-model="upload.open" width="400px" append-to-body>
      <el-upload ref="uploadRef" :limit="1" accept=".xlsx, .xls" :headers="upload.headers" :action="upload.url + '?updateSupport=' + upload.updateSupport" :disabled="upload.isUploading" :on-progress="handleFileUploadProgress" :on-success="handleFileSuccess" :on-change="handleFileChange" :on-remove="handleFileRemove" :auto-upload="false" drag>
        <el-icon class="el-icon--upload"><upload-filled /></el-icon>
        <div class="el-upload__text">Arraste o arquivo até aqui ou <em>Clique para enviar</em></div>
        <template #tip>
          <div class="el-upload__tip text-center">
            <div class="el-upload__tip">
              <el-checkbox v-model="upload.updateSupport" />Atualizar os usuários já existentes
            </div>
            <span>Importe apenas arquivos xls、xlsx.</span>
            <el-link type="primary" underline="never" style="font-size: 12px; vertical-align: baseline" @click="importTemplate">Baixar modelo</el-link>
          </div>
        </template>
      </el-upload>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitFileForm">Confirmar</el-button>
          <el-button @click="upload.open = false">Cancelar</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="User">
import { getToken } from "@/utils/auth"
import useAppStore from '@/store/modules/app'
import { changeUserStatus, listUser, resetUserPwd, delUser, getUser, updateUser, addUser, deptTreeSelect } from "@/api/system/user"
import { Splitpanes, Pane } from "splitpanes"
import "splitpanes/dist/splitpanes.css"
import { Search, Refresh, FolderOpened } from "@element-plus/icons-vue"
import type { SysUser, UserQueryParams, UserFormDataResult } from '@/types/api/system/user'
import type { SysRole } from '@/types/api/system/role'
import type { SysPost } from '@/types/api/system/post'
import type { TreeSelect, TableShowColumns, AjaxResult } from '@/types/api/common'

const router = useRouter()
const appStore = useAppStore()
const { proxy } = getCurrentInstance()
const { sys_normal_disable, sys_user_sex } = proxy.useDict("sys_normal_disable", "sys_user_sex")

const userList = ref<SysUser[]>([])
const open = ref<boolean>(false)
const loading = ref<boolean>(true)
const showSearch = ref<boolean>(true)
const ids = ref<number[]>([])
const single = ref<boolean>(true)
const multiple = ref<boolean>(true)
const total = ref<number>(0)
const title = ref<string>("")
const dateRange = ref<string[]>([])
const deptName = ref<string>("")
const currentDeptId = ref<number | null>(null)
const deptOptions = ref<TreeSelect[] | undefined>(undefined)
const enabledDeptOptions = ref<TreeSelect[] | undefined>(undefined)
const initPassword = ref<string | undefined>(undefined)
const postOptions = ref<SysPost[]>([])
const roleOptions = ref<SysRole[]>([])
/*** Importar usuários Parâmetro */
const upload = reactive({
  // define se exibe camada flutuante （ Importar usuários ）
  open: false,
  // camada flutuante Título （ Importar usuários ）
  title: "",
  // define se Inativo Enviar
  isUploading: false,
  // Atualizar os usuários já existentes
  updateSupport: 0,
  // Configurações Enviar requisição cabeçalho
  headers: { Authorization: "Bearer " + getToken() },
  // Enviar Endereço
  url: import.meta.env.VITE_APP_BASE_API + "/system/user/importData"
})
// coluna exibe oculta Informações
const columns = ref<Record<string, TableShowColumns>>({
  userId: { label: 'Nº do usuário', visible: true },
  userName: { label: 'Usuário', visible: true },
  nickName: { label: 'Nome de exibição', visible: true },
  deptName: { label: 'Departamento', visible: true },
  phonenumber: { label: 'Telefone', visible: true },
  status: { label: 'Status', visible: true },
  createTime: { label: 'Criado em', visible: true }
})

const data = reactive({
  form: {} as SysUser,
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    userName: undefined,
    phonenumber: undefined,
    status: undefined,
    deptId: undefined
  } as UserQueryParams,
  rules: {
    userName: [{ required: true, message: "O usuário é obrigatório", trigger: "blur" }, { min: 2, max: 20, message: "O usuário deve ter entre  2 e 20 caracteres", trigger: "blur" }],
    nickName: [{ required: true, message: "O nome de exibição é obrigatório", trigger: "blur" }],
    password: [{ required: true, message: "A senha é obrigatória", trigger: "blur" }, { min: 5, max: 20, message: "A senha deve ter entre  5 e 20 caracteres", trigger: "blur" }, { pattern: /^[^<>"'|\\]+$/, message: "não pode conter caracteres inválidos: < > \" ' \\\ |", trigger: "blur" }],
    email: [{ type: "email", message: "Digite um e-mail válido", trigger: ["blur", "change"] }],
    phonenumber: [{ pattern: /^1[3|4|5|6|7|8|9][0-9]\d{8}$/, message: "Digite um telefone válido", trigger: "blur" }]
  }
})

const { queryParams, form, rules } = toRefs(data)

/** geral passou item item passou filtra Nó  */
const filterNode = (value: string, data: any): boolean => {
  if (!value) return true
  return data.label.indexOf(value) !== -1
}

/** conforme Nome filtra Departamento árvore */
watch(deptName, (val: string) => {
  proxy.$refs["deptTreeRef"].filter(val)
})

/** consulta a lista de usuários */
function getList() {
  loading.value = true
  listUser(proxy.addDateRange(queryParams.value, dateRange.value)).then(res => {
    loading.value = false
    userList.value = res.rows
    total.value = res.total
  })
}

/** consulta a árvore suspensa de departamentos */
function getDeptTree() {
  deptTreeSelect().then(response => {
    deptOptions.value = response.data
    enabledDeptOptions.value = filterDisabledDept(JSON.parse(JSON.stringify(response.data)))
  })
}

/** passou filtra Inativo Departamento */
function filterDisabledDept(deptList: TreeSelect[]) {
  return deptList.filter(dept => {
    if (dept.disabled) {
      return false
    }
    if (dept.children && dept.children.length) {
      dept.children = filterDisabledDept(dept.children)
    }
    return true
  })
}

/** evento de clique no nó */
function handleNodeClick(data: any) {
  currentDeptId.value = data.id
  queryParams.value.deptId = data.id
  handleQuery()
}

/** ação do botão Buscar */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** ação do botão Redefinir */
function resetQuery() {
  dateRange.value = []
  proxy.resetForm("queryRef")
  queryParams.value.deptId = undefined
  currentDeptId.value = null
  proxy.$refs.deptTreeRef.setCurrentKey(null)
  handleQuery()
}

/** ação do botão Excluir */
function handleDelete(row?: SysUser) {
  const userIds = row?.userId || ids.value
  proxy.$modal.confirm('Confirma a exclusão do usuário nº "' + userIds + '"?').then(function () {
    return delUser(userIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
  }).catch(() => {})
}

/** ação do botão Exportar */
function handleExport() {
  proxy.download("system/user/export", {
    ...queryParams.value,
  },`user_${new Date().getTime()}.xlsx`)
}

/** Situação Editar  */
function handleStatusChange(row: SysUser) {
  const text = row.status === "0" ? "Ativar" : "Desativar"
  proxy.$modal.confirm('Confirma ' + text + ' o usuário "' + row.userName + '"?').then(function () {
    return changeUserStatus(row.userId!, row.status!)
  }).then(() => {
    proxy.$modal.msgSuccess(text + "Sucesso")
  }).catch(function () {
    row.status = row.status === "0" ? "1" : "0"
  })
}

/** Mais Ações */
function handleCommand(command: string, row: SysUser) {
  switch (command) {
    case "handleResetPwd":
      handleResetPwd(row)
      break
    case "handleAuthRole":
      handleAuthRole(row)
      break
    default:
      break
  }
}

/** navega para Perfil min configura */
function handleAuthRole(row: SysUser) {
  const userId = row.userId
  router.push("/system/user-auth/role/" + userId)
}

/** Redefinir senha Botão Ações */
function handleResetPwd(row: SysUser) {
  proxy.$prompt('Digite"' + row.userName + '": nova senha', "Aviso", {
    confirmButtonText: "Confirmar",
    cancelButtonText: "Cancelar",
    closeOnClickModal: false,
    inputPattern: /^.{5,20}$/,
    inputErrorMessage: "A senha deve ter entre  5 e 20 caracteres",
    inputValidator: (value: string) => {
      if (/<|>|"|'|\||\\/.test(value)) {
        return "não pode conter caracteres inválidos: < > \" ' \\\ |"
      }
      return true
    },
  }).then(({ value }: { value: string }) => { 
    resetUserPwd(row.userId!, value).then(() => {
      proxy.$modal.msgSuccess("Alterado com sucesso. Nova senha: " + value)
    })
  }).catch(() => {})
}

/** quantidade selecionada  */
function handleSelectionChange(selection: SysUser[]) {
  ids.value = selection.map(item => item.userId!)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

/** ação do botão Importar */
function handleImport() {
  upload.title = "Importar usuários"
  upload.open = true
  upload.selectedFile = null
}

/** Baixar modelo Ações */
function importTemplate() {
  proxy.download("system/user/importTemplate", {
  }, `user_template_${new Date().getTime()}.xlsx`)
}

/**Upload de arquivo Tratar */
const handleFileUploadProgress = (event: any, file: any, fileList: any[]) => {
  upload.isUploading = true
}

/** Arquivo Selecionar Tratar */
const handleFileChange = (file: any, fileList: any[]) => {
  upload.selectedFile = file
}

/** Arquivo Excluir Tratar */
const handleFileRemove = (file: any, fileList: any[]) => {
  upload.selectedFile = null
}

/** Upload de arquivo Sucesso Tratar */
const handleFileSuccess = (response: AjaxResult, file: any, fileList: any[]) => {
  upload.open = false
  upload.isUploading = false
  proxy.$refs["uploadRef"].handleRemove(file)
  proxy.$alert("<div style='overflow: auto;overflow-x: hidden;max-height: 70vh;padding: 10px 20px 0;'>" + response.msg + "</div>", "Resultado da importação", { dangerouslyUseHTMLString: true })
  getList()
}

/** Enviar Enviar Arquivo */
function submitFileForm() {
  const file = upload.selectedFile
  if (!file || file.length === 0 || !file.name.toLowerCase().endsWith('.xls') && !file.name.toLowerCase().endsWith('.xlsx')) {
    proxy.$modal.msgError("Selecione um arquivo com extensão  “xls” ou “xlsx”.")
    return
  }
  proxy.$refs["uploadRef"].submit()
}

/** Redefinir Ações formulário */
function reset() {
  form.value = {
    userId: undefined,
    deptId: undefined,
    userName: undefined,
    nickName: undefined,
    password: undefined,
    phonenumber: undefined,
    email: undefined,
    sex: undefined,
    status: "0",
    remark: undefined,
    postIds: [],
    roleIds: []
  }
  proxy.resetForm("userRef")
}

/** botão Cancelar */
function cancel() {
  open.value = false
  reset()
}

/** ação do botão Novo */
function handleAdd() {
  reset()
  getUser().then(response => {
    postOptions.value = response.posts
    roleOptions.value = response.roles
    open.value = true
    title.value = "Adicionar usuário"
    form.value.password = initPassword.value
  })
}

/** ação do botão Editar */
function handleUpdate(row?: SysUser) {
  reset()
  const userId = row?.userId || ids.value[0]
  getUser(userId).then(response => {
    form.value = response.data!
    postOptions.value = response.posts
    roleOptions.value = response.roles
    form.value.postIds = response.postIds
    form.value.roleIds = response.roleIds
    open.value = true
    title.value = "Editar usuário"
    form.value.password = ""
  })
}

/** botão Enviar */
function submitForm() {
  proxy.$refs["userRef"].validate((valid: boolean) => {
    if (valid) {
      if (form.value.userId != undefined) {
        updateUser(form.value).then(() => {
          proxy.$modal.msgSuccess("Alterado com sucesso")
          open.value = false
          getList()
        })
      } else {
        addUser(form.value).then(() => {
          proxy.$modal.msgSuccess("Cadastrado com sucesso")
          open.value = false
          getList()
        })
      }
    }
  })
}

onMounted(() => {
  getDeptTree()
  getList()
  proxy.getConfigKey("sys.user.initPassword").then((response: AjaxResult) => {
    initPassword.value = response.msg
  })
})
</script>

<style lang="scss" scoped>
.app-container {
  padding: 16px;
  animation: fadeIn 0.4s ease-out;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.search-box {
  margin-bottom: 16px;
}

/* ========== formulário de busca ========== */
.query-form {
  padding: 10px 15px;
  background: var(--el-bg-color-overlay);
  border-radius: 10px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px 0 rgba(0, 0, 0, 0.04);
  margin-bottom: 0 !important;
  animation: fadeInUp 0.4s ease-out 0.15s both;
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 10px;

  :deep(.el-form-item) {
    margin-bottom: 0;
    margin-right: 0;
  }

  :deep(.el-input__wrapper),
  :deep(.el-select .el-input__wrapper) {
    box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
    transition: all 0.3s;

    &:hover,
    &:focus-within {
      box-shadow: 0 0 0 1px var(--el-color-primary-light-5) inset;
    }

    &:focus-within {
      box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
    }
  }
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.search-btn {
  transition: all 0.3s;

  &:hover {
    transform: translateY(-1px);
    box-shadow: 0 4px 12px var(--el-color-primary-light-7);
  }

  &:active {
    transform: translateY(0);
  }
}

.reset-btn {
  transition: all 0.3s;

  &:hover {
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.06);
  }

  &:active {
    transform: translateY(0);
  }
}

/* ========== barra de ferramentas ========== */
.toolbar-row {
  padding: 4px 0;
  animation: fadeInUp 0.4s ease-out 0.2s both;
}

.action-buttons {
  display: flex;
  gap: 12px;
  margin-top: 12px;
  align-items: center;
}

.action-btn {
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);

  &:not(:disabled):hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(0, 0, 0, 0.1);
  }

  &:not(:disabled):active {
    transform: translateY(0);
  }

  &:disabled {
    opacity: 0.5;
    cursor: not-allowed;
  }
}

.delete-btn:not(:disabled):hover {
  box-shadow: 0 6px 16px var(--el-color-danger-light-7);
}

/* área dos botões */
.form-actions {
  margin-left: auto !important;
  margin-right: 0 !important;
  padding-left: 16px;
  border-left: 1px solid var(--el-border-color-lighter);
  margin-left: 12px !important;

  .button-group {
    display: flex;
    gap: 12px;
  }
}

/* otimização do contêiner da tabela */
.table-wrapper {
  background: var(--el-bg-color-overlay);
  border-radius: 10px;
  border: 1px solid var(--el-border-color-lighter);
  box-shadow: 0 2px 8px 0 rgba(0, 0, 0, 0.04);
  overflow: hidden;
  animation: fadeInUp 0.4s ease-out 0.25s both;
  transition: box-shadow 0.3s;
}

.table-wrapper:hover {
  box-shadow: 0 4px 16px 0 rgba(0, 0, 0, 0.06);
}

.custom-table {
  --el-table-header-bg-color: var(--el-fill-color-light);

  :deep(.el-table__header-wrapper) {
    th {
      background-color: var(--el-fill-color-light) !important;
      color: var(--el-text-color-primary);
      font-weight: 600;
      font-size: 13px;
      letter-spacing: 0.3px;
      transition: background-color 0.3s;
    }
  }

  :deep(.el-table__body-wrapper) {
    .el-table__row {
      transition: all 0.25s ease;
      animation: rowFadeIn 0.4s ease-out both;

      &:hover {
        background-color: var(--el-color-primary-light-9) !important;
        transform: scale(1.002);
      }

      &.current-row {
        background-color: var(--el-color-primary-light-9) !important;
      }
    }
  }

  :deep(.el-table__empty-block) {
    padding: 40px 0;
  }
}

@keyframes rowFadeIn {
  from {
    opacity: 0;
    transform: translateX(-10px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

/* badge de código */
.id-badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 28px;
  height: 22px;
  padding: 0 8px;
  background: var(--el-color-primary-light-9);
  color: var(--el-color-primary);
  border-radius: 11px;
  font-size: 12px;
  font-weight: 600;
  transition: all 0.3s;

  .el-table__row:hover & {
    background: var(--el-color-primary-light-8);
    transform: scale(1.05);
  }
}

/* otimização da paginação */
:deep(.el-pagination) {
  padding: 12px 0;
  animation: fadeInUp 0.4s ease-out 0.3s both;
}

:deep(.el-pagination__total) {
  color: var(--el-text-color-secondary);
}

:deep(.el-pagination__sizes) .el-input__wrapper {
  box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
}

:deep(.el-pager li) {
  transition: all 0.3s;
}

:deep(.el-pager li:hover:not(.is-active)) {
  color: var(--el-color-primary);
  transform: translateY(-1px);
}

:deep(.el-pager li.is-active) {
  box-shadow: 0 2px 8px var(--el-color-primary-light-5);
}

.table-actions {
  display: flex;
  align-items: center;
  gap: 6px;
  justify-content: center;
}

.table-actions .el-button {
  padding: 7px 10px;
  height: auto;
  font-size: 14px;
  transition: all 0.2s ease;
}

.table-actions .el-button:hover {
  transform: scale(1.08);
}

.table-actions .el-button .el-icon {
  color: #ffffff !important;
}

.table-actions .el-button--primary,
.table-actions .el-button--primary[text],
.table-actions .el-button--primary[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-primary) !important;
  border-color: var(--el-color-primary) !important;
}

.table-actions .el-button--danger,
.table-actions .el-button--danger[text],
.table-actions .el-button--danger[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-danger) !important;
  border-color: var(--el-color-danger) !important;
}

.table-actions .el-button--success,
.table-actions .el-button--success[text],
.table-actions .el-button--success[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-success) !important;
  border-color: var(--el-color-success) !important;
}

.table-actions .el-button--warning,
.table-actions .el-button--warning[text],
.table-actions .el-button--warning[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-warning) !important;
  border-color: var(--el-color-warning) !important;
}

/* ========== Departamento árvore estilo ========== */
.dept-tree-container {
  height: 100%;
  display: flex;
  flex-direction: column;
  animation: fadeIn 0.35s ease-out;
  padding: 4px;
}

/* área de busca */
.search-area {
  padding: 0 0 12px 0;
  flex-shrink: 0;

  .search-input {
    :deep(.el-input__wrapper) {
      border-radius: 8px 0 0 8px;
      box-shadow: 0 0 0 1px var(--el-border-color-light) inset;
      transition: all 0.3s;

      &:focus-within {
        box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
      }
    }

    :deep(.el-input-group__prepend) {
      padding: 0;
      background: transparent;
      border-radius: 8px 0 0 8px;
      overflow: hidden;

      .refresh-btn {
        border: none;
        border-radius: 0;
        margin: 0;
        height: 100%;
        padding: 0 12px;
        background: var(--el-fill-color-light);
        color: var(--el-text-color-regular);
        transition: all 0.3s;

        &:hover {
          background: var(--el-color-primary-light-9);
          color: var(--el-color-primary);
        }
      }
    }
  }
}

/* componente de árvore */
.custom-tree {
  flex: 1;
  overflow: auto;
  padding: 4px;

  :deep(.el-tree-node__content) {
    height: 36px;
    border-radius: 8px;
    margin: 2px 0;
    padding-right: 8px !important;
    transition: all 0.25s ease;

    &:hover {
      background-color: var(--el-color-primary-light-9) !important;
    }
  }

  :deep(.el-tree-node.is-current > .el-tree-node__content) {
    background: linear-gradient(90deg, var(--el-color-primary-light-9) 0%, var(--el-color-primary-light-8) 100%) !important;
    box-shadow: 0 0 0 1px var(--el-color-primary-light-7) inset;
  }

  :deep(.el-tree-node__expand-icon) {
    color: var(--el-text-color-secondary);
    transition: all 0.3s;

    &:hover {
      color: var(--el-color-primary);
    }
  }

  :deep(.el-tree-node__loading-icon) {
    color: var(--el-color-primary);
  }
}

/* nó de árvore personalizado */
.custom-tree-node {
  display: flex;
  align-items: center;
  gap: 6px;
  width: 100%;
  font-size: 14px;
  color: var(--el-text-color-primary);
  transition: all 0.25s;

  &.is-active {
    .node-label {
      color: var(--el-color-primary);
      font-weight: 600;
    }

    .folder-icon {
      color: var(--el-color-primary);
    }
  }
}

.node-icon-wrap {
  display: flex;
  align-items: center;
  flex-shrink: 0;
}

.node-icon {
  font-size: 18px;
  transition: all 0.3s;
  flex-shrink: 0;

  &.folder-icon {
    color: var(--el-color-warning);
  }
}

.node-label {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  transition: color 0.25s;
}

/* estilização da barra de rolagem */
.custom-tree::-webkit-scrollbar {
  width: 5px;
}

.custom-tree::-webkit-scrollbar-thumb {
  background: var(--el-border-color);
  border-radius: 3px;
}

.custom-tree::-webkit-scrollbar-thumb:hover {
  background: var(--el-color-primary-light-5);
}

.custom-tree::-webkit-scrollbar-track {
  background: transparent;
}

/* ajuste para o modo escuro */
html.dark {
  .dept-tree-container {
    .search-input {
      :deep(.el-input-group__prepend .refresh-btn) {
        background: var(--el-bg-color-overlay);
      }
    }

    .custom-tree {
      :deep(.el-tree-node.is-current > .el-tree-node__content) {
        background: rgba(64, 158, 255, 0.1) !important;
        box-shadow: 0 0 0 1px rgba(64, 158, 255, 0.2) inset;
      }

      :deep(.el-tree-node__content:hover) {
        background-color: rgba(64, 158, 255, 0.08) !important;
      }
    }
  }
}
</style>
