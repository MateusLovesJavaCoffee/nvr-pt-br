<template>
   <div class="app-container page-fade-in">
      <transition name="search-slide">
      <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" class="search-card">
         <el-form-item label="Nome do menu" prop="menuName">
            <el-input
               v-model="queryParams.menuName"
               placeholder="Digite o nome do menu"
               clearable
               style="width: 200px"
               @keyup.enter="handleQuery"
            />
         </el-form-item>
         <el-form-item label="Status" prop="status">
            <el-select v-model="queryParams.status" placeholder="Situação" clearable style="width: 200px">
               <el-option
                  v-for="dict in sys_normal_disable"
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
      </transition>

      <el-row :gutter="10" class="mb8">
         <el-col :span="1.5">
            <el-button
               type="primary"
               plain
               icon="Plus"
               @click="handleAdd"
               v-hasPermi="['system:menu:add']"
            >Novo</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button
               type="warning"
               plain
               icon="Check"
               @click="handleSaveSort"
               v-hasPermi="['system:menu:edit']"
            >Salvar ordem</el-button>
         </el-col>
         <el-col :span="1.5">
            <el-button 
               type="info"
               plain
               icon="Sort"
               @click="toggleExpandAll"
            >Expandir/Recolher</el-button>
         </el-col>
         <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
      </el-row>

      <el-table
         v-if="refreshTable"
         v-loading="loading"
         :data="menuList"
         row-key="menuId"
         :default-expand-all="isExpandAll"
         :tree-props="{ children: 'children', hasChildren: 'hasChildren' }"
         class="menu-table"
      >
         <el-table-column prop="menuName" label="Nome do menu" :show-overflow-tooltip="true" width="220">
            <template #default="scope">
               <svg-icon :icon-class="scope.row.icon" />
               <span class="ml5">{{ scope.row.menuName }}</span>
            </template>
         </el-table-column>
         <el-table-column prop="menuName" label="Tipo" :show-overflow-tooltip="true" width="100">
            <template #default="scope">
               <el-tag v-if="scope.row.menuType === 'M' && scope.row.isFrame === '0'" type="danger" size="small">Link externo</el-tag>
               <el-tag v-else-if="scope.row.menuType === 'M'" type="primary" size="small">Pasta</el-tag>
               <el-tag v-else-if="scope.row.menuType === 'C' && scope.row.isFrame === '0'" type="danger" size="small">Link externo</el-tag>
               <el-tag v-else-if="scope.row.menuType === 'C'" type="success" size="small">Menu</el-tag>
               <el-tag v-else-if="scope.row.menuType === 'F'" type="warning" size="small">Botão</el-tag>
            </template>
         </el-table-column>
         <el-table-column prop="orderNum" label="Ordem" width="200">
            <template #default="scope">
               <el-input-number v-model="scope.row.orderNum" controls-position="right" :min="0" style="width: 88px" />
            </template>
         </el-table-column>
         <el-table-column prop="perms" label="Chave de permissão" :show-overflow-tooltip="true" />
         <el-table-column prop="component" label="Caminho do componente" :show-overflow-tooltip="true" />
         <el-table-column prop="status" label="Status" width="80">
            <template #default="scope">
               <dict-tag :options="sys_normal_disable" :value="scope.row.status" />
            </template>
         </el-table-column>
         <el-table-column label="Ações" align="center" width="210" class-name="small-padding fixed-width">
            <template #default="scope">
               <div class="table-actions">
                  <el-tooltip content="Editar">
                     <el-button type="primary" text bg size="small" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['system:menu:edit']"></el-button>
                  </el-tooltip>
                  <el-tooltip content="Novo">
                     <el-button type="success" text bg size="small" icon="Plus" @click="handleAdd(scope.row)" v-hasPermi="['system:menu:add']"></el-button>
                  </el-tooltip>
                  <el-tooltip content="Excluir">
                     <el-button type="danger" text bg size="small" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['system:menu:remove']"></el-button>
                  </el-tooltip>
               </div>
            </template>
         </el-table-column>
      </el-table>

      <!-- Adicionar ou Editar menu diálogo -->
      <el-dialog :title="title" v-model="open" width="680px" append-to-body class="menu-dialog">
         <el-form ref="menuRef" :model="form" :rules="rules" label-width="150px">
            <el-row>
               <el-col :span="24">
                  <el-form-item label="Menu superior">
                     <el-tree-select
                        v-model="form.parentId"
                        :data="menuOptions"
                        :props="{ value: 'menuId', label: 'menuName', children: 'children' }"
                        value-key="menuId"
                        placeholder="Selecione o menu superior"
                        check-strictly
                     />
                  </el-form-item>
               </el-col>
               <el-col :span="24">
                  <el-form-item label="Tipo de menu" prop="menuType">
                     <el-radio-group v-model="form.menuType">
                        <el-radio value="M">Pasta</el-radio>
                        <el-radio value="C">Menu</el-radio>
                        <el-radio value="F">Botão</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType != 'F'">
                  <el-form-item label="Ícone do menu" prop="icon">
                     <el-popover
                        placement="bottom-start"
                        :width="540"
                        trigger="click"
                     >
                        <template #reference>
                           <el-input v-model="form.icon" placeholder="Clique para escolher o ícone" @blur="showSelectIcon" readonly>
                              <template #prefix>
                                 <svg-icon
                                    v-if="form.icon"
                                    :icon-class="form.icon"
                                    class="el-input__icon"
                                    style="height: 32px;width: 16px;"
                                 />
                                 <el-icon v-else style="height: 32px;width: 16px;"><search /></el-icon>
                              </template>
                           </el-input>
                        </template>
                        <icon-select ref="iconSelectRef" @selected="selected" :active-icon="form.icon" />
                     </el-popover>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="Ordem de exibição" prop="orderNum">
                     <el-input-number v-model="form.orderNum" controls-position="right" :min="0" />
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item label="Nome do menu" prop="menuName">
                     <el-input v-model="form.menuName" placeholder="Digite o nome do menu" />
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType == 'C'">
                  <el-form-item prop="routeName">
                     <template #label>
                        <span>
                           <el-tooltip content="Se ficar em branco, será igual ao caminho da rota. Ex.: caminho `user` → nome `User` (atenção: o router remove rotas de mesmo nome; personalize para garantir unicidade quando necessário)" placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Nome da rota
                        </span>
                     </template>
                     <el-input v-model="form.routeName" placeholder="Digite o nome da rota" />
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType != 'F'">
                  <el-form-item>
                     <template #label>
                        <span>
                           <el-tooltip content="Se for link externo, o caminho deve começar com `http(s)://`começando com " placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>Link externo
                        </span>
                     </template>
                     <el-radio-group v-model="form.isFrame">
                        <el-radio value="0">Sim</el-radio>
                        <el-radio value="1">Não</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType != 'F'">
                  <el-form-item prop="path">
                     <template #label>
                        <span>
                           <el-tooltip content="Caminho da rota, ex.: `user`. Para abrir um endereço externo internamente, use `http(s)://`começando com " placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Caminho da rota
                        </span>
                     </template>
                     <el-input v-model="form.path" placeholder="Digite o caminho da rota" />
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType == 'C'">
                  <el-form-item prop="component">
                     <template #label>
                        <span>
                           <el-tooltip content="Caminho do componente, ex.: `system/user/index`, por padrão em `views`" placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Caminho do componente
                        </span>
                     </template>
                     <el-input v-model="form.component" placeholder="Digite o caminho do componente" />
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType != 'M'">
                  <el-form-item>
                     <el-input v-model="form.perms" placeholder="Digite a chave de permissão" maxlength="100" />
                     <template #label>
                        <span>
                           <el-tooltip content="Chave de permissão definida no controlador, ex.: @PreAuthorize(`@ss.hasPermi('system:user:list')`)" placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Chave de permissão
                        </span>
                     </template>
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType == 'C'">
                  <el-form-item>
                     <el-input v-model="form.query" placeholder="Digite os parâmetros da rota" maxlength="255" />
                     <template #label>
                        <span>
                           <el-tooltip content='Parâmetros padrão da rota, ex.: `{"id": 1, "name": "ry"}`' placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Parâmetros da rota
                        </span>
                     </template>
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType == 'C'">
                  <el-form-item>
                     <template #label>
                        <span>
                           <el-tooltip content="Se sim, será mantido em `keep-alive` — precisa coincidir com o `name` do componente e com o caminho" placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Manter em cache
                        </span>
                     </template>
                     <el-radio-group v-model="form.isCache">
                        <el-radio value="0">Em cache</el-radio>
                        <el-radio value="1">Sem cache</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
               <el-col :span="12" v-if="form.menuType != 'F'">
                  <el-form-item>
                     <template #label>
                        <span>
                           <el-tooltip content="Se oculto, a rota não aparece no menu lateral, mas continua acessível" placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Exibição
                        </span>
                     </template>
                     <el-radio-group v-model="form.visible">
                        <el-radio
                           v-for="dict in sys_show_hide"
                           :key="dict.value"
                           :value="dict.value"
                        >{{ dict.label }}</el-radio>
                     </el-radio-group>
                  </el-form-item>
               </el-col>
               <el-col :span="12">
                  <el-form-item>
                     <template #label>
                        <span>
                           <el-tooltip content="Se inativo, a rota não aparece no menu lateral e fica inacessível" placement="top">
                              <el-icon><question-filled /></el-icon>
                           </el-tooltip>
                           Situação
                        </span>
                     </template>
                     <el-radio-group v-model="form.status">
                        <el-radio
                           v-for="dict in sys_normal_disable"
                           :key="dict.value"
                           :value="dict.value"
                        >{{ dict.label }}</el-radio>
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
   </div>
