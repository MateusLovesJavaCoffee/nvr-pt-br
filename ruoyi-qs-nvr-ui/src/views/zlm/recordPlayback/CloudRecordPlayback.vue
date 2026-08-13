<template>
  <div class="app-container">
    <el-row :gutter="0">
      <splitpanes class="default-theme record-splitpanes">
        <!-- esquerda lateral Dispositivo árvore -->
        <pane size="20">
          <el-col class="tree-col">
            <div class="panel-header">
              <div class="header-accent"></div>
              <div class="header-icon-wrap">
                <el-icon><VideoCamera /></el-icon>
              </div>
              <span>Lista de dispositivos</span>
              <div class="header-switch">
                <el-switch
                    v-model="showRegion"
                    active-text="Região"
                    inactive-text="Grupo"
                    @change="handleTreeTypeChange"
                />
              </div>
            </div>
            <div class="tree-container">
              <div v-if="showRegion">
                <RegionTree
                    ref="regionTree"
                    :showIndex="false"
                    :showContextmenu="false"
                    :hasDevice="true"
                    @handleNodeClick="handleDeviceClick"
                    :isContextmenu="false"
                />
              </div>
              <div v-else>
                <GroupTree
                    ref="groupTree"
                    :showIndex="false"
                    :showContextmenu="false"
                    :hasDevice="true"
                    @handleNodeClick="handleDeviceClick"
                    :isContextmenu="false"
                />
              </div>
            </div>
          </el-col>
        </pane>

        <!-- Lista de gravações -->
        <pane size="20">
          <el-col class="list-col">
            <div class="panel-header">
              <div class="header-accent"></div>
              <div class="header-icon-wrap">
                <el-icon><VideoPlay /></el-icon>
              </div>
              <span>Lista de gravações</span>
              <span class="device-name" v-if="currentDevice">{{ currentDevice.deviceName }}</span>
            </div>
            <div class="list-container">
              <!-- Seleção de data -->
              <div class="date-panel">
                <el-button :icon="ArrowLeft" @click="prevDay" circle class="date-nav-btn" />
                <el-date-picker
                  :clearable="false"
                  v-model="selectedDate"
                  type="date"
                  placeholder="Selecione a data"
                  format="YYYY-MM-DD"
                  value-format="YYYY-MM-DD"
                  @change="handleDateChange"
                  class="record-date-picker"
                />
                <el-button :icon="ArrowRight" @click="nextDay" circle class="date-nav-btn" />
                <el-button type="primary" @click="handleToday" plain class="today-btn">Hoje</el-button>
              </div>

              <!-- Lista de gravações -->
              <div class="record-list" v-loading="loading">
                <div v-if="cloudRecordList.length > 0" class="record-items-wrap">
                  <div
                    v-for="(record, idx) in cloudRecordList"
                    :key="record.id"
                    class="record-item"
                    :class="{ active: selectedRecord && selectedRecord.id === record.id }"
                    :style="{ animationDelay: `${0.05 + idx * 0.04}s` }"
                    @click="handleRecordItemClick(record)"
                  >
                    <div class="record-indicator">
                      <div class="record-dot"></div>
                      <div class="record-line" v-if="idx !== cloudRecordList.length - 1"></div>
                    </div>
                    <div class="record-body">
                      <div class="record-time">
                        <el-icon><Timer /></el-icon>
                        <span>{{ formatShortTime(record.startTime) }} - {{ formatShortTime(record.endTime) }}</span>
                      </div>
                      <div class="record-info">
                        <el-tag type="success" size="small" effect="light" class="duration-tag">
                          {{ formatTime(record.timeLen) }}
                        </el-tag>
                      </div>
                    </div>
                  </div>
                </div>
                <div v-else class="list-empty">
                  <div class="empty-animation">
                    <el-icon size="48"><VideoPlay /></el-icon>
                  </div>
                  <span>Nenhuma gravação</span>
                  <p v-if="currentDevice">O dispositivo não tem gravação na data selecionada</p>
                  <p v-else>Selecione um dispositivo à esquerda</p>
                </div>
              </div>
            </div>
          </el-col>
        </pane>

        <!-- Direita player -->
        <pane size="60">
          <el-col class="player-col">
            <div class="panel-header">
              <div class="header-accent"></div>
              <div class="header-icon-wrap">
                <el-icon><Monitor /></el-icon>
              </div>
              <span>Reprodução de gravações</span>
              <span v-if="selectedRecord" class="record-meta">
                <el-icon size="12"><VideoCamera /></el-icon>
                {{ currentDevice?.deviceName || '' }} · {{ selectedDateText }} · {{ formatShortTime(selectedRecord.startTime) }}
              </span>
            </div>
            <div class="player-area">
              <div id="recordPlayer" class="player-wrapper">
                <div class="player-container" :style="'height:' + jessibucaHeight">
                  <!-- mensagem de estado vazio -->
                  <div v-if="!selectedRecord" class="player-empty-overlay">
                    <div class="empty-content">
                      <div class="empty-icon-wrap">
                        <el-icon size="64"><VideoPlay /></el-icon>
                      </div>
                      <div class="empty-text">Selecione o dispositivo e o arquivo de gravação</div>
                      <div class="empty-hint">Escolha um dispositivo na lista à esquerda e depois uma gravação para reproduzir</div>
                    </div>
                  </div>
                  <!-- player -->
                  <EasyPlayer
                    v-else
                    :style="'height:' + jessibucaHeight"
                    :ref="'EasyPlayerRef_' + currentDevice.id"
                    :id="`EasyPlayerRef_${currentDevice.id}`"
                    style="width: 100%"
                    width="100"
                    height="100"
                    @error="easyPlayeError"
                    :isPercentage="true"
                    :quality="quality"
                    :defaultQuality="defaultQuality"
                    :isPtz="isPtz"
                    :isQuality="isQuality"
                    :hasAudio="true"
                    :isMute="true"
                    :isLive="isLive"
                    :videoUrl="wsUrl"
                  />
                </div>

                <div class="player-controls" :class="{ 'disabled': !selectedRecord }">
                  <div class="player-time start-time">{{ showPlayTimeValue }}</div>
                  <div class="player-progress-wrap">
                    <div
                      class="player-progress"
                      ref="timeProcess"
                      @click="selectedRecord && timeProcessClick($event)"
                      @mouseenter="selectedRecord && timeProcessMouseEnter($event)"
                      @mousemove="selectedRecord && timeProcessMouseMove($event)"
                      @mouseleave="selectedRecord && timeProcessMouseLeave($event)"
                    >
                      <div v-if="streamInfo" class="player-progress-track">
                        <div class="player-progress-bar" :style="playTimeValue"></div>
                        <div class="player-progress-glow" :style="playTimeValue"></div>
                      </div>
                      <transition name="el-fade-in-linear">
                        <div v-show="showTimeLeft" class="player-progress-tooltip" :style="playTimeTitleStyle">
                          <div class="tooltip-arrow"></div>
                          {{ showPlayTimeTitle }}
                        </div>
                      </transition>
                    </div>
                  </div>
                  <div class="player-time end-time">{{ showPlayTimeTotal }}</div>
                </div>

                <div class="player-toolbar" :class="{ 'disabled': !selectedRecord }">
                  <div class="player-toolbar-left">
                    <el-tooltip content="Snapshot" placement="top">
                      <el-button circle size="small" class="toolbar-btn" :disabled="!selectedRecord" @click="snap">
                        <el-icon><Camera /></el-icon>
                      </el-button>
                    </el-tooltip>
                    <el-tooltip content="Atualizar" placement="top">
                      <el-button circle size="small" class="toolbar-btn" :disabled="!selectedRecord" @click="refresh">
                        <el-icon><Refresh /></el-icon>
                      </el-button>
                    </el-tooltip>
                    <el-tooltip content="Baixar" placement="top">
                      <el-button circle size="small" class="toolbar-btn" :disabled="!selectedRecord" @click="download">
                        <el-icon><Download /></el-icon>
                      </el-button>
                    </el-tooltip>
                  </div>

                  <div class="player-toolbar-center">
                    <el-tooltip content="Voltar 5s" placement="top">
                      <el-button circle size="small" class="toolbar-btn" :disabled="!selectedRecord" @click="seekBackward">
                        <el-icon><DArrowLeft /></el-icon>
                      </el-button>
                    </el-tooltip>
                    <el-tooltip content="Parar" placement="top">
                      <el-button circle class="toolbar-btn stop-btn" :disabled="!selectedRecord" @click="stopPLay">
                        <el-icon><VideoPause /></el-icon>
                      </el-button>
                    </el-tooltip>
                    <el-tooltip :content="playing ? 'Pausar' : 'Reproduzir'" placement="top">
                      <el-button
                        circle
                        class="toolbar-btn play-btn"
                        :disabled="!selectedRecord"
                        @click="playing ? pausePlay() : playRecord()"
                      >
                        <el-icon v-if="playing"><VideoPause /></el-icon>
                        <el-icon v-else><VideoPlay /></el-icon>
                      </el-button>
                    </el-tooltip>
                    <el-tooltip content="Avançar 5s" placement="top">
                      <el-button circle size="small" class="toolbar-btn" :disabled="!selectedRecord" @click="seekForward">
                        <el-icon><DArrowRight /></el-icon>
                      </el-button>
                    </el-tooltip>
                    <el-dropdown @command="changePlaySpeed" :popper-append-to-body="false" :disabled="!selectedRecord">
                      <el-button class="toolbar-btn speed-btn" size="small" :disabled="!selectedRecord">
                        {{ playSpeed }}X
                        <el-icon><ArrowDown /></el-icon>
                      </el-button>
                      <template #dropdown>
                        <el-dropdown-menu class="speed-dropdown-menu">
                          <el-dropdown-item
                            v-for="item in playSpeedRange"
                            :key="item"
                            :command="item"
                            :class="{ 'is-active': playSpeed === item }"
                          >{{ item }}X</el-dropdown-item>
                        </el-dropdown-menu>
                      </template>
                    </el-dropdown>
                  </div>

                  <div class="player-toolbar-right">
                    <el-tooltip :content="isFullScreen ? 'Sair da tela cheia' : 'Tela cheia'" placement="top">
                      <el-button circle size="small" class="toolbar-btn" :disabled="!selectedRecord" @click="fullScreen">
                        <el-icon v-if="!isFullScreen"><FullScreen /></el-icon>
                        <el-icon v-else><Aim /></el-icon>
                      </el-button>
                    </el-tooltip>
                  </div>
                </div>
              </div>
            </div>
          </el-col>
        </pane>
      </splitpanes>
    </el-row>
  </div>
