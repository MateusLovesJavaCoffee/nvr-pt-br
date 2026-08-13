<template>
  <div class="app-container">
    <el-row :gutter="20">
      <splitpanes class="default-theme">
        <pane size="25">
          <el-col>
            <DeviceTree ref="deviceTree"
                        @clickEvent="treeChannelClickEvent"
                        :isContextmenu="true"
                        @playChannel="playChannelFun"
                        @updatePosition="updatePositionFun"
                        @change="deviceTreeChange"
            ></DeviceTree>
          </el-col>
        </pane>

        <pane size="80" style="width: 100%">
          <el-col>
            <div id="Map" style="width: 100%" :style="'height:' + height + 'min-width:' + width"></div>
          </el-col>
        </pane>
      </splitpanes>
    </el-row>

    <!--Alterar a localização do dispositivo-->
    <el-dialog draggable title="Alterar a localização do dispositivo" v-model="openPosition" width="500px" append-to-body>
      <el-form ref="formPositionRef" :model="formPosition" label-width="128px">
        <el-form-item label="Longitude">
          <el-input v-model="formPosition.longitude" placeholder="Digite a longitude">
            <template #append>
              <el-button @click="selectMapPositionFun">
                Selecionar
              </el-button>
            </template>
          </el-input>
        </el-form-item>

        <el-form-item label="Latitude">
          <el-input v-model="formPosition.latitude" placeholder="Digite a latitude">
            <template #append>
              <el-button @click="selectMapPositionFun">
                Selecionar
              </el-button>
            </template>
          </el-input>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="formPositionSubmit">Confirmar</el-button>
          <el-button @click="openPosition = false">Cancelar</el-button>
        </div>
      </template>
    </el-dialog>

    <SelectMapPosition ref="selectMapPositionRef" @onSubmit="selectMapPositionSubmit"/>


    <el-dialog :title="`Reprodução de vídeo-${deviceRow.deviceName}`"
               v-model="easyPlayerOpen"
               width="840px"
               append-to-body
               draggable
               @close="getList"
    >
      <div style="width: 100%;height: 100%;display: flex;justify-content: center" v-if="easyPlayerOpen">
        <EasyPlayer
            ref="EasyPlayerRef"
            style="width: 800px;height: 400px;"
            width="100"
            height="100"
            :isPercentage="true"
            :quality="quality"
            :defaultQuality="defaultQuality"
            :isPtz="isPtz"
            :isQuality="isQuality"
            :hasAudio="deviceRow.enableAudio === '1'"
            :isMute="deviceRow.enableAudio === '1'"
            :isLive="isLive"
            :videoUrl="wsUrl"
            @ptz="handlePtz"/>
      </div>

      <el-tabs v-model="tabActiveName"
               type="card"
               :stretch="true"
               v-if="easyPlayerOpen"
               style="margin-top: 10px;">
        <el-tab-pane label="Ao vivo" name="media">
          <el-row :gutter="10">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">Endereço de reprodução: </span></el-col>
            <el-col :span="21">
              <el-input v-model="flvUrl" :disabled="true">
                <template #prepend>Endereço FLV</template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(flvUrl)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>

          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">iframe：</span></el-col>
            <el-col :span="21">
              <el-input v-model="sharedIframe" :disabled="true">
                <template #prepend>iframe：</template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(sharedIframe)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>

          <el-row :gutter="10" style="margin-top: 10px">
            <el-col :span="3"><span style="width: 80px; line-height: 40px; text-align: right;">Endereço do recurso: </span></el-col>
            <el-col :span="21">
              <el-input v-model="rtcUrl" :disabled="true">
                <template #prepend>
                  <StreamDropdown :stream-info="streamInfo"/>
                </template>
                <template #append>
                  <el-button type="primary" :icon="DocumentCopy" @click="handleCopy(wsUrl)"/>
                </template>
              </el-input>
            </el-col>
          </el-row>
        </el-tab-pane>
        <el-tab-pane label="Informações de codificação" name="codec">
          <MediaInfo v-if="tabActiveName === 'codec' && streamInfo" ref="mediaInfo" :app="streamInfo.app"
                     :stream="streamInfo.stream" :mediaServerId="streamInfo.mediaServerId"></MediaInfo>
        </el-tab-pane>
        <el-tab-pane label="Controle PTZ" name="control">
          <div v-if="!isPtz" style="text-align: center; padding: 40px; color: #909399;">
            <el-icon style="font-size: 48px; margin-bottom: 16px;"><InfoFilled/></el-icon>
            <p>Este dispositivo não suporta controle PTZ</p>
          </div>
          <div v-else style="display: grid; grid-template-columns: 240px auto; height: 180px; overflow: auto" v-if="tabActiveName === 'control'">
            <!-- área de controle à esquerda -->
            <div style="display: grid; grid-template-columns: 100px auto;">
              <!-- Direção controle -->
              <div class="control-wrapper">
                <div class="control-btn control-top" @mousedown="ptzCamera('up')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretTop/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-left" @mousedown="ptzCamera('left')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretLeft/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-bottom" @mousedown="ptzCamera('down')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretBottom/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-btn control-right" @mousedown="ptzCamera('right')" @mouseup="ptzCamera('stop')">
                  <el-icon class="icon">
                    <CaretRight/>
                  </el-icon>
                  <div class="control-inner-btn control-inner"></div>
                </div>
                <div class="control-round">
                  <div class="control-round-inner"><i class="fa fa-pause-circle"></i></div>
                </div>
                <!-- controle de velocidade -->
                <div class="contro-speed" style="position: absolute; left: 4px; top: 112px; width: 100px;">
                  <el-slider v-model="controSpeed" :min="1" :max="controSpeedMax"></el-slider>
                </div>
              </div>
              <!-- controle de zoom, foco e íris -->
              <div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzCamera('zoomin')" @mouseup="ptzCamera('stop')" title="Zoom+">
                    <el-icon class="control-zoom-btn" style="font-size: 24px;">
                      <ZoomIn/>
                    </el-icon>
                  </div>
                  <div @mousedown="ptzCamera('zoomout')" @mouseup="ptzCamera('stop')" title="Zoom-">
                    <el-icon class="control-zoom-btn" style="font-size: 24px;">
                      <ZoomOut/>
                    </el-icon>
                  </div>
                </div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzCamera('near')" @mouseup="ptzCamera('stop')" title="Foco+">
                    <i class="iconfont icon-bianjiao-fangda control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                  <div @mousedown="ptzCamera('far')" @mouseup="ptzCamera('stop')" title="Foco-">
                    <i class="iconfont icon-bianjiao-suoxiao control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                </div>
                <div class="ptz-btn-box">
                  <div @mousedown="ptzCamera('in')" @mouseup="ptzCamera('stop')" title="Íris+">
                    <i class="iconfont icon-guangquan control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                  <div @mousedown="ptzCamera('out')" @mouseup="ptzCamera('stop')" title="Íris-">
                    <i class="iconfont icon-guangquan- control-zoom-btn" style="font-size: 24px;"></i>
                  </div>
                </div>
              </div>
            </div>

            <!-- área de seleção de recursos à direita -->
            <div style="text-align: left">
              <el-tabs type="card" class="ptz-tabs" v-if="isPresetSupported">
                <!-- gerenciamento de presets -->
                <el-tab-pane label="Preset">
                  <div class="preset-panel">
                    <el-select v-model="selectedPresetIndex" placeholder="Selecionar preset" class="preset-select" clearable @change="handlePresetSelect">
                      <el-option v-for="preset in presetList" :key="preset.index" :label="preset.name || `Preset${preset.index}`" :value="preset.index" />
                    </el-select>
                    <div class="preset-buttons">
                      <el-button type="primary" size="small" @click="handleGotoPreset" :disabled="!selectedPresetIndex">
                        Chamar
                      </el-button>
                      <el-button type="success" size="small" @click="openSetPresetDialog">
                        Configurações
                      </el-button>
                      <el-button type="danger" size="small" @click="handleDeletePreset" :disabled="!selectedPresetIndex">
                        Excluir
                      </el-button>
                    </div>
                    <el-button type="primary" link @click="loadPresetList" class="refresh-btn">
                      <el-icon><Refresh /></el-icon>
                      Atualizar
                    </el-button>
                  </div>
                </el-tab-pane>
              </el-tabs>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-dialog>

    <!-- diálogo de definição de preset -->
    <el-dialog title="Salvar preset" v-model="presetDialogVisible" width="400px" append-to-body>
      <el-form ref="presetFormRef" :model="presetForm" :rules="presetRules" label-width="120px">
        <el-form-item label="Código" prop="index">
          <el-input-number v-model="presetForm.index" :min="1" :max="255" style="width: 100%;" />
        </el-form-item>
        <el-form-item label="Nome" prop="name">
          <el-input v-model="presetForm.name" placeholder="Digite o nome do preset" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="presetDialogVisible = false">Cancelar</el-button>
        <el-button type="primary" @click="handleSetPreset">Confirmar</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts" name="Map">
