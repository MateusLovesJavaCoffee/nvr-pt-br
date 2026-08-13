<template>
  <div
    class="easy-player-wrapper"
    :class="{
      'is-loading': isLoading,
      'is-error': hasError,
      'is-dark': isDarkMode,
      'is-fullscreen': isFullscreen
    }"
    :style="wrapperStyle"
  >
    <!-- contêiner do player -->
    <div class="player-container">
      <div class="player_box" :id="id ? id : 'player_box'"/>
    </div>

    <!-- imagem de capa/Poster camada -->
    <div
      v-if="poster && !isPlaying && !hasError"
      class="player-poster"
      :style="{ backgroundImage: `url(${poster})` }"
    >
      <div class="poster-overlay">
        <div class="play-button" @click="handlePlayClick">
          <el-icon :size="48"><VideoPlay /></el-icon>
        </div>
        <div v-if="videoTitle" class="poster-title">{{ videoTitle }}</div>
      </div>
    </div>

    <!-- estado de carregamento -->
    <div v-if="isLoading" class="player-loading">
      <div class="loading-spinner">
        <div class="spinner-ring"></div>
        <div class="spinner-ring"></div>
        <div class="spinner-ring"></div>
      </div>
      <div class="loading-text">Carregando o vídeo...</div>
      <div class="loading-sub">{{ loadingProgress }}</div>
    </div>

    <!-- estado de erro -->
    <div v-if="hasError" class="player-error">
      <div class="error-icon">
        <el-icon :size="40"><WarningFilled /></el-icon>
      </div>
      <div class="error-title">Falha ao carregar o vídeo</div>
      <div class="error-desc">Verifique a conexão de rede e o endereço do vídeo</div>
      <el-button type="primary" class="error-retry" @click="handleRetry">
        <el-icon><RefreshRight /></el-icon>
        Recarregar
      </el-button>
    </div>

    <!-- barra de informações do topo -->
    <div v-if="videoTitle && isPlaying" class="player-info-bar">
      <div class="info-left">
        <el-icon class="info-icon"><VideoCamera /></el-icon>
        <span class="info-title">{{ videoTitle }}</span>
      </div>
      <div class="info-right">
        <span v-if="isLive" class="live-badge">
          <span class="live-dot"></span>
          Ao vivo
        </span>
      </div>
    </div>

    <!-- rodapé controle barra sobrescreve （ quando player original gera controle Oculto h usa ） -->
    <div v-if="showCustomControls && isPlaying" class="player-controls-overlay">
      <div class="controls-main">
        <el-button text class="control-btn" @click="togglePlay">
          <el-icon :size="18"><VideoPause v-if="isPlayingState" /><VideoPlay v-else /></el-icon>
        </el-button>
        <el-button text class="control-btn" @click="toggleMute">
          <el-icon :size="18"><Mute v-if="isMuted" /><Microphone v-else /></el-icon>
        </el-button>
        <el-button text class="control-btn" @click="handleScreenshot">
          <el-icon :size="18"><Camera /></el-icon>
        </el-button>
        <el-button text class="control-btn" @click="handleFullscreen">
          <el-icon :size="18"><FullScreen /></el-icon>
        </el-button>
      </div>
    </div>

    <!-- indicador de status da rede -->
    <div v-if="showNetworkStatus && networkStatus" class="network-status" :class="networkStatus.type">
      <el-icon :size="14"><Connection /></el-icon>
      <span>{{ networkStatus.text }}</span>
    </div>
  </div>
</template>

<script setup lang="ts">
import {
  VideoPlay, VideoPause, WarningFilled, RefreshRight,
  VideoCamera, Mute, Microphone, Camera, FullScreen, Connection
} from '@element-plus/icons-vue'
import useSettingsStore from '@/store/modules/settings'

const emit = defineEmits(['error', 'play', 'pause', 'fullscreen', 'screenshot', 'ptz'])

