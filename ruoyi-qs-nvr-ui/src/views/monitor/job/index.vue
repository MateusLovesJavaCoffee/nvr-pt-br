<template>
  <div class="app-container">
    <div class="search-box">
      <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="108px" class="query-form">
        <el-form-item label="Nome da tarefa" prop="jobName">
          <el-input
            v-model="queryParams.jobName"
            placeholder="Digite o nome da tarefa"
            clearable
            @keyup.enter="handleQuery"
          />
        </el-form-item>
        <el-form-item label="Grupo da tarefa" prop="jobGroup">
          <el-select v-model="queryParams.jobGroup" placeholder="Selecione o grupo da tarefa" clearable>
            <el-option
               v-for="dict in sys_job_group"
               :key="dict.value"
               :label="dict.label"
               :value="dict.value"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="Situação da tarefa" prop="status">
          <el-select v-model="queryParams.status" placeholder="Selecione a situação da tarefa" clearable>
            <el-option
               v-for="dict in sys_job_status"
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
             v-hasPermi="['monitor:job:add']"
          >Novo</el-button>
        </el-col>
        <el-col :span="1.5">
          <el-button
             type="success"
             plain
             icon="Edit"
             :disabled="single"
             @click="handleUpdate"
             v-hasPermi="['monitor:job:edit']"
          >Editar</el-button>
        </el-col>
        <el-col :span="1.5">
          <el-button
             type="danger"
             plain
             icon="Delete"
             :disabled="multiple"
             @click="handleDelete"
             v-hasPermi="['monitor:job:remove']"
             class="action-btn delete-btn"
          >Excluir</el-button>
        </el-col>
        <el-col :span="1.5">
          <el-button
             type="warning"
             plain
             icon="Download"
             @click="handleExport"
             v-hasPermi="['monitor:job:export']"
          >Exportar</el-button>
        </el-col>
        <el-col :span="1.5">
          <el-button
             type="info"
             plain
             icon="Operation"
             @click="handleJobLog"
             v-hasPermi="['monitor:job:query']"
          >Log</el-button>
        </el-col>
        <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>
    </div>

    <div class="table-wrapper">
      <el-table
        v-loading="loading"
        :data="jobList"
        @selection-change="handleSelectionChange"
        class="custom-table"
        highlight-current-row
      >
        <el-table-column type="selection" width="55" align="center" fixed />
        <el-table-column label="Nº da tarefa" width="110" align="center" prop="jobId">
          <template #default="scope">
            <span class="id-badge">{{ scope.row.jobId }}</span>
          </template>
        </el-table-column>
        <el-table-column label="Nome da tarefa" align="center" :show-overflow-tooltip="true">
          <template #default="scope">
            <a class="link-type" style="cursor:pointer" @click="handleView(scope.row)">{{ scope.row.jobName }}</a>
          </template>
        </el-table-column>
        <el-table-column label="Grupo da tarefa" align="center" prop="jobGroup">
          <template #default="scope">
            <dict-tag :options="sys_job_group" :value="scope.row.jobGroup" />
          </template>
        </el-table-column>
        <el-table-column label="Método a invocar" align="center" prop="invokeTarget" :show-overflow-tooltip="true" />
        <el-table-column label="cron Expressão cron" align="center" prop="cronExpression" :show-overflow-tooltip="true" />
        <el-table-column label="Status" align="center">
          <template #default="scope">
            <el-switch
               v-model="scope.row.status"
               active-value="0"
               inactive-value="1"
               @change="handleStatusChange(scope.row)"
            ></el-switch>
          </template>
        </el-table-column>
        <el-table-column label="Ações" align="center" width="280" class-name="small-padding fixed-width" fixed="right">
          <template #default="scope">
            <div class="table-actions">
              <el-tooltip content="Editar" placement="top">
                <el-button
                  type="primary"
                  text
                  bg
                  size="small"
                  icon="Edit"
                  @click="handleUpdate(scope.row)"
                  v-hasPermi="['monitor:job:edit']"
                />
              </el-tooltip>
              <el-tooltip content="Executar uma vez" placement="top">
                <el-button
                  type="success"
                  text
                  bg
                  size="small"
                  icon="CaretRight"
                  @click="handleRun(scope.row)"
                  v-hasPermi="['monitor:job:changeStatus']"
                />
              </el-tooltip>
              <el-tooltip content="Log de execuções" placement="top">
                <el-button
                  type="warning"
                  text
                  bg
                  size="small"
                  icon="Operation"
                  @click="handleJobLog(scope.row)"
                  v-hasPermi="['monitor:job:query']"
                />
              </el-tooltip>
              <el-tooltip content="Excluir" placement="top">
                <el-button
                  type="danger"
                  text
                  bg
                  size="small"
                  icon="Delete"
                  @click="handleDelete(scope.row)"
                  v-hasPermi="['monitor:job:remove']"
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

    <!-- Adicionar ou Editar Programado tarefa diálogo -->
    <el-dialog :title="title" v-model="open" width="820px" append-to-body>
      <el-form ref="jobRef" :model="form" :rules="rules" label-width="120px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="Nome da tarefa" prop="jobName">
              <el-input v-model="form.jobName" placeholder="Digite o nome da tarefa" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="Grupo da tarefa" prop="jobGroup">
              <el-select v-model="form.jobGroup" placeholder="Selecione">
                <el-option
                   v-for="dict in sys_job_group"
                   :key="dict.value"
                   :label="dict.label"
                   :value="dict.value"
                ></el-option>
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="24">
            <el-form-item prop="invokeTarget">
              <template #label>
                <span>
                  Método
                  <el-tooltip placement="top">
                    <template #content>
                      <div>
                        Bean Exemplo: ryTask.ryParams('ry')
                        <br />Class Exemplo com classe: com.ruoyi.quartz.task.RyTask.ryParams('ry')
                        <br />Parâmetros aceitos: string, boolean, long, float e int
                      </div>
                    </template>
                    <el-icon><question-filled /></el-icon>
                  </el-tooltip>
                </span>
              </template>
              <el-input v-model="form.invokeTarget" placeholder="Digite o método a invocar" />
            </el-form-item>
          </el-col>
          <el-col :span="24">
            <el-form-item label="cron Expressão" prop="cronExpression">
              <el-input v-model="form.cronExpression" placeholder="Digite a expressão cron">
                <template #append>
                  <el-button type="primary" @click="handleShowCron">
                    Gerar expressão
                    <i class="el-icon-time el-icon--right"></i>
                  </el-button>
                </template>
              </el-input>
            </el-form-item>
          </el-col>
          <el-col :span="24" v-if="form.jobId !== undefined">
            <el-form-item label="Status">
              <el-radio-group v-model="form.status">
                <el-radio
                   v-for="dict in sys_job_status"
                   :key="dict.value"
                   :value="dict.value"
                >{{ dict.label }}</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="Política de execução" prop="misfirePolicy">
              <el-radio-group v-model="form.misfirePolicy">
                <el-radio-button value="1">Executar imediatamente</el-radio-button>
                <el-radio-button value="2">Executar uma vez</el-radio-button>
                <el-radio-button value="3">Descartar execução</el-radio-button>
              </el-radio-group>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="Concorrente" prop="concurrent">
              <el-radio-group v-model="form.concurrent">
                <el-radio-button value="0">Permitir</el-radio-button>
                <el-radio-button value="1">Bloquear</el-radio-button>
              </el-radio-group>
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

    <el-dialog title="Cron Gerador de expressão cron" v-model="openCron" append-to-body destroy-on-close>
      <crontab ref="crontabRef" @hide="openCron=false" @fill="crontabFill" :expression="expression"></crontab>
    </el-dialog>

    <!-- tarefa Log Detalhes -->
    <job-detail v-model:visible="openView" :row="form" type="job" />
  </div>
