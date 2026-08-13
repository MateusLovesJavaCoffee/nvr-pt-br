<template>
  <div class="associated-wrap">
    <el-tabs v-model="hasLink" class="demo-tabs" @tab-click="handleClick">
      <el-tab-pane label="Não vinculado" :name="false"/>
      <el-tab-pane label="Vinculado" :name="true"/>

      <div class="search-panel" v-show="showSearch">
        <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="108px">
        <el-form-item label="Nome do dispositivo" prop="deviceName">
          <el-input
              v-model="queryParams.deviceName"
              placeholder="Digite o nome do dispositivo"
              clearable
              @keyup.enter="handleQuery"
          />
        </el-form-item>
        <el-form-item label="Endereço IP" prop="ipAddress">
          <el-input
              v-model="queryParams.ipAddress"
              placeholder="Digite o endereço IP"
              clearable
              @keyup.enter="handleQuery"
          />
        </el-form-item>
        <el-form-item label="Tipo de conexão" prop="type">
          <el-select v-model="queryParams.type" placeholder="Selecione o tipo de conexão do stream ao vivo" clearable>
            <el-option
                v-for="dict in qs_live_stream_type"
                :key="dict.value"
                :label="dict.label"
                :value="dict.value"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="Status do dispositivo" prop="deviceStatus">
          <el-select v-model="queryParams.deviceStatus" placeholder="Selecione o status do dispositivo" clearable>
            <el-option
                v-for="dict in qs_device_status"
                :key="dict.value"
                :label="dict.label"
                :value="dict.value"
            />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" @click="handleQuery">Buscar</el-button>
          <el-button icon="Refresh" @click="resetQuery">Redefinir</el-button>
        </el-form-item>
        </el-form>
      </div>

      <el-row :gutter="10" class="mb8">
        <el-col :span="1.5" v-if="!hasLink">
          <el-button type="primary"
                     plain
                     icon="Plus"
                     :disabled="multiple"
                     @click="handleAdd">Novo
          </el-button>
        </el-col>
        <el-col :span="1.5" v-if="hasLink">
          <el-button
              type="danger"
              plain
              icon="Delete"
              :disabled="multiple"
              @click="handleDelete">
            Excluir
          </el-button>
        </el-col>
        <el-col :span="1.5" v-if="!hasLink">
          <el-button type="primary"
                     plain
                     icon="Plus"
                     @click="handleAddAll">
            Adicionar todos
          </el-button>
        </el-col>
        <el-col :span="1.5" v-if="hasLink">
          <el-button
              type="danger"
              plain
              icon="Delete"
              @click="handleRemoveAll">
            Remover todos
          </el-button>
        </el-col>
        <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <el-table v-loading="loading" :data="channelList" @selection-change="handleSelectionChange" border>
        <el-table-column type="selection" width="55" align="center" fixed/>
        <el-table-column label="Código" align="center" prop="id" width="60" fixed show-overflow-tooltip />
        <el-table-column label="Nome do dispositivo" align="center" prop="deviceName" fixed show-overflow-tooltip />
        <el-table-column label="Endereço IP" align="center" prop="ipAddress" show-overflow-tooltip />
        <el-table-column label="Tipo de conexão" align="center" prop="type">
          <template #default="scope">
            <dict-tag :options="qs_live_stream_type" :value="scope.row.type"/>
          </template>
        </el-table-column>
        <el-table-column label="Nº do dispositivo" align="center" prop="channel" show-overflow-tooltip />
        <el-table-column label="Status do dispositivo" align="center" prop="deviceStatus">
          <template #default="scope">
            <dict-tag :options="qs_device_status" :value="scope.row.deviceStatus"/>
          </template>
        </el-table-column>
      </el-table>

      <pagination
          v-show="total > 0"
          :total="total"
          v-model:page="queryParams.page"
          v-model:limit="queryParams.count"
          @pagination="getList"
      />

    </el-tabs>
  </div>
</template>