</template>

<script setup lang="ts" name="Menu">
import { addMenu, delMenu, getMenu, listMenu, updateMenu, updateMenuSort, } from "@/api/system/menu"
import SvgIcon from "@/components/SvgIcon/index.vue"
import IconSelect from "@/components/IconSelect/index.vue"
import type { SysMenu, MenuQueryParams } from '@/types/api/system/menu'

const { proxy } = getCurrentInstance()
const { sys_show_hide, sys_normal_disable } = proxy.useDict("sys_show_hide", "sys_normal_disable")

const menuList = ref<any[]>([])
const open = ref<boolean>(false)
const loading = ref<boolean>(true)
const showSearch = ref<boolean>(true)
const title = ref<string>("")
const menuOptions = ref<any[]>([])
const isExpandAll = ref<boolean>(false)
const refreshTable = ref<boolean>(true)
const iconSelectRef = ref<any | null>(null)
const originalOrders = ref<Record<number, number>>({})

const data = reactive({
  form: {} as SysMenu,
  queryParams: {
    menuName: undefined,
    visible: undefined
  } as MenuQueryParams,
  rules: {
    menuName: [{ required: true, message: "O nome do menu é obrigatório", trigger: "blur" }],
    orderNum: [{ required: true, message: "A ordem do menu é obrigatória", trigger: "blur" }],
    path: [{ required: true, message: "O caminho da rota é obrigatório", trigger: "blur" }]
  },
})