const props = defineProps({
  videoUrl: { type: String },
  width: { type: [Number, String], default: 1000 },
  height: { type: [Number, String], default: 500 },
  isPercentage: { type: Boolean, default: false },
  isLive: { type: Boolean, default: true },
  hasAudio: { type: Boolean, default: true },
  watermark: { type: Object },
  fullWatermark: { type: Object },
  quality: { type: Array, default: () => ['SD', 'HD', 'Full HD'] },
  defaultQuality: { type: String, default: 'HD' },
  isPtz: { type: Boolean, default: true },
  isQuality: { type: Boolean, default: true },
  poster: { type: String, default: '' },
  isMute: { type: Boolean, default: true },
  id: { type: String },
  videoTitle: { type: String, default: '' },
  showCustomControls: { type: Boolean, default: false },
  showNetworkStatus: { type: Boolean, default: false },
})

const easyplayer = ref<any>(null)
const live = ref('STOP')
const isLoading = ref(false)
const hasError = ref(false)
const isPlaying = ref(false)
const isPlayingState = ref(false)
const isMuted = ref(props.isMute)
const isFullscreen = ref(false)
const loadingProgress = ref('')
const networkStatus = ref<{ type: string; text: string } | null>(null)

const settingsStore = useSettingsStore()
const isDarkMode = computed(() => settingsStore.isDark)

// conteúdo player escala medida estilo
const wrapperStyle = computed(() => {
  const w = typeof props.width === 'number' ? `${props.width}px` : props.width
  const h = typeof props.height === 'number' ? `${props.height}px` : props.height
  if (props.isPercentage) {
    return { width: w, height: h }
  }
  return { width: w, height: h }
})

onMounted(() => {
  if (props.videoUrl) {
    isLoading.value = true
    playCreate()
  }
})

onBeforeUnmount(() => {
  if (easyplayer.value) {
    destroy()
  }
})

watch(() => props.videoUrl, (newUrl) => {
  if (newUrl && easyplayer.value) {
    hasError.value = false
    isLoading.value = true
    play(newUrl)
  }
})

const playCreate = () => {
  const container = props.id
    ? document.getElementById(props.id)
    : document.getElementById('player_box')

  if (!container) return

  const config: any = {
    isLive: props.isLive,
    hasAudio: props.hasAudio,
    isMute: props.isMute,
    stretch: false,
    poster: props.poster,
    bufferTime: 0.2,
    loadTimeOut: 10,
    loadTimeReplay: 3,
    // Decodificacao por HARDWARE. Com estas duas em false o player caia no decodificador
    // WASM, que decodifica H264 em software: o consumo de CPU do NAVEGADOR cresce de forma
    // linear a cada bloco do mosaico, e e o que limita a quantidade de cameras na tela.
    // O servidor nao e o gargalo -- com 27 streams publicados o host ficou em load 0,33 de
    // 28 nucleos, porque o ZLMediaKit apenas remultiplexa (RTSP -> FLV), nao decodifica.
    //
    // WCS (WebCodecs) e a via mais eficiente e aceita H265 quando o Chrome tem suporte;
    // MSE usa o decodificador nativo do navegador e cobre H264. Deixar as duas ligadas faz
    // o player escolher a melhor disponivel e cair para WASM so quando nenhuma serve --
    // o caso do canal em H265 sem suporte de hardware. Ver DECISION-LOG D-052.
    MSE: true,
    WCS: true,
    WASM: true,
    WASMSIMD: true,
    gpuDecoder: false,
    isFlv: false,
    webGPU: false,
    canvasRender: false,
    isRtcSRS: false,
    isRtcZLM: false,
    isFlow: false,
    quality: props.quality,
    defaultQuality: props.defaultQuality,
    ptzConfig: { ptz: true, ptzMore: true },
    debug: false,
    isBand: true,
    btns: {
      play: true,
      audio: true,
      record: true,
      zoom: true,
      ptz: props.isPtz,
      quality: props.isQuality,
      stretch: true,
      screenshot: true,
      fullscreen: true,
    }
  }

  if (props.watermark) config.watermark = props.watermark
  if (props.fullWatermark) config.fullWatermark = props.fullWatermark

  try {
    easyplayer.value = new (window as any).EasyPlayerPro(container, config)
    bindEvents()
  } catch (e) {
    console.error('EasyPlayer init failed:', e)
    hasError.value = true
    isLoading.value = false
  }
}