import EasyPlayer from "@/components/EasyPlayer";
import {DocumentCopy, InfoFilled, CaretTop, CaretLeft, CaretBottom, CaretRight, ZoomIn, ZoomOut, Refresh} from '@element-plus/icons-vue'
import StreamDropdown from "@/components/Channel/streamDropdown.vue";
import MediaInfo from "@/components/Channel/mediaInfo.vue";
import useClipboard from "vue-clipboard3";
import DeviceTree from '@/components/DeviceTree'
import SelectMapPosition from '@/components/SelectMapPosition'
import {Pane, Splitpanes} from "splitpanes"
import "splitpanes/dist/splitpanes.css"
import {getConfigKey} from "@/api/system/config";
import {
  L,
  criarMapa,
  iconeDispositivo,
  adicionarMenuContexto,
  CENTRO_PADRAO,
  ZOOM_PADRAO,
  ZOOM_DISPOSITIVO,
} from "@/utils/mapa";
import {queryRegionForDevice} from "@/api/qs/region";
import {queryGroupForDevice} from "@/api/qs/group";
import {getDevice, getVideoSnapshot, updateDevice, startPtz, endPtz, getPresetList, setPreset, gotoPreset, deletePreset} from "@/api/qs/device";
import {PullConfig, RTPServerParam} from "@/types/api";
import {loadRecord, rtpPlay, streamPullPlay, streamPullPush, startGb28181Play, startJt1078Play} from "@/api/qs/zlm";
import {ElLoading} from "element-plus";