</template>

<script setup lang="ts" name="CloudRecordPlayback">
import useClipboard from 'vue-clipboard3'
import screenfull from 'screenfull'
import moment from 'moment'
import EasyPlayer from '@/components/EasyPlayer'
import { Pane, Splitpanes } from 'splitpanes'
import 'splitpanes/dist/splitpanes.css'
import RegionTree from '@/views/components/common/RegionTree.vue'
import GroupTree from '@/views/components/common/GroupTree.vue'
import type { CloudRecordQueryParams, ZlmCloudRecord } from '@/types/api/qs/cloudRecord'
import { closeStreams, listAllCloudRecord, loadRecord, seekCloudRecord, setCloudRecordSpeed } from '@/api/qs/cloudRecord'
import momentDurationFormatSetup from 'moment-duration-format'
import {
  Aim,
  ArrowDown,
  ArrowLeft,
  ArrowRight,
  Camera,
  DArrowLeft,
  DArrowRight,
  Download,
  FullScreen,
  Monitor,
  Refresh,
  Timer,
  VideoCamera,
  VideoPause,
  VideoPlay
} from '@element-plus/icons-vue'
import { getDevice } from '@/api/qs/device'

const { toClipboard } = useClipboard()
momentDurationFormatSetup(moment)
const { proxy } = getCurrentInstance()

