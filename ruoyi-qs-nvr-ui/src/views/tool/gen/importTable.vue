<template>
  <!-- Importar tabelas -->
  <el-dialog title="Importar tabelas" v-model="visible" width="800px" top="5vh" append-to-body>
    <el-form :model="queryParams" ref="queryRef" :inline="true">
      <el-form-item label="Nome da tabela" prop="tableName">
        <el-input
          v-model="queryParams.tableName"
          placeholder="Digite o nome da tabela"
          clearable
          style="width: 180px"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="Descrição da tabela" prop="tableComment">
        <el-input
          v-model="queryParams.tableComment"
          placeholder="Digite a descrição da tabela"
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
      <el-table border @row-click="clickRow" ref="table" :data="dbTableList" @selection-change="handleSelectionChange" height="260px">
        <el-table-column type="selection" width="55"></el-table-column>
        <el-table-column prop="tableName" label="Nome da tabela" :show-overflow-tooltip="true"></el-table-column>
        <el-table-column prop="tableComment" label="Descrição da tabela" :show-overflow-tooltip="true"></el-table-column>
        <el-table-column prop="createTime" label="Criado em"></el-table-column>
        <el-table-column prop="updateTime" label="Atualizado em"></el-table-column>
      </el-table>
      <pagination
        v-show="total>0"
        :total="total"
        v-model:page="queryParams.pageNum"
        v-model:limit="queryParams.pageSize"
        @pagination="getList"
      />
    </el-row>
    <template #footer>
      <div class="dialog-footer">
        <el-button type="primary" @click="handleImportTable">Confirmar</el-button>
        <el-button @click="visible = false">Cancelar</el-button>
      </div>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { listDbTable, importTable } from "@/api/tool/gen"
import type { GenQueryParams, GenTable } from '@/types/api/tool/gen'

const total = ref<number>(0)
const visible = ref<boolean>(false)
const tables = ref<string[]>([])
const dbTableList = ref<GenTable[]>([])
const { proxy } = getCurrentInstance()

const queryParams = reactive<GenQueryParams>({
  pageNum: 1,
  pageSize: 10,
  tableName: undefined,
  tableComment: undefined
})

const emit = defineEmits(["ok"])

/** Consultar parâmetros Lista */
function show(): void {
  getList()
  visible.value = true
}

/** clique Selecionar linha */
function clickRow(row: GenTable) {
  proxy.$refs.table.toggleRowSelection(row)
}

/** dados marcados nas caixas de seleção */
function handleSelectionChange(selection: GenTable[]) {
  tables.value = selection.map(item => item.tableName)
}

/** consulta os dados da tabela */
function getList() {
  listDbTable(queryParams).then(res => {
    dbTableList.value = res.rows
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

/** ação do botão Importar */
function handleImportTable() {
  const tableNames = tables.value.join(",")
  if (tableNames == "") {
    proxy.$modal.msgError("Selecione as tabelas a importar")
    return
  }
  importTable({ tables: tableNames, tplWebType: 'element-plus-typescript' }).then(res => {
    proxy.$modal.msgSuccess(res.msg)
    if (res.code === 200) {
      visible.value = false
      emit("ok")
    }
  })
}

defineExpose({
  show,
})
</script>
