<template>
  <div class="top-right-btn" :style="style">
    <el-row>
      <el-tooltip class="item" effect="dark" :content="showSearch ? 'Ocultar busca' : 'Exibir busca'" placement="top" v-if="search">
        <el-button circle icon="Search" @click="toggleSearch()" style="margin-right: 6px" />
      </el-tooltip>
      <el-tooltip class="item" effect="dark" content="Atualizar" placement="top">
        <el-button circle icon="Refresh" @click="refresh()" style="margin-right: 6px" />
      </el-tooltip>
      <template v-if="showViewSwitch">
        <el-tooltip class="item" effect="dark" :content="viewMode === 'list' ? 'Cartões' : 'Lista'" placement="top">
          <el-button circle :icon="viewMode === 'list' ? List : Grid" @click="handleViewModeChange(viewMode === 'list' ? 'card' : 'list')" :type="viewMode === 'list' ? 'primary' : ''" style="margin-right: 6px" />
        </el-tooltip>
      </template>
      <el-tooltip class="item" effect="dark" content="Colunas" placement="top" v-if="Object.keys(columns).length > 0">
        <el-button circle icon="Menu" @click="showColumn()" v-if="showColumnsType == 'transfer'"/>
        <el-dropdown trigger="click" :hide-on-click="false" style="padding-left: 12px" v-if="showColumnsType == 'checkbox'">
          <el-button circle icon="Menu" />
          <template #dropdown>
            <el-dropdown-menu>
              <!-- Marcar todos/inverte a seleção Botão -->
              <el-dropdown-item>
                <el-checkbox :indeterminate="isIndeterminate" v-model="isChecked" @change="toggleCheckAll"> Colunas exibidas </el-checkbox>
              </el-dropdown-item>
              <div class="check-line"></div>
              <template v-for="(item, key) in columns" :key="item.key">
                <el-dropdown-item>
                  <el-checkbox v-model="item.visible" @change="checkboxChange($event, key)" :label="item.label" />
                </el-dropdown-item>
              </template>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </el-tooltip>
    </el-row>
    <el-dialog :title="title" v-model="open" append-to-body>
      <el-transfer
        :titles="['Exibir', 'Oculto']"
        v-model="value"
        :data="transferData"
        @change="dataChange"
      ></el-transfer>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, nextTick, getCurrentInstance } from 'vue'
import type { TableShowColumns } from '@/types/api/common'
import { List, Grid } from '@element-plus/icons-vue'

const props = defineProps({
  /* define se exibe verifica busca item item */
  showSearch: {
    type: Boolean,
    default: true
  },
  /* Colunas Informações （ array formato 、 objeto formato) */
  columns: {
    type: [Array, Object],
    default: () => ({})
  },
  /* define se exibe verifica busca Ícone */
  search: {
    type: Boolean,
    default: true
  },
  /* Colunas tipo (transfer atravessa vai e volta campo 、caixa de seleção） */
  showColumnsType: {
    type: String,
    default: "checkbox"
  },
  /* direita externo borda distância */
  gutter: {
    type: Number,
    default: 10
  },
  /* define se exibe vídeo imagem Alternar */
  showViewSwitch: {
    type: Boolean,
    default: false
  },
  /* Atual vídeo imagem modo */
  viewMode: {
    type: String,
    default: "list"
  }
})

const emits = defineEmits(['update:showSearch', 'queryTable', 'update:viewMode'])

// exibe oculta dados
const value = ref<number[]>([])
// camada flutuante Título
const title = ref("Exibir/Oculto")
// define se exibe camada flutuante
const open = ref(false)

const style = computed(() => {
  const ret: Record<string, string> = {}
  if (props.gutter) {
    ret.marginRight = `${props.gutter / 2}px`
  }
  return ret
})

function handleViewModeChange(mode: string) {
  emits('update:viewMode', mode)
}

