<template>
  <router-view />
</template>

<script setup lang="ts">
import useSettingsStore from '@/store/modules/settings'
import { handleThemeStyle } from '@/utils/theme'

onMounted(() => {
  nextTick(() => {
    // inicializa principal tema estilo
    handleThemeStyle(useSettingsStore().theme)
  })
})
</script>