</template>

<script setup lang="ts" name="Job">
import JobDetail from './detail'
import Crontab from '@/components/Crontab/index.vue'
import { listJob, getJob, delJob, addJob, updateJob, runJob, changeJobStatus } from "@/api/monitor/job"
import type { JobQueryParams, SysJob } from '@/types/api/monitor/job'

const router = useRouter()
const { proxy } = getCurrentInstance()
const { sys_job_group, sys_job_status } = proxy.useDict("sys_job_group", "sys_job_status")

const jobList = ref<SysJob[]>([])
const open = ref<boolean>(false)
const loading = ref<boolean>(true)
const showSearch = ref<boolean>(true)
const ids = ref<number[]>([])
const single = ref<boolean>(true)
const multiple = ref<boolean>(true)
const total = ref<number>(0)
const title = ref<string>("")
const openView = ref<boolean>(false)
const openCron = ref<boolean>(false)
const expression = ref<string>("")

const data = reactive({
  form: {} as SysJob,
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    jobName: undefined,
    jobGroup: undefined,
    status: undefined
  } as JobQueryParams,
  rules: {
    jobName: [{ required: true, message: "O nome da tarefa é obrigatório", trigger: "blur" }],
    invokeTarget: [{ required: true, message: "O método a invocar é obrigatório", trigger: "blur" }],
    cronExpression: [{ required: true, message: "cron A expressão cron é obrigatória", trigger: "change" }]
  }
})

