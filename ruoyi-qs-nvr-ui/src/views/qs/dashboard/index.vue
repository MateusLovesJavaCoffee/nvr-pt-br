<template>
  <div class="dashboard-container">
    <div class="dashboard-header">
      <div class="header-left">
        <div class="logo-icon">
          <el-icon><Monitor /></el-icon>
        </div>
        <div class="header-title">
          <h1>Painel de monitoramento inteligente</h1>
          <p>Intelligent Video Monitoring Dashboard</p>
        </div>
      </div>
      
      <div class="header-center">
        <div class="stat-card">
          <div class="stat-value">{{ deviceStats.total || 0 }}</div>
          <div class="stat-label">Total de dispositivos</div>
        </div>
        <div class="stat-card">
          <div class="stat-value online">{{ deviceStats.online || 0 }}</div>
          <div class="stat-label">Dispositivos online</div>
        </div>
        <div class="stat-card">
          <div class="stat-value offline">{{ deviceStats.offline || 0 }}</div>
          <div class="stat-label">Dispositivos offline</div>
        </div>
      </div>

      <div class="header-right">
        <div class="current-time">
          <div class="time-date">{{ currentDate }}</div>
          <div class="time-clock">{{ currentTime }}</div>
        </div>
        <div class="header-actions">
          <el-button :icon="Setting" @click="goBack" class="action-btn">Sistema</el-button>
          <el-button :icon="Refresh" @click="refreshData" class="action-btn">Atualizar</el-button>
          <el-button :icon="FullScreen" @click="toggleFullScreen" class="action-btn">Tela cheia</el-button>
        </div>
      </div>
    </div>

    <div class="dashboard-content">
      <div class="dashboard-panel left-panel">
        <div class="panel-card">
          <div class="panel-title">
            <div class="title-icon">
              <el-icon><List /></el-icon>
            </div>
            <span>Lista de dispositivos</span>
            <div class="panel-tools">
              <el-switch
                v-model="showRegion"
                active-text="Região"
                inactive-text="Grupo"
                @change="handleTreeTypeChange"
              />
            </div>
          </div>
          <div class="panel-body device-list">
            <div v-if="showRegion">
              <RegionTree
                ref="regionTreeRef"
                :showIndex="false"
                :showContextmenu="false"
                :hasDevice="true"
                @handleNodeClick="handleDeviceClick"
                :isContextmenu="false"
              />
            </div>
            <div v-else>
              <GroupTree
                ref="groupTreeRef"
                :showIndex="false"
                :showContextmenu="false"
                :hasDevice="true"
                @handleNodeClick="handleDeviceClick"
                :isContextmenu="false"
              />
            </div>
          </div>
        </div>
      </div>

      <div class="dashboard-panel center-panel">
        <div class="panel-card video-card">
          <div class="panel-title">
            <div class="title-icon">
              <el-icon><VideoPlay /></el-icon>
            </div>
            <span>Ao vivo</span>
            <div class="panel-tools">
              <div v-if="centerTab === 'video'" class="split-tools-inline">
                <el-radio-group v-model="splitCount" size="small" @change="handleSplitChange" class="split-radio-group">
                  <el-radio-button :value="1">1</el-radio-button>
                  <el-radio-button :value="4">4</el-radio-button>
                  <el-radio-button :value="6">6</el-radio-button>
                  <el-radio-button :value="9">9</el-radio-button>
                  <el-radio-button :value="12">12</el-radio-button>
                  <el-radio-button :value="16">16</el-radio-button>
                  <el-radio-button :value="25">25</el-radio-button>
                </el-radio-group>
              </div>
              <el-tabs v-model="centerTab" type="card" size="small">
                <el-tab-pane label="Vídeo" name="video" />
                <el-tab-pane label="Mapa" name="map" />
              </el-tabs>
            </div>
          </div>
          <div class="panel-body" v-show="centerTab === 'video'">
            <div class="video-grid" :style="gridStyle">
              <div
                v-for="i in splitCount"
                :key="i"
                class="video-item"
                :class="{ active: playerIdx === (i-1) }"
                @click="playerIdx = (i-1)"
              >
                <div v-if="!videoUrls[i-1]" class="no-video" :style="{ gap: `${getNoVideoSize(i-1).gap}px` }">
                  <div class="no-video-icon" :style="{ width: `${getNoVideoSize(i-1).iconSize}px`, height: `${getNoVideoSize(i-1).iconSize}px`, borderRadius: `${getNoVideoSize(i-1).iconSize / 4}px` }">
                    <el-icon :size="getNoVideoSize(i-1).iconSize * 0.6"><VideoCamera /></el-icon>
                  </div>
                  <span :style="{ fontSize: `${getNoVideoSize(i-1).fontSize}px` }">{{ videoTips[i-1] || 'Selecione um dispositivo para reproduzir' }}</span>
                </div>
                <div v-else class="video-player">
                  <div class="close-btn" @click.stop="deleteClick(i-1)" :style="{ 
                    width: `${Math.max(20, 28 - (splitCount - 1) * 0.3)}px`, 
                    height: `${Math.max(20, 28 - (splitCount - 1) * 0.3)}px`, 
                    borderRadius: `${Math.max(4, 8 - (splitCount - 1) * 0.15)}px`,
                    top: `${Math.max(4, 8 - (splitCount - 1) * 0.15)}px`,
                    right: `${Math.max(4, 8 - (splitCount - 1) * 0.15)}px`
                  }">
                    <el-icon :size="Math.max(12, 16 - (splitCount - 1) * 0.2)"><Close /></el-icon>
                  </div>
                  <EasyPlayer
                      :ref="`dashboard-player${i-1}`"
                      :id="`dashboard-player${i-1}`"
                      class="easy-player"
                      width="100"
                      height="100"
                      :isPercentage="true"
                      :quality="quality"
                      :defaultQuality="defaultQuality"
                      :isPtz="isPtz"
                      :isQuality="isQuality"
                      :hasAudio="enableAudio[i-1] === '1'"
                      :isMute="enableAudio[i-1] === '1'"
                      :isLive="isLive"
                      :videoUrl="videoUrls[i-1]"
                    />
                </div>
              </div>
            </div>
          </div>
          <div class="panel-body" v-show="centerTab === 'map'" id="dashboard-map" style="height: 100%;"></div>
        </div>
      </div>

      <div class="dashboard-panel right-panel">
        <div class="panel-card">
          <div class="panel-title">
            <div class="title-icon">
              <el-icon><DataAnalysis /></el-icon>
            </div>
            <span>Estatísticas de dispositivos</span>
          </div>
          <div class="panel-body">
            <div class="device-stats-wrapper">
              <LeftTop ref="leftTopRef" />
            </div>
          </div>
        </div>

        <div class="panel-card">
          <div class="panel-title">
            <div class="title-icon">
              <el-icon><Odometer /></el-icon>
            </div>
            <span>Recursos do sistema</span>
          </div>
          <div class="panel-body">
            <el-tabs v-model="activeResourceTab" class="resource-tabs" @tab-change="handleResourceTabChange">
              <el-tab-pane label="CPU" name="cpu">
                <div class="resource-item-wrapper" v-if="activeResourceTab === 'cpu'" :key="'cpu-' + tabKey">
                  <RightTop ref="rightTopRef" />
                </div>
              </el-tab-pane>
              <el-tab-pane label="Rede" name="net">
                <div class="resource-item-wrapper" v-if="activeResourceTab === 'net'" :key="'net-' + tabKey">
                  <LeftBottom ref="leftBottomRef" />
                </div>
              </el-tab-pane>
              <el-tab-pane label="Memória" name="mem">
                <div class="resource-item-wrapper" v-if="activeResourceTab === 'mem'" :key="'mem-' + tabKey">
                  <BottomCenter ref="bottomCenterRef" />
                </div>
              </el-tab-pane>
              <el-tab-pane label="Disco" name="disk">
                <div class="resource-item-wrapper" v-if="activeResourceTab === 'disk'" :key="'disk-' + tabKey">
                  <RightBottom ref="rightBottomRef" />
                </div>
              </el-tab-pane>
              <el-tab-pane label="Servidor de mídia" name="media">
                <div class="resource-item-wrapper" v-if="activeResourceTab === 'media'" :key="'media-' + tabKey">
                  <TopCenter ref="topCenterRef" />
                </div>
              </el-tab-pane>
            </el-tabs>
          </div>
        </div>
      </div>
    </div>

    <!-- Reprodução de vídeo Modal -->
    <el-dialog :title="`Reprodução de vídeo-${mapDeviceRow.deviceName || ''}`"
               v-model="easyPlayerOpen"
               width="840px"
               append-to-body
               draggable
               @close="closeEasyPlayer"
               :z-index="99999"
               class="dashboard-video-dialog"
    >
      <div style="width: 100%;height: 100%;display: flex;justify-content: center" v-if="easyPlayerOpen">
        <EasyPlayer
            ref="mapEasyPlayerRef"
            style="width: 800px;height: 400px;"
            width="100"
            height="100"
            :isPercentage="true"
            :quality="mapQuality"
            :defaultQuality="mapDefaultQuality"
            :isPtz="mapIsPtz"
            :isQuality="mapIsQuality"
            :hasAudio="mapDeviceRow.enableAudio === '1'"
            :isMute="mapDeviceRow.enableAudio === '1'"
            :isLive="mapIsLive"
            :videoUrl="mapWsUrl"
            @ptz="handleMapPtz"/>
      </div>

      <el-tabs v-model="mapTabActiveName"
               type="card"
               :stretch="true"
               v-if="easyPlayerOpen"
               style="margin-top: 10px;">
        <el-tab-pane label="Ao vivo" name="media">
          <el-row :gutter="10">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">Endereço de reprodução: </span></el-col>
            <el-col :span="21">
              <el-input v-model="mapFlvUrl" :disabled="true">
                <template #prepend>Endereço FLV</template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleMapCopy(mapFlvUrl)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>

          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">iframe：</span></el-col>
            <el-col :span="21">
              <el-input v-model="mapSharedIframe" :disabled="true">
                <template #prepend>iframe：</template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleMapCopy(mapSharedIframe)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>

          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">Endereço do recurso: </span></el-col>
            <el-col :span="21">
              <el-input v-model="mapRtcUrl" :disabled="true">
                <template #prepend>
                  <StreamDropdown :stream-info="mapStreamInfo"/>
                </template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleMapCopy(mapWsUrl)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>
        </el-tab-pane>
        <el-tab-pane label="Informações de codificação" name="codec">
          <div class="media-info-wrapper">
            <MediaInfo v-if="mapTabActiveName === 'codec' && mapStreamInfo" ref="mapMediaInfo" :app="mapStreamInfo.app"
                       :stream="mapStreamInfo.stream" :mediaServerId="mapStreamInfo.mediaServerId"></MediaInfo>
          </div>
        </el-tab-pane>
        <el-tab-pane label="Controle PTZ" name="control">
          <div v-if="!mapIsPtz" style="text-align: center; padding: 40px; color: #909399;">
            <el-icon style="font-size: 48px; margin-bottom: 16px;"><InfoFilled/></el-icon>
            <p>Este dispositivo não suporta controle PTZ</p>
          </div>
          <div v-else style="display: grid; grid-template-columns: 240px auto; height: 180px; overflow: auto" v-if="mapTabActiveName === 'control'">
            <div style="display: grid; grid-template-columns: 100px auto;">
              <div class="control-wrapper">
                <div class="control-btn control-top" @mousedown="ptzMapCamera('up')" @mouseup="ptzMapCamera('stop')">
                  <el-icon class="icon">
                    <CaretTop/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-left" @mousedown="ptzMapCamera('left')" @mouseup="ptzMapCamera('stop')">
                  <el-icon class="icon">
                    <CaretLeft/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-bottom" @mousedown="ptzMapCamera('down')" @mouseup="ptzMapCamera('stop')">
                  <el-icon class="icon">
                    <CaretBottom/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-right" @mousedown="ptzMapCamera('right')" @mouseup="ptzMapCamera('stop')">
                  <el-icon class="icon">
                    <CaretRight/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-round">
                  <div class="control-round-inner"><i class="fa fa-pause-circle"></i></div>
                </div>
                <div class="contro-speed" style="position: absolute; left: 4px; top: 112px; width: 100px;">
                  <el-slider v-model="mapControSpeed" :min="1" :max="mapControSpeedMax"></el-slider>
                </div>
              </div>
              <div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzMapCamera('zoomin')" @mouseup="ptzMapCamera('stop')" title="Zoom+">
                    <el-icon class="control-zoom-btn" style="font-size: 24px;">
                      <ZoomIn/>
                    </el-icon>
                  </div>
                  <div @mousedown="ptzMapCamera('zoomout')" @mouseup="ptzMapCamera('stop')" title="Zoom-">
                    <el-icon class="control-zoom-btn" style="font-size: 24px;">
                      <ZoomOut/>
                    </el-icon>
                  </div>
                </div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzMapCamera('near')" @mouseup="ptzMapCamera('stop')" title="Foco+">
                    <i class="iconfont icon-bianjiao-fangda control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                  <div @mousedown="ptzMapCamera('far')" @mouseup="ptzMapCamera('stop')" title="Foco-">
                    <i class="iconfont icon-bianjiao-suoxiao control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                </div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzMapCamera('in')" @mouseup="ptzMapCamera('stop')" title="Íris+">
                    <i class="iconfont icon-guangquan control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                  <div @mousedown="ptzMapCamera('out')" @mouseup="ptzMapCamera('stop')" title="Íris-">
                    <i class="iconfont icon-guangquan-guanbi control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                </div>
              </div>
            </div>
            <div style="display: flex; flex-direction: column;">
              <div class="preset-panel">
                <el-select v-model="mapSelectedPresetIndex" placeholder="Selecionar preset" class="preset-select" clearable @change="handleMapPresetSelect">
                  <el-option v-for="preset in mapPresetList" :key="preset.index" :label="preset.name || `Preset${preset.index}`" :value="preset.index" />
                </el-select>
                <div class="preset-buttons">
                  <el-button type="primary" size="small" @click="handleMapGotoPreset" :disabled="!mapSelectedPresetIndex">
                    Chamar
                  </el-button>
                  <el-button type="success" size="small" @click="openMapSetPresetDialog">
                    Configurações
                  </el-button>
                  <el-button type="danger" size="small" @click="handleMapDeletePreset" :disabled="!mapSelectedPresetIndex">
                    Excluir
                  </el-button>
                </div>
                <el-button type="primary" link @click="loadMapPresetList" class="refresh-btn">
                  <el-icon><Refresh /></el-icon>
                  Atualizar
                </el-button>
              </div>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-dialog>

    <!-- Alterar a localização do dispositivo diálogo -->
    <el-dialog draggable title="Alterar a localização do dispositivo" v-model="openPosition" width="500px" append-to-body>
      <el-form ref="formPositionRef" :model="formPosition" label-width="128px">
        <el-form-item label="Longitude">
          <el-input v-model="formPosition.longitude" placeholder="Digite a longitude" />
        </el-form-item>

        <el-form-item label="Latitude">
          <el-input v-model="formPosition.latitude" placeholder="Digite a latitude" />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="formPositionSubmit">Confirmar</el-button>
          <el-button @click="openPosition = false">Cancelar</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- diálogo de definição de preset -->
    <el-dialog title="Salvar preset" v-model="mapPresetDialogVisible" width="400px" append-to-body>
      <el-form ref="mapPresetFormRef" :model="mapPresetForm" :rules="mapPresetRules" label-width="120px">
        <el-form-item label="Código" prop="index">
          <el-input-number v-model="mapPresetForm.index" :min="1" :max="255" style="width: 100%;" />
        </el-form-item>
        <el-form-item label="Nome" prop="name">
          <el-input v-model="mapPresetForm.name" placeholder="Digite o nome do preset" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="mapPresetDialogVisible = false">Cancelar</el-button>
        <el-button type="primary" @click="handleMapSetPreset">Confirmar</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="Dashboard">
