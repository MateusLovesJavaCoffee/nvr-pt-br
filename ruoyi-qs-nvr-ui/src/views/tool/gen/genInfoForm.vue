<template>
  <el-form ref="genInfoForm" :model="info" :rules="rules" label-width="150px">
    <el-row>
      <el-col :span="12">
        <el-form-item prop="tplCategory">
          <template #label>Modelo de geração</template>
          <el-select v-model="info.tplCategory" @change="tplSelectChange">
            <el-option label="Tabela simples (CRUD)" value="crud" />
            <el-option label="Tabela em árvore (CRUD)" value="tree" />
            <el-option label="Tabela mestre-detalhe (CRUD)" value="sub" />
          </el-select>
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item prop="tplWebType">
          <template #label>Tipo de front-end</template>
          <el-select v-model="info.tplWebType">
            <el-option label="Vue2 Element UI Modelo" value="element-ui" />
            <el-option label="Vue3 Element Plus Modelo" value="element-plus" />
            <el-option label="Vue3 Element Plus TypeScript Modelo" value="element-plus-typescript" />
          </el-select>
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item prop="packageName">
          <template #label>
            Pacote de destino
            <el-tooltip content="Em qual java gerar, por exemplo  com.ruoyi.system" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-input v-model="info.packageName" />
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item prop="moduleName">
          <template #label>
            Nome do módulo
            <el-tooltip content="equivale ao nome do subsistema, por exemplo  system" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-input v-model="info.moduleName" />
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item prop="businessName">
          <template #label>
            Nome da funcionalidade
            <el-tooltip content="nome da funcionalidade em inglês, por exemplo  user" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-input v-model="info.businessName" />
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item prop="functionName">
          <template #label>
            Descrição da funcionalidade
            <el-tooltip content="usado como descrição da classe, por exemplo  Usuário" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-input v-model="info.functionName" />
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item prop="genType">
          <template #label>
            Forma de geração
            <el-tooltip content="Por padrão, zip baixa um .zip; também é possível definir um caminho" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-radio v-model="info.genType" value="0">zip Arquivo .zip</el-radio>
          <el-radio v-model="info.genType" value="1">Caminho personalizado</el-radio>
        </el-form-item>
      </el-col>

      <el-col :span="12">
        <el-form-item>
          <template #label>
            Menu superior
            <el-tooltip content="atribuído ao menu indicado, por exemplo  Sistema" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-tree-select
            v-model="info.parentMenuId"
            :data="menuOptions"
            :props="{ value: 'menuId', label: 'menuName', children: 'children' }"
            value-key="menuId"
            placeholder="Selecione o menu do sistema"
            check-strictly
          />
        </el-form-item>
      </el-col>

      <el-col :span="24" v-if="info.genType == '1'">
        <el-form-item prop="genPath">
          <template #label>
            Caminho personalizado
            <el-tooltip content="Informe o caminho absoluto no disco; em branco, gera no Web atual" placement="top">
              <el-icon><question-filled /></el-icon>
            </el-tooltip>
          </template>
          <el-input v-model="info.genPath">
            <template #append>
              <el-dropdown>
                <el-button type="primary">
                  Caminhos recentes
                  <i class="el-icon-arrow-down el-icon--right"></i>
                </el-button>
                <template #dropdown>
                  <el-dropdown-menu>
                    <el-dropdown-item @click="info.genPath = '/'">Restaurar o caminho padrão de geração</el-dropdown-item>
                  </el-dropdown-menu>
                </template>
              </el-dropdown>
            </template>
          </el-input>
        </el-form-item>
      </el-col>
    </el-row>
    
    <template v-if="info.tplCategory == 'tree'">
      <h4 class="form-header">Outras informações</h4>
      <el-row v-show="info.tplCategory == 'tree'">
        <el-col :span="12">
          <el-form-item>
            <template #label>
              Campo de código da árvore
              <el-tooltip content="Campo de código exibido na árvore,  ex.: dept_id" placement="top">
                <el-icon><question-filled /></el-icon>
              </el-tooltip>
            </template>
            <el-select v-model="info.treeCode" placeholder="Selecione">
              <el-option
                v-for="(column, index) in info.columns"
                :key="index"
                :label="column.columnName + '：' + column.columnComment"
                :value="column.columnName"
              ></el-option>
            </el-select>
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item>
            <template #label>
              Campo de código do pai
              <el-tooltip content="Campo de código do pai exibido na árvore,  ex.: parent_Id" placement="top">
                <el-icon><question-filled /></el-icon>
              </el-tooltip>
            </template>
            <el-select v-model="info.treeParentCode" placeholder="Selecione">
              <el-option
                v-for="(column, index) in info.columns"
                :key="index"
                :label="column.columnName + '：' + column.columnComment"
                :value="column.columnName"
              ></el-option>
            </el-select>
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item>
            <template #label>
              Campo de nome da árvore
              <el-tooltip content="Campo de nome exibido no nó,  ex.: dept_name" placement="top">
                <el-icon><question-filled /></el-icon>
              </el-tooltip>
            </template>
            <el-select v-model="info.treeName" placeholder="Selecione">
              <el-option
                v-for="(column, index) in info.columns"
                :key="index"
                :label="column.columnName + '：' + column.columnComment"
                :value="column.columnName"
              ></el-option>
            </el-select>
          </el-form-item>
        </el-col>
      </el-row>
    </template>

    <template v-if="info.tplCategory == 'sub'">
      <h4 class="form-header">Relacionamento</h4>
      <el-row>
        <el-col :span="12">
          <el-form-item>
            <template #label>
              Tabela filha relacionada
              <el-tooltip content="Nome da tabela filha relacionada,  ex.: sys_user" placement="top">
                <el-icon><question-filled /></el-icon>
              </el-tooltip>
            </template>
            <el-select v-model="info.subTableName" placeholder="Selecione" @change="subSelectChange">
              <el-option
                v-for="(table, index) in tables"
                :key="index"
                :label="table.tableName + '：' + table.tableComment"
                :value="table.tableName"
              ></el-option>
            </el-select>
          </el-form-item>
        </el-col>
        <el-col :span="12">
          <el-form-item>
            <template #label>
              Chave estrangeira da tabela filha
              <el-tooltip content="Nome da chave estrangeira da tabela filha,  ex.: user_id" placement="top">
                <el-icon><question-filled /></el-icon>
              </el-tooltip>
            </template>
            <el-select v-model="info.subTableFkName" placeholder="Selecione">
              <el-option
                v-for="(column, index) in subColumns"
                :key="index"
                :label="column.columnName + '：' + column.columnComment"
                :value="column.columnName"
              ></el-option>
            </el-select>
          </el-form-item>
        </el-col>
      </el-row>
    </template>

  </el-form>
