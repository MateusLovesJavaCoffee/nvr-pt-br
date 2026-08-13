<template>
  <el-form ref="basicInfoForm" :model="info" :rules="rules" label-width="150px">
    <el-row>
      <el-col :span="12">
        <el-form-item label="Nome da tabela" prop="tableName">
          <el-input placeholder="Digite o nome do repositório" v-model="info.tableName" />
        </el-form-item>
      </el-col>
      <el-col :span="12">
        <el-form-item label="Descrição da tabela" prop="tableComment">
          <el-input placeholder="Digite" v-model="info.tableComment" />
        </el-form-item>
      </el-col>
      <el-col :span="12">
        <el-form-item label="Nome da classe de entidade" prop="className">
          <el-input placeholder="Digite" v-model="info.className" />
        </el-form-item>
      </el-col>
      <el-col :span="12">
        <el-form-item label="Autor" prop="functionAuthor">
          <el-input placeholder="Digite" v-model="info.functionAuthor" />
        </el-form-item>
      </el-col>
      <el-col :span="24">
        <el-form-item label="Observação" prop="remark">
          <el-input type="textarea" :rows="3" v-model="info.remark"></el-input>
        </el-form-item>
      </el-col>
    </el-row>
  </el-form>
</template>

<script setup lang="ts">
defineProps({
  info: {
    type: Object,
    default: null
  }
})

// validação do formulário
const rules = ref({
  tableName: [{ required: true, message: "Digite o nome da tabela", trigger: "blur" }],
  tableComment: [{ required: true, message: "Digite a descrição da tabela", trigger: "blur" }],
  className: [{ required: true, message: "Digite o nome da classe de entidade", trigger: "blur" }],
  functionAuthor: [{ required: true, message: "Digite o autor", trigger: "blur" }]
})
</script>