import { ref, computed, onMounted, onUnmounted, onBeforeUnmount, nextTick, watch, getCurrentInstance, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElLoading } from 'element-plus'
import { Monitor, Refresh, FullScreen, DataAnalysis, Odometer, VideoPlay, VideoCamera, List, Back, Close, Setting, DocumentCopy, InfoFilled, CaretTop, CaretLeft, CaretBottom, CaretRight, ZoomIn, ZoomOut } from '@element-plus/icons-vue'
import screenFull from 'screenfull'
import useClipboard from 'vue-clipboard3'
import LeftTop from '../../components/home/left-top.vue'
import TopCenter from '../../components/home/top-center.vue'
import RightTop from '../../components/home/right-top.vue'
import LeftBottom from '../../components/home/left-bottom.vue'
import BottomCenter from '../../components/home/bottom-center.vue'
import RightBottom from '../../components/home/right-bottom.vue'
import RegionTree from '@/views/components/common/RegionTree.vue'
import GroupTree from '@/views/components/common/GroupTree.vue'
import EasyPlayer from '@/components/EasyPlayer'
import StreamDropdown from '@/components/Channel/streamDropdown.vue'
import MediaInfo from '@/components/Channel/mediaInfo.vue'
import { getDeviceStatistics, getSystemInfo } from '@/api/qs/system'
import { getMediaLoad } from '@/api/qs/zlm'
import { getDevice, getVideoSnapshot, updateDevice, startPtz, endPtz, getPresetList, setPreset, gotoPreset, deletePreset } from '@/api/qs/device'
import { queryRegionForDevice } from '@/api/qs/region'
import { queryGroupForDevice } from '@/api/qs/group'
import { getConfigKey } from '@/api/system/config'
import {
  L,
  criarMapa,
  iconeDispositivo,
  adicionarMenuContexto,
  CENTRO_PADRAO,
  ZOOM_PADRAO,
  ZOOM_DISPOSITIVO,
} from '@/utils/mapa'
import { streamPullPlay, rtpPlay, streamPullPush, startGb28181Play, startJt1078Play, loadRecord } from '@/api/qs/zlm'
import type { PullConfig, RTPServerParam } from '@/types/api'

const { toClipboard } = useClipboard()

const router = useRouter()

const currentTime = ref('')
const currentDate = ref('')
const splitCount = ref(4)
const centerTab = ref('video')
let mapInitialized = false
let mapCenterConfig: any = null

let map = null
let channelMap = []
let currentOpenInfoWindow = null
let markerMap = new Map()
let removerMenu: (() => void) | null = null

/**
 * Remove os marcadores de dispositivo, preservando a camada de tiles.
 *
 * O `map.clearOverLays()` do Tianditu apagava tudo; no Leaflet a camada base e uma layer
 * como qualquer outra, entao a remocao passa pelo markerMap, que rastreia o que este
 * componente criou.
 */
function limparMarcadores() {
  if (!map) return
  markerMap.forEach((m) => map.removeLayer(m))
  markerMap.clear()
  currentOpenInfoWindow = null
}

/**
 * Coordenada utilizavel. O teste anterior (`lng < 0 || lat < 0`) descartava qualquer
 * ponto do Brasil, onde ambas sao negativas. Ver BUGS-ENCONTRADOS B-033.
 */
function temCoordenada(d: any) {
  const lat = Number(d?.latitude)
  const lng = Number(d?.longitude)
  return Number.isFinite(lat) && Number.isFinite(lng)
      && lat !== 0 && lng !== 0
      && lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180
}
const videoUrls = ref([])
const videoTips = ref([])
const enableAudio = ref([])
const deviceRows = ref([])
const playerIdx = ref(0)
const currentPlayerIndex = ref(0)
const activeResourceTab = ref('cpu')
const tabKey = ref(0)
const showRegion = ref(false)

// conforme Mosaico número calcula Ícone e texto Tamanho
const getNoVideoSize = computed(() => {
  return (index: number) => {
    const count = splitCount.value
    let iconSize = 40
    let fontSize = 13
    let gap = 12
    
    if (count === 1) {
      iconSize = 64
      fontSize = 16
      gap = 20
    } else if (count === 4) {
      iconSize = 48
      fontSize = 14
      gap = 16
    } else if (count === 6) {
      iconSize = 40
      fontSize = 13
      gap = 12
    } else if (count === 9) {
      iconSize = 36
      fontSize = 12
      gap = 10
    } else if (count === 12) {
      iconSize = 32
      fontSize = 11
      gap = 8
    } else if (count === 16) {
      iconSize = 28
      fontSize = 10
      gap = 6
    } else if (count === 25) {
      iconSize = 24
      fontSize = 9
      gap = 5
    }
    
    return { iconSize, fontSize, gap }
  }
})

// player relacionado Propriedade
const quality = ref(['SD', 'HD', 'Full HD'])
const defaultQuality = ref('HD')
const isPtz = ref(true)
const isQuality = ref(true)
const isLive = ref(true)