// relativo a dados
const cloudRecordList = ref<ZlmCloudRecord[]>([])
const loading = ref<boolean>(false)
const currentDevice = ref<any>(null)
const selectedRecord = ref<ZlmCloudRecord | null>(null)
const showRegion = ref(false)

// relativo a datas
const selectedDate = ref<string>(moment().format('YYYY-MM-DD'))
const selectedDateText = computed(() => {
  const date = moment(selectedDate.value)
  const today = moment().format('YYYY-MM-DD')
  const yesterday = moment().subtract(1, 'day').format('YYYY-MM-DD')
  if (selectedDate.value === today) return date.format('YYYY-MM-DD') + ' (Hoje)'
  if (selectedDate.value === yesterday) return date.format('YYYY-MM-DD') + ' (Ontem)'
  return date.format('YYYY-MM-DD') + ' (' + ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'][date.day()] + ')'
})

// Consultar parâmetros
const data = reactive({
  queryParams: {
    app: undefined,
    stream: undefined,
    queryStartTime: undefined,
    queryEndTime: undefined,
    mediaServerId: undefined
  } as CloudRecordQueryParams
})
const { queryParams } = toRefs(data)

// Reproduzir relacionado
const easyPlayerOpen = ref(false)
const cloudRecordRow = ref({})
const rtcUrl = ref('')
const flvUrl = ref('')
const wsUrl = ref('')
const tabActiveName = ref('media')
const streamInfo = ref<any>({})
const quality = ref(['SD', 'HD', 'Full HD'])
const defaultQuality = ref('HD')
const isPtz = ref(true)
const isQuality = ref(true)
const isLive = ref(true)
const currentWidth = ref(0)
const playerTime = ref(0)
const showTimeLeft = ref<number | null>(0)
const step = ref(0)
const timeLen = ref<number | null>(null)
const startTime = ref<number | null>(null)
const playing = ref(false)
const timer = ref<any>(null)
const playSpeed = ref<number>(1)
const isFullScreen = ref(false)
const playSpeedRange = ref([1, 2, 4])
const jessibucaHeight = ref<string>(document.documentElement.clientHeight - 300 + 'px;')
const isPaused = ref(false)

