<template>
  <el-card>
    <el-tabs v-model="activeName">
      <el-tab-pane label="Informações básicas" name="basic">
        <basic-info-form ref="basicInfo" :info="info" />
      </el-tab-pane>
      <el-tab-pane label="Campos" name="columnInfo">
        <el-table border ref="dragTable" :data="columns" row-key="columnId" :max-height="tableHeight">
          <el-table-column label="Nº" type="index" min-width="5%" class-name="allowDrag"/>
          <el-table-column label="Coluna" prop="columnName" min-width="10%" :show-overflow-tooltip="true" class-name="allowDrag"/>
          <el-table-column label="Descrição" min-width="10%">
            <template #default="scope">
              <el-input v-model="scope.row.columnComment"></el-input>
            </template>
          </el-table-column>
          <el-table-column
            label="Tipo no banco"
            prop="columnType"
            min-width="10%"
            :show-overflow-tooltip="true"
          />
          <el-table-column label="Java Tipo" min-width="11%">
            <template #default="scope">
              <el-select v-model="scope.row.javaType">
                <el-option label="Long" value="Long" />
                <el-option label="String" value="String" />
                <el-option label="Integer" value="Integer" />
                <el-option label="Double" value="Double" />
                <el-option label="BigDecimal" value="BigDecimal" />
                <el-option label="Date" value="Date" />
                <el-option label="Boolean" value="Boolean" />
              </el-select>
            </template>
          </el-table-column>
          <el-table-column label="java Propriedade" min-width="10%">
            <template #default="scope">
              <el-input v-model="scope.row.javaField"></el-input>
            </template>
          </el-table-column>

          <el-table-column label="Inserir" min-width="5%">
            <template #default="scope">
              <el-checkbox true-value="1" false-value="0" v-model="scope.row.isInsert"></el-checkbox>
            </template>
          </el-table-column>
          <el-table-column label="Editar" min-width="5%">
            <template #default="scope">
              <el-checkbox true-value="1" false-value="0" v-model="scope.row.isEdit"></el-checkbox>
            </template>
          </el-table-column>
          <el-table-column label="Lista" min-width="5%">
            <template #default="scope">
              <el-checkbox true-value="1" false-value="0" v-model="scope.row.isList"></el-checkbox>
            </template>
          </el-table-column>
          <el-table-column label="Buscar" min-width="5%">
            <template #default="scope">
              <el-checkbox true-value="1" false-value="0" v-model="scope.row.isQuery"></el-checkbox>
            </template>
          </el-table-column>
          <el-table-column label="Tipo de busca" min-width="10%">
            <template #default="scope">
              <el-select v-model="scope.row.queryType">
                <el-option label="=" value="EQ" />
                <el-option label="!=" value="NE" />
                <el-option label=">" value="GT" />
                <el-option label=">=" value="GTE" />
                <el-option label="<" value="LT" />
                <el-option label="<=" value="LTE" />
                <el-option label="LIKE" value="LIKE" />
                <el-option label="BETWEEN" value="BETWEEN" />
              </el-select>
            </template>
          </el-table-column>
          <el-table-column label="Obrigatório" min-width="5%">
            <template #default="scope">
              <el-checkbox true-value="1" false-value="0" v-model="scope.row.isRequired"></el-checkbox>
            </template>
          </el-table-column>
          <el-table-column label="Componente" min-width="12%">
            <template #default="scope">
              <el-select v-model="scope.row.htmlType">
                <el-option label="Campo de texto" value="input" />
                <el-option label="Área de texto" value="textarea" />
                <el-option label="Lista suspensa" value="select" />
                <el-option label="Botão de opção" value="radio" />
                <el-option label="Caixa de seleção" value="checkbox" />
                <el-option label="Seletor de data" value="datetime" />
                <el-option label="Upload de imagem" value="imageUpload" />
                <el-option label="Upload de arquivo" value="fileUpload" />
                <el-option label="Editor de texto rico" value="editor" />
              </el-select>
            </template>
          </el-table-column>
          <el-table-column label="Tipo de dicionário" min-width="12%">
            <template #default="scope">
              <el-select v-model="scope.row.dictType" clearable filterable placeholder="Selecione">
                <el-option
                  v-for="dict in dictOptions"
                  :key="dict.dictType"
                  :label="dict.dictName"
                  :value="dict.dictType">
                  <span style="float: left">{{ dict.dictName }}</span>
                  <span style="float: right; color: #8492a6; font-size: 13px">{{ dict.dictType }}</span>
              </el-option>
              </el-select>
            </template>
          </el-table-column>
        </el-table>
      </el-tab-pane>
      <el-tab-pane label="Configuração da geração" name="genInfo">
        <gen-info-form ref="genInfo" :info="info" :tables="tables" />
      </el-tab-pane>
    </el-tabs>
    <el-form label-width="150px">
      <div style="text-align: center;margin-left:-100px;margin-top:10px;">
        <el-button type="primary" @click="submitForm()">Enviar</el-button>
        <el-button @click="close()">Voltar</el-button>
      </div>
    </el-form>
  </el-card>