const deviceStats = ref({
  total: 0,
  online: 0,
  offline: 0
})

// Reproduzir Modal relacionado
const easyPlayerOpen = ref(false)
const mapDeviceRow = ref({})
const mapRtcUrl = ref('')
const mapFlvUrl = ref('')
const mapWsUrl = ref('')
const mapSharedIframe = ref('')
const mapTabActiveName = ref('media')
const mapStreamInfo = ref({})
const mapQuality = ref(['SD', 'HD', 'Full HD'])
const mapDefaultQuality = ref('HD')
const mapIsPtz = ref(true)
const mapIsQuality = ref(true)
const mapIsLive = ref(true)
const mapControSpeed = ref(5)

const closeEasyPlayer = () => {
  console.log('closeEasyPlayer called')
  easyPlayerOpen.value = false
}

const checkDialogElement = () => {
  setTimeout(() => {
    const dialogs = document.querySelectorAll('.el-dialog')
    console.log('Found el-dialog elements:', dialogs.length)
    dialogs.forEach((dialog, index) => {
      console.log(`Dialog ${index}:`, dialog)
      console.log(`Dialog ${index} display:`, window.getComputedStyle(dialog).display)
      console.log(`Dialog ${index} visibility:`, window.getComputedStyle(dialog).visibility)
      console.log(`Dialog ${index} z-index:`, window.getComputedStyle(dialog).zIndex)
    })
    
    const dialogWrappers = document.querySelectorAll('.el-overlay')
    console.log('Found el-overlay elements:', dialogWrappers.length)
    dialogWrappers.forEach((wrapper, index) => {
      console.log(`Overlay ${index}:`, wrapper)
      console.log(`Overlay ${index} display:`, window.getComputedStyle(wrapper).display)
    })
  }, 100)
}
const mapControSpeedMax = ref(10)
const mapLastPtzCommand = ref('up')
const mapIsPresetSupported = ref(true)
const openPosition = ref(false)
const formPosition = ref({})

// Preset relacionado
const mapPresetList = ref([])
const mapSelectedPresetIndex = ref(null)
const mapPresetDialogVisible = ref(false)
const mapPresetFormRef = ref()
const mapPresetForm = reactive({
  index: 1,
  name: ''
})
const mapPresetRules = {
  index: [{ required: true, message: 'Digite o código do preset', trigger: 'blur' }],
  name: [{ required: true, message: 'Digite o nome do preset', trigger: 'blur' }]
}

const { proxy } = getCurrentInstance() as any

const gridStyle = computed(() => {
  let columns = '1fr'
  let rows = '1fr'
  
  if (splitCount.value === 4) {
    columns = '1fr 1fr'
    rows = '1fr 1fr'
  } else if (splitCount.value === 6) {
    columns = '1fr 1fr 1fr'
    rows = '1fr 1fr'
  } else if (splitCount.value === 9) {
    columns = '1fr 1fr 1fr'
    rows = '1fr 1fr 1fr'
  } else if (splitCount.value === 12) {
    columns = '1fr 1fr 1fr 1fr'
    rows = '1fr 1fr 1fr'
  } else if (splitCount.value === 16) {
    columns = '1fr 1fr 1fr 1fr'
    rows = '1fr 1fr 1fr 1fr'
  } else if (splitCount.value === 25) {
    columns = '1fr 1fr 1fr 1fr 1fr'
    rows = '1fr 1fr 1fr 1fr 1fr'
  }
  
  return {
    display: 'grid',
    gridTemplateColumns: columns,
    gridTemplateRows: rows,
    gap: '8px',
    height: '100%'
  }
})

function updateTime() {
  const now = new Date()
  currentTime.value = now.toLocaleTimeString('zh-CN', {
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  })
  currentDate.value = now.toLocaleDateString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    weekday: 'short'
  })
}

let timer: number | null = null
let dataTimer: number | null = null

// Localização Editar relacionado função
function handleEdit(row) {
  getDevice(row.id).then((res) => {
    formPosition.value = {
      id: res.data.id,
      longitude: res.data.longitude,
      latitude: res.data.latitude,
    }
    openPosition.value = true
  })
}

function formPositionSubmit() {
  updateDevice(formPosition.value).then(async () => {
    proxy.$modal.msgSuccess('Alterado com sucesso');
    openPosition.value = false
    if (currentOpenInfoWindow) {
      currentOpenInfoWindow.closePopup();
    }
    await queryForDeviceFun()
  }).catch(() => {
  })
}

// observa a abertura do diálogo de reprodução e carrega a lista de presets
watch(easyPlayerOpen, (newVal) => {
  console.log('easyPlayerOpen changed to:', newVal)
  if (newVal) {
    checkDialogElement()
    if (mapIsPtz.value && mapIsPresetSupported.value) {
      setTimeout(() => {
        loadMapPresetList();
      }, 500);
    }
  }
})

// Escuta aba Alternar
watch(centerTab, async (newTab) => {
  if (newTab === 'map') {
    if (!mapInitialized) {
      await initMap()
    } else {
      nextTick(() => {
        if (map) {
          queryForDeviceFun()
        }
      })
    }
  }
})

onMounted(() => {
  document.documentElement.classList.add('dark')
  
  updateTime()
  timer = window.setInterval(updateTime, 1000)
  
  loadData()
  dataTimer = window.setInterval(loadData, 5000)
  
  while (videoUrls.value.length < splitCount.value) {
    videoUrls.value.push('')
    videoTips.value.push('')
    enableAudio.value.push('')
    deviceRows.value.push(null)
  }
  
  // expõe expõe todo escopo método （ conforme foto map/index.vue Forma ）
  (window as any).handlePlay = (id) => {
    channelMap.forEach(async (channel) => {
      if (String(channel.id) === id) {
        if (channel) {
          if (currentOpenInfoWindow) {
            currentOpenInfoWindow.closePopup()
          }
          await mapPlay(channel.id)
        }
      }
    })
  }
  
  (window as any).handlePosition = (id) => {
    channelMap.forEach((item) => {
      if (String(item.id) === id) {
        if (item) {
          handleEdit({
            id: item.id,
            type: "position"
          })
        }
      }
    })
  }
})

onUnmounted(() => {
  document.documentElement.classList.remove('dark')
  if (timer) {
    clearInterval(timer)
  }
  if (dataTimer) {
    clearInterval(dataTimer)
  }
  if (typeof window !== 'undefined') {
    delete (window as any).handlePlay
    delete (window as any).handlePosition
  }
  // O Leaflet tem destrutor, diferente da API anterior: sem ele os listeners de
  // move/zoom do minimapa e o menu de contexto ficam presos a um container ja removido.
  if (map) {
    limparMarcadores()
    removerMenu?.()
    removerMenu = null
    map.remove()
    map = null
    mapInitialized = false
  }
})

// Mapa inicializa
async function initMap() {
  const res = await getConfigKey("sys.map.param")
  
  nextTick(async () => {
    if (!res.msg || res.msg === '') {
      proxy.$modal.msgError("Configure os parâmetros padrão do mapa.")
      return
    }
    const [lng, lat, zoom] = res.msg.split(',').map(Number)
    mapCenterConfig = { lng, lat, zoom }
    
    // sys.map.param guarda "lng,lat,zoom"; se vier incompleto usa o centro default.
    const centro = (Number.isFinite(lat) && Number.isFinite(lng))
        ? [lat, lng]
        : CENTRO_PADRAO

    map = criarMapa('dashboard-map', {
      centro,
      zoom: Number.isFinite(zoom) ? zoom : ZOOM_PADRAO,
    })

    removerMenu = adicionarMenuContexto(map, [
      {texto: 'Ampliar', acao: () => map.zoomIn()},
      {texto: 'Reduzir', acao: () => map.zoomOut()},
      {texto: null},
      {texto: 'Ver o Brasil inteiro', acao: () => map.setView(CENTRO_PADRAO, ZOOM_PADRAO)},
    ])

    mapInitialized = true
    await queryForDeviceFun()
  })
}

// Atualizar Mapa Exibir
function refreshMap() {
  if (!map || !mapCenterConfig) return
  
  nextTick(() => {
    // O painel muda de layout (abas, splitter): o Leaflet precisa remedir o container,
    // senao fica com tiles cortados.
    map.invalidateSize()
    setTimeout(() => {
      map.setView([mapCenterConfig.lat, mapCenterConfig.lng], mapCenterConfig.zoom)
      queryForDeviceFun()
    }, 100)
  })
}

function refreshData() {
  loadData()
  ElMessage.success('Dados atualizados')
}

function loadData() {
  getSystemInfo().then(res => {
    proxy.$refs.rightTopRef?.setData?.(res.data.cpu)
    proxy.$refs.leftBottomRef?.setData?.(res.data.net)
    proxy.$refs.bottomCenterRef?.setData?.(res.data.mem)
    proxy.$refs.rightBottomRef?.setData?.(res.data.disk)
  })
  
  getDeviceStatistics().then(res => {
    proxy.$refs.leftTopRef?.setData?.(res.data)
    deviceStats.value = {
      total: res.data.totalDeviceCount || 0,
      online: res.data.totalOnlineCount || 0,
      offline: res.data.totalOfflineCount || 0
    }
  })
}

function goBack() {
  window.location.href = '/'
}

function toggleFullScreen() {
  if (screenFull.isEnabled) {
    screenFull.toggle()
  }
}

function handleSplitChange() {
  // garante mantém todos array tamanho suficiente suficiente
  while (videoUrls.value.length < splitCount.value) {
    videoUrls.value.push('')
    videoTips.value.push('')
    enableAudio.value.push('')
    deviceRows.value.push(null)
  }
}

function handleTreeTypeChange() {
  // alterna o tipo de componente de árvore
  if (centerTab.value === 'map' && map) {
    queryForDeviceFun()
  }
}

// armamento XSS(simples escape）
function escapeHtml(str: string) {
  if (typeof str !== 'string') return str == null ? '' : String(str)
  return str.replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
}