/**
 * Ponto clique Dispositivo árvore Nó
 */
const handleDeviceClick = async (data: any) => {
  try {
    // verifica se é um nó folha (dispositivo)
    if (!data.leaf) {
      return
    }
    
    const res = await getDevice(data.id)
    const device = res.data
    currentDevice.value = device

    // define os parâmetros da busca - todos os tipos de dispositivo suportam reprodução de gravações
    queryParams.value.app =
      device.type === '1'
        ? 'rtsp'
        : device.type === '2'
        ? 'rtmp'
        : device.type === '3'
        ? 'flv'
        : device.type === '4'
        ? 'hls'
        : device.type === '5'
        ? 'onvif'
        : device.type === '7'
        ? 'haikang'
        : device.type === '8'
        ? 'haikang_isup'
        : device.type === '9'
        ? 'dahua'
        : device.type === '12'
        ? 'gb28181'
        : device.type === '13'
        ? 'push'
        : device.type === '14'
        ? 'jt1078'
        : 'live'
    queryParams.value.stream = device.deviceCode

    // limpa as gravações selecionadas
    selectedRecord.value = null
    stopPLay()

    // consulta a lista de gravações
    getList()
  } catch (e) {
    console.error('Falha ao obter as informações do dispositivo', e)
  }
}

/**
 * alterna o tipo de componente de árvore
 */
const handleTreeTypeChange = () => {
  // Alternar h Limpar Atual Selecionar
  currentDevice.value = null
  selectedRecord.value = null
  cloudRecordList.value = []
  stopPLay()
}

/**
 * mudança de data
 */
const handleDateChange = () => {
  getList()
}

/**
 * antes 1 dia
 */
const prevDay = () => {
  selectedDate.value = moment(selectedDate.value).subtract(1, 'day').format('YYYY-MM-DD')
  getList()
}