</template>

<script setup lang="ts" name="GenEdit">
import { getGenTable, updateGenTable } from "@/api/tool/gen"
import { optionselect as getDictOptionselect } from "@/api/system/dict/type"
import type { GenTableInfoResult } from '@/types/api/tool/gen'
import BasicInfoForm from "./basicInfoForm.vue"
import GenInfoForm from "./genInfoForm.vue"
import Sortable from 'sortablejs'

const route = useRoute()
const { proxy } = getCurrentInstance()

const activeName = ref<string>("columnInfo")
const tableHeight = ref<string>(document.documentElement.scrollHeight - 245 + "px")
const tables = ref<any[]>([])
const columns = ref<any[]>([])
const dictOptions = ref<any[]>([])
const info = ref<Record<string, any>>({})

/** botão Enviar */
function submitForm(): void {
  const basicForm = proxy.$refs.basicInfo.$refs.basicInfoForm
  const genForm = proxy.$refs.genInfo.$refs.genInfoForm
  Promise.all([basicForm, genForm].map(getFormPromise)).then(res => {
    const validateResult = res.every(item => !!item)
    if (validateResult) {
      const genTable = Object.assign({}, info.value)
      genTable.columns = columns.value
      genTable.params = {
        treeCode: info.value.treeCode,
        treeName: info.value.treeName,
        treeParentCode: info.value.treeParentCode,
        parentMenuId: info.value.parentMenuId
      }
      updateGenTable(genTable).then(res => {
        proxy.$modal.msgSuccess(res.msg)
        if (res.code === 200) {
          close()
        }
      })
    } else {
      proxy.$modal.msgError("O formulário tem erros. Revise os dados informados.")
    }
  })
}

function getFormPromise(form: any): Promise<boolean> {
  return new Promise(resolve => {
    form.validate((res: boolean) => {
      resolve(res)
    })
  })
}

function close(): void {
  const obj = { path: "/tool/gen", query: { t: Date.now(), pageNum: route.query.pageNum } }
  proxy.$tab.closeOpenPage(obj)
}

(() => {
  const tableId = route.params && route.params.tableId
  if (tableId) {
    // Obter tabela Detalhes Informações
    getGenTable(Number(tableId)).then(res => {
      const data = res.data as GenTableInfoResult
      columns.value = data.rows
      info.value = data.info
      tables.value = data.tables
    })
    /** Buscar dicionário lista suspensa Lista */
    getDictOptionselect().then(response => {
      dictOptions.value = response.data
    })
  }
})()

// ordenação por arraste
onMounted(() => {
  const element = document.querySelector('.el-table__body > tbody')
  if (element) {
    Sortable.create(element as HTMLElement, {
      //@ts-ignore
      handle: ".allowDrag",
      onEnd: (evt) => {
        const targetRow = columns.value.splice(evt.oldIndex!, 1)[0]
        columns.value.splice(evt.newIndex!, 0, targetRow)
        for (const index in columns.value) {
          columns.value[index].sort = parseInt(index) + 1
        }
      }
    })
  }
})
</script>