async function queryForDeviceFun() {
  if (!map) return
  
  limparMarcadores()
  markerMap.clear()

  let res = {}
  if (showRegion.value) {
    res = await queryRegionForDevice()
  } else {
    res = await queryGroupForDevice()
  }

  let data = res.data
  if (data.length > 0) {
    channelMap = JSON.parse(JSON.stringify(data))

    for (let i = 0; i < data.length; i++) {
      // Icone pelo formato da camera, mesmo mapeamento de antes, com desenho local.
      const icon = iconeDispositivo(data[i].ptzType)

      // Leaflet e latitude primeiro; o Tianditu era longitude primeiro.
      let marker = L.marker([data[i].latitude, data[i].longitude], {icon: icon}).addTo(map);
      marker._channel = data[i]
      markerMap.set(data[i].id, marker);
      marker.addEventListener("click", function (e) {
        if (currentOpenInfoWindow) {
          currentOpenInfoWindow.closePopup();
        }
        const channel = this._channel

        const sContent = `
              <div style="
                width: 240px;
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                font-size: 13px;
                color: #333;
                line-height: 1.6;
              ">
                <div style="
                  font-size: 15px;
                  font-weight: 700;
                  color: #1a202c;
                  padding-bottom: 8px;
                  margin-bottom: 8px;
                  border-bottom: 1px solid rgba(0,0,0,0.06);
                  display: flex;
                  align-items: center;
                  gap: 6px;
                ">
                  <span style="
                    width: 6px;
                    height: 6px;
                    border-radius: 50%;
                    background: ${channel.status === 'ON' ? '#52c41a' : '#ff4d4f'};
                    display: inline-block;
                  "></span>
                  ${escapeHtml(channel.name)}
                </div>
                <div style="color: #555;">
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">IP</span>
                    <span style="font-weight: 500;">${escapeHtml(channel.ipAddress || 'Desconhecido')}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">Fabricante</span>
                    <span>${escapeHtml(channel.manufacturer || 'Desconhecido')}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">Endereço</span>
                    <span>${escapeHtml(channel.address || 'Desconhecido')}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">Status</span>
                    <span style="color: ${channel.status === 'ON' ? '#52c41a' : '#ff4d4f'}; font-weight: 600;">${channel.status === 'ON' ? 'Online' : 'Offline'}</span>
                  </div>
                </div>
                <div style="margin-top: 10px; display: flex; gap: 8px; justify-content: flex-end;">
                  <button
                    ${channel.status !== 'ON' ? 'disabled' : ''}
                    onclick="window.handlePlay('${channel.id}')"
                    style="
                      padding: 5px 14px;
                      font-size: 12px;
                      border: none;
                      border-radius: 6px;
                      background: #409EFF;
                      color: white;
                      cursor: ${channel.status === 'ON' ? 'pointer' : 'not-allowed'};
                      opacity: ${channel.status === 'ON' ? 1 : 0.45};
                      font-weight: 500;
                      transition: all 0.25s ease;
                    "
                    onmouseover="if(!this.disabled){this.style.transform='translateY(-2px)';this.style.boxShadow='0 4px 12px rgba(64,158,255,0.35)';}"
                    onmouseout="this.style.transform='';this.style.boxShadow='';">
                    ▶ Reproduzir
                  </button>
                </div>
              </div>
              `.trim();
        this.bindPopup(sContent, {maxWidth: 280, autoPan: true}).openPopup();

        currentOpenInfoWindow = marker
      });
    }
  }
}

function handleDeviceClick(data: any) {
  // verifica se é um nó folha (dispositivo)
  if (!data || !data.leaf) {
    return
  }
  // se Atual em Vídeo aba ， direto em Mosaico Reproduzir
  if (centerTab.value === 'video') {
    if (data.id) {
      treeChannelClickEvent(data.id)
    }
  } else {
    // se em Mapa aba ， navega para e Localização do dispositivo e Exibir Informações janela
    if (data.id) {
      navigateToMapAndShowInfo(data.id)
    }
  }
}

function treeChannelClickEvent(id) {
  sendDevicePush(id);
}

// navega para e Mapa e Exibir Informações janela
async function navigateToMapAndShowInfo(id) {
  // verificação de segurança
  if (!id || typeof id !== 'string' && typeof id !== 'number') {
    console.error('Invalid device id:', id)
    return
  }
  await getDevice(id).then((res) => {
    let data = res.data
    if (!temCoordenada(data)) {
      proxy.$modal.msgError("Sem localização")
      return
    }
    map.setView([Number(data.latitude), Number(data.longitude)], ZOOM_DISPOSITIVO)

    const sContent = `
              <div style="
                width: 240px;
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                font-size: 13px;
                color: #333;
                line-height: 1.6;
              ">
                <div style="
                  font-size: 15px;
                  font-weight: 700;
                  color: #1a202c;
                  padding-bottom: 8px;
                  margin-bottom: 8px;
                  border-bottom: 1px solid rgba(0,0,0,0.06);
                  display: flex;
                  align-items: center;
                  gap: 6px;
                ">
                  <span style="
                    width: 6px;
                    height: 6px;
                    border-radius: 50%;
                    background: ${data.deviceStatus === 'ON' ? '#52c41a' : '#ff4d4f'};
                    display: inline-block;
                  "></span>
                  ${escapeHtml(data.deviceName || data.name)}
                </div>
                <div style="color: #555;">
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">IP</span>
                    <span style="font-weight: 500;">${escapeHtml(data.ipAddress || 'Desconhecido')}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">Fabricante</span>
                    <span>${escapeHtml(data.manufacturer || 'Desconhecido')}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">Endereço</span>
                    <span>${escapeHtml(data.address || 'Desconhecido')}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between; padding: 2px 0;">
                    <span style="color: #888;">Status</span>
                    <span style="color: ${data.deviceStatus === 'ON' ? '#52c41a' : '#ff4d4f'}; font-weight: 600;">${data.deviceStatus === 'ON' ? 'Online' : 'Offline'}</span>
                  </div>
                </div>
                <div style="margin-top: 10px; display: flex; gap: 8px; justify-content: flex-end;">
                  <button
                    ${data.deviceStatus !== 'ON' ? 'disabled' : ''}
                    style="
                      padding: 5px 14px;
                      font-size: 12px;
                      border: none;
                      border-radius: 6px;
                      background: #409EFF;
                      color: white;
                      cursor: ${data.deviceStatus === 'ON' ? 'pointer' : 'not-allowed'};
                      opacity: ${data.deviceStatus === 'ON' ? 1 : 0.45};
                      font-weight: 500;
                      transition: all 0.25s ease;
                    "
                    onmouseover="if(!this.disabled){this.style.transform='translateY(-2px)';this.style.boxShadow='0 4px 12px rgba(64,158,255,0.35)';}"
                    onmouseout="this.style.transform='';this.style.boxShadow='';"
                    onclick="window.handlePlay('${data.id}')"
                  >▶ Reproduzir</button>
                </div>
              </div>
              `.trim();
    if (marker) {
      marker.bindPopup(sContent, {maxWidth: 280, autoPan: true}).openPopup();
      currentOpenInfoWindow = marker
    }
    currentOpenInfoWindow = marker
  })
}