const { queryParams, form, rules } = toRefs(data)

/** Buscar Programado tarefa Lista */
function getList() {
  loading.value = true
  listJob(queryParams.value).then(response => {
    jobList.value = response.rows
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
    jobId: undefined,
    jobName: undefined,
    jobGroup: undefined,
    invokeTarget: undefined,
    cronExpression: undefined,
    misfirePolicy: '1',
    concurrent: '1',
    status: "0"
  }
  proxy.resetForm("jobRef")
}

/** ação do botão Buscar */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** ação do botão Redefinir */
function resetQuery() {
  proxy.resetForm("queryRef")
  handleQuery()
}

// dados marcados nas caixas de seleção
function handleSelectionChange(selection: SysJob[]) {
  ids.value = selection.map(item => item.jobId!)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

// alteração do status da tarefa
function handleStatusChange(row: SysJob) {
  const text = row.status === "0" ? "Ativar" : "Desativar"
  proxy.$modal.confirm('Confirma ' + text + ' a tarefa "' + row.jobName + '"?').then(function () {
    return changeJobStatus(row.jobId!, row.status!)
  }).then(() => {
    proxy.$modal.msgSuccess(text + "Sucesso")
  }).catch(function () {
    row.status = row.status === "0" ? "1" : "0"
  })
}

/* Executar imediatamente 1 vez */
function handleRun(row: SysJob) {
  proxy.$modal.confirm('Confirma a execução imediata da tarefa "' + row.jobName + '"?').then(function () {
    return runJob(row.jobId!, row.jobGroup!)
  }).then(() => {
    proxy.$modal.msgSuccess("Executado com sucesso")
  }).catch(() => {})
}

/** Detalhes da tarefa Informações */
function handleView(row: SysJob) {
  getJob(row.jobId!).then(response => {
    form.value = response.data!
    openView.value = true
  })
}

/** cron Expressão Botão Ações */
function handleShowCron() {
  expression.value = form.value.cronExpression || ""
  openCron.value = true
}

/** Confirmar depois retorna envia valor */
function crontabFill(value: string) {
  form.value.cronExpression = value
}

/** tarefa Log Lista Buscar */
function handleJobLog(row: SysJob) {
  const jobId = row.jobId || 0
  router.push('/monitor/job-log/index/' + jobId)
}

/** ação do botão Novo */
function handleAdd() {
  reset()
  open.value = true
  title.value = "Nova tarefa"
}

/** ação do botão Editar */
function handleUpdate(row?: SysJob) {
  reset()
  const jobId = row?.jobId || ids.value[0]
  getJob(jobId).then(response => {
    form.value = response.data!
    open.value = true
    title.value = "Editar tarefa"
  })
}

/** botão Enviar */
function submitForm() {
  proxy.$refs["jobRef"].validate((valid: boolean) => {
    if (valid) {
      if (form.value.jobId != undefined) {
        updateJob(form.value).then(() => {
          proxy.$modal.msgSuccess("Alterado com sucesso")
          open.value = false
          getList()
        })
      } else {
        addJob(form.value).then(() => {
          proxy.$modal.msgSuccess("Cadastrado com sucesso")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** ação do botão Excluir */
function handleDelete(row?: SysJob) {
  const jobIds = row?.jobId || ids.value
  proxy.$modal.confirm('Confirma a exclusão da tarefa nº "' + jobIds + '"?').then(function () {
    return delJob(jobIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
  }).catch(() => {})
}

/** ação do botão Exportar */
function handleExport() {
  proxy.download("schedule/job/export", {
    ...queryParams.value,
  }, `job_${new Date().getTime()}.xlsx`)
}

getList()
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

      @for $i from 1 through 20 {
        &:nth-child(#{$i}) {
          animation-delay: #{$i * 0.03 + 0.25}s;
        }
      }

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

.table-actions .el-button--danger,
.table-actions .el-button--danger[text],
.table-actions .el-button--danger[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-danger) !important;
  border-color: var(--el-color-danger) !important;
}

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
