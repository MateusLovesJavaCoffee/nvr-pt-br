<template>
   <!-- autorização Usuário -->
   <el-dialog title="Selecionar usuários" v-model="visible" width="800px" top="5vh" append-to-body>
      <el-form :model="queryParams" ref="queryRef" :inline="true">
         <el-form-item label="Usuário" prop="userName">
            <el-input
               v-model="queryParams.userName"
               placeholder="Digite o usuário"
               clearable
               style="width: 180px"
               @keyup.enter="handleQuery"
            />
         </el-form-item>
         <el-form-item label="Telefone" prop="phonenumber">
            <el-input
               v-model="queryParams.phonenumber"
               placeholder="Digite o telefone"
               clearable
               style="width: 180px"
               @keyup.enter="handleQuery"
            />
         </el-form-item>
         <el-form-item>
            <el-button type="primary" icon="Search" @click="handleQuery">Buscar</el-button>
            <el-button icon="Refresh" @click="resetQuery">Redefinir</el-button>
         </el-form-item>
      </el-form>
      <el-row>
         <el-table border @row-click="clickRow" ref="refTable" :data="userList" @selection-change="handleSelectionChange" height="260px">
            <el-table-column type="selection" width="55"></el-table-column>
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
         </el-table>
         <pagination
            v-show="total > 0"
            :total="total"
            v-model:page="queryParams.pageNum"
            v-model:limit="queryParams.pageSize"
            @pagination="getList"
         />
      </el-row>
      <template #footer>
         <div class="dialog-footer">
            <el-button type="primary" @click="handleSelectUser">Confirmar</el-button>
            <el-button @click="visible = false">Cancelar</el-button>
         </div>
      </template>
   </el-dialog>
</template>

<script setup lang="ts" name="SelectUser">
import { authUserSelectAll, unallocatedUserList } from "@/api/system/role"
import type { SysUser, UserQueryParams } from '@/types/api/system/user'

const props = defineProps({
  roleId: {
    type: [Number, String]
  }
})

const { proxy } = getCurrentInstance()
const { sys_normal_disable } = proxy.useDict("sys_normal_disable")

const userList = ref<SysUser[]>([])
const visible = ref<boolean>(false)
const total = ref<number>(0)
const userIds = ref<number[]>([])

const queryParams = reactive<UserQueryParams>({
  pageNum: 1,
  pageSize: 10,
  roleId: undefined,
  userName: undefined,
  phonenumber: undefined
})

// Exibir flutuante campo
function show() {
  queryParams.roleId = props.roleId
  getList()
  visible.value = true
}

/**Selecionar linha */
function clickRow(row: SysUser) {
  proxy.$refs["refTable"].toggleRowSelection(row)
}

// dados marcados nas caixas de seleção
function handleSelectionChange(selection: SysUser[]) {
  userIds.value = selection.map(item => item.userId!)
}

// consulta os dados da tabela
function getList() {
  unallocatedUserList(queryParams).then(res => {
    userList.value = res.rows
    total.value = res.total
  })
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

const emit = defineEmits(["ok"])
/** Selecionar autorização Usuário Ações */
function handleSelectUser() {
  const roleId = queryParams.roleId
  const uIds = userIds.value.join(",")
  if (uIds == "") {
    proxy.$modal.msgError("Selecione os usuários a atribuir")
    return
  }
  authUserSelectAll({ roleId: roleId!, userIds: uIds }).then(res => {
    proxy.$modal.msgSuccess(res.msg)
    visible.value = false
    emit("ok")
  })
}

defineExpose({
  show,
})
</script>