// define se Marcar todos/seleção parcial Status
const isChecked = computed({
  get: () => Array.isArray(props.columns) ? props.columns.every((col: TableShowColumns) => col.visible) : Object.values(props.columns).every((col) => (col as TableShowColumns).visible),
  set: () => {}
})
const isIndeterminate = computed(() => Array.isArray(props.columns) ? props.columns.some((col: TableShowColumns) => col.visible) && !isChecked.value : Object.values(props.columns).some((col) => (col as TableShowColumns).visible) && !isChecked.value)
const transferData = computed(() => Array.isArray(props.columns) ? props.columns.map((item: TableShowColumns, index: number) => ({ key: index, label: item.label })) : Object.keys(props.columns).map((key, index) => ({ key: index, label: props.columns[key].label })))

// Buscar
const { proxy } = getCurrentInstance()!
function toggleSearch(): void {
  let el: HTMLElement | null = proxy!.$el
  let formEl: HTMLElement | null = null
  while ((el = el!.parentElement) && el !== document.body) {
    if ((formEl = el.querySelector('.el-form'))) break
  }
  if (!formEl) return emits('update:showSearch', !props.showSearch)
  animateSearch(formEl, props.showSearch)
}
function animateSearch(el: HTMLElement, isHide: boolean): void {
  const DURATION = 260
  const TRANSITION = 'max-height 0.25s ease, opacity 0.2s ease'
  const clear = () => Object.assign(el.style, { transition: '', maxHeight: '', opacity: '', overflow: '' })
  Object.assign(el.style, { overflow: 'hidden', transition: '' })
  if (isHide) {
    Object.assign(el.style, { maxHeight: el.scrollHeight + 'px', opacity: '1', transition: TRANSITION })
    requestAnimationFrame(() => Object.assign(el.style, { maxHeight: '0', opacity: '0' }))
    setTimeout(() => { emits('update:showSearch', false); clear() }, DURATION)
  } else {
    emits('update:showSearch', true)
    nextTick(() => {
      Object.assign(el.style, { maxHeight: '0', opacity: '0' })
      requestAnimationFrame(() => requestAnimationFrame(() => {
        Object.assign(el.style, { transition: TRANSITION, maxHeight: el.scrollHeight + 'px', opacity: '1' })
      }))
      setTimeout(clear, DURATION)
    })
  }
}

// Atualizar
function refresh(): void {
  emits("queryTable")
}

// Direita Lista elemento mudança
function dataChange(data: number[]): void {
  if (Array.isArray(props.columns)) {
    for (let item in props.columns) {
      const key = props.columns[item].key
      props.columns[item].visible = !data.includes(parseInt(key))
    }
  } else {
    Object.keys(props.columns).forEach((key, index) => {
      props.columns[key].visible = !data.includes(index)
    })
  }
}

// abre Colunas dialog
function showColumn(): void {
  open.value = true
}

if (props.showColumnsType == "transfer") {
  // transfer atravessa vai e volta Colunas inicial Padrão Oculto coluna
  if (Array.isArray(props.columns)) {
    for (let item in props.columns) {
      if (props.columns[item].visible === false) {
        value.value.push(parseInt(item))
      }
    }
  } else {
    Object.keys(props.columns).forEach((key, index) => {
      if (props.columns[key].visible === false) {
        value.value.push(index)
      }
    })
  }
}

// único marca seleciona
function checkboxChange(event: boolean, key: string): void {
  if (Array.isArray(props.columns)) {
    const col = props.columns.filter((item: any) => item.key == key)[0]
    if (col) {
      col.visible = event
    }
  } else {
    props.columns[key].visible = event
  }
}

// Alternar Marcar todos/inverte a seleção
function toggleCheckAll(): void {
  const newValue = !isChecked.value
  if (Array.isArray(props.columns)) {
    props.columns.forEach((col: TableShowColumns) => (col.visible = newValue))
  } else {
    Object.values(props.columns).forEach((col) => ((col as TableShowColumns).visible = newValue))
  }
}
</script>

<style lang='scss' scoped>
:deep(.el-transfer__button) {
  border-radius: 50%;
  display: block;
  margin-left: 0px;
}
:deep(.el-transfer__button:first-child) {
  margin-bottom: 10px;
}
:deep(.el-dropdown-menu__item) {
  line-height: 30px;
  padding: 0 17px;
}
.check-line {
  width: 90%;
  height: 1px;
  background-color: #ccc;
  margin: 3px auto;
}
</style>