const {toClipboard} = useClipboard()

const {proxy} = getCurrentInstance()

var map;
var channelMap = [];
let currentOpenInfoWindow = null;
let markerMap = new Map();
let removerMenu = null;

/**
 * Remove do mapa os marcadores de dispositivo, preservando a camada de tiles.
 *
 * Substitui o `map.clearOverLays()` do Tianditu, que apagava tudo. No Leaflet a camada
 * base e uma layer como qualquer outra, entao limpar indiscriminadamente apagaria o mapa
 * junto -- por isso a remocao usa o markerMap, que ja rastreia o que foi criado aqui.
 */
function limparMarcadores() {
  if (!map) return
  markerMap.forEach((m) => map.removeLayer(m))
  markerMap.clear()
  currentOpenInfoWindow = null
}

/**
 * Coordenada utilizavel.
 *
 * O teste original era `!lng || lng < 0 || !lat || lat < 0`, que descarta qualquer ponto
 * do Brasil: aqui a longitude e sempre negativa e a latitude tambem, fora do extremo
 * norte. Ver BUGS-ENCONTRADOS B-033.
 */
function temCoordenada(d) {
  const lat = Number(d?.latitude)
  const lng = Number(d?.longitude)
  return Number.isFinite(lat) && Number.isFinite(lng)
      && lat !== 0 && lng !== 0
      && lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180
}
const height = ref(document.documentElement.clientHeight - 150 + "px;")
const width = ref(document.documentElement.clientWidth - 600 + "px;")

// Localização
const openPosition = ref(false);
const formPosition = ref({});

// Reproduzir
const easyPlayerOpen = ref(false)
const deviceRow = ref({})
const rtcUrl = ref("");
const flvUrl = ref("");
const wsUrl = ref('');
const tabActiveName = ref('media');
const streamInfo = ref({});
const quality = ref(['SD', 'HD', 'Full HD']);
const defaultQuality = ref('HD');
const isPtz = ref(true);
const isPresetSupported = ref(true); // suporta presets
const isQuality = ref(true);
const isLive = ref(true);

// PTZ
const controSpeed = ref(5);
const controSpeedMax = ref(10);
const lastPtzCommand = ref('up');

// Preset
const presetList = ref([]);
const selectedPresetIndex = ref(null);
const newPresetIndex = ref(1);
const newPresetName = ref('');
const presetDialogVisible = ref(false);
const presetFormRef = ref();
const sharedIframe = ref(null);

// dados do formulário de preset
const presetForm = reactive({
  index: 1,
  name: ''
});

// regras de validação do formulário de preset
const presetRules = {
  index: [
    { required: true, message: 'O código do preset é obrigatório', trigger: 'blur' }
  ],
  name: [
    { required: true, message: 'O nome do preset é obrigatório', trigger: 'blur' }
  ]
};

onMounted(async () => {
  window.onresize = function temp() {
    height.value = document.documentElement.clientHeight - 150 + "px;"
    // width.value = document.documentElement.clientWidth - 200 + "px;"
  }
  const res = await getConfigKey("sys.map.param")

  nextTick(async () => {
    if (res.msg === null || res.msg === '') {
      proxy.$modal.msgError("Configure os parâmetros padrão do mapa.")
      return
    }
    // sys.map.param guarda "lng,lat,zoom" -- mantida a ordem original do parametro para
    // nao invalidar o valor que ja esta configurado no banco. Se vier incompleto, cai no
    // centro default (Brasil), em vez de deixar o mapa em NaN.
    const [lng, lat, zoom] = res.msg.split(',').map(Number);
    const centro: [number, number] = (Number.isFinite(lat) && Number.isFinite(lng))
        ? [lat, lng]
        : (CENTRO_PADRAO as [number, number]);

    map = criarMapa('Map', {
      centro,
      zoom: Number.isFinite(zoom) ? zoom : ZOOM_PADRAO,
    })

    removerMenu = adicionarMenuContexto(map, [
      {texto: 'Ampliar', acao: () => map.zoomIn()},
      {texto: 'Reduzir', acao: () => map.zoomOut()},
      {texto: null},
      {texto: 'Ver o Brasil inteiro', acao: () => map.setView(CENTRO_PADRAO, ZOOM_PADRAO)},
    ])

    await queryForDeviceFun()
  })
})