function mapPlay(id) {
  // verificação de segurança
  console.log('mapPlay called with id:', id)
  if (!id || typeof id !== 'string' && typeof id !== 'number') {
    console.error('Invalid device id for mapPlay:', id)
    return
  }
  getDevice(id).then((res) => {
    console.log('getDevice response:', res)
    let row = res.data
    console.log('Device row:', row)

    const loading = ElLoading.service({
      lock: true,
      text: 'Processando...',
      background: 'rgba(0, 0, 0, 0.7)',
    })

    if (row.type === '1' || row.type === '2' || row.type === '3' || row.type === '4' || row.type === '5') {
      let data = {
        deviceId: row.id,
        app: '',
        stream: row.deviceCode,
        url: row.liveAddress,
        enable_audio: false,
        enable_mp4: false,
        rtp_type: '1',
        timeOut: 10,
      } as PullConfig;

      if (row.type === '1') {
        data.app = "rtsp"
      } else if (row.type === '2') {
        data.app = "rtmp"
      } else if (row.type === '3') {
        data.app = "flv"
      } else if (row.type === '4') {
        data.app = "hls"
      } else if (row.type === '5') {
        data.app = "onvif"
      }

      if (row.type === '3' && row.flvType === 'ws') {
        if (row.liveAddress != null) {
          data.url = convertWsToHttp(row.liveAddress)
        }
      }

      if (row.protocol === 'UDP') {
        data.rtp_type = '1'
      } else if (row.protocol === 'TCP') {
        data.rtp_type = '0'
      }

      if (row.enableAudio === '1') {
        data.enable_audio = true
      }

      if (row.enableMp4 === '1') {
        data.enable_mp4 = true
      }

      streamPullPlay(data).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            mapFlvUrl.value = res.data.https_flv;
            mapRtcUrl.value = res.data.rtcs;
            mapWsUrl.value = res.data.wss_flv;
          } else {
            mapFlvUrl.value = res.data.flv;
            mapRtcUrl.value = res.data.rtc;
            mapWsUrl.value = res.data.ws_flv;
          }
          mapSharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(mapWsUrl.value) + '"></iframe>';

          mapStreamInfo.value = res.data;
          mapQuality.value = []
          mapDefaultQuality.value = ''
          mapIsPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9';
          mapIsPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12';
          mapIsQuality.value = false
          mapIsLive.value = true
          mapDeviceRow.value = row
          console.log('Setting easyPlayerOpen.value = true')
          
          await nextTick()
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['mapEasyPlayerRef']) {
            proxy.$refs['mapEasyPlayerRef'].play(mapWsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '6') {
      loadRecord(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            mapFlvUrl.value = res.data.https_flv;
            mapRtcUrl.value = res.data.rtcs;
            mapWsUrl.value = res.data.wss_flv;
          } else {
            mapFlvUrl.value = res.data.flv;
            mapRtcUrl.value = res.data.rtc;
            mapWsUrl.value = res.data.ws_flv;
          }
          mapSharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(mapWsUrl.value) + '"></iframe>';

          mapStreamInfo.value = res.data;
          mapQuality.value = []
          mapDefaultQuality.value = ''
          mapIsPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9';
          mapIsPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12';
          mapIsQuality.value = false
          mapIsLive.value = true
          mapDeviceRow.value = row
          console.log('Setting easyPlayerOpen.value = true')
          
          await nextTick()
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['mapEasyPlayerRef']) {
            proxy.$refs['mapEasyPlayerRef'].play(mapWsUrl.value)
          }

          getVideoSnapshot(row.id);
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '7' || row.type === '8' || row.type === '9') {
      let data = {
        app: "haikang",
        streamId: row.deviceCode,
        tcpMode: "0",
        type: row.type,
        id: row.id
      } as RTPServerParam;

      if (row.type === '7') {
        data.app = "haikang"
      } else if (row.type === '8') {
        data.app = "haikang_isup"
      } else if (row.type === '9') {
        data.app = "dahua"
      }

      rtpPlay(data).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            mapFlvUrl.value = res.data.https_flv;
            mapRtcUrl.value = res.data.rtcs;
            mapWsUrl.value = res.data.wss_flv;
          } else {
            mapFlvUrl.value = res.data.flv;
            mapRtcUrl.value = res.data.rtc;
            mapWsUrl.value = res.data.ws_flv;
          }
          mapSharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(mapWsUrl.value) + '"></iframe>';

          mapStreamInfo.value = res.data;
          mapQuality.value = []
          mapDefaultQuality.value = ''
          mapIsPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9';
          mapIsPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12';
          mapIsQuality.value = false
          mapIsLive.value = true
          mapDeviceRow.value = row
          console.log('Setting easyPlayerOpen.value = true')
          
          await nextTick()
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['mapEasyPlayerRef']) {
            proxy.$refs['mapEasyPlayerRef'].play(mapWsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '13') {
      streamPullPush(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            mapFlvUrl.value = res.data.https_flv;
            mapRtcUrl.value = res.data.rtcs;
            mapWsUrl.value = res.data.wss_flv;
          } else {
            mapFlvUrl.value = res.data.flv;
            mapRtcUrl.value = res.data.rtc;
            mapWsUrl.value = res.data.ws_flv;
          }
          mapSharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(mapWsUrl.value) + '"></iframe>';

          mapStreamInfo.value = res.data;
          mapQuality.value = []
          mapDefaultQuality.value = ''
          mapIsPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9';
          mapIsPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12';
          mapIsQuality.value = false
          mapIsLive.value = true
          mapDeviceRow.value = row
          console.log('Setting easyPlayerOpen.value = true')
          
          await nextTick()
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['mapEasyPlayerRef']) {
            proxy.$refs['mapEasyPlayerRef'].play(mapWsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '12') {
      startGb28181Play(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            mapFlvUrl.value = res.data.https_flv;
            mapRtcUrl.value = res.data.rtcs;
            mapWsUrl.value = res.data.wss_flv;
          } else {
            mapFlvUrl.value = res.data.flv;
            mapRtcUrl.value = res.data.rtc;
            mapWsUrl.value = res.data.ws_flv;
          }
          mapSharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(mapWsUrl.value) + '"></iframe>';

          mapStreamInfo.value = res.data;
          mapQuality.value = []
          mapDefaultQuality.value = ''
          mapIsPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9';
          mapIsPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12';
          mapIsQuality.value = false
          mapIsLive.value = true
          mapDeviceRow.value = row
          console.log('Setting easyPlayerOpen.value = true')
          
          await nextTick()
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['mapEasyPlayerRef']) {
            proxy.$refs['mapEasyPlayerRef'].play(mapWsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '14') {
      startJt1078Play(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            mapFlvUrl.value = res.data.https_flv;
            mapRtcUrl.value = res.data.rtcs;
            mapWsUrl.value = res.data.wss_flv;
          } else {
            mapFlvUrl.value = res.data.flv;
            mapRtcUrl.value = res.data.rtc;
            mapWsUrl.value = res.data.ws_flv;
          }
          mapSharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(mapWsUrl.value) + '"></iframe>';

          mapStreamInfo.value = res.data;
          mapQuality.value = []
          mapDefaultQuality.value = ''
          mapIsPtz.value = true;
          mapIsPresetSupported.value = false;
          mapIsQuality.value = false
          mapIsLive.value = true
          mapDeviceRow.value = row
          console.log('Setting easyPlayerOpen.value = true')
          
          await nextTick()
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['mapEasyPlayerRef']) {
            proxy.$refs['mapEasyPlayerRef'].play(mapWsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    }

  })
}

const loadMapPresetList = async () => {
  if (!mapIsPresetSupported.value || !mapDeviceRow.value || !mapDeviceRow.value.id) {
    return
  }
  try {
    const res = await getPresetList(mapDeviceRow.value.id, mapDeviceRow.value.channel);
    if (res && res.data) {
      mapPresetList.value = res.data;
    }
  } catch (err) {
    console.error('Falha ao carregar os presets:', err);
  }
}

const handleMapPresetSelect = (index) => {
  mapSelectedPresetIndex.value = index;
  if (index) {
    mapPresetForm.index = index;
    const preset = mapPresetList.value.find(p => p.index === index);
    if (preset) {
      mapPresetForm.name = preset.name || '';
    }
  }
}

const openMapSetPresetDialog = () => {
  mapPresetForm.index = 1;
  mapPresetForm.name = '';
  if (mapSelectedPresetIndex.value) {
    const preset = mapPresetList.value.find(p => p.index === mapSelectedPresetIndex.value);
    if (preset) {
      mapPresetForm.index = preset.index;
      mapPresetForm.name = preset.name || '';
    }
  }
  mapPresetDialogVisible.value = true;
  nextTick(() => {
    mapPresetFormRef.value?.resetFields();
  })
}

const handleMapSetPreset = async () => {
  if (!mapIsPresetSupported.value || !mapDeviceRow.value || !mapDeviceRow.value.id) {
    return;
  }
  if (!mapPresetFormRef.value) return;
  await mapPresetFormRef.value.validate(async (valid) => {
    if (valid) {
      try {
        await setPreset(mapDeviceRow.value.id, mapDeviceRow.value.channel, mapPresetForm.index, mapPresetForm.name);
        proxy.$modal.msgSuccess('Preset salvo');
        mapPresetDialogVisible.value = false;
        await loadMapPresetList();
      } catch (err) {
        console.error('Falha ao salvar o preset:', err);
      }
    }
  })
}

const handleMapGotoPreset = async () => {
  if (!mapIsPresetSupported.value || !mapDeviceRow.value || !mapDeviceRow.value.id) {
    return;
  }
  const presetIndex = mapSelectedPresetIndex.value || mapPresetForm.index;
  if (!presetIndex) {
    proxy.$modal.msgWarning('Selecione o preset');
    return;
  }
  try {
    await gotoPreset(mapDeviceRow.value.id, mapDeviceRow.value.channel, presetIndex);
    proxy.$modal.msgSuccess('Preset chamado');
  } catch (err) {
    console.error('Falha ao chamar o preset:', err);
  }
}

const handleMapDeletePreset = async () => {
  if (!mapIsPresetSupported.value || !mapDeviceRow.value || !mapDeviceRow.value.id) {
    return;
  }
  const presetIndex = mapSelectedPresetIndex.value || mapPresetForm.index;
  if (!presetIndex) {
    proxy.$modal.msgWarning('Selecione o preset');
    return;
  }
  try {
    await deletePreset(mapDeviceRow.value.id, mapDeviceRow.value.channel, presetIndex);
    proxy.$modal.msgSuccess('Preset excluído');
    mapSelectedPresetIndex.value = null;
    await loadMapPresetList();
  } catch (err) {
    console.error('Falha ao excluir o preset:', err);
  }
}

// Controle PTZ
const handleMapPtzStart = async (command: string) => {
  if (!mapIsPtz.value || !mapDeviceRow.value || !mapDeviceRow.value.id) {
    return;
  }
  mapLastPtzCommand.value = command;
  try {
    await startPtz(mapDeviceRow.value.id, mapDeviceRow.value.channel, command, mapControSpeed.value);
  } catch (err) {
    console.error('Falha no controle PTZ:', err);
  }
}

const handleMapPtzStop = async () => {
  if (!mapIsPtz.value || !mapDeviceRow.value || !mapDeviceRow.value.id) {
    return;
  }
  try {
    await endPtz(mapDeviceRow.value.id, mapDeviceRow.value.channel, mapLastPtzCommand.value);
  } catch (err) {
    console.error('Falha ao parar o controle PTZ:', err);
  }
}

const ptzMapCamera = (command: string) => {
  if (command === 'stop') {
    handleMapPtzStop();
  } else {
    handleMapPtzStart(command);
  }
}

function sendDevicePush(id: any) {
  const idxTmp = playerIdx.value
  videoTips.value[idxTmp] = 'Conectando ao stream...'

  getDevice(id).then((res) => {
    let row = res.data

    if (row.type === '1' || row.type === '2' || row.type === '3' || row.type === '4' || row.type === '5') {
      let data = {
        deviceId: row.id,
        app: '',
        stream: row.deviceCode,
        url: row.liveAddress,
        enable_audio: false,
        enable_mp4: false,
        rtp_type: '1',
        timeOut: 10,
      } as PullConfig;

      if (row.type === '1') {
        data.app = "rtsp"
      } else if (row.type === '2') {
        data.app = "rtmp"
      } else if (row.type === '3') {
        data.app = "flv"
      } else if (row.type === '4') {
        data.app = "hls"
      } else if (row.type === '5') {
        data.app = "onvif"
      }

      if (row.type === '3' && row.flvType === 'ws') {
        if (row.liveAddress != null) {
          data.url = convertWsToHttp(row.liveAddress)
        }
      }

      if (row.protocol === 'UDP') {
        data.rtp_type = '1'
      } else if (row.protocol === 'TCP') {
        data.rtp_type = '0'
      }

      if (row.enableAudio === '1') {
        data.enable_audio = true
      }

      if (row.enableMp4 === '1') {
        data.enable_mp4 = true
      }

      streamPullPlay(data).then(async (res: any) => {
        await nextTick(async () => {
          let videoUrl
          if (location.protocol === 'https:') {
            videoUrl = res.data.wss_flv
          } else {
            videoUrl = res.data.ws_flv
          }

          console.log('Endereço de reprodução:', videoUrl)

          // atualiza as propriedades de reprodução
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12'
          isQuality.value = false
          isLive.value = true

          // limpa primeiro e define os novos URL
          videoUrls.value[idxTmp] = ''
          videoTips.value[idxTmp] = ''
          
          await nextTick()
          
          setPlayUrl(videoUrl, idxTmp)
          setEnableAudio(row.enableAudio, idxTmp)
          deviceRows.value[idxTmp] = row

          await nextTick()
          const playerRef = proxy.$refs[`dashboard-player${idxTmp}`]
          console.log('playerRef:', playerRef)
          if (playerRef && playerRef.length > 0) {
            console.log('Iniciar reprodução')
            playerRef[0].play(videoUrl)
          }
        })
      }).catch(err => {
        console.error('Falha ao puxar o stream:', err)
        videoTips.value[idxTmp] = 'Falha ao reproduzir'
      })
    } else if (row.type === '6') {
      loadRecord(row.id).then(async (res: any) => {
        await nextTick(async () => {
          let videoUrl
          if (location.protocol === 'https:') {
            videoUrl = res.data.wss_flv
          } else {
            videoUrl = res.data.ws_flv
          }

          console.log('Endereço de reprodução:', videoUrl)

          // atualiza as propriedades de reprodução
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12'
          isQuality.value = false
          isLive.value = true

          // limpa primeiro e define os novos URL
          videoUrls.value[idxTmp] = ''
          videoTips.value[idxTmp] = ''
          
          await nextTick()
          
          setPlayUrl(videoUrl, idxTmp)
          setEnableAudio(row.enableAudio, idxTmp)
          deviceRows.value[idxTmp] = row

          await nextTick()
          const playerRef = proxy.$refs[`dashboard-player${idxTmp}`]
          console.log('playerRef:', playerRef)
          if (playerRef && playerRef.length > 0) {
            console.log('Iniciar reprodução')
            playerRef[0].play(videoUrl)
          }
        })
      }).catch(err => {
        console.error('Falha ao puxar o stream:', err)
        videoTips.value[idxTmp] = 'Falha ao reproduzir'
      })
    } else if (row.type === '7' || row.type === '8' || row.type === '9') {
      let data = {
        app: "haikang",
        streamId: row.deviceCode,
        tcpMode: "0",
        type: row.type,
        id: row.id
      } as RTPServerParam;

      if (row.type === '7') {
        data.app = "haikang"
      } else if (row.type === '8') {
        data.app = "haikang_isup"
      } else if (row.type === '9') {
        data.app = "dahua"
      }

      rtpPlay(data).then(async (res: any) => {
        await nextTick(async () => {
          let videoUrl
          if (location.protocol === 'https:') {
            videoUrl = res.data.wss_flv
          } else {
            videoUrl = res.data.ws_flv
          }

          console.log('Endereço de reprodução:', videoUrl)

          // atualiza as propriedades de reprodução
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12'
          isQuality.value = false
          isLive.value = true

          // limpa primeiro e define os novos URL
          videoUrls.value[idxTmp] = ''
          videoTips.value[idxTmp] = ''
          
          await nextTick()
          
          setPlayUrl(videoUrl, idxTmp)
          setEnableAudio(row.enableAudio, idxTmp)
          deviceRows.value[idxTmp] = row

          await nextTick()
          const playerRef = proxy.$refs[`dashboard-player${idxTmp}`]
          console.log('playerRef:', playerRef)
          if (playerRef && playerRef.length > 0) {
            console.log('Iniciar reprodução')
            playerRef[0].play(videoUrl)
          }
        })
      }).catch(err => {
        console.error('Falha ao puxar o stream:', err)
        videoTips.value[idxTmp] = 'Falha ao reproduzir'
      })
    } else if (row.type === '13') {
      streamPullPush(row.id).then(async (res: any) => {
        await nextTick(async () => {
          let videoUrl
          if (location.protocol === 'https:') {
            videoUrl = res.data.wss_flv
          } else {
            videoUrl = res.data.ws_flv
          }

          console.log('Endereço de reprodução:', videoUrl)

          // atualiza as propriedades de reprodução
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12'
          isQuality.value = false
          isLive.value = true

          // limpa primeiro e define os novos URL
          videoUrls.value[idxTmp] = ''
          videoTips.value[idxTmp] = ''
          
          await nextTick()
          
          setPlayUrl(videoUrl, idxTmp)
          setEnableAudio(row.enableAudio, idxTmp)
          deviceRows.value[idxTmp] = row

          await nextTick()
          const playerRef = proxy.$refs[`dashboard-player${idxTmp}`]
          console.log('playerRef:', playerRef)
          if (playerRef && playerRef.length > 0) {
            console.log('Iniciar reprodução')
            playerRef[0].play(videoUrl)
          }
        })
      }).catch(err => {
        console.error('Falha ao puxar o stream:', err)
        videoTips.value[idxTmp] = 'Falha ao reproduzir'
      })
    } else if (row.type === '12') {
      startGb28181Play(row.id).then(async (res: any) => {
        await nextTick(async () => {
          let videoUrl
          if (location.protocol === 'https:') {
            videoUrl = res.data.wss_flv
          } else {
            videoUrl = res.data.ws_flv
          }

          console.log('Endereço de reprodução:', videoUrl)

          // atualiza as propriedades de reprodução
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12'
          isQuality.value = false
          isLive.value = true

          // limpa primeiro e define os novos URL
          videoUrls.value[idxTmp] = ''
          videoTips.value[idxTmp] = ''
          
          await nextTick()
          
          setPlayUrl(videoUrl, idxTmp)
          setEnableAudio(row.enableAudio, idxTmp)
          deviceRows.value[idxTmp] = row

          await nextTick()
          const playerRef = proxy.$refs[`dashboard-player${idxTmp}`]
          console.log('playerRef:', playerRef)
          if (playerRef && playerRef.length > 0) {
            console.log('Iniciar reprodução')
            playerRef[0].play(videoUrl)
          }
        })
      }).catch(err => {
        console.error('Falha ao puxar o stream:', err)
        videoTips.value[idxTmp] = 'Falha ao reproduzir'
      })
    } else if (row.type === '14') {
      startJt1078Play(row.id).then(async (res: any) => {
        await nextTick(async () => {
          let videoUrl
          if (location.protocol === 'https:') {
            videoUrl = res.data.wss_flv
          } else {
            videoUrl = res.data.ws_flv
          }

          console.log('Endereço de reprodução:', videoUrl)

          // atualiza as propriedades de reprodução
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12'
          isQuality.value = false
          isLive.value = true

          // limpa primeiro e define os novos URL
          videoUrls.value[idxTmp] = ''
          videoTips.value[idxTmp] = ''
          
          await nextTick()
          
          setPlayUrl(videoUrl, idxTmp)
          setEnableAudio(row.enableAudio, idxTmp)
          deviceRows.value[idxTmp] = row

          await nextTick()
          const playerRef = proxy.$refs[`dashboard-player${idxTmp}`]
          console.log('playerRef:', playerRef)
          if (playerRef && playerRef.length > 0) {
            console.log('Iniciar reprodução')
            playerRef[0].play(videoUrl)
          }
        })
      }).catch(err => {
        console.error('Falha ao puxar o stream:', err)
        videoTips.value[idxTmp] = 'Falha ao reproduzir'
      })
    }
  })
}

function setPlayUrl(url: string, idx: number) {
  videoUrls.value[idx] = url
}

function setEnableAudio(audio: string, idx: number) {
  enableAudio.value[idx] = audio
}

function deleteClick(index: number) {
  videoUrls.value[index] = ''
  videoTips.value[index] = ''
  enableAudio.value[index] = ''
  deviceRows.value[index] = null
}

const convertWsToHttp = (wsUrl: string) => {
  if (!wsUrl) return wsUrl;
  const regex = /^wss?:\/\//;
  if (regex.test(wsUrl)) {
    if (wsUrl.startsWith('wss://')) {
      return wsUrl.replace(regex, 'https://');
    } else {
      return wsUrl.replace(regex, 'http://');
    }
  }
  return wsUrl;
}

function handleResourceTabChange(tabName: string) {
  tabKey.value++
  // Latência Atualizar dados ， garante mantém componente renderiza novamente depois novamente Configurações
  setTimeout(() => {
    getSystemInfo().then(res => {
      if (tabName === 'cpu') {
        proxy.$refs.rightTopRef?.setData?.(res.data.cpu)
      } else if (tabName === 'net') {
        proxy.$refs.leftBottomRef?.setData?.(res.data.net)
      } else if (tabName === 'mem') {
        proxy.$refs.bottomCenterRef?.setData?.(res.data.mem)
      } else if (tabName === 'disk') {
        proxy.$refs.rightBottomRef?.setData?.(res.data.disk)
      } else if (tabName === 'media') {
        getMediaLoad().then(res => {
          proxy.$refs.topCenterRef?.setData?.(res.data)
        })
      }
    })
  }, 50)
}
</script>

<style scoped lang="scss">
.dashboard-container {
  height: 100vh;
  width: 100vw;
  display: flex;
  flex-direction: column;
  background: linear-gradient(135deg, #0f172a 0%, #1e293b 50%, #0f172a 100%);
  padding: 10px;
  overflow: hidden;
  position: fixed;
  top: 0;
  left: 0;
  z-index: 9999;
  
  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: 
      radial-gradient(circle at 20% 20%, rgba(59, 130, 246, 0.1) 0%, transparent 50%),
      radial-gradient(circle at 80% 80%, rgba(16, 185, 129, 0.08) 0%, transparent 50%),
      radial-gradient(circle at 50% 50%, rgba(139, 92, 246, 0.05) 0%, transparent 60%);
    pointer-events: none;
    z-index: -1;
  }
}

.dashboard-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0 20px;
  background: linear-gradient(180deg, rgba(15, 23, 42, 0.95) 0%, rgba(15, 23, 42, 0.7) 100%);
  backdrop-filter: blur(20px);
  border-radius: 12px;
  border: 1px solid rgba(59, 130, 246, 0.15);
  margin-bottom: 10px;
  box-shadow: 
    0 8px 32px rgba(0, 0, 0, 0.4),
    0 1px 0 rgba(255, 255, 255, 0.05) inset;
  height: 70px;
  position: relative;
  
  &::before,
  &::after {
    content: '';
    position: absolute;
    top: -1px;
    width: 120px;
    height: 32px;
    border: 2px solid #3b82f6;
  }
  
  &::before {
    left: -1px;
    border-right: none;
    border-bottom: none;
    border-radius: 16px 0 0 0;
  }
  
  &::after {
    right: -1px;
    border-left: none;
    border-bottom: none;
    border-radius: 0 16px 0 0;
  }
}

.header-left {
  display: flex;
  align-items: center;
  gap: 16px;
}

.logo-icon {
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #3b82f6 0%, #8b5cf6 100%);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 16px rgba(59, 130, 246, 0.4);
  
  .el-icon {
    font-size: 22px;
    color: white;
  }
}

.header-title {
  h1 {
    font-size: 22px;
    font-weight: 700;
    color: white;
    margin: 0;
    letter-spacing: 2px;
    background: linear-gradient(90deg, #60a5fa, #34d399, #a78bfa);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
  }
  
  p {
    font-size: 10px;
    color: rgba(255, 255, 255, 0.5);
    margin: 2px 0 0 0;
    letter-spacing: 2px;
  }
}

.header-center {
  display: flex;
  gap: 12px;
}

.stat-card {
  min-width: 100px;
  text-align: center;
  padding: 8px 16px;
  background: linear-gradient(135deg, rgba(59, 130, 246, 0.1) 0%, rgba(59, 130, 246, 0.05) 100%);
  border-radius: 10px;
  border: 1px solid rgba(59, 130, 246, 0.2);
  position: relative;
  overflow: hidden;
  
  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 2px;
    background: linear-gradient(90deg, #3b82f6, #10b981, #8b5cf6);
  }
  
  .stat-value {
    font-size: 22px;
    font-weight: 700;
    color: white;
    line-height: 1.2;
    
    &.online {
      color: #10b981;
      text-shadow: 0 0 16px rgba(16, 185, 129, 0.5);
    }
    
    &.offline {
      color: #ef4444;
      text-shadow: 0 0 16px rgba(239, 68, 68, 0.5);
    }
  }
  
  .stat-label {
    font-size: 11px;
    color: rgba(255, 255, 255, 0.6);
    margin-top: 2px;
  }
}

.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
}

.current-time {
  text-align: right;
  
  .time-date {
    font-size: 11px;
    color: rgba(255, 255, 255, 0.5);
  }
  
  .time-clock {
    font-size: 20px;
    font-weight: 700;
    color: white;
    font-family: 'Courier New', monospace;
    letter-spacing: 2px;
  }
}

.header-actions {
  display: flex;
  gap: 6px;
}

.action-btn {
  background: linear-gradient(135deg, rgba(59, 130, 246, 0.2) 0%, rgba(59, 130, 246, 0.1) 100%);
  border: 1px solid rgba(59, 130, 246, 0.3);
  color: white;
  border-radius: 6px;
  padding: 6px 12px;
  transition: all 0.3s;
  font-size: 13px;
  
  &:hover {
    background: linear-gradient(135deg, rgba(59, 130, 246, 0.3) 0%, rgba(59, 130, 246, 0.2) 100%);
    border-color: rgba(59, 130, 246, 0.5);
    transform: translateY(-1px);
  }
}

.dashboard-content {
  flex: 1;
  display: grid;
  grid-template-columns: 320px 1.5fr 320px;
  gap: 10px;
  overflow: hidden;
}

.dashboard-panel {
  display: flex;
  flex-direction: column;
  gap: 10px;
  overflow: hidden;
}

.panel-card {
  background: linear-gradient(135deg, rgba(15, 23, 42, 0.8) 0%, rgba(30, 41, 59, 0.9) 100%);
  backdrop-filter: blur(16px);
  border-radius: 12px;
  border: 1px solid rgba(59, 130, 246, 0.15);
  box-shadow: 
    0 4px 24px rgba(0, 0, 0, 0.3),
    0 1px 0 rgba(255, 255, 255, 0.05) inset;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  flex: 1;
  position: relative;
  
  &::before {
    content: '';
    position: absolute;
    top: 0;
    left: 20px;
    right: 20px;
    height: 1px;
    background: linear-gradient(90deg, transparent, rgba(59, 130, 246, 0.3), transparent);
  }
}

.panel-title {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 14px;
  background: linear-gradient(90deg, rgba(59, 130, 246, 0.1) 0%, transparent 100%);
  border-bottom: 1px solid rgba(59, 130, 246, 0.1);
  position: relative;
  
  .title-icon {
    width: 26px;
    height: 26px;
    background: linear-gradient(135deg, rgba(59, 130, 246, 0.3) 0%, rgba(59, 130, 246, 0.1) 100%);
    border-radius: 6px;
    display: flex;
    align-items: center;
    justify-content: center;
    
    .el-icon {
      font-size: 14px;
      color: #60a5fa;
    }
  }
  
  span {
    font-size: 14px;
    font-weight: 600;
    color: white;
    letter-spacing: 1px;
  }
}

.panel-tools {
  margin-left: auto;
  display: flex;
  align-items: center;
  gap: 16px;
  
  :deep(.el-tabs--card > .el-tabs__header) {
    border: none;
    margin: 0;
  }
  
  :deep(.el-tabs--card > .el-tabs__header .el-tabs__nav-wrap) {
    padding: 0;
  }
  
  :deep(.el-tabs--card > .el-tabs__header .el-tabs__nav) {
    border: none;
    border-radius: 6px;
    background: rgba(59, 130, 246, 0.1);
    padding: 2px;
  }
  
  :deep(.el-tabs--card > .el-tabs__header .el-tabs__item) {
    border: none;
    background: transparent;
    color: rgba(255, 255, 255, 0.6);
    padding: 4px 16px;
    font-size: 12px;
    height: 28px;
    line-height: 28px;
  }
  
  :deep(.el-tabs--card > .el-tabs__header .el-tabs__item.is-active) {
    background: rgba(59, 130, 246, 0.3);
    color: #60a5fa;
    font-weight: 500;
  }
  
  :deep(.el-tabs--card > .el-tabs__header .el-tabs__item:hover) {
    color: #60a5fa;
  }
}

.split-tools-inline {
  :deep(.el-radio-group) {
    background: rgba(59, 130, 246, 0.1);
    border-radius: 6px;
    padding: 2px;
  }
  
  :deep(.el-radio-button__inner) {
    background: transparent;
    border: none;
    color: rgba(255, 255, 255, 0.6);
    padding: 4px 10px;
    font-size: 12px;
    height: 28px;
    line-height: 28px;
  }
  
  :deep(.el-radio-button__original-radio:checked + .el-radio-button__inner) {
    background: rgba(59, 130, 246, 0.3);
    color: #60a5fa;
    font-weight: 500;
  }
  
  :deep(.el-radio-button__inner:hover) {
    color: #60a5fa;
  }
}

.panel-body {
  flex: 1;
  padding: 10px 12px;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  min-height: 0;
}

.device-stats-wrapper {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
}

.device-stats-wrapper > div {
  width: 100% !important;
  height: 100% !important;
}

.resource-tabs {
  height: 100%;
  display: flex;
  flex-direction: column;
  
  :deep(.el-tabs__header) {
    margin: 0 0 10px 0;
  }
  
  :deep(.el-tabs__nav-wrap::after) {
    display: none;
  }
  
  :deep(.el-tabs__item) {
    color: rgba(255, 255, 255, 0.5);
    padding: 0 14px;
    height: 32px;
    line-height: 32px;
    font-size: 13px;
    font-weight: 500;
    
    &.is-active {
      color: #60a5fa;
      font-weight: 600;
    }
    
    &:hover {
      color: rgba(255, 255, 255, 0.8);
    }
  }
  
  :deep(.el-tabs__active-bar) {
    background: linear-gradient(90deg, #3b82f6, #10b981);
    height: 2px;
    border-radius: 1px;
  }
  
  :deep(.el-tabs__content) {
    flex: 1;
    overflow: hidden;
    padding: 0;
  }
  
  :deep(.el-tab-pane) {
    height: 100%;
  }
}

.resource-item-wrapper {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
}

.resource-item-wrapper > div {
  width: 100% !important;
  height: 100% !important;
}

.video-card {
  flex: 1;
}

.video-grid {
  height: 100%;
}

.video-item {
  background: linear-gradient(135deg, rgba(15, 23, 42, 0.9) 0%, rgba(30, 41, 59, 0.8) 100%);
  border-radius: 12px;
  border: 2px solid rgba(59, 130, 246, 0.15);
  overflow: hidden;
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
  cursor: pointer;
  
  &:hover {
    border-color: rgba(59, 130, 246, 0.4);
    transform: translateY(-2px);
    box-shadow: 0 8px 24px rgba(59, 130, 246, 0.2);
  }
  
  &.active {
    border-color: #3b82f6;
    box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.2), 0 8px 24px rgba(59, 130, 246, 0.3);
  }
}

.no-video {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  color: rgba(255, 255, 255, 0.5);
}

.no-video-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 64px;
  height: 64px;
  border-radius: 16px;
  background: rgba(59, 130, 246, 0.1);
  
  .el-icon {
    color: rgba(255, 255, 255, 0.4);
  }
}