const bindEvents = () => {
  if (!easyplayer.value) return

  easyplayer.value.on('play', (data: any) => {
    isLoading.value = false
    isPlaying.value = true
    isPlayingState.value = true
    emit('play', data)
  })

  easyplayer.value.on('pause', (data: any) => {
    isPlayingState.value = false
    emit('pause', data)
  })

  easyplayer.value.on('fullscreen', (data: any) => {
    isFullscreen.value = data
    emit('fullscreen', data)
  })

  easyplayer.value.on('mute', (data: any) => {
    isMuted.value = data
  })

  easyplayer.value.on('screenshots', (data: any) => {
    emit('screenshot', data)
  })

  easyplayer.value.on('error', (data: any) => {
    isLoading.value = false
    hasError.value = true
    emit('error', data)
  })

  easyplayer.value.on('timeout', () => {
    isLoading.value = false
    hasError.value = true
  })

  easyplayer.value.on('liveEnd', () => {
    isPlayingState.value = false
  })

  // Status da rede
  easyplayer.value.on('kBps', (data: any) => {
    if (!props.showNetworkStatus) return
    const speed = Number(data)
    if (speed > 500) {
      networkStatus.value = { type: 'excellent', text: `Rede ótima ${speed}KB/s` }
    } else if (speed > 200) {
      networkStatus.value = { type: 'good', text: `Rede boa ${speed}KB/s` }
    } else if (speed > 50) {
      networkStatus.value = { type: 'normal', text: `Rede regular ${speed}KB/s` }
    } else {
      networkStatus.value = { type: 'poor', text: `Rede ruim ${speed}KB/s` }
    }
  })

  // PTZ Evento
  easyplayer.value.on('ptz', (data: any) => {
    // não suporta direções combinadas como superior-esquerda, inferior-esquerda, superior-direita e inferior-direita
    const unsupportedCommands = ['leftUp', 'leftdown', 'rightup', 'rightdown', 'upleft', 'downleft', 'upright', 'downright']
    if (unsupportedCommands.includes(data)) {
      console.log('Comando PTZ não suportado:', data)
      return
    }
    emit('ptz', data)
  })
}

const play = (url?: string) => {
  const targetUrl = url || props.videoUrl
  if (!targetUrl) return

  hasError.value = false
  isLoading.value = true

  if (easyplayer.value && live.value === 'STOP') {
    live.value = 'LIVE'
    easyplayer.value.play(targetUrl)
  } else if (easyplayer.value && live.value === 'PAUSE') {
    live.value = 'LIVE'
    easyplayer.value.play(targetUrl)
  } else if (!easyplayer.value) {
    playCreate()
    live.value = 'LIVE'
    easyplayer.value?.play(targetUrl)
  }
}

const playback = (url: string) => {
  if (!url) return

  hasError.value = false
  isLoading.value = true

  if (easyplayer.value) easyplayer.value.playback(url)
}

const pause = () => {
  live.value = 'PAUSE'
  if (easyplayer.value) easyplayer.value.pause()
}

const togglePlay = () => {
  if (isPlayingState.value) {
    pause()
  } else {
    play()
  }
}

const setMute = (mute: boolean) => {
  if (easyplayer.value) easyplayer.value.setMute(mute)
}

const toggleMute = () => {
  setMute(!isMuted.value)
}

const isMuteFn = () => {
  return easyplayer.value ? easyplayer.value.isMute() : false
}

const screenshot = (data?: any) => {
  if (easyplayer.value) easyplayer.value.screenshot(data)
}

const handleScreenshot = () => {
  screenshot({ name: 'screenshot', type: 'png', compress: 0.8, download: 'download' })
}

const setFullscreen = () => {
  if (easyplayer.value) easyplayer.value.setFullscreen()
}

const exitFullscreen = () => {
  if (easyplayer.value) easyplayer.value.exitFullscreen()
}

const handleFullscreen = () => {
  if (isFullscreen.value) {
    exitFullscreen()
  } else {
    setFullscreen()
  }
}