async function deviceTreeChange(data) {
  await queryForDeviceFun()
}

async function queryForDeviceFun() {
  if (map) {
    limparMarcadores()
  }

  let res = {}
  if (proxy.$refs["deviceTree"].showRegion) {
    res = await queryRegionForDevice();
  } else {
    res = await queryGroupForDevice();
  }


  let data = res.data
  if (data.length > 0) {

    channelMap = JSON.parse(JSON.stringify(data))

    for (let i = 0; i < data.length; i++) {
      // Icone pelo formato da camera: speed dome (1), mini dome (2 e 5), bullet (3 e 4),
      // pino para o resto. Mesmo mapeamento de antes, com desenho local.
      const icon = iconeDispositivo(data[i].ptzType)

      // Leaflet e latitude primeiro; o Tianditu era longitude primeiro.
      let marker = L.marker([data[i].latitude, data[i].longitude], {icon: icon}).addTo(map);
      marker._channel = data[i]
      markerMap.set(data[i].id, marker);
      marker.on("click", function (e) {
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
                    onmouseout="this.style.transform='';this.style.boxShadow='';"
                    onclick="window.handlePlay('${channel.id}')"
                  >▶ Reproduzir</button>
                  <button
                    style="
                      padding: 5px 14px;
                      font-size: 12px;
                      border: none;
                      border-radius: 6px;
                      background: #f0f0f0;
                      color: #555;
                      cursor: pointer;
                      font-weight: 500;
                      transition: all 0.25s ease;
                    "
                    onmouseover="this.style.transform='translateY(-2px)';this.style.background='#e8e8e8';"
                    onmouseout="this.style.transform='';this.style.background='#f0f0f0';"
                    onclick="window.handlePosition('${channel.id}')"
                  >📍 Localização</button>
                </div>
              </div>
              `.trim();
        // maxWidth: o conteudo tem 240px fixos; sem isto o Leaflet limita em 300 e
        // ainda desenha a borda longe do texto. autoPan mantem o popup visivel quando o
        // marcador esta na beirada.
        this.bindPopup(sContent, {maxWidth: 280, autoPan: true}).openPopup();

        currentOpenInfoWindow = marker
      }); // vai rótulo registra Adicionar e Mapa
    }
  }
}

function updatePositionFun(data, type) {
  handleEdit({
    id: data.id,
    type: "position"
  })
}

/**
 * Editar
 *
 * @param row
 */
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

function selectMapPositionFun() {
  proxy.$refs["selectMapPositionRef"].openDialog({
    lat: formPosition.value.latitude,
    lng: formPosition.value.longitude,
  })
}

function selectMapPositionSubmit(data) {
  formPosition.value.longitude = data.lng
  formPosition.value.latitude = data.lat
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

async function treeChannelClickEvent(id) {
  await getDevice(id).then((res) => {
    let data = res.data
    // Nao testar por "< 0": no Brasil a longitude e sempre negativa e a latitude tambem,
    // fora do extremo norte. O teste original descartava qualquer coordenada brasileira.
    // Ver BUGS-ENCONTRADOS B-033.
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
                  ${escapeHtml(data.deviceName)}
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
                  <button
                    style="
                      padding: 5px 14px;
                      font-size: 12px;
                      border: none;
                      border-radius: 6px;
                      background: #f0f0f0;
                      color: #555;
                      cursor: pointer;
                      font-weight: 500;
                      transition: all 0.25s ease;
                    "
                    onmouseover="this.style.transform='translateY(-2px)';this.style.background='#e8e8e8';"
                    onmouseout="this.style.transform='';this.style.background='#f0f0f0';"
                    onclick="window.handlePosition('${data.id}')"
                  >📍 Localização</button>
                </div>
              </div>
              `.trim();
    let marker = markerMap.get(id)
    if (marker) {
      marker.bindPopup(sContent, {maxWidth: 280, autoPan: true}).openPopup();
      currentOpenInfoWindow = marker
    }
  })
}

// armamento XSS(simples escape）
function escapeHtml(str) {
  if (typeof str !== 'string') return str == null ? '' : String(str)
  return str.replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;')
}

async function playChannelFun(data, type) {
  await treeChannelClickEvent(data.id)
  await play(data.id)
}

/**
 * Reproduzir
 */
function play(id) {
  getDevice(id).then((res) => {
    let row = res.data
    if (!temCoordenada(row)) {
      return
    }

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
        data.rtp_type = '0'
      } else if (row.protocol === 'TCP') {
        data.rtp_type = '1'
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
            flvUrl.value = res.data.https_flv;
            rtcUrl.value = res.data.rtcs;
            wsUrl.value = res.data.wss_flv;
          } else {
            flvUrl.value = res.data.flv;
            rtcUrl.value = res.data.rtc;
            wsUrl.value = res.data.ws_flv;
          }
          sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>';

          streamInfo.value = res.data;
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9'; // tipos de dispositivo que suportam PTZ
          isPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12'; // tipos de dispositivo que suportam presets
          isQuality.value = false
          isLive.value = true
          deviceRow.value = row
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['EasyPlayerRef']) {
            proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '6') {
      loadRecord(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            flvUrl.value = res.data.https_flv;
            rtcUrl.value = res.data.rtcs;
            wsUrl.value = res.data.wss_flv;
          } else {
            flvUrl.value = res.data.flv;
            rtcUrl.value = res.data.rtc;
            wsUrl.value = res.data.ws_flv;
          }
          sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>';

          streamInfo.value = res.data;
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9'; // tipos de dispositivo que suportam PTZ
          isPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12'; // tipos de dispositivo que suportam presets
          isQuality.value = false
          isLive.value = true
          deviceRow.value = row
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['EasyPlayerRef']) {
            proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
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
            flvUrl.value = res.data.https_flv;
            rtcUrl.value = res.data.rtcs;
            wsUrl.value = res.data.wss_flv;
          } else {
            flvUrl.value = res.data.flv;
            rtcUrl.value = res.data.rtc;
            wsUrl.value = res.data.ws_flv;
          }
          sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>';

          streamInfo.value = res.data;
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9'; // tipos de dispositivo que suportam PTZ
          isPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12'; // tipos de dispositivo que suportam presets
          isQuality.value = false
          isLive.value = true
          deviceRow.value = row
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['EasyPlayerRef']) {
            proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    }else if (row.type === '13') {
      streamPullPush(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            flvUrl.value = res.data.https_flv;
            rtcUrl.value = res.data.rtcs;
            wsUrl.value = res.data.wss_flv;
          } else {
            flvUrl.value = res.data.flv;
            rtcUrl.value = res.data.rtc;
            wsUrl.value = res.data.ws_flv;
          }
          sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>';

          streamInfo.value = res.data;
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9'; // tipos de dispositivo que suportam PTZ
          isPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12'; // tipos de dispositivo que suportam presets
          isQuality.value = false
          isLive.value = true
          deviceRow.value = row
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['EasyPlayerRef']) {
            proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '12') {
      startGb28181Play(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            flvUrl.value = res.data.https_flv;
            rtcUrl.value = res.data.rtcs;
            wsUrl.value = res.data.wss_flv;
          } else {
            flvUrl.value = res.data.flv;
            rtcUrl.value = res.data.rtc;
            wsUrl.value = res.data.ws_flv;
          }
          sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>';

          streamInfo.value = res.data;
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = row.type === '5' || row.type === '12' || row.type === '7' || row.type === '8' || row.type === '9'; // tipos de dispositivo que suportam PTZ
          isPresetSupported.value = row.type === '5' || row.type === '7' || row.type === '8' || row.type === '9' || row.type === '12'; // tipos de dispositivo que suportam presets
          isQuality.value = false
          isLive.value = true
          deviceRow.value = row
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['EasyPlayerRef']) {
            proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    } else if (row.type === '14') {
      startJt1078Play(row.id).then(async (res: any) => {
        await nextTick(async () => {
          if (location.protocol === "https:") {
            flvUrl.value = res.data.https_flv;
            rtcUrl.value = res.data.rtcs;
            wsUrl.value = res.data.wss_flv;
          } else {
            flvUrl.value = res.data.flv;
            rtcUrl.value = res.data.rtc;
            wsUrl.value = res.data.ws_flv;
          }
          sharedIframe.value = '<iframe src="' + window.location.origin + '/easyPlayer?url=' + encodeURIComponent(wsUrl.value) + '"></iframe>';

          streamInfo.value = res.data;
          quality.value = []
          defaultQuality.value = ''
          isPtz.value = true; // JT1078 suporta PTZ
          isPresetSupported.value = false; // JT1078 não suporta presets
          isQuality.value = false
          isLive.value = true
          deviceRow.value = row
          easyPlayerOpen.value = true

          await nextTick()
          if (proxy.$refs['EasyPlayerRef']) {
            proxy.$refs['EasyPlayerRef'].play(wsUrl.value)
          }
        })
      }).finally(() => {
        loading.close()
      })
    }

  })
}