.no-video span {
  font-size: 13px;
  font-weight: 500;
  color: rgba(255, 255, 255, 0.6);
}

.video-player {
  width: 100%;
  height: 100%;
  position: relative;
}

.easy-player {
  width: 100% !important;
  height: 100% !important;
}

.close-btn {
  position: absolute;
  top: 8px;
  right: 8px;
  z-index: 100;
  width: 28px;
  height: 28px;
  border-radius: 8px;
  background: rgba(239, 68, 68, 0.9);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  color: white;
  box-shadow: 0 4px 12px rgba(239, 68, 68, 0.4);
  opacity: 0;
  
  &:hover {
    background: #dc2626;
    transform: scale(1.1) rotate(90deg);
    box-shadow: 0 6px 16px rgba(239, 68, 68, 0.5);
  }
}

.split-radio-group {
  :deep(.el-radio-button__inner) {
    display: flex;
    align-items: center;
    justify-content: center;
    text-align: center;
  }
}

.video-item:hover .close-btn {
  opacity: 1;
}

#dashboard-map {
  width: 100%;
  height: 100%;
  min-height: 400px;
}

.device-list {
  ::v-deep .device-tree-container,
  ::v-deep .region-tree-container,
  ::v-deep .group-tree-container {
    background: transparent;
  }
  ::v-deep .tree-content {
    background: transparent;
  }
  ::v-deep .el-tree {
    background: transparent;
  }
  ::v-deep .el-tree-node__label {
    color: rgba(255, 255, 255, 0.85) !important;
  }
  ::v-deep .el-tree-node__content:hover {
    background: rgba(64, 158, 255, 0.15) !important;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2) !important;
  }
  ::v-deep .el-tree-node.is-current > .el-tree-node__content {
    background: linear-gradient(135deg, rgba(64, 158, 255, 0.18) 0%, rgba(64, 158, 255, 0.12) 100%) !important;
    color: #409eff !important;
    box-shadow: 0 4px 16px rgba(64, 158, 255, 0.2) !important;
  }
  ::v-deep .panel-header {
    background: linear-gradient(90deg, rgba(59, 130, 246, 0.1) 0%, transparent 100%) !important;
    border-bottom: 1px solid rgba(59, 130, 246, 0.15) !important;
  }
  ::v-deep .switch-container {
    background: transparent !important;
    border-bottom: 1px solid rgba(59, 130, 246, 0.15) !important;
  }
  ::v-deep .panel-header span {
    color: rgba(255, 255, 255, 0.95) !important;
    font-weight: 600 !important;
    letter-spacing: 0.5px !important;
  }
  ::v-deep .header-icon-wrap {
    background: rgba(59, 130, 246, 0.3) !important;
    color: #60a5fa !important;
  }
  ::v-deep .header-accent {
    background: linear-gradient(to bottom, #3b82f6, #10b981) !important;
  }
  ::v-deep .el-switch__label {
    color: rgba(255, 255, 255, 0.6) !important;
  }
  ::v-deep .el-switch__label.is-active {
    color: rgba(255, 255, 255, 0.9) !important;
  }
  ::v-deep .el-tree-node__expand-icon {
    color: rgba(255, 255, 255, 0.5) !important;
  }
  ::v-deep .el-tree-node__expand-icon.is-leaf {
    color: transparent !important;
  }
  /* Buscar campo ajusta configura */
  ::v-deep .search-area {
    padding: 0 0 12px;
  }
  ::v-deep .search-input {
    .el-input__wrapper {
      background: rgba(30, 41, 59, 0.8);
      box-shadow: 0 0 0 1px rgba(59, 130, 246, 0.2) inset;
      
      &:focus-within {
        box-shadow: 0 0 0 1px rgba(59, 130, 246, 0.5) inset, 0 0 0 3px rgba(59, 130, 246, 0.2);
      }
      
      .el-input__inner {
        color: rgba(255, 255, 255, 0.85);
        
        &::placeholder {
          color: rgba(255, 255, 255, 0.4);
        }
      }
      
      .el-input__prefix,
      .el-input__suffix {
        color: rgba(255, 255, 255, 0.6);
      }
    }
    
    .el-input-group__prepend {
      background: rgba(30, 41, 59, 0.8) !important;
      border-color: rgba(59, 130, 246, 0.2) !important;
      
      .refresh-btn {
        background: rgba(30, 41, 59, 0.8) !important;
        color: rgba(255, 255, 255, 0.7) !important;
        
        &:hover {
          background: rgba(59, 130, 246, 0.2) !important;
          color: #60a5fa !important;
        }
      }
    }
    
    .el-input-group__append {
      background: rgba(30, 41, 59, 0.8) !important;
      border-color: rgba(59, 130, 246, 0.2) !important;
      
      .index-checkbox {
        .el-checkbox__label {
          color: rgba(255, 255, 255, 0.7) !important;
        }
      }
    }
  }
  /* Buscar resultado ajusta configura */
  ::v-deep .result-item {
    background: rgba(30, 41, 59, 0.6) !important;
    border-color: rgba(59, 130, 246, 0.15) !important;
    
    &:hover {
      background: rgba(59, 130, 246, 0.15) !important;
      border-color: rgba(59, 130, 246, 0.3) !important;
    }
    
    &.is-active {
      background: linear-gradient(90deg, rgba(59, 130, 246, 0.15) 0%, rgba(59, 130, 246, 0.1) 100%) !important;
      border-color: rgba(59, 130, 246, 0.3) !important;
    }
  }
  ::v-deep .result-icon-wrap {
    background: rgba(30, 41, 59, 0.8) !important;
  }
  ::v-deep .device-id-badge {
    background: rgba(59, 130, 246, 0.2) !important;
  }
  ::v-deep .result-name {
    color: rgba(255, 255, 255, 0.85) !important;
  }
  ::v-deep .result-id {
    color: rgba(255, 255, 255, 0.5) !important;
  }
}