/**
 * o dia seguinte
 */
const nextDay = () => {
  selectedDate.value = moment(selectedDate.value).add(1, 'day').format('YYYY-MM-DD')
  getList()
}

/**
 * Hoje
 */
const handleToday = () => {
  selectedDate.value = moment().format('YYYY-MM-DD')
  getList()
}

/**
 * Ponto clique Lista de gravações item(ns)
 */
const handleRecordItemClick = (record: ZlmCloudRecord) => {
  handlePlay(record)
}

/**
 * consulta a lista de gravações
 */
function getList() {
  if (!queryParams.value.app || !queryParams.value.stream) {
    cloudRecordList.value = []
    return
  }

  // define o início e o fim do dia
  const dayStart = moment(selectedDate.value).startOf('day').format('YYYY-MM-DD HH:mm:ss')
  const dayEnd = moment(selectedDate.value).endOf('day').format('YYYY-MM-DD HH:mm:ss')
  queryParams.value.queryStartTime = dayStart
  queryParams.value.queryEndTime = dayEnd

  loading.value = true
  listAllCloudRecord(queryParams.value)
    .then((response) => {
      cloudRecordList.value = response.data || []
      loading.value = false
    })
    .catch(() => {
      loading.value = false
    })
}

/**
 * reproduz a gravação
 */
const handlePlay = async (row: ZlmCloudRecord) => {
  // para a reprodução atual primeiro
  if (selectedRecord.value) {
    await stopPLay()
  }

  await loadRecord(row.id).then(async (res) => {
    await nextTick(async () => {
      if (location.protocol === 'https:') {
        flvUrl.value = res.data.https_flv
        rtcUrl.value = res.data.rtcs
        wsUrl.value = res.data.wss_flv
      } else {
        flvUrl.value = res.data.flv
        rtcUrl.value = res.data.rtc
        wsUrl.value = res.data.ws_flv
      }
      console.log(wsUrl.value)
      selectedRecord.value = row

      streamInfo.value = res.data
      quality.value = []
      defaultQuality.value = ''
      isPtz.value = false
      isQuality.value = false
      isLive.value = true
      cloudRecordRow.value = row
      playing.value = true

      currentWidth.value = 0
      playerTime.value = 0
      playSpeed.value = 1
      isFullScreen.value = false

      jessibucaHeight.value = document.documentElement.clientHeight - 300 + 'px;'
      step.value = 100 / (cloudRecordRow.value.timeLen / 1000)
      timer.value = setInterval(() => {
        if (isPaused.value) return
        // avança o progresso
        currentWidth.value = currentWidth.value + step.value * playSpeed.value
        playerTime.value += 1000 * playSpeed.value

        // verifica se terminou
        if (currentWidth.value >= 100) {
          currentWidth.value = 100
          clearInterval(timer.value) // para o temporizador
        }
      }, 1000)

      timeLen.value = row.timeLen
      startTime.value = row.startTime

      // chama o método do player play método
      await setTimeout(async () => {
        await nextTick()
        if (proxy.$refs['EasyPlayerRef_' + currentDevice.value.id]) {
          proxy.$refs['EasyPlayerRef_' + currentDevice.value.id].play(wsUrl.value)
        }
      }, 1000)
    })
  })
}

/**
 * encerra o stream
 */
const handleCloseStreams = () => {
  streamInfo.value = null
  currentWidth.value = 0
  playerTime.value = 0
  playSpeed.value = 0
  isPaused.value = false
  if (timer.value) {
    clearInterval(timer.value) // para o temporizador
  }
  if (selectedRecord.value) {
    closeStreams(selectedRecord.value.id)
  }
}

/**
 * callback de erro do player
 */
const easyPlayeError = () => {
  if (timer.value) {
    clearInterval(timer.value) // para o temporizador
  }
  currentWidth.value = 0
  playerTime.value = 0
  playSpeed.value = 0
  isPaused.value = false
}

/**
 * copia o conteúdo para a área de transferência
 */
