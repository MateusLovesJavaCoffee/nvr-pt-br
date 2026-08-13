
<template>
   <div class="app-container">
      <el-form :model="queryParams" ref="queryRef" v-show="showSearch" :inline="true">
         <el-form-item label="Usuário" prop="userName">
            <el-input
               v-model="queryParams.userName"
               placeholder="Digite o usuário"
               clearable
               style="width: 240px"
               @keyup.enter="handleQuery"
            />
         </el-form-item>
         <el-form-item label="Telefone" prop="phonenumber">
            <el-input
               v-model="queryParams.phonenumber"
               placeholder="Digite o telefone"
               clearable
               style="width: 240px"
               @keyup.enter="handleQuery"
            />
         </el-form-item>
         <el-form-item>
            <el-button type="primary" icon="Search" @click="handleQuery">Buscar</el-button>
            <el-button icon="Refresh" @click="resetQuery">Redefinir</el-button>
         </el-form-item>
      </el-form>

      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button
               type="primary"
               plain
               icon="Plus"
               @click="openSelectUser"
               v-hasPermi="['system:role:add']"
            >Adicionar usuário</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button
               type="danger"
               plain
               icon="CircleClose"
               :disabled="multiple"
               @click="cancelAuthUserAll"
               v-hasPermi="['system:role:remove']"
            >Remover autorização em lote</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button 
               type="warning" 
               plain 
               icon="Close"
               @click="handleClose"
            >Fechar</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <el-table border v-loading="loading" :data="userList" @selection-change="handleSelectionChange">
         <el-table-column type="selection" width="55" align="center" />
         <el-table-column label="Usuário" prop="userName" :show-overflow-tooltip="true" />
         <el-table-column label="Nome de exibição" prop="nickName" :show-overflow-tooltip="true" />
         <el-table-column label="E-mail" prop="email" :show-overflow-tooltip="true" />
         <el-table-column label="Telefone" prop="phonenumber" :show-overflow-tooltip="true" />
         <el-table-column label="Status" align="center" prop="status">
            <template #default="scope">
               <dict-tag :options="sys_normal_disable" :value="scope.row.status" />
            </template>
         </el-table-column>
         <el-table-column label="Criado em" align="center" prop="createTime" width="180">
            <template #default="scope">
               <span>{{ parseTime(scope.row.createTime) }}</span>
            </template>
         </el-table-column>
         <el-table-column label="Ações" align="center" class-name="small-padding fixed-width">
              <template #default="scope">
                <div class="table-actions">
                  <el-tooltip content="Remover autorização">
                    <el-button type="danger" text bg size="small" icon="CircleClose" @click="cancelAuthUser(scope.row)" v-hasPermi="['system:role:remove']"></el-button>
                  </el-tooltip>
                </div>
              </template>
            </el-table-column>
      </el-table>

      <pagination
         v-show="total > 0"
         :total="total"
         v-model:page="queryParams.pageNum"
         v-model:limit="queryParams.pageSize"
         @pagination="getList"
      />
      <select-user ref="selectRef" :roleId="queryParams.roleId" @ok="handleQuery" />
   </div>
</template>

<script setup lang="ts" name="AuthUser">
import selectUser from "./selectUser.vue"
import { allocatedUserList, authUserCancel, authUserCancelAll } from "@/api/system/role"
import type { SysUser, AuthUserQueryParams } from '@/types/api/system/user'

const route = useRoute()
const { proxy } = getCurrentInstance()
const { sys_normal_disable } = proxy.useDict("sys_normal_disable")

const userList = ref<SysUser[]>([])
const loading = ref<boolean>(true)
const showSearch = ref<boolean>(true)
const multiple = ref<boolean>(true)
const total = ref<number>(0)
const userIds = ref<number[]>([])

const queryParams = reactive<AuthUserQueryParams>({
  pageNum: 1,
  pageSize: 10,
  roleId: route.params.roleId,
  userName: undefined,
  phonenumber: undefined,
})

/** Buscar autorização Usuário Lista */
function getList() {
  loading.value = true
  allocatedUserList(queryParams).then(response => {
    userList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

/** Voltar Botão */
function handleClose() {
  const obj = { path: "/system/role" }
  proxy.$tab.closeOpenPage(obj)
}

/** ação do botão Buscar */
function handleQuery() {
  queryParams.pageNum = 1
  getList()
}

/** ação do botão Redefinir */
function resetQuery() {
  proxy.resetForm("queryRef")
  handleQuery()
}

/** dados marcados nas caixas de seleção */
function handleSelectionChange(selection: SysUser[]) {
  userIds.value = selection.map(item => item.userId!)
  multiple.value = !selection.length
}

/** abre autorização Usuário tabela Modal */
function openSelectUser() {
  proxy.$refs["selectRef"].show()
}

/** Remover autorização Botão Ações */
function cancelAuthUser(row: SysUser) {
  proxy.$modal.confirm('Confirma remover o perfil deste usuário"' + row.userName + '"?').then(function () {
    return authUserCancel({ userId: row.userId!, roleId: queryParams.roleId })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Autorização removida")
  }).catch(() => {})
}

/** Remover autorização em lote Botão Ações */
function cancelAuthUserAll() {
  const roleId = queryParams.roleId
  const uIds = userIds.value.join(",")
  proxy.$modal.confirm("Confirma remover a autorização dos usuários selecionados?").then(function () {
    return authUserCancelAll({ roleId: roleId, userIds: uIds })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Autorização removida")
  }).catch(() => {})
}

getList()
</script>

<style lang="scss" scoped>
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
.table-actions .el-button:hover { transform: scale(1.08); }
.table-actions .el-button .el-icon { color: #ffffff !important; }
</style>