/* Reprodução de vídeo Modal ajuste para o modo escuro */
:global(.dashboard-video-dialog) {
  & .el-dialog {
    background: rgba(30, 41, 59, 0.95) !important;
    border: 1px solid rgba(59, 130, 246, 0.3) !important;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5) !important;
    backdrop-filter: blur(10px);
  }
  
  & .el-dialog__header {
    background: linear-gradient(90deg, rgba(59, 130, 246, 0.2) 0%, transparent 100%);
    border-bottom: 1px solid rgba(59, 130, 246, 0.2);
  }
  
  & .el-dialog__title {
    color: rgba(255, 255, 255, 0.95) !important;
    font-weight: 600;
    letter-spacing: 0.5px;
  }
  
  & .el-dialog__headerbtn {
    .el-dialog__close {
      color: rgba(255, 255, 255, 0.7) !important;
      
      &:hover {
        color: #60a5fa !important;
      }
    }
  }
  
  & .el-dialog__body {
    color: rgba(255, 255, 255, 0.85);
    
    span {
      color: rgba(255, 255, 255, 0.8) !important;
    }
    
    p {
      color: rgba(255, 255, 255, 0.75) !important;
    }
  }
  
  & .el-tabs {
    .el-tabs__header {
      border-color: rgba(59, 130, 246, 0.2);
    }
    
    .el-tabs__nav-wrap::after {
      background-color: rgba(59, 130, 246, 0.2);
    }
    
    .el-tabs__item {
      color: rgba(255, 255, 255, 0.6) !important;
      
      &:hover {
        color: #60a5fa !important;
      }
      
      &.is-active {
        color: #60a5fa !important;
        background: rgba(59, 130, 246, 0.15) !important;
        border-color: rgba(59, 130, 246, 0.3) !important;
      }
    }
    
    .el-tabs__active-bar {
      background-color: #3b82f6 !important;
    }
  }
  
  & .el-tab-pane {
    color: rgba(255, 255, 255, 0.85) !important;
  }
  
  & .el-input {
    .el-input__wrapper {
      background: rgba(15, 23, 42, 0.8) !important;
      box-shadow: 0 0 0 1px rgba(59, 130, 246, 0.2) inset !important;
    }
    
    .el-input__inner {
      color: rgba(255, 255, 255, 0.85) !important;
    }
    
    .el-input-group__prepend,
    .el-input-group__append {
      background: rgba(15, 23, 42, 0.8) !important;
      border-color: rgba(59, 130, 246, 0.2) !important;
      color: rgba(255, 255, 255, 0.7) !important;
    }
    
    .el-button {
      background: rgba(59, 130, 246, 0.2) !important;
      border-color: rgba(59, 130, 246, 0.3) !important;
      color: #60a5fa !important;
      
      &:hover {
        background: rgba(59, 130, 246, 0.3) !important;
      }
    }
  }
  
  & .el-row {
    span {
      color: rgba(255, 255, 255, 0.8) !important;
    }
  }
  
  & .el-select-dropdown,
  & .el-dropdown-menu {
    background: rgba(15, 23, 42, 0.95) !important;
    border-color: rgba(59, 130, 246, 0.2) !important;
    
    .el-select-dropdown__item,
    .el-dropdown-menu__item {
      color: rgba(255, 255, 255, 0.8) !important;
      
      &:hover {
        background: rgba(59, 130, 246, 0.2) !important;
        color: #60a5fa !important;
      }
      
      &.selected {
        color: #60a5fa !important;
        font-weight: 600;
      }
    }
  }
}