/**
 * PTZ Direção
 * @param command
 * @returns {Promise<void>}
 */
const ptzCamera = async (command) => {
  console.log(command);
  console.log(deviceRow.value);
  
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  
  if (!isPtz.value) {
    proxy.$modal.msgWarning('Este dispositivo não suporta controle PTZ');
    return;
  }
  
  try {
    if (command !== 'stop') {
      // inicia o controle PTZ
      await startPtz(deviceRow.value.id, command, controSpeed.value);
    } else {
      // encerra o controle PTZ — enviamos a direção padrão ou a anterior
      // por simplicidade, enviamos 'up' como Direção ， mas real real acima back-end pode pode apenas precisa de id e a velocidade
      await endPtz(deviceRow.value.id, 'up', controSpeed.value);
    }
  } catch (error) {
    console.error('Falha no controle PTZ:', error);
    proxy.$modal.msgError('Falha no controle PTZ');
  }
};

/**
 * EasyPlayer tratamento dos eventos de PTZ
 * @param data dados de PTZ 'up'|'down'|'left'|'right'|'zoomin'|'zoomout'|'near'|'far'|'in'|'out'|'stop'
 */
const handlePtz = async (data: any) => {
  console.log('handlePtz', data);
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  
  if (!isPtz.value) {
    proxy.$modal.msgWarning('Este dispositivo não suporta controle PTZ');
    return;
  }
  
  try {
    if (data === 'stop') {
      // fim Controle PTZ ， usa acima 1 vez Salvar comando
      await endPtz(deviceRow.value.id, lastPtzCommand.value, controSpeed.value);
    } else {
      // salva o comando atual
      lastPtzCommand.value = data;
      // inicia o controle PTZ
      await startPtz(deviceRow.value.id, data, controSpeed.value);
    }
  } catch (error) {
    console.error('Falha no controle PTZ:', error);
    proxy.$modal.msgError('Falha no controle PTZ');
  }
};

