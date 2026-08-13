<template>
  <div class="app-container">
    <div class="search-box">
      <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="108px" class="query-form">
        <el-form-item label="Nome do dispositivo" prop="deviceName">
          <el-input
            v-model="queryParams.deviceName"
            placeholder="Digite o nome do dispositivo"
            clearable
            @keyup.enter="handleQuery"
          />
        </el-form-item>
        <el-form-item label="Tipo de SDK" prop="sdkType">
          <el-select v-model="queryParams.sdkType" placeholder="Selecione Tipo de SDK" clearable style="width: 240px">
            <el-option label="Hikvision" value="hik" />
            <el-option label="Hikvision ISUP" value="hik_isup" />
            <el-option label="Dahua" value="dahua" />
            <el-option label="Uniview" value="uniview" />
            <el-option label="Tiandy" value="tiandy" />
            <el-option label="GB28181" value="gb28181" />
            <el-option label="Outros" value="other" />
          </el-select>
        </el-form-item>
        <el-form-item label="Tipo de alarme" prop="alarmType">
          <el-select v-model="queryParams.alarmType" placeholder="Selecione o tipo de alarme" clearable style="width: 240px">
            <el-option label="Detecção de movimento" value="motion" />
            <el-option label="Detecção de movimento (estendida)" value="motion_ex" />
            <el-option label="Perda de vídeo" value="video_loss" />
            <el-option label="Perda de vídeo (estendida)" value="video_loss_ex" />
            <el-option label="Obstrução de vídeo" value="cover" />
            <el-option label="Obstrução de vídeo (estendida)" value="cover_ex" />
            <el-option label="Alarme externo" value="alarm_in" />
            <el-option label="Alarme externo (estendido)" value="alarm_ex" />
            <el-option label="Disco cheio" value="disk_full" />
            <el-option label="Erro de disco" value="disk_error" />
            <el-option label="Cruzamento de linha" value="cross_line" />
            <el-option label="Intrusão em área" value="enter_area" />
            <el-option label="Saída de área" value="leave_area" />
            <el-option label="Objeto removido" value="object_remove" />
            <el-option label="Objeto abandonado" value="object_leave" />
            <el-option label="Detecção de face" value="face_detection" />
            <el-option label="Outros" value="other" />
          </el-select>
        </el-form-item>
        <el-form-item label="Prioridade" prop="alarmLevel">
          <el-select v-model="queryParams.alarmLevel" placeholder="Selecione a prioridade" clearable style="width: 240px">
            <el-option label="Baixa" value="low" />
            <el-option label="" value="medium" />
            <el-option label="Alta" value="high" />
            <el-option label="Urgente" value="critical" />
          </el-select>
        </el-form-item>
        <el-form-item label="Tratamento" prop="handled">
          <el-select v-model="queryParams.handled" placeholder="Selecione o tratamento" clearable style="width: 240px">
            <el-option label="Pendente" :value="0" />
            <el-option label="Tratado" :value="1" />
          </el-select>
        </el-form-item>
        <el-form-item label="Data do alarme">
          <el-date-picker
            v-model="dateRange"
            type="daterange"
            range-separator="-"
            start-placeholder="Data inicial"
            end-placeholder="Data final"
            value-format="YYYY-MM-DD"
          ></el-date-picker>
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
            icon="Check"
            :disabled="multiple"
            @click="handleBatchHandle"
            class="action-btn handle-btn"
          >Tratar em lote
          </el-button>
        </el-col>
        <el-col :span="1.5">
          <el-button
            type="danger"
            plain
            icon="Delete"
            :disabled="multiple"
            @click="handleDelete"
            class="action-btn delete-btn"
          >Excluir
          </el-button>
        </el-col>
        <el-col :span="1.5">
          <el-button
            type="warning"
            plain
            icon="Download"
            @click="handleExport"
          >Exportar</el-button>
        </el-col>
        <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>
    </div>

    <div class="table-wrapper">
      <el-table
        v-loading="loading"
        :data="alarmList"
        @selection-change="handleSelectionChange"
        class="custom-table"
        highlight-current-row
      >
        <el-table-column type="selection" width="55" align="center" fixed />
        <el-table-column label="Código" align="center" prop="id" width="70">
          <template #default="scope">
            <span class="id-badge">{{ scope.row.id }}</span>
          </template>
        </el-table-column>
         <el-table-column label="Código do dispositivo" align="center" prop="deviceCode" show-overflow-tooltip />
        <el-table-column label="Nome do dispositivo" align="center" prop="deviceName" :show-overflow-tooltip="true" />
        <el-table-column label="Tipo de SDK" align="center" prop="sdkType">
          <template #default="scope">
            <el-tag v-if="scope.row.sdkType === 'hik'" type="danger">Hikvision</el-tag>
            <el-tag v-else-if="scope.row.sdkType === 'hik_isup'" type="danger">Hikvision ISUP</el-tag>
            <el-tag v-else-if="scope.row.sdkType === 'dahua'" type="warning">Dahua</el-tag>
            <el-tag v-else-if="scope.row.sdkType === 'uniview'" type="success">Uniview</el-tag>
            <el-tag v-else-if="scope.row.sdkType === 'tiandy'" type="info">Tiandy</el-tag>
            <el-tag v-else-if="scope.row.sdkType === 'gb28181'" type="primary">GB28181</el-tag>
            <el-tag v-else>Outros</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Nº do canal" align="center" prop="channel" show-overflow-tooltip />
        <el-table-column label="Imagem do alarme" align="center" prop="imageUrl">
          <template #default="scope">
            <image-preview v-if="scope.row.imageUrl" :src="scope.row.imageUrl" :width="80" :height="50"/>
          </template>
        </el-table-column>
        <el-table-column label="Tipo de alarme" align="center" prop="alarmType">
          <template #default="scope">
            <el-tag v-if="scope.row.alarmType === 'motion'" type="danger">Detecção de movimento</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'motion_ex'" type="danger">Detecção de movimento (estendida)</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'video_loss'" type="warning">Perda de vídeo</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'video_loss_ex'" type="warning">Perda de vídeo (estendida)</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'cover'" type="info">Obstrução de vídeo</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'cover_ex'" type="info">Obstrução de vídeo (estendida)</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'alarm_in'" type="danger">Alarme externo</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'alarm_ex'" type="danger">Alarme externo (estendido)</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'disk_full'" type="warning">Disco cheio</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'disk_error'" type="danger">Erro de disco</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'cross_line'" type="danger">Cruzamento de linha</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'enter_area'" type="warning">Intrusão em área</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'leave_area'" type="info">Saída de área</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'object_remove'" type="danger">Objeto removido</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'object_leave'" type="warning">Objeto abandonado</el-tag>
            <el-tag v-else-if="scope.row.alarmType === 'face_detection'" type="primary">Detecção de face</el-tag>
            <el-tag v-else-if="scope.row.alarmType && scope.row.alarmType.startsWith('other_')" type="info">{{ scope.row.alarmType }}</el-tag>
            <el-tag v-else>Outros</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Prioridade" align="center" prop="alarmLevel">
          <template #default="scope">
            <el-tag v-if="scope.row.alarmLevel === 'low'" type="success">Baixa</el-tag>
            <el-tag v-else-if="scope.row.alarmLevel === 'medium'" type="warning"></el-tag>
            <el-tag v-else-if="scope.row.alarmLevel === 'high'" type="danger">Alta</el-tag>
            <el-tag v-else-if="scope.row.alarmLevel === 'critical'" type="danger">Urgente</el-tag>
            <el-tag v-else>Outros</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Tratamento" align="center" prop="handled">
          <template #default="scope">
            <el-tag v-if="scope.row.handled === 1" type="success">Tratado</el-tag>
            <el-tag v-else type="danger">Pendente</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Data do alarme" align="center" prop="alarmTime">
          <template #default="scope">
            <span>{{ parseTime(scope.row.alarmTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="Descrição do alarme" align="center" prop="alarmContent" :show-overflow-tooltip="true" />
        <el-table-column label="Ações" align="center" width="200" class-name="small-padding fixed-width" fixed="right">
          <template #default="scope">
            <div class="table-actions">
              <el-tooltip v-if="scope.row.handled !== 1" content="Tratar">
                <el-button
                  type="primary"
                  text
                  bg
                  size="small"
                  icon="Check"
                  @click="handleHandle(scope.row)"
                />
              </el-tooltip>
              <el-tooltip content="Excluir">
                <el-button
                  type="danger"
                  text
                  bg
                  size="small"
                  icon="Delete"
                  @click="handleDeleteOne(scope.row)"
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
  </div>
</template>

<script setup lang="ts" name="DeviceAlarm">
import { getCurrentInstance, onMounted, reactive, ref, toRefs } from 'vue'
import { delAlarm, listAlarm, exportAlarm, updateAlarm, batchHandleAlarm } from '@/api/qs/alarm'
import type { QsDeviceAlarm, AlarmQueryParams } from '@/types/api/qs/alarm'
import useUserStore from '@/store/modules/user'

import { ElMessage, ElMessageBox } from 'element-plus'
import { Download, Search, Delete, Refresh, Check } from '@element-plus/icons-vue'

const instance = getCurrentInstance()
const proxy = instance?.proxy as any
const userStore = useUserStore()

const dateRange = ref<string[]>([])
const alarmList = ref<QsDeviceAlarm[]>([])

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    deviceName: undefined,
    sdkType: undefined,
    alarmType: undefined,
    alarmLevel: undefined,
    handled: undefined,
    beginTime: undefined,
    endTime: undefined
  } as AlarmQueryParams,
  loading: true,
  showSearch: true,
  ids: [] as number[],
  single: true,
  multiple: true,
  total: 0
})