<script setup name="AssociatedDevice" lang="ts">
import {useRoute} from "vue-router";
import {link, listPlanRecord} from "@/api/qs/device";

const {proxy} = getCurrentInstance()
const {
  qs_live_stream_type,
  qs_device_status,
} = proxy.useDict('qs_live_stream_type', 'qs_device_status')

const route = useRoute();

const loading = ref(false)
const channelList = ref([])
const total = ref(0);
const showSearch = ref(true);
const multiple = ref(true);
const selectionList = ref([]);

const hasLink = ref(false);

const props = defineProps({
  planId: {
    type: String,
    default: undefined,
  },
})

const data = reactive({
  form: {},
  queryParams: {
    page: 1,
    count: 10,
    deviceName: undefined,
    ipAddress: undefined,
    type: undefined,
    deviceStatus: undefined,
    recordPlanId: undefined,
  },
});

const {queryParams, form} = toRefs(data);

function getList() {
  loading.value = true

  if(hasLink.value){
    queryParams.value.recordPlanId = props.planId;
  }else {
    queryParams.value.recordPlanId = undefined;
  }
  listPlanRecord(queryParams.value).then((res) => {
    total.value = res.total
    channelList.value = res.rows
    loading.value = false
  })
}

/** ação do botão Buscar */
function handleQuery() {
  queryParams.value.page = 1;
  getList();
}

/** ação do botão Redefinir */
function resetQuery() {
  proxy.resetForm("queryRef");
  handleQuery();
}

/** quantidade selecionada  */
function handleSelectionChange(selection) {
  selectionList.value = selection
  multiple.value = !selection.length;
}

function handleAdd() {
  let deviceIds = []
  for (let i = 0; i < selectionList.value.length; i++) {
    deviceIds.push(selectionList.value[i].id)
  }
  if (deviceIds.length === 0) {
    proxy.$modal.msgError("Selecione os dispositivos a vincular");
    return;
  }
  linkPlan({
    planId: props.planId,
    deviceIds: deviceIds
  })
  proxy.$modal.msgSuccess("Vinculado com sucesso");
}

function linkPlan(data) {
  link(data).then((res) => {
    getList();
  })
}

function handleDelete() {
  let deviceIds = []
  for (let i = 0; i < selectionList.value.length; i++) {
    deviceIds.push(selectionList.value[i].id)
  }
  if (deviceIds.length === 0) {
    proxy.$modal.msgError("Selecione os dispositivos a vincular");
    return;
  }
  linkPlan({
    deviceIds: deviceIds
  })
  proxy.$modal.msgSuccess("Vínculo removido");
}

function handleAddAll() {
  proxy.$modal.confirm('Isso inclui dispositivos já vinculados a outras programações. Adicionar todos?').then(function () {
    return linkPlan({
      planId: props.planId,
      allLink: true
    })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Adicionado com sucesso");
  }).catch(() => {
  });
}

function handleRemoveAll() {
  proxy.$modal.confirm('Remover todos os dispositivos?').then(function () {
    return linkPlan({
      planId: props.planId,
      allLink: false
    })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Removido com sucesso");
  }).catch(() => {
  });
}

const handleClick = () => {
  nextTick(() => {
    getList();
  })
}


onMounted(() => {
  getList();
})
</script>

<style scoped>
.associated-wrap {
  animation: wrapEnter 0.45s ease-out;
}

