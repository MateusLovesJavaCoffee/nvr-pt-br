<template>
  <el-dialog title="Detalhes do log de operação" v-model="dialogVisible" width="780px" append-to-body @close="$emit('update:visible', false)">
    <div class="detail-wrap">
      <!-- Informações básicas -->
      <div class="detail-card">
        <div class="detail-card-title"><el-icon><InfoFilled /></el-icon> Informações básicas</div>
        <el-row class="detail-row">
          <el-col :span="12">
            <div class="detail-item"><span class="detail-label">Módulo</span><span class="detail-value">{{ form.title }}</span></div>
          </el-col>
          <el-col :span="12">
            <div class="detail-item"><span class="detail-label">Tipo de operação</span><span class="detail-value">{{ typeLabel }}</span></div>
          </el-col>
        </el-row>
        <el-row class="detail-row">
          <el-col :span="12">
            <div class="detail-item"><span class="detail-label">Data da operação</span><span class="detail-value">{{ form.operTime }}</span></div>
          </el-col>
          <el-col :span="12">
            <div class="detail-item">
              <span class="detail-label">Status da execução</span>
              <el-tag v-if="form.status === 0" type="success" size="small">Normal</el-tag>
              <el-tag v-else type="danger" size="small">Falha</el-tag>
            </div>
          </el-col>
        </el-row>
      </div>

      <!-- Operador -->
      <div class="detail-card">
        <div class="detail-card-title"><el-icon><User /></el-icon> Operador</div>
        <el-row class="detail-row">
          <el-col :span="12">
            <div class="detail-item"><span class="detail-label">Operador</span><span class="detail-value">{{ form.operName }}</span></div>
          </el-col>
          <el-col :span="12" v-if="form.deptName">
            <div class="detail-item"><span class="detail-label">Departamento</span><span class="detail-value">{{ form.deptName }}</span></div>
          </el-col>
        </el-row>
        <el-row class="detail-row">
          <el-col :span="24">
            <div class="detail-item">
              <span class="detail-label">Endereço da operação</span>
              <span class="detail-value">{{ form.operIp }}&nbsp;&nbsp;<span class="detail-location">{{ form.operLocation }}</span></span>
            </div>
          </el-col>
        </el-row>
      </div>

      <!-- Requisição -->
      <div class="detail-card">
        <div class="detail-card-title"><el-icon><Sort /></el-icon> Requisição</div>
        <el-row class="detail-row">
          <el-col :span="24">
            <div class="detail-item">
              <span class="detail-label">Endereço da requisição</span>
              <span class="detail-value">
                <span :class="'method-tag method-' + form.requestMethod">{{ form.requestMethod }}</span>
                {{ form.operUrl }}
              </span>
            </div>
          </el-col>
        </el-row>
        <el-row class="detail-row">
          <el-col :span="24">
            <div class="detail-item"><span class="detail-label">Método</span><span class="detail-value mono">{{ form.method }}</span></div>
          </el-col>
        </el-row>
        <el-row class="detail-row">
          <el-col :span="12">
            <div class="detail-item"><span class="detail-label">Duração</span><span class="detail-value">{{ form.costTime }} ms</span></div>
          </el-col>
        </el-row>
      </div>

      <!-- Parâmetros da requisição -->
      <div class="detail-card">
        <div class="detail-card-title"><el-icon><Upload /></el-icon> Parâmetros da requisição</div>
        <div class="code-body">
          <div class="code-wrap">
            <div class="code-action">
              <el-button size="small" :icon="CopyDocument" @click="copyText(form.operParam)">Copiar</el-button>
            </div>
            <pre class="code-pre">{{ formatJson(form.operParam) }}</pre>
          </div>
        </div>
      </div>

      <!-- Resposta -->
      <div class="detail-card">
        <div class="detail-card-title"><el-icon><Download /></el-icon> Resposta</div>
        <div class="code-body">
          <div class="code-wrap">
            <div class="code-action">
              <el-button size="small" :icon="CopyDocument" @click="copyText(form.jsonResult)">Copiar</el-button>
            </div>
            <pre class="code-pre">{{ formatJson(form.jsonResult) }}</pre>
          </div>
        </div>
      </div>

      <!-- Detalhes do erro -->
      <div class="detail-card" v-if="form.status !== 0">
        <div class="detail-card-title error-title"><el-icon><Warning /></el-icon> Detalhes do erro</div>
        <div class="error-body">
          <div class="error-msg">{{ form.errorMsg }}</div>
        </div>
      </div>

    </div>
  </el-dialog>
</template>

<script setup lang="ts">
const { proxy } = getCurrentInstance()
import type { SysOperLog } from '@/types/api/monitor/operlog'

const props = defineProps<{
  visible: boolean
  row: SysOperLog
}>()

const emit = defineEmits<{(e: 'update:visible', val: boolean): void}>()

const dialogVisible = computed({
  get: () => props.visible,
  set: (val: boolean) => emit('update:visible', val)
})

const { sys_oper_type } = proxy.useDict('sys_oper_type')

const form = computed<SysOperLog>(() => props.row || {})
const typeLabel = computed<string>(() => proxy.selectDictLabel(sys_oper_type.value, form.value.businessType) || '-')

function formatJson(str?: string): string {
  if (!str) return '(sem dados)'
  try { return JSON.stringify(JSON.parse(str), null, 2) } catch { return str }
}

function copyText(str?: string): void {
  const text = formatJson(str)
  if (navigator.clipboard) {
    navigator.clipboard.writeText(text).then(() => proxy.$modal.msgSuccess({ message: 'Copiado', type: 'success', duration: 1500 }))
  } else {
    const ta = document.createElement('textarea')
    ta.value = text
    document.body.appendChild(ta)
    ta.select()
    document.execCommand('copy')
    document.body.removeChild(ta)
    proxy.$modal.msgSuccess({ message: 'Copiado', type: 'success', duration: 1500 })
  }
}
</script>