const { queryParams, loading, showSearch, ids, single, multiple, total } = toRefs(data)

function getList() {
  loading.value = true
  const params = proxy ? proxy.addDateRange(queryParams.value, dateRange.value) : queryParams.value
  listAlarm(params).then(response => {
    alarmList.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  dateRange.value = []
  if (proxy) {
    proxy.resetForm("queryRef")
  }
  handleQuery()
}

function handleSelectionChange(selection: QsDeviceAlarm[]) {
  ids.value = selection.map(item => item.id!)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

function handleHandle(row: QsDeviceAlarm) {
  const doHandle = () => {
    const updateData: QsDeviceAlarm = {
      id: row.id,
      handled: 1,
      handler: userStore.name,
      handleTime: new Date().toISOString()
    }
    return updateAlarm(updateData)
  }
  
  if (proxy) {
    proxy.$modal.confirm('Confirma o tratamento deste alarme?').then(() => {
      return doHandle()
    }).then(() => {
      getList()
      proxy.$modal.msgSuccess("Tratado com sucesso")
    }).catch(() => {})
  } else {
    ElMessageBox.confirm('Confirma o tratamento deste alarme?', 'Aviso', {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      type: 'warning'
    }).then(() => {
      return doHandle()
    }).then(() => {
      getList()
      ElMessage.success("Tratado com sucesso")
    }).catch(() => {})
  }
}

function handleDeleteOne(row: QsDeviceAlarm) {
  const doDelete = () => delAlarm(row.id!)
  
  if (proxy) {
    proxy.$modal.confirm('Confirma a exclusão do registro de alarme?').then(() => {
      return doDelete()
    }).then(() => {
      getList()
      proxy.$modal.msgSuccess("Excluído com sucesso")
    }).catch(() => {})
  } else {
    ElMessageBox.confirm('Confirma a exclusão do registro de alarme?', 'Aviso', {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      type: 'warning'
    }).then(() => {
      return doDelete()
    }).then(() => {
      getList()
      ElMessage.success("Excluído com sucesso")
    }).catch(() => {})
  }
}

function handleDelete() {
  const doDelete = () => delAlarm(ids.value)
  
  if (proxy) {
    proxy.$modal.confirm('Confirma a exclusão dos alarmes selecionados?').then(() => {
      return doDelete()
    }).then(() => {
      getList()
      proxy.$modal.msgSuccess("Excluído com sucesso")
    }).catch(() => {})
  } else {
    ElMessageBox.confirm('Confirma a exclusão dos alarmes selecionados?', 'Aviso', {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      type: 'warning'
    }).then(() => {
      return doDelete()
    }).then(() => {
      getList()
      ElMessage.success("Excluído com sucesso")
    }).catch(() => {})
  }
}

function handleBatchHandle() {
  console.log('=== Tratamento em lote acionado ===')
  console.log('selecionados ids:', ids.value)
  
  if (!ids.value || ids.value.length === 0) {
    ElMessage.warning('Selecione os alarmes a tratar')
    return
  }
  
  const doBatchHandle = () => {
    const data: any = {
      ids: ids.value.map(id => Number(id)),
      handler: userStore.name,
      handleTime: new Date().toISOString()
    }
    console.log('Dados do tratamento em lote:', data)
    return batchHandleAlarm(data)
  }
  
  if (proxy) {
    proxy.$modal.confirm(`Confirma o tratamento dos  ${ids.value.length}  alarmes selecionados?`).then(() => {
      return doBatchHandle()
    }).then(() => {
      getList()
      proxy.$modal.msgSuccess("Tratados com sucesso")
    }).catch(() => {})
  } else {
    ElMessageBox.confirm(`Confirma o tratamento dos  ${ids.value.length}  alarmes selecionados?`, 'Aviso', {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      type: 'warning'
    }).then(() => {
      return doBatchHandle()
    }).then(() => {
      getList()
      ElMessage.success("Tratados com sucesso")
    }).catch(() => {})
  }
}

function handleExport() {
  if (proxy) {
    proxy.download("qs/alarm/export", {
      ...queryParams.value
    }, `alarm_${new Date().getTime()}.xlsx`)
  } else {
    ElMessage.warning("Exportação indisponível no momento")
  }
}

onMounted(() => {
  getList()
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

.handle-btn:not(:disabled):hover {
  box-shadow: 0 6px 16px var(--el-color-primary-light-7);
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

.table-actions .el-button--success,
.table-actions .el-button--success[text],
.table-actions .el-button--success[text][bg] {
  color: #ffffff !important;
  background-color: var(--el-color-success) !important;
  border-color: var(--el-color-success) !important;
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