// ==================== recurso de presets ====================

// carrega a lista de presets
const loadPresetList = async () => {
  if (!isPresetSupported.value || !deviceRow.value || !deviceRow.value.id) {
    return;
  }
  try {
    const res = await getPresetList(deviceRow.value.id, deviceRow.value.channel);
    if (res && res.data) {
      presetList.value = res.data;
    }
  } catch (error) {
    console.error('Falha ao obter a lista de presets:', error);
    proxy.$modal.msgError('Falha ao obter a lista de presets');
  }
};

// seleção de preset
const handlePresetSelect = (index) => {
  selectedPresetIndex.value = index;
  if (index) {
    newPresetIndex.value = index;
    const preset = presetList.value.find(p => p.index === index);
    if (preset) {
      newPresetName.value = preset.name || '';
    }
  }
};

// abre o diálogo de definição de preset
const openSetPresetDialog = () => {
  // se nenhum preset foi selecionado nem informado, o padrão é 1
  presetForm.index = newPresetIndex.value || 1;
  presetForm.name = '';
  // se um preset foi selecionado, preenche o nome automaticamente
  if (selectedPresetIndex.value) {
    const preset = presetList.value.find(p => p.index === selectedPresetIndex.value);
    if (preset) {
      presetForm.index = preset.index;
      presetForm.name = preset.name || '';
    }
  }
  presetDialogVisible.value = true;
  // Redefinir validação do formulário
  nextTick(() => {
    presetFormRef.value?.resetFields();
  });
};

// Salvar preset
const handleSetPreset = async () => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  // valida o formulário
  if (!presetFormRef.value) return;
  await presetFormRef.value.validate(async (valid) => {
    if (valid) {
      try {
        await setPreset(deviceRow.value.id, deviceRow.value.channel, presetForm.index, presetForm.name);
        proxy.$modal.msgSuccess('Preset salvo');
        presetDialogVisible.value = false;
        await loadPresetList();
      } catch (error) {
        console.error('Falha ao salvar o preset:', error);
        proxy.$modal.msgError('Falha ao salvar o preset');
      }
    }
  });
};

// chama o preset
const handleGotoPreset = async () => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  const presetIndex = selectedPresetIndex.value || newPresetIndex.value;
  if (!presetIndex) {
    proxy.$modal.msgWarning('Selecione ou digite um preset primeiro');
    return;
  }
  try {
    await gotoPreset(deviceRow.value.id, deviceRow.value.channel, presetIndex);
    proxy.$modal.msgSuccess('Preset chamado');
  } catch (error) {
    console.error('Falha ao chamar o preset:', error);
    proxy.$modal.msgError('Falha ao chamar o preset');
  }
};

// exclui o preset
const handleDeletePreset = async () => {
  if (!deviceRow.value || !deviceRow.value.id) {
    proxy.$modal.msgError('Selecione um dispositivo primeiro');
    return;
  }
  const presetIndex = selectedPresetIndex.value || newPresetIndex.value;
  if (!presetIndex) {
    proxy.$modal.msgWarning('Selecione ou digite um preset primeiro');
    return;
  }
  try {
    await proxy.$modal.confirm('Confirma a exclusão deste preset?');
    await deletePreset(deviceRow.value.id, deviceRow.value.channel, presetIndex);
    proxy.$modal.msgSuccess('Preset excluído');
    selectedPresetIndex.value = null;
    await loadPresetList();
  } catch (error) {
    if (error !== 'cancel') {
      console.error('Falha ao excluir o preset:', error);
      proxy.$modal.msgError('Falha ao excluir o preset');
    }
  }
};

