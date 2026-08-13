<template>
  <el-dialog :title="type === 'log' ? 'Detalhes da execução' : 'Detalhes da tarefa'" v-model="dialogVisible" width="780px" append-to-body>
    <div class="detail-wrap">
      <template v-if="type === 'log'">
        <!-- Informações básicas -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><InfoFilled /></el-icon> Informações básicas
          </div>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Nº do log</span><span class="detail-value">{{ logForm.jobLogId }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item">
                <span class="detail-label">Status da execução</span>
                <el-tag v-if="logForm.status == 0" type="success" size="small">Normal</el-tag>
                <el-tag v-else type="danger" size="small">Falha</el-tag>
              </div>
            </el-col>
          </el-row>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Início</span><span class="detail-value">{{ logForm.startTime }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Fim</span><span class="detail-value">{{ logForm.endTime }}</span></div>
            </el-col>
          </el-row>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Registrado em</span><span class="detail-value">{{ logForm.createTime }}</span></div>
            </el-col>
            <el-col :span="12" v-if="logForm.status == 0 && logForm.startTime && logForm.endTime">
              <div class="detail-item"><span class="detail-label">Duração</span><span class="detail-value">{{ costTime }} ms</span></div>
            </el-col>
          </el-row>
        </div>
        <!-- Dados da tarefa -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><Clock /></el-icon> Dados da tarefa
          </div>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Nome da tarefa</span><span class="detail-value">{{ logForm.jobName }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item">
                <span class="detail-label">Grupo da tarefa</span>
                <dict-tag :options="sys_job_group" :value="logForm.jobGroup" />
              </div>
            </el-col>
          </el-row>
          <el-row class="detail-row">
            <el-col :span="24">
              <div class="detail-item"><span class="detail-label">Log</span><span class="detail-value">{{ logForm.jobMessage }}</span></div>
            </el-col>
          </el-row>
        </div>
        <!-- Método invocado -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><Operation /></el-icon> Método invocado
          </div>
          <div class="code-body">
            <div class="code-wrap"><pre class="code-pre">{{ logForm.invokeTarget || '(nenhum)' }}</pre></div>
          </div>
        </div>
        <!-- Detalhes do erro -->
        <div class="detail-card" v-if="logForm.status == 1">
          <div class="detail-card-title error-title">
            <el-icon><Warning /></el-icon> Detalhes do erro
          </div>
          <div class="error-body"><div class="error-msg">{{ logForm.exceptionInfo }}</div></div>
        </div>
      </template>

      <template v-else>
        <!-- Configuração da tarefa -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><Setting /></el-icon> Configuração da tarefa
          </div>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Nº da tarefa</span><span class="detail-value">{{ jobForm.jobId }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Nome da tarefa</span><span class="detail-value">{{ jobForm.jobName }}</span></div>
            </el-col>
          </el-row>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item">
                <span class="detail-label">Grupo da tarefa</span>
                <dict-tag :options="sys_job_group" :value="jobForm.jobGroup" />
              </div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item">
                <span class="detail-label">Status da execução</span>
                <el-tag v-if="jobForm.status == 0" type="success" size="small">Normal</el-tag>
                <el-tag v-else type="info" size="small">Pausar</el-tag>
              </div>
            </el-col>
          </el-row>
        </div>
        <!-- Agendamento -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><Calendar /></el-icon> Agendamento
          </div>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">cron Expressão</span><span class="detail-value mono">{{ jobForm.cronExpression }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Próxima execução</span><span class="detail-value">{{ parseTime(jobForm.nextValidTime) }}</span></div>
            </el-col>
          </el-row>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item">
                <span class="detail-label">Política de execução</span>
                <el-tag v-if="jobForm.misfirePolicy == 0" type="info" size="small">Política padrão</el-tag>
                <el-tag v-else-if="jobForm.misfirePolicy == 1" type="warning" size="small">Executar imediatamente</el-tag>
                <el-tag v-else-if="jobForm.misfirePolicy == 2" type="primary" size="small">Executar uma vez</el-tag>
                <el-tag v-else-if="jobForm.misfirePolicy == 3" type="danger" size="small">Descartar execução</el-tag>
              </div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item">
                <span class="detail-label">Execução concorrente</span>
                <el-tag v-if="jobForm.concurrent == 0" type="success" size="small">Permitir</el-tag>
                <el-tag v-else type="danger" size="small">Bloquear</el-tag>
              </div>
            </el-col>
          </el-row>
        </div>
        <!-- Método -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><Operation /></el-icon> Método
          </div>
          <div class="code-body">
            <div class="code-wrap"><pre class="code-pre">{{ jobForm.invokeTarget || '(nenhum)' }}</pre></div>
          </div>
        </div>
        <!-- Metadados -->
        <div class="detail-card">
          <div class="detail-card-title">
            <el-icon><Document /></el-icon> Metadados
          </div>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Criado por</span><span class="detail-value">{{ jobForm.createBy || '-' }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Criado em</span><span class="detail-value">{{ jobForm.createTime }}</span></div>
            </el-col>
          </el-row>
          <el-row class="detail-row">
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Atualizado por</span><span class="detail-value">{{ jobForm.updateBy || '-' }}</span></div>
            </el-col>
            <el-col :span="12">
              <div class="detail-item"><span class="detail-label">Atualizado em</span><span class="detail-value">{{ jobForm.updateTime || '-' }}</span></div>
            </el-col>
          </el-row>
          <el-row class="detail-row" v-if="jobForm.remark">
            <el-col :span="24">
              <div class="detail-item"><span class="detail-label">Observação</span><span class="detail-value">{{ jobForm.remark }}</span></div>
            </el-col>
          </el-row>
        </div>
      </template>
    </div>
    <template #footer>
      <div class="dialog-footer">
        <el-button @click="dialogVisible = false">Fechar</el-button>
      </div>
    </template>
  </el-dialog>
</template>

<script setup lang="ts" name="JobDetail">
import type { SysJob } from '@/types/api/monitor/job'
import type { SysJobLog } from '@/types/api/monitor/jobLog'

type DetailType = 'job' | 'log'

const props = defineProps<{
  visible: boolean
  row: SysJob | SysJobLog
  type?: DetailType
}>()

const emit = defineEmits<{
  (e: 'update:visible', val: boolean): void
}>()

const dialogVisible = computed({
  get: () => props.visible,
  set: (val: boolean) => emit('update:visible', val)
})

const { proxy } = getCurrentInstance()!
const { sys_job_group } = proxy!.useDict('sys_job_group')

const jobForm = computed<SysJob>(() => props.row as SysJob)
const logForm = computed<SysJobLog>(() => props.row as SysJobLog)

const costTime = computed<number>(() => {
  const { startTime, endTime } = logForm.value
  if (!startTime || !endTime) return 0
  return new Date(endTime).getTime() - new Date(startTime).getTime()
})
</script>

<style scoped>
.detail-label {
  width: 80px;
}
</style>
