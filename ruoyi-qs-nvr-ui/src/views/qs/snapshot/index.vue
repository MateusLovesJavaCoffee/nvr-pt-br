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
        <el-form-item label="Tipo de snapshot" prop="snapshotType">
          <el-select v-model="queryParams.snapshotType" placeholder="Selecione o tipo de snapshot" clearable style="width: 240px">
            <el-option label="Manual" value="manual" />
            <el-option label="Alarme" value="alarm" />
            <el-option label="Programado" value="schedule" />
            <el-option label="Ao vivo" value="preview" />
          </el-select>
        </el-form-item>
        <el-form-item label="Hora do snapshot">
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
        :data="snapshotList"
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
        <el-table-column label="Prévia do snapshot" align="center" prop="fileUrl">
          <template #default="scope">
            <image-preview v-if="scope.row.fileUrl" :src="scope.row.fileUrl" :width="80" :height="50"/>
          </template>
        </el-table-column>
        <el-table-column label="Tipo de snapshot" align="center" prop="snapshotType">
          <template #default="scope">
            <el-tag v-if="scope.row.snapshotType === 'manual'" type="success">Manual</el-tag>
            <el-tag v-else-if="scope.row.snapshotType === 'alarm'" type="danger">Alarme</el-tag>
            <el-tag v-else-if="scope.row.snapshotType === 'schedule'" type="warning">Programado</el-tag>
            <el-tag v-else-if="scope.row.snapshotType === 'preview'" type="info">Ao vivo</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Hora do snapshot" align="center" prop="captureTime">
          <template #default="scope">
            <span>{{ parseTime(scope.row.captureTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="Tamanho do arquivo" align="center" prop="fileSize">
          <template #default="scope">
            {{ formatFileSize(scope.row.fileSize) }}
          </template>
        </el-table-column>
        <el-table-column label="Tipo de arquivo" align="center" prop="fileType" show-overflow-tooltip />
        <el-table-column label="Ações" align="center" width="140" class-name="small-padding fixed-width" fixed="right">
          <template #default="scope">
            <div class="table-actions">
              <el-tooltip content="Baixar">
                <el-button
                  type="success"
                  text
                  bg
                  size="small"
                  icon="Download"
                  @click="handleDownload(scope.row)"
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

<script setup lang="ts" name="DeviceSnapshot">
import { getCurrentInstance, onMounted, reactive, ref, toRefs } from 'vue'
import { delSnapshot, listSnapshot, exportSnapshot } from '@/api/qs/snapshot'
import type { QsDeviceSnapshot, SnapshotQueryParams } from '@/types/api/qs/snapshot'

import { ElMessage, ElMessageBox } from 'element-plus'
import { Download, Search, Delete, Refresh } from '@element-plus/icons-vue'

const { proxy } = getCurrentInstance() as any

const dateRange = ref<string[]>([])
const snapshotList = ref<QsDeviceSnapshot[]>([])

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    deviceName: undefined,
    sdkType: undefined,
    snapshotType: undefined,
    beginTime: undefined,
    endTime: undefined
  } as SnapshotQueryParams,
  loading: true,
  showSearch: true,
  ids: [] as number[],
  single: true,
  multiple: true,
  total: 0
})

const { queryParams, loading, showSearch, ids, single, multiple, total } = toRefs(data)

// simples único Baixar função
function downloadFile(url: string, filename?: string) {
  const link = document.createElement('a')
  link.href = url
  link.download = filename || url.split('/').pop() || 'download'
  document.body.appendChild(link)
  link.click()
  document.body.removeChild(link)
}

function getList() {
  loading.value = true
  listSnapshot(proxy.addDateRange(queryParams.value, dateRange.value)).then(response => {
    snapshotList.value = response.rows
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
  proxy.resetForm("queryRef")
  handleQuery()
}

function handleSelectionChange(selection: QsDeviceSnapshot[]) {
  ids.value = selection.map(item => item.id!)
  single.value = selection.length != 1
  multiple.value = !selection.length
}

async function handleDownload(row: QsDeviceSnapshot) {
  if (row.fileUrl) {
    try {
      // usa fetch Obter blob， garante o download em vez da visualização
      const response = await fetch(row.fileUrl);
      if (!response.ok) {
        throw new Error('Falha ao baixar');
      }
      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = row.fileName || row.fileUrl.split('/').pop() || 'snapshot.jpg';
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      window.URL.revokeObjectURL(url);
    } catch (error) {
      console.error('Falha ao baixar:', error);
      ElMessage.error('Falha ao baixar. Tente novamente.');
    }
  }
}

function handleDeleteOne(row: QsDeviceSnapshot) {
  proxy.$modal.confirm('Confirma a exclusão deste snapshot?').then(function () {
    return delSnapshot(row.id!)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
  }).catch(() => {})
}

function handleDelete() {
  proxy.$modal.confirm('Confirma a exclusão dos snapshots selecionados?').then(function () {
    return delSnapshot(ids.value)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
  }).catch(() => {})
}

function handleExport() {
  proxy.download("qs/snapshot/export", {
    ...queryParams.value
  }, `snapshot_${new Date().getTime()}.xlsx`)
}

function formatFileSize(bytes: number | undefined): string {
  if (bytes === undefined) return '-'
  if (bytes === 0) return '0 B'
  const k = 1024
  const sizes = ['B', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i]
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