/**
 * copia o conteúdo para a área de transferência
 *
 * @param text
 */
const handleCopy = async (text: string) => {
  if (!text) {
    proxy.$modal.msgError('Conteúdo vazio, nada a copiar');
    return;
  }

  try {
    await toClipboard(text)
    proxy.$modal.msgSuccess('Copiado para a área de transferência');
  } catch (e) {
    console.error(e)
  }
};

// expõe expõe todo escopo método （ em Vue setup ）
window.handlePlay = (id) => {
  channelMap.forEach(async (channel) => {
    if (String(channel.id) === id) {
      if (channel) {
        await treeChannelClickEvent(channel.id)
        await play(channel.id)
      }
    }
  })
}

window.handlePosition = (id) => {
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

// observa a abertura do diálogo de reprodução e carrega a lista de presets
watch(easyPlayerOpen, (newVal) => {
  if (newVal && isPtz.value && isPresetSupported.value) {
    setTimeout(() => {
      loadPresetList();
    }, 500);
  }
})

onBeforeUnmount(() => {
  // O Leaflet TEM destrutor (map.remove()), diferente da API anterior. Sem ele os
  // listeners de move/zoom do minimapa e o menu de contexto ficam presos a um container
  // que o Vue ja removeu do DOM.
  if (map) {
    limparMarcadores()
    removerMenu?.()
    removerMenu = null
    map.remove()
    map = null
  }
  delete window.handlePlay
  delete window.handlePosition
})
</script>

<style scoped>
::v-deep(.el-icon) {
  height: auto !important;
}

/* ========== Controle PTZ Área ========== */
.control-wrapper {
  position: relative;
  width: 100px;
  height: 100px;
  max-width: 100px;
  max-height: 100px;
  border-radius: 100%;
  margin-top: 24px;
  margin-left: 8px;
  float: left;
  filter: drop-shadow(0 2px 8px rgba(64, 158, 255, 0.15));
}

.control-btn {
  display: flex;
  justify-content: center;
  position: absolute;
  width: 44%;
  height: 44%;
  border-radius: 5px;
  border: 1px solid rgba(64, 158, 255, 0.5);
  box-sizing: border-box;
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
  background: rgba(255, 255, 255, 0.6);
  backdrop-filter: blur(4px);
}

.control-btn:hover {
  cursor: pointer;
  border-color: var(--el-color-primary);
  background: rgba(64, 158, 255, 0.08);
  transform: scale(1.08);
  box-shadow: 0 0 16px rgba(64, 158, 255, 0.25);
}

.control-btn:active {
  transform: scale(0.95);
}

.control-btn .icon {
  width: 100%;
  font-size: 20px;
  color: var(--el-color-primary);
  display: flex;
  justify-content: center;
  align-items: center;
  transition: color 0.3s;
}

.control-btn:hover .icon {
  color: var(--el-color-primary);
}

.control-zoom-btn {
  color: var(--el-color-primary);
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.control-zoom-btn:hover {
  cursor: pointer;
  transform: scale(1.15);
  filter: drop-shadow(0 0 6px rgba(64, 158, 255, 0.4));
}

.control-round {
  position: absolute;
  top: 21%;
  left: 21%;
  width: 58%;
  height: 58%;
  background: #fff;
  border-radius: 100%;
  box-shadow: 0 2px 12px rgba(64, 158, 255, 0.1);
}

.control-round-inner {
  position: absolute;
  left: 13%;
  top: 13%;
  display: flex;
  justify-content: center;
  align-items: center;
  width: 70%;
  height: 70%;
  font-size: 40px;
  color: var(--el-color-primary);
  border: 1px solid rgba(64, 158, 255, 0.3);
  border-radius: 100%;
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
  animation: centerPulse 3s ease-in-out infinite;
}

@keyframes centerPulse {
  0%, 100% {
    box-shadow: 0 0 0 0 rgba(64, 158, 255, 0.15);
    border-color: rgba(64, 158, 255, 0.3);
  }
  50% {
    box-shadow: 0 0 0 8px rgba(64, 158, 255, 0.05);
    border-color: rgba(64, 158, 255, 0.5);
  }
}

.control-inner-btn {
  position: absolute;
  width: 60%;
  height: 60%;
  background: #fafafa;
}

.control-top {
  top: -12px;
  left: 27%;
  transform: rotate(-45deg);
  border-radius: 5px 100% 5px 0;
}

.control-top .icon {
  transform: rotate(45deg);
  border-radius: 5px 100% 5px 0;
}

.control-top .control-inner {
  left: -1px;
  bottom: 0;
  border-top: 1px solid rgba(64, 158, 255, 0.4);
  border-right: 1px solid rgba(64, 158, 255, 0.4);
  border-radius: 0 100% 0 0;
}

.control-top .fa {
  transform: rotate(45deg) translateY(-7px);
}

.control-left {
  top: 27%;
  left: -12px;
  transform: rotate(45deg);
  border-radius: 5px 0 5px 100%;
}

.control-left .icon {
  transform: rotate(-45deg);
}

.control-left .control-inner {
  right: -1px;
  top: -1px;
  border-bottom: 1px solid rgba(64, 158, 255, 0.4);
  border-left: 1px solid rgba(64, 158, 255, 0.4);
  border-radius: 0 0 0 100%;
}

.control-left .fa {
  transform: rotate(-45deg) translateX(-7px);
}

.control-right {
  top: 27%;
  right: -12px;
  transform: rotate(45deg);
  border-radius: 5px 100% 5px 0;
}

.control-right .icon {
  transform: rotate(-45deg);
}

.control-right .control-inner {
  left: -1px;
  bottom: -1px;
  border-top: 1px solid rgba(64, 158, 255, 0.4);
  border-right: 1px solid rgba(64, 158, 255, 0.4);
  border-radius: 0 100% 0 0;
}

.control-right .fa {
  transform: rotate(-45deg) translateX(7px);
}

.control-bottom {
  left: 27%;
  bottom: -12px;
  transform: rotate(45deg);
  border-radius: 0 5px 100% 5px;
}

.control-bottom .icon {
  transform: rotate(-45deg);
}

.control-bottom .control-inner {
  top: -1px;
  left: -1px;
  border-bottom: 1px solid rgba(64, 158, 255, 0.4);
  border-right: 1px solid rgba(64, 158, 255, 0.4);
  border-radius: 0 0 100% 0;
}

.control-bottom .fa {
  transform: rotate(-45deg) translateY(7px);
}

.ptz-btn-box {
  display: grid;
  grid-template-columns: 1fr 1fr;
  padding: 0 32px;
  height: 48px;
  line-height: 64px;
}

/* ========== Preset face painel ========== */
.preset-panel {
  padding: 20px;
  animation: panelFadeIn 0.4s ease-out;
}

@keyframes panelFadeIn {
  from { opacity: 0; transform: translateY(8px); }
  to { opacity: 1; transform: translateY(0); }
}

.preset-select {
  width: 100%;
  margin-bottom: 16px;
}

.preset-select :deep(.el-input__wrapper) {
  border-radius: 8px;
}

.preset-buttons {
  display: flex;
  gap: 8px;
  margin-bottom: 16px;
}

.preset-buttons .el-button {
  flex: 1;
  border-radius: 8px;
  transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.preset-buttons .el-button:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.refresh-btn {
  padding: 8px 0;
  transition: all 0.3s;
}

.refresh-btn:hover {
  transform: rotate(180deg);
}

/* ========== diálogo animação ========== */
:deep(.el-dialog) {
  border-radius: 16px;
  overflow: hidden;
}

:deep(.el-dialog__header) {
  padding: 16px 20px;
  border-bottom: 1px solid var(--el-border-color-lighter);
}

:deep(.el-dialog__body) {
  padding: 20px;
}

:deep(.el-dialog__footer) {
  padding: 12px 20px;
  border-top: 1px solid var(--el-border-color-lighter);
}

/* Reprodução de vídeo diálogo aba */
:deep(.el-tabs__nav) {
  border-radius: 8px;
}

:deep(.el-tabs__item) {
  transition: all 0.3s;
}

:deep(.el-tabs__item.is-active) {
  font-weight: 600;
}

/* PTZ aba */
.ptz-tabs :deep(.el-tabs__header) {
  margin-bottom: 12px;
}

/* Controle deslizante */
.contro-speed :deep(.el-slider__runway) {
  margin: 8px 0;
}

.contro-speed :deep(.el-slider__button) {
  transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.contro-speed :deep(.el-slider__button:hover) {
  transform: scale(1.3);
}

/* Copiar Botão */
:deep(.el-input-group__append .el-button) {
  transition: all 0.3s;
}

:deep(.el-input-group__append .el-button:hover) {
  transform: scale(1.05);
}

/* ajuste para o modo escuro */
html.dark .control-btn {
  background: rgba(30, 30, 40, 0.6);
  border-color: rgba(64, 158, 255, 0.35);
}

html.dark .control-btn:hover {
  background: rgba(64, 158, 255, 0.12);
  box-shadow: 0 0 16px rgba(64, 158, 255, 0.3);
}

html.dark .control-round {
  background: rgba(30, 30, 40, 0.8);
}

html.dark .control-round-inner {
  color: #409EFF;
  border-color: rgba(64, 158, 255, 0.35);
}

html.dark .control-inner-btn {
  background: rgba(20, 20, 30, 0.5);
}
</style>