@keyframes wrapEnter {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* ===== Tabs atual representa converte ===== */
:deep(.el-tabs__header) {
  margin-bottom: 20px;
}

:deep(.el-tabs__nav-wrap::after) {
  display: none;
}

:deep(.el-tabs__active-bar) {
  height: 3px;
  border-radius: 2px;
  background: linear-gradient(90deg, var(--el-color-primary), var(--el-color-primary-light-3));
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

:deep(.el-tabs__item) {
  font-size: 14px;
  font-weight: 500;
  padding: 0 20px;
  transition: all 0.3s ease;
  height: 40px;
  line-height: 40px;
}

:deep(.el-tabs__item:hover) {
  color: var(--el-color-primary);
}

:deep(.el-tabs__item.is-active) {
  font-weight: 600;
}

/* ===== Buscar face painel cartão de vidro ===== */
.search-panel {
  padding: 16px 20px;
  margin-bottom: 16px;
  background: var(--el-bg-color-page);
  backdrop-filter: blur(10px) saturate(1.1);
  -webkit-backdrop-filter: blur(10px) saturate(1.1);
  border: 1px solid var(--el-border-color-lighter);
  border-radius: 14px;
  box-shadow: var(--el-box-shadow-lighter);
  animation: panelEnter 0.4s ease-out 0.08s backwards;
}

@keyframes panelEnter {
  from {
    opacity: 0;
    transform: translateY(-8px) scale(0.99);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

/* ===== coluna de ações ===== */
.mb8 {
  animation: panelEnter 0.4s ease-out 0.14s backwards;
}

:deep(.mb8 .el-button) {
  transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
}

:deep(.mb8 .el-button:hover:not(:disabled)) {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(var(--el-color-primary-rgb), 0.2);
}

:deep(.mb8 .el-button--danger:hover:not(:disabled)) {
  box-shadow: 0 4px 12px rgba(var(--el-color-danger-rgb), 0.2);
}

/* ===== otimização da tabela ===== */
:deep(.el-table) {
  border-radius: 14px;
  overflow: hidden;
  animation: panelEnter 0.4s ease-out 0.2s backwards;
  box-shadow: var(--el-box-shadow-lighter);
}

:deep(.el-table__header-wrapper th.el-table__cell) {
  background: var(--el-fill-color-lighter) !important;
  font-weight: 600;
  color: var(--el-text-color-primary);
  transition: background 0.2s;
}

:deep(.el-table__body-wrapper .el-table__row) {
  transition: all 0.2s ease;
  animation: rowEnter 0.3s ease-out backwards;
}

:deep(.el-table__body-wrapper .el-table__row:nth-child(1)) { animation-delay: 0.04s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(2)) { animation-delay: 0.08s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(3)) { animation-delay: 0.12s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(4)) { animation-delay: 0.16s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(5)) { animation-delay: 0.20s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(6)) { animation-delay: 0.24s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(7)) { animation-delay: 0.28s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(8)) { animation-delay: 0.32s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(9)) { animation-delay: 0.36s; }
:deep(.el-table__body-wrapper .el-table__row:nth-child(10)) { animation-delay: 0.40s; }

@keyframes rowEnter {
  from {
    opacity: 0;
    transform: translateX(-8px);
  }
  to {
    opacity: 1;
    transform: translateX(0);
  }
}

:deep(.el-table__body-wrapper .el-table__row:hover > td.el-table__cell) {
  background: var(--el-fill-color-light) !important;
}

:deep(.el-table__body-wrapper .el-table__row td.el-table__cell) {
  transition: background 0.2s ease;
}

/* tabela DictTag entrada local */
:deep(.el-table .dict-tag),
:deep(.el-table .dict-text) {
  animation: tagIn 0.3s ease-out backwards;
}

@keyframes tagIn {
  from {
    opacity: 0;
    transform: scale(0.9);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}

/* ===== paginação ===== */
:deep(.pagination-container) {
  animation: panelEnter 0.4s ease-out 0.25s backwards;
}

/* ===== modo escuro ===== */
html.dark .search-panel {
  background: var(--el-bg-color-page);
  border-color: var(--el-border-color);
  box-shadow: var(--el-box-shadow-dark);
}

html.dark :deep(.el-table) {
  box-shadow: var(--el-box-shadow-dark);
}

html.dark :deep(.el-table__header-wrapper th.el-table__cell) {
  background: var(--el-fill-color) !important;
}

html.dark :deep(.el-table__body-wrapper .el-table__row:hover > td.el-table__cell) {
  background: var(--el-fill-color) !important;
}
</style>