const { queryParams, form, rules } = toRefs(data)

/** consulta a lista de menus */
function getList() {
  loading.value = true
  listMenu(queryParams.value).then(response => {
    menuList.value = proxy.handleTree(response.data, "menuId")
    recordOriginalOrders(menuList.value)
    loading.value = false
  })
}

/** consulta a árvore suspensa de menus */
function getTreeselect() {
  menuOptions.value = []
  listMenu().then(response => {
    const menu = { menuId: 0, menuName: "Categoria principal", children: [] }
    menu.children = proxy.handleTree(response.data, "menuId")
    menuOptions.value.push(menu)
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
    menuId: undefined,
    parentId: 0,
    menuName: undefined,
    icon: undefined,
    menuType: "M",
    orderNum: undefined,
    isFrame: "1",
    isCache: "0",
    visible: "0",
    status: "0"
  }
  proxy.resetForm("menuRef")
}

/** exibição lista suspensa Ícone */
function showSelectIcon() {
  iconSelectRef.value?.reset()
}

/** Escolher ícone */
function selected(name: string) {
  form.value.icon = name
}

/** ação do botão Buscar */
function handleQuery() {
  getList()
}

/** ação do botão Redefinir */
function resetQuery() {
  proxy.resetForm("queryRef")
  handleQuery()
}

/** ação do botão Novo */
function handleAdd(row?: SysMenu) {
  reset()
  getTreeselect()
  if (row != null && row.menuId) {
    form.value.parentId = row.menuId
  } else {
    form.value.parentId = 0
  }
  open.value = true
  title.value = "Novo menu"
}

/** Expandir/ação de recolher */
function toggleExpandAll() {
  refreshTable.value = false
  isExpandAll.value = !isExpandAll.value
  nextTick(() => {
    refreshTable.value = true
  })
}

/** ação do botão Editar */
async function handleUpdate(row: SysMenu) {
  reset()
  await getTreeselect()
  getMenu(row.menuId!).then(response => {
    form.value = response.data!
    open.value = true
    title.value = "Editar menu"
  })
}

/** botão Enviar */
function submitForm() {
  proxy.$refs["menuRef"].validate((valid: boolean) => {
    if (valid) {
      if (form.value.menuId != undefined) {
        updateMenu(form.value).then(() => {
          proxy.$modal.msgSuccess("Alterado com sucesso")
          open.value = false
          getList()
        })
      } else {
        addMenu(form.value).then(() => {
          proxy.$modal.msgSuccess("Cadastrado com sucesso")
          open.value = false
          getList()
        })
      }
    }
  })
}

/** registra recursivamente a ordem original */
function recordOriginalOrders(list: SysMenu[]) {
  list.forEach(item => {
    originalOrders.value[item.menuId] = item.orderNum
    if (item.children && item.children.length) {
      recordOriginalOrders(item.children)
    }
  })
}

/** Salvar ordem */
function handleSaveSort() {
  const changedMenuIds: number[] = []
  const changedOrderNums: number[] = []
  const collectChanged = (list: SysMenu[]) => {
    list.forEach(item => {
      if (String(originalOrders.value[item.menuId!]) !== String(item.orderNum)) {
        changedMenuIds.push(item.menuId!)
        changedOrderNums.push(item.orderNum!)
      }
      if (item.children && item.children.length) {
        collectChanged(item.children)
      }
    })
  }
  collectChanged(menuList.value)
  if (changedMenuIds.length === 0) {
   proxy.$modal.msgWarning("Nenhuma alteração de ordem")
    return
  }
  updateMenuSort({ menuIds: changedMenuIds.join(","), orderNums: changedOrderNums.join(",") }).then(() => {
   proxy.$modal.msgSuccess("Ordem salva")
    recordOriginalOrders(menuList.value)
  })
}

/** ação do botão Excluir */
function handleDelete(row: SysMenu) {
  proxy.$modal.confirm('Confirma a exclusão de "' + row.menuName + '"?').then(function() {
    return delMenu(row.menuId!)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess("Excluído com sucesso")
  }).catch(() => {})
}

getList()
</script>


<style lang="scss" scoped>
.page-fade-in {
  animation: pageFadeIn 0.5s ease both;
}

.search-card {
  background: var(--el-bg-color-overlay);
  border: 1px solid var(--el-border-color-extra-light);
  border-radius: 10px;
  padding: 16px 20px 0;
  margin-bottom: 12px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
  transition: all 0.3s ease;

  &:hover {
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.06);
    border-color: var(--el-border-color-light);
  }

  :deep(.el-input__wrapper),
  :deep(.el-select .el-input__wrapper) {
    transition: box-shadow 0.25s ease;

    &.is-focus {
      box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
    }
  }

  .el-button {
    transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);

    &:hover {
      transform: translateY(-2px);

      .el-icon {
        transform: rotate(-10deg) scale(1.1);
      }
    }

    &:active {
      transform: translateY(0) scale(0.98);
    }
  }
}