const setQuality = () => {
  if (easyplayer.value) easyplayer.value.setQuality()
}

const setRate = () => {
  if (easyplayer.value) easyplayer.value.setRate()
}

const seekTime = () => {
  if (easyplayer.value) easyplayer.value.seekTime()
}

const getVideoInfo = () => {
  return easyplayer.value ? easyplayer.value.getVideoInfo() : null
}

const getAudioInfo = () => {
  return easyplayer.value ? easyplayer.value.getAudioInfo() : null
}

const setMic = (mic: boolean) => {
  if (easyplayer.value) easyplayer.value.setMic(mic)
}

const destroy = () => {
  if (easyplayer.value) {
    live.value = 'STOP'
    easyplayer.value.destroy()
    easyplayer.value = null
  }
}

const handlePlayClick = () => {
  if (props.videoUrl) {
    play(props.videoUrl)
  }
}

const handleRetry = () => {
  hasError.value = false
  isLoading.value = true
  if (easyplayer.value) {
    destroy()
  }
  playCreate()
  if (props.videoUrl) {
    play(props.videoUrl)
  }
}

defineExpose({
  play, playback, pause, setMute, isMute: isMuteFn,
  screenshot, setFullscreen, exitFullscreen, setQuality,
  setRate, seekTime, getVideoInfo, getAudioInfo, setMic, destroy
})
</script>

<style scoped>
/* ==========================================
   EasyPlayer atual representa estilo célula pacote monta
   ========================================== */
.easy-player-wrapper {
  position: relative;
  background-color: #000;
  border-radius: var(--radius-lg, 12px);
  overflow: hidden;
  box-shadow: var(--shadow-md, 0 4px 12px rgba(0, 0, 0, 0.08));
  transition: box-shadow var(--transition-normal, 250ms) ease;
}

.easy-player-wrapper:hover {
  box-shadow: var(--shadow-lg, 0 8px 24px rgba(0, 0, 0, 0.12));
}

.easy-player-wrapper.is-fullscreen {
  border-radius: 0;
  box-shadow: none;
}

/* contêiner do player */
.player-container {
  width: 100%;
  height: 100%;
  position: relative;
}

.player_box {
  width: 100%;
  height: 100%;
}

/* ==========================================
   imagem de capa / Poster
   ========================================== */
.player-poster {
  position: absolute;
  inset: 0;
  background-size: cover;
  background-position: center;
  z-index: 10;
  cursor: pointer;
}

.poster-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    180deg,
    rgba(0, 0, 0, 0.1) 0%,
    rgba(0, 0, 0, 0.3) 60%,
    rgba(0, 0, 0, 0.6) 100%
  );
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 16px;
}

.play-button {
  width: 64px;
  height: 64px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.15);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  border: 2px solid rgba(255, 255, 255, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  cursor: pointer;
  transition: all var(--transition-fast, 150ms) ease;
}

.play-button:hover {
  background: rgba(255, 255, 255, 0.25);
  border-color: rgba(255, 255, 255, 0.5);
  transform: scale(1.08);
}

.play-button:active {
  transform: scale(0.95);
}

.poster-title {
  color: #fff;
  font-size: 16px;
  font-weight: 500;
  text-shadow: 0 2px 8px rgba(0, 0, 0, 0.4);
  max-width: 80%;
  text-align: center;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* ==========================================
   estado de carregamento
   ========================================== */
.player-loading {
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.75);
  backdrop-filter: blur(4px);
  -webkit-backdrop-filter: blur(4px);
  z-index: 20;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 16px;
}

.loading-spinner {
  position: relative;
  width: 48px;
  height: 48px;
}

