<template>
  <div>
    <el-dialog
        draggable
        title="Selecionar no mapa"
        width="800"
        top="5re"
        :close-on-click-modal="false"
        v-model="showDialog"
        :destroy-on-close="true"
        @close="close()"
    >
      <div style="width: 100%;height: 500px" id="SelectMapPosition"></div>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="onSubmit">Confirmar</el-button>
          <el-button @click="close">Cancelar</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="SelectMapPosition" lang="ts">
import {defineEmits} from "vue";
import {ElMessage} from "element-plus";
import {
  L,
  criarMapa,
  iconePosicao,
  adicionarMenuContexto,
  CENTRO_PADRAO,
  ZOOM_PADRAO,
} from "@/utils/mapa";

const emit = defineEmits(['onSubmit']);

defineExpose({openDialog})

// Zoom de trabalho ao abrir com uma coordenada ja gravada: nivel de bairro, para o
// operador reconhecer o lugar sem precisar navegar.
const ZOOM_EDICAO = 15;

var map: L.Map | null = null;
var marker: L.Marker | null = null;
var removerMenu: (() => void) | null = null;
const showDialog = ref(false);
const data = ref({
  lat: null as number | null,
  lng: null as number | null,
});

function openDialog(e) {
  showDialog.value = true;
  nextTick(() => {
    const temCoordenada = e.lat || e.lng;

    map = criarMapa('SelectMapPosition', {
      centro: temCoordenada ? [Number(e.lat), Number(e.lng)] : CENTRO_PADRAO,
      zoom: temCoordenada ? ZOOM_EDICAO : ZOOM_PADRAO,
    });

    // O el-dialog mede 0x0 no instante em que o mapa e criado; sem isto o Leaflet
    // calcula os tiles para um container sem tamanho e a area fica cinza.
    setTimeout(() => map?.invalidateSize(), 0);

    map.on('click', mapClick);

    removerMenu = adicionarMenuContexto(map, [
      {texto: 'Ampliar', acao: () => map?.zoomIn()},
      {texto: 'Reduzir', acao: () => map?.zoomOut()},
      {texto: null},
      {texto: 'Ver o Brasil inteiro', acao: () => map?.setView(CENTRO_PADRAO, ZOOM_PADRAO)},
    ]);

    if (temCoordenada) {
      data.value.lat = e.lat
      data.value.lng = e.lng
      marcar(Number(e.lat), Number(e.lng))
    } else {
      data.value.lat = null
      data.value.lng = null
    }
  })
}

function marcar(lat: number, lng: number) {
  if (!map) return
  if (marker) {
    map.removeLayer(marker)
  }
  marker = L.marker([lat, lng], {icon: iconePosicao()}).addTo(map)
}

function close() {
  showDialog.value = false;
  // destroy-on-close descarta o DOM do dialog; o mapa precisa ser destruido junto,
  // senao o Leaflet segue com listeners apontando para um container que nao existe.
  removerMenu?.();
  removerMenu = null;
  map?.remove();
  map = null;
  marker = null;
}

function mapClick(e: L.LeafletMouseEvent) {
  marcar(e.latlng.lat, e.latlng.lng)
  data.value.lat = e.latlng.lat
  data.value.lng = e.latlng.lng
}

function onSubmit() {
  if (!data.value.lat || !data.value.lng) {
    ElMessage({
      message: 'Selecione a localização',
      type: 'error',
    })
    return
  }
  const escolhido = {lat: data.value.lat, lng: data.value.lng};
  close();
  emit('onSubmit', escolhido);
}
</script>

<style scoped>

</style>