const handleCopy = async (text: string) => {
  if (!text) {
    proxy.$modal.msgError('Conteúdo vazio, nada a copiar')
    return
  }
  try {
    await toClipboard(text)
    proxy.$modal.msgSuccess('Copiado para a área de transferência')
  } catch (e) {
    console.error(e)
  }
}

/**
 * Baixar Gravação
 */
function download() {
  if (!selectedRecord.value) {
    return
  }
  const link = document.createElement('a')
  link.target = '_blank'
  let baseUri = import.meta.env.VITE_APP_BASE_API
  let downloadUrl = `${location.origin}${baseUri}/zlm/cloudRecord/download/zip?ids=${selectedRecord.value.id}`
  link.href = downloadUrl
  link.click()
}

/**
 * Tela cheia
 */
const fullScreen = () => {
  if (isFullScreen.value) {
    screenfull.exit()
    isFullScreen.value = false
    jessibucaHeight.value = document.documentElement.clientHeight - 300 + 'px;'
    return
  }
  screenfull.request(document.getElementById('recordPlayer'))
  screenfull.on('change', (event) => {
    isFullScreen.value = screenfull.isFullscreen
  })
  isFullScreen.value = true
  jessibucaHeight.value = '100%'
}

/**
 * reprodução acelerada
 */
const changePlaySpeed = (speed: number) => {
  if (!streamInfo.value) {
    return
  }
  playSpeed.value = speed
  setCloudRecordSpeed({
    mediaServerId: streamInfo.value.mediaServerId,
    app: streamInfo.value.app,
    stream: streamInfo.value.stream,
    key: streamInfo.value.key,
    speed: playSpeed.value,
    schema: 'ts'
  }).then((res) => {})
}

/**
 * Pausar
 */
const pausePlay = () => {
  if (proxy.$refs['EasyPlayerRef_' + currentDevice.value.id]) {
    proxy.$refs['EasyPlayerRef_' + currentDevice.value.id].pause()
  }
  playing.value = false
  togglePause()
}

/**
 * Reproduzir
 */
const playRecord = () => {
  playing.value = true
  togglePause()
  if (!streamInfo.value && selectedRecord.value) {
    handlePlay(selectedRecord.value)
    return
  }
  if (proxy.$refs['EasyPlayerRef_' + currentDevice.value.id]) {
    proxy.$refs['EasyPlayerRef_' + currentDevice.value.id].play()
  }
}

/**
 * Ativar/Pausar função de alternância
 */
const togglePause = () => {
  isPaused.value = !isPaused.value
}

/**
 * para a reprodução
 */
function stopPLay() {
  if (proxy.$refs['EasyPlayerRef_' + currentDevice.value.id]) {
    proxy.$refs['EasyPlayerRef_' + currentDevice.value.id].destroy()
  }
  playing.value = false
  playSpeed.value = 1
  handleCloseStreams()
}

/**
 * Voltar 5s
 */
const seekBackward = () => {
  if (!streamInfo.value) {
    return
  }
  const newVal = (playerTime.value || 0) - 5 * 1000
  playerTime.value = newVal < 0 ? 0 : newVal
  seekRecord(playerTime.value)
}

/**
 * Avançar 5s
 */
const seekForward = () => {
  if (!streamInfo.value) {
    return
  }
  playerTime.value = playerTime.value + 5 * 1000
  seekRecord(playerTime.value)
}

/**
 * Snapshot
 */
const snap = () => {
  if (proxy.$refs['EasyPlayerRef_' + currentDevice.value.id]) {
    proxy.$refs['EasyPlayerRef_' + currentDevice.value.id].screenshot()
  }
}

/**
 * Atualizar
 */
const refresh = () => {
  if (proxy.$refs['EasyPlayerRef_' + currentDevice.value.id]) {
    proxy.$refs['EasyPlayerRef_' + currentDevice.value.id].play()
  }
}

/**
 * clique na barra de progresso
 */
function timeProcessClick(event: MouseEvent) {
  if (!timeLen.value) return
  let x = event.offsetX
  let clientWidth = (proxy.$refs['timeProcess'] as HTMLElement).clientWidth
  seekRecord((x / clientWidth) * timeLen.value)
}