.spinner-ring {
  position: absolute;
  inset: 0;
  border-radius: 50%;
  border: 3px solid transparent;
  border-top-color: var(--el-color-primary, #409eff);
  animation: spinner-rotate 1s linear infinite;
}

.spinner-ring:nth-child(1) {
  animation-duration: 1s;
}

.spinner-ring:nth-child(2) {
  animation-duration: 1.2s;
  inset: 6px;
  border-top-color: rgba(var(--el-color-primary-rgb, 64, 158, 255), 0.6);
}

.spinner-ring:nth-child(3) {
  animation-duration: 1.4s;
  inset: 12px;
  border-top-color: rgba(var(--el-color-primary-rgb, 64, 158, 255), 0.3);
}

@keyframes spinner-rotate {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.loading-text {
  color: #fff;
  font-size: 14px;
  font-weight: 500;
}

.loading-sub {
  color: rgba(255, 255, 255, 0.6);
  font-size: 12px;
}

/* ==========================================
   estado de erro
   ========================================== */
.player-error {
  position: absolute;
  inset: 0;
  background: rgba(0, 0, 0, 0.8);
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
  z-index: 20;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.error-icon {
  color: var(--el-color-danger, #f56c6c);
}

.error-title {
  color: #fff;
  font-size: 16px;
  font-weight: 600;
}

.error-desc {
  color: rgba(255, 255, 255, 0.6);
  font-size: 13px;
}

.error-retry {
  margin-top: 8px;
  border-radius: var(--radius-md, 8px);
}

/* ==========================================
   barra de informações do topo
   ========================================== */
.player-info-bar {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 40px;
  padding: 0 16px;
  background: linear-gradient(180deg, rgba(0, 0, 0, 0.5) 0%, transparent 100%);
  display: flex;
  align-items: center;
  justify-content: space-between;
  z-index: 15;
  pointer-events: none;
  opacity: 0;
  transition: opacity var(--transition-fast, 150ms) ease;
}

.easy-player-wrapper:hover .player-info-bar {
  opacity: 1;
}

.info-left {
  display: flex;
  align-items: center;
  gap: 8px;
}

.info-icon {
  color: rgba(255, 255, 255, 0.8);
  font-size: 14px;
}

.info-title {
  color: #fff;
  font-size: 13px;
  font-weight: 500;
  text-shadow: 0 1px 4px rgba(0, 0, 0, 0.4);
}

.live-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 3px 10px;
  background: rgba(var(--el-color-danger-rgb, 245, 108, 108), 0.85);
  border-radius: var(--radius-full, 9999px);
  color: #fff;
  font-size: 11px;
  font-weight: 600;
  pointer-events: auto;
}

.live-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #fff;
  animation: live-pulse 1.5s ease-in-out infinite;
}

@keyframes live-pulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.5; transform: scale(0.85); }
}

/* ==========================================
   rodapé controle barra sobrescreve
   ========================================== */
.player-controls-overlay {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 48px;
  padding: 0 12px;
  background: linear-gradient(0deg, rgba(0, 0, 0, 0.5) 0%, transparent 100%);
  display: flex;
  align-items: center;
  z-index: 15;
  opacity: 0;
  transition: opacity var(--transition-fast, 150ms) ease;
}

.easy-player-wrapper:hover .player-controls-overlay {
  opacity: 1;
}

.controls-main {
  display: flex;
  align-items: center;
  gap: 4px;
}

.control-btn {
  color: rgba(255, 255, 255, 0.85) !important;
  padding: 6px !important;
  border-radius: var(--radius-sm, 6px) !important;
}

.control-btn:hover {
  color: #fff !important;
  background: rgba(255, 255, 255, 0.1) !important;
}

/* ==========================================
   indicador de status da rede
   ========================================== */
.network-status {
  position: absolute;
  top: 12px;
  right: 12px;
  z-index: 16;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 4px 10px;
  border-radius: var(--radius-sm, 6px);
  font-size: 11px;
  font-weight: 500;
  backdrop-filter: blur(8px);
  -webkit-backdrop-filter: blur(8px);
}

.network-status.excellent {
  background: rgba(var(--el-color-success-rgb, 103, 194, 58), 0.85);
  color: #fff;
}

.network-status.good {
  background: rgba(var(--el-color-primary-rgb, 64, 158, 255), 0.85);
  color: #fff;
}

.network-status.normal {
  background: rgba(var(--el-color-warning-rgb, 230, 162, 60), 0.85);
  color: #fff;
}

.network-status.poor {
  background: rgba(var(--el-color-danger-rgb, 245, 108, 108), 0.85);
  color: #fff;
}
</style>