</template>

<script setup lang="ts">
import { listMenu } from "@/api/system/menu"

const subColumns = ref([])
const menuOptions = ref([])
const { proxy } = getCurrentInstance()

const props = defineProps({
  info: {
    type: Object,
    default: null
  },
  tables: {
    type: Array,
    default: null
  }
})

// validação do formulário
const rules = ref({
  tplCategory: [{ required: true, message: "Selecione o modelo de geração", trigger: "blur" }],
  packageName: [{ required: true, message: "Digite o pacote de destino", trigger: "blur" }],
  moduleName: [{ required: true, message: "Digite o nome do módulo", trigger: "blur" }],
  businessName: [{ required: true, message: "Digite o nome da funcionalidade", trigger: "blur" }],
  functionName: [{ required: true, message: "Digite a descrição da funcionalidade", trigger: "blur" }]
})

function subSelectChange(value: string): void {
  if (props.info) {
    props.info.subTableFkName = ""
  }
}

function tplSelectChange(value: string): void {
  if (value !== "sub" && props.info) {
    props.info.subTableName = ""
    props.info.subTableFkName = ""
  }
}

function setSubTableColumns(value: string): void {
  for (const item of props.tables || []) {
    const name = item.tableName
    if (value === name) {
      subColumns.value = item.columns || []
      break
    }
  }
}

/** consulta a árvore suspensa de menus */
function getMenuTreeselect(): void {
  listMenu().then(response => {
    menuOptions.value = proxy.handleTree(response.data, "menuId")
  })
}

onMounted(() => {
  getMenuTreeselect()
})

watch(() => props.info?.subTableName, (val: string) => {
  if (val) {
    setSubTableColumns(val)
  }
})

watch(() => props.info?.tplWebType, (val: string) => {
  if (val === '' && props.info) {
    props.info.tplWebType = "element-plus"
  }
})
</script>
