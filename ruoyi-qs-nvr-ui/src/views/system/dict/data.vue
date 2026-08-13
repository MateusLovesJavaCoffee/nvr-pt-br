<template>
   <div class="app-container">
      <div class="search-box">
         <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" class="query-form">
            <el-form-item label="Nome do dicionário" prop="dictType">
               <el-select v-model="queryParams.dictType" style="width: 240px">
                  <el-option
                     v-for="item in typeOptions"
                     :key="item.dictId"
                     :label="item.dictName"
                     :value="item.dictType"
                  />
               </el-select>
            </el-form-item>
            <el-form-item label="Rótulo" prop="dictLabel">
               <el-input
                  v-model="queryParams.dictLabel"
                  placeholder="Digite o rótulo"
                  clearable
                  @keyup.enter="handleQuery"
               />
            </el-form-item>
            <el-form-item label="Status" prop="status">
               <el-select v-model="queryParams.status" placeholder="Situação" clearable style="width: 240px">
                  <el-option
                     v-for="dict in sys_normal_disable"
                     :key="dict.value"
                     :label="dict.label"
                     :value="dict.value"
                  />
               </el-select>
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
               <el-button
                  type="primary"
                  plain
                  icon="Plus"
                  @click="handleAdd"
                  v-hasPermi="['system:dict:add']"
               >Novo</el-button>
            </el-col>
            <el-col :span="1.5">
               <el-button
                  type="success"
                  plain
                  icon="Edit"
                  :disabled="single"
                  @click="handleUpdate"
                  v-hasPermi="['system:dict:edit']"
               >Editar</el-button>
            </el-col>
            <el-col :span="1.5">
               <el-button
                  type="danger"
                  plain
                  icon="Delete"
                  :disabled="multiple"
                  @click="handleDelete"
                  v-hasPermi="['system:dict:remove']"
                  class="action-btn delete-btn"
               >Excluir</el-button>
            </el-col>
            <el-col :span="1.5">
               <el-button
                  type="warning"
                  plain
                  icon="Download"
                  @click="handleExport"
                  v-hasPermi="['system:dict:export']"
               >Exportar</el-button>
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
      </div>

      <div class="table-wrapper">
         <el-table
            v-loading="loading"
            :data="dataList"
            @selection-change="handleSelectionChange"
            class="custom-table"
            highlight-current-row
         >
            <el-table-column type="selection" width="55" align="center" fixed />
            <el-table-column label="Código" align="center" prop="dictCode" width="70">
               <template #default="scope">
                  <span class="id-badge">{{ scope.row.dictCode }}</span>
               </template>
            </el-table-column>
            <el-table-column label="Rótulo" align="center" prop="dictLabel">
               <template #default="scope">
                  <span v-if="(scope.row.listClass == '' || scope.row.listClass == 'default') && (scope.row.cssClass == '' || scope.row.cssClass == null)">{{ scope.row.dictLabel }}</span>
                  <el-tag v-else :type="scope.row.listClass == 'primary' ? '' : scope.row.listClass" :class="scope.row.cssClass">{{ scope.row.dictLabel }}</el-tag>
               </template>
            </el-table-column>
            <el-table-column label="Valor" align="center" prop="dictValue" show-overflow-tooltip />
            <el-table-column label="Ordem" align="center" prop="dictSort" show-overflow-tooltip />
            <el-table-column label="Status" align="center" prop="status">
               <template #default="scope">
                  <dict-tag :options="sys_normal_disable" :value="scope.row.status" />
               </template>
            </el-table-column>
            <el-table-column label="Observação" align="center" prop="remark" :show-overflow-tooltip="true" />
            <el-table-column label="Criado em" align="center" prop="createTime" width="180">
               <template #default="scope">
                  <span>{{ parseTime(scope.row.createTime) }}</span>
               </template>
            </el-table-column>
            <el-table-column label="Ações" align="center" width="150" class-name="small-padding fixed-width" fixed="right">
               <template #default="scope">
                  <div class="table-actions">
                     <el-tooltip content="Editar">
                        <el-button
                           type="primary"
                           text
                           bg
                           size="small"
                           icon="Edit"
                           @click="handleUpdate(scope.row)"
                           v-hasPermi="['system:dict:edit']"
                        />
                     </el-tooltip>
                     <el-tooltip content="Excluir">
                        <el-button
                           type="danger"
                           text
                           bg
                           size="small"
                           icon="Delete"
                           @click="handleDelete(scope.row)"
                           v-hasPermi="['system:dict:remove']"
                        />
                     </el-tooltip>
                  </div>
               </template>
            </el-table-column>
         </el-table>
      </div>

      <pagination
         v-show="total > 0"
         :total="total"
         v-model:page="queryParams.pageNum"
         v-model:limit="queryParams.pageSize"
         @pagination="getList"
      />

      <!-- diálogo de novo/editar parâmetro -->
      <el-dialog :title="title" v-model="open" width="500px" append-to-body>
         <el-form ref="dataRef" :model="form" :rules="rules" label-width="120px">
            <el-form-item label="Tipo de dicionário">
               <el-input v-model="form.dictType" :disabled="true" />
            </el-form-item>
            <el-form-item label="Rótulo" prop="dictLabel">
               <el-input v-model="form.dictLabel" placeholder="Digite o rótulo" />
            </el-form-item>
            <el-form-item label="Valor" prop="dictValue">
               <el-input v-model="form.dictValue" placeholder="Digite o valor" />
            </el-form-item>
            <el-form-item label="Classe CSS" prop="cssClass">
               <el-input v-model="form.cssClass" placeholder="Digite a classe CSS" />
            </el-form-item>
            <el-form-item label="Ordem de exibição" prop="dictSort">
               <el-input-number v-model="form.dictSort" controls-position="right" :min="0" />
            </el-form-item>
            <el-form-item label="Estilo da tag" prop="listClass">
               <el-select v-model="form.listClass">
                  <el-option
                     v-for="item in listClassOptions"
                     :key="item.value"
                     :label="item.label + '(' + item.value + ')'"
                     :value="item.value"
                  ></el-option>
               </el-select>
            </el-form-item>
            <el-form-item label="Status" prop="status">
               <el-radio-group v-model="form.status">
                  <el-radio
                     v-for="dict in sys_normal_disable"
                     :key="dict.value"
                     :value="dict.value"
                  >{{ dict.label }}</el-radio>
               </el-radio-group>
            </el-form-item>
            <el-form-item label="Observação" prop="remark">
               <el-input v-model="form.remark" type="textarea" placeholder="Digite o conteúdo"></el-input>
            </el-form-item>
         </el-form>
         <template #footer>
            <div class="dialog-footer">
               <el-button type="primary" @click="submitForm">Confirmar</el-button>
               <el-button @click="cancel">Cancelar</el-button>
            </div>
         </template>
      </el-dialog>
   </div>