/**
 * posiciona na gravação
 */
function seekRecord(playSeekValue: number) {
  if (!streamInfo.value) return
  seekCloudRecord({
    mediaServerId: streamInfo.value.mediaServerId,
    app: streamInfo.value.app,
    stream: streamInfo.value.stream,
    stamp: playSeekValue,
    schema: 'fmp4'
  }).then((data) => {
    currentWidth.value = (playSeekValue / 1000) * step.value
  })
}

/**
 * obtém o instante da reprodução
 */
const showPlayTimeValue = computed(() => {
  return streamInfo.value === null ? '--:--:-- --:--:--' : selectedRecord.value ? formatTimeStamp(selectedRecord.value.startTime) : '--:--:-- --:--:--'
})

/**
 * obtém o instante da reprodução
 */
const showPlayTimeTotal = computed(() => {
  if (streamInfo.value === null || !selectedRecord.value) {
    return '--:--:-- --:--:--'
  } else {
    return formatTimeStamp(selectedRecord.value.endTime)
  }
})

/**
 * obtém o instante da reprodução Aviso
 */
const showPlayTimeTitle = computed(() => {
  if (showTimeLeft.value && timeLen.value && selectedRecord.value) {
    let time = (showTimeLeft.value / (proxy.$refs['timeProcess'] as HTMLElement).clientWidth) * timeLen.value
    let realTime = (timeLen.value / selectedRecord.value.timeLen) * time + selectedRecord.value.startTime
    return `${moment(time + 1000).format('mm:ss')}(${moment(realTime).format('HH:mm:ss')})`
  } else {
    return ''
  }
})

/**
 * obtém o estilo da barra de progresso
 */
const playTimeTitleStyle = computed(() => {
  return { left: (showTimeLeft.value || 0) - 32 + 'px' }
})

/**
 * evento de mouse
 */
function timeProcessMouseEnter(event: MouseEvent) {
  showTimeLeft.value = event.offsetX
}

function timeProcessMouseMove(event: MouseEvent) {
  showTimeLeft.value = event.offsetX
}

function timeProcessMouseLeave(event: MouseEvent) {
  showTimeLeft.value = null
}

/**
 * obtém o estilo da barra de progresso
 */
const playTimeValue = computed(() => {
  return { width: currentWidth.value + '%' }
})

/**
 * formata o timestamp
 */
function formatTimeStamp(time: number) {
  if (!time) return ''
  return moment.unix(time / 1000).format('YYYY-MM-DD HH:mm:ss')
}

/**
 * formata a hora curta
 */
function formatShortTime(time: number) {
  if (!time) return ''
  return moment.unix(time / 1000).format('HH:mm')
}

/**
 * formata a duração
 */
function formatTime(time: number) {
  if (!time) return '0 s'
  const h = parseInt(String(time / 3600 / 1000))
  const minute = parseInt(String((time - h * 3600 * 1000) / 60 / 1000))
  let second = Math.ceil((time - h * 3600 * 1000 - minute * 60 * 1000) / 1000)
  if (second < 0) second = 0
  return (h > 0 ? h + 'h' : '') + (minute > 0 ? minute + 'm' : '') + (second > 0 ? second + 's' : '')
}

/**
 * atualiza o estado de tela cheia
 */
const updateFullscreenState = () => {
  isFullScreen.value = !!document.fullscreenElement
  if (!isFullScreen.value) {
    screenfull.exit()
    isFullScreen.value = false
    jessibucaHeight.value = document.documentElement.clientHeight - 300 + 'px;'
  }
}

/**
 * componente montado
 */
onMounted(() => {
  document.addEventListener('fullscreenchange', updateFullscreenState)
})

/**
 * componente desmontado
 */
onUnmounted(() => {
  document.removeEventListener('fullscreenchange', updateFullscreenState)
  handleCloseStreams()
})
</script>

<style lang="scss" scoped>
@import './style.scss';
</style>