.search-slide-enter-active,
.search-slide-leave-active {
  transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
  transform-origin: top center;
}

.search-slide-enter-from,
.search-slide-leave-to {
  opacity: 0;
  transform: translateY(-12px) scale(0.98);
}

.mb8 {
  align-items: center;

  .el-button {
    transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);

    &:hover {
      transform: translateY(-2px);
      box-shadow: 0 4px 10px rgba(0, 0, 0, 0.08);
    }

    &:active {
      transform: translateY(0) scale(0.97);
    }
  }
}

.menu-table {
  border-radius: 10px;
  overflow: hidden;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
  transition: box-shadow 0.3s ease;

  &:hover {
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.06);
  }

  :deep(.el-table__row) {
    animation: fadeInUp 0.4s ease both;

    @for $i from 1 through 30 {
      &:nth-child(#{$i}) {
        animation-delay: $i * 0.04s;
      }
    }

    td {
      transition: background-color 0.2s ease;
    }

    &:hover td {
      background-color: var(--el-fill-color-light) !important;
    }
  }

  :deep(.el-table__expand-icon) {
    transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);

    &:hover {
      transform: scale(1.2);
      color: var(--el-color-primary);
    }
  }

  :deep(.el-table__expand-icon--expanded) {
    transform: rotate(90deg);

    &:hover {
      transform: rotate(90deg) scale(1.2);
    }
  }

  :deep(.el-input-number) {
    transition: transform 0.2s ease;

    &:hover {
      transform: scale(1.05);
    }
  }

  :deep(.dict-tag) {
    display: inline-block;
    transition: transform 0.25s ease;

    &:hover {
      transform: scale(1.08);
    }
  }

  :deep(.el-tag) {
    transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);

    &:hover {
      transform: scale(1.1);
    }
  }

  :deep(.svg-icon) {
    transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
    display: inline-block;
  }

  :deep(td:hover .svg-icon) {
    transform: rotate(-10deg) scale(1.15);
    color: var(--el-color-primary);
  }

  .op-btn {
    transition: all 0.2s ease;

    &:hover {
      transform: translateY(-1px);

      .el-icon {
        transform: rotate(-8deg) scale(1.15);
      }
    }

    &:active {
      transform: scale(0.95);
    }
  }

  .op-btn-del {
    &:hover {
      color: var(--el-color-danger);

      .el-icon {
        animation: shake 0.4s ease both;
      }
    }
  }
}