</template>

<script setup lang="ts" name="Data">
import useDictStore from '@/store/modules/dict'
import { optionselect as getDictOptionselect, getType } from "@/api/system/dict/type"
import { listData, getData, delData, addData, updateData } from "@/api/system/dict/data"
import type { SysDictData, SysDictType, DictDataQueryParams } from '@/types/api/system/dict'

interface ListClassOption {
  value: string
  label: string
}

const { proxy } = getCurrentInstance()
const { sys_normal_disable } = proxy.useDict("sys_normal_disable")

const dataList = ref<SysDictData[]>([])
const open = ref<boolean>(false)
const loading = ref<boolean>(true)
const showSearch = ref<boolean>(true)
const ids = ref<number[]>([])
const single = ref<boolean>(true)
const multiple = ref<boolean>(true)
const total = ref<number>(0)
const title = ref<string>("")
const defaultDictType = ref<string>("")
const typeOptions = ref<SysDictType[]>([])
const route = useRoute()
// Rótulo Estilo da tag
const listClassOptions = ref<ListClassOption[]>([
  { value: "default", label: "Padrão" }, 
  { value: "primary", label: "Primário" }, 
  { value: "success", label: "Sucesso" },
  { value: "info", label: "Informações" },
  { value: "warning", label: "Atenção" },
  { value: "danger", label: "Perigo" }
])