:global(.el-overlay) {
  background-color: rgba(0, 0, 0, 0.6) !important;
  backdrop-filter: blur(4px);
}

/* MediaInfo componente ajuste para o modo escuro */
.dashboard-video-dialog .media-info-wrapper,
.dashboard-video-dialog .media-info {
  background: rgba(15, 23, 42, 0.8) !important;
  border-radius: 8px;
}

.dashboard-video-dialog .media-info-wrapper .media-info,
.dashboard-video-dialog .media-info {
  padding: 12px 16px;
}

.dashboard-video-dialog .media-info-wrapper .media-info .title,
.dashboard-video-dialog .media-info .title {
  color: rgba(255, 255, 255, 0.95) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .refresh-btn,
.dashboard-video-dialog .media-info .refresh-btn {
  color: rgba(255, 255, 255, 0.6) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .refresh-btn:hover,
.dashboard-video-dialog .media-info .refresh-btn:hover {
  color: #60a5fa !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .stat-label,
.dashboard-video-dialog .media-info .stat-label {
  color: rgba(255, 255, 255, 0.6) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .stat-value,
.dashboard-video-dialog .media-info .stat-value {
  color: rgba(255, 255, 255, 0.9) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .detail-section,
.dashboard-video-dialog .media-info .detail-section {
  border-top-color: rgba(59, 130, 246, 0.2) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .block-label,
.dashboard-video-dialog .media-info .block-label {
  color: rgba(255, 255, 255, 0.8) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .tag,
.dashboard-video-dialog .media-info .tag {
  color: rgba(255, 255, 255, 0.8) !important;
  background: rgba(59, 130, 246, 0.1) !important;
  border-color: rgba(59, 130, 246, 0.2) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .tag.success,
.dashboard-video-dialog .media-info .tag.success {
  color: #10b981 !important;
  background: rgba(16, 185, 129, 0.1) !important;
  border-color: rgba(16, 185, 129, 0.2) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .tag.warning,
.dashboard-video-dialog .media-info .tag.warning {
  color: #f59e0b !important;
  background: rgba(245, 158, 11, 0.1) !important;
  border-color: rgba(245, 158, 11, 0.2) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .tag.danger,
.dashboard-video-dialog .media-info .tag.danger {
  color: #ef4444 !important;
  background: rgba(239, 68, 68, 0.1) !important;
  border-color: rgba(239, 68, 68, 0.2) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .el-tag,
.dashboard-video-dialog .media-info .el-tag {
  background: rgba(15, 23, 42, 0.6) !important;
  border-color: rgba(59, 130, 246, 0.2) !important;
  color: rgba(255, 255, 255, 0.85) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .el-tag--success,
.dashboard-video-dialog .media-info .el-tag--success {
  color: #10b981 !important;
  background: rgba(16, 185, 129, 0.15) !important;
  border-color: rgba(16, 185, 129, 0.3) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .el-tag--primary,
.dashboard-video-dialog .media-info .el-tag--primary {
  color: #3b82f6 !important;
  background: rgba(59, 130, 246, 0.15) !important;
  border-color: rgba(59, 130, 246, 0.3) !important;
}

.dashboard-video-dialog .media-info-wrapper .media-info .el-empty__description,
.dashboard-video-dialog .media-info .el-empty__description {
  color: rgba(255, 255, 255, 0.5) !important;
}
</style>