.menu-dialog {
  :deep(.el-dialog) {
    border-radius: 12px;
    background: var(--el-bg-color-overlay);
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
    animation: dialogScaleIn 0.3s cubic-bezier(0.34, 1.56, 0.64, 1) both;

    .el-dialog__header {
      margin-right: 0;
      padding-bottom: 16px;
      border-bottom: 1px solid var(--el-border-color-extra-light);
      font-weight: 600;
    }

    .el-dialog__body {
      padding: 20px 24px 8px;
    }

    .el-dialog__footer {
      padding-top: 16px;
      border-top: 1px solid var(--el-border-color-extra-light);

      .el-button {
        transition: all 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);

        &:hover {
          transform: translateY(-2px);
        }

        &:active {
          transform: translateY(0) scale(0.97);
        }
      }
    }
  }

  :deep(.el-form-item) {
    transition: all 0.2s ease;

    &:hover {
      .el-form-item__label {
        color: var(--el-color-primary);
      }
    }

    .el-input__wrapper,
    .el-textarea__inner {
      transition: box-shadow 0.25s ease;

      &.is-focus,
      &:focus {
        box-shadow: 0 0 0 1px var(--el-color-primary) inset, 0 0 0 3px var(--el-color-primary-light-8);
      }
    }

    .el-icon {
      transition: transform 0.25s ease;
      cursor: help;

      &:hover {
        transform: rotate(15deg) scale(1.2);
        color: var(--el-color-primary);
      }
    }
  }

  :deep(.el-input[readonly]) {
    transition: transform 0.2s ease;

    &:hover {
      transform: scale(1.02);
    }
  }
}

@keyframes pageFadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translate3d(0, 10px, 0);
  }
  to {
    opacity: 1;
    transform: translate3d(0, 0, 0);
  }
}

@keyframes dialogScaleIn {
  from {
    opacity: 0;
    transform: scale(0.95);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}

@keyframes shake {
  0%, 100% {
    transform: rotate(0);
  }
  20% {
    transform: rotate(-12deg);
  }
  40% {
    transform: rotate(10deg);
  }
  60% {
    transform: rotate(-8deg);
  }
  80% {
    transform: rotate(6deg);
  }
}

@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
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
</style>