const data = reactive({
  form: {} as SysDictData,
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    dictType: undefined,
    dictLabel: undefined,
    status: undefined
  } as DictDataQueryParams,
  rules: {
    dictLabel: [{ required: true, message: "O rótulo é obrigatório", trigger: "blur" }],
    dictValue: [{ required: true, message: "O valor é obrigatório", trigger: "blur" }],
    dictSort: [{ required: true, message: "A ordem é obrigatória", trigger: "blur" }]
  }
})

const { queryParams, form, rules } = toRefs(data)

/** Buscar Tipo de dicionário Detalhes */
function getTypes(dictId: number) {
  getType(dictId).then(response => {
    queryParams.value.dictType = response.data!.dictType
    defaultDictType.value = response.data!.dictType!
    getList()
  })
}

/** consulta a lista de tipos de dicionário */
function getTypeList() {
  getDictOptionselect().then(response => {
    typeOptions.value = response.data
  })
}

/** Buscar Itens do dicionário Lista */
function getList() {
  loading.value = true
  listData(queryParams.value).then(response => {
    dataList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

/** botão Cancelar */
function cancel() {
  open.value = false
  reset()
}

/** reinicia o formulário */
function reset() {
  form.value = {
    dictCode: undefined,
    dictLabel: undefined,
    dictValue: undefined,
    cssClass: undefined,
    listClass: "default",
    dictSort: 0,
    status: "0",
    remark: undefined
  }
  proxy.resetForm("dataRef")
}

/** ação do botão Buscar */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** Voltar Botão Ações */
function handleClose() {
  const obj = { path: "/system/dict" }
  proxy.$tab.closeOpenPage(obj)
}

/** ação do botão Redefinir */
function resetQuery() {
  proxy.resetForm("queryRef")
  queryParams.value.dictType = defaultDictType.value
  handleQuery()
}

/** ação do botão Novo */
function handleAdd() {
  reset()
  open.value = true
  title.value = "Novo item do dicionário"
  form.value.dictType = queryParams.value.dictType
}

/** dados marcados nas caixas de seleção */
function handleSelectionChange(selection: SysDictData[]) {
  ids.value = selection.map(item => item.dictCode!)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

/** ação do botão Editar */
function handleUpdate(row?: SysDictData) {
  reset()
  const dictCode = row?.dictCode || ids.value[0]
  getData(dictCode).then(response => {
    form.value = response.data!
    open.value = true
    title.value = "Editar item do dicionário"
  })
}

/** botão Enviar */
function submitForm() {
  proxy.$refs["dataRef"].validate((valid: boolean) => {
    if (valid) {
      if (form.value.dictCode != undefined) {
        updateData(form.value).then(() => {
          useDictStore().removeDict(queryParams.value.dictType!)
          proxy.$modal.msgSuccess("Alterado com sucesso")
          open.value = false
          getList()
        })
      } else {
        addData(form.value).then(() => {
          useDictStore().removeDict(queryParams.value.dictType!)
          proxy.$modal.msgSuccess("Cadastrado com sucesso")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** ação do botão Excluir */
function handleDelete(row?: SysDictData) {
  const dictCodes = row?.dictCode || ids.value
  proxy.$modal.confirm('Confirma a exclusão do item de código "' + dictCodes + '"?').then(function() {
    return delData(dictCodes)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
    useDictStore().removeDict(queryParams.value.dictType!)
  }).catch(() => {})
}

/** ação do botão Exportar */
function handleExport() {
  proxy.download("system/dict/data/export", {
    ...queryParams.value
  }, `dict_data_${new Date().getTime()}.xlsx`)
}

getTypes(route.params && Number(route.params.dictId))
getTypeList()
</script>

<style lang="scss" scoped>
.app-container {
  padding: 16px;
  animation: fadeIn 0.4s ease-out;
}

/* botões de ação da tabela */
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

/* força os ícones em branco */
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
</style>
