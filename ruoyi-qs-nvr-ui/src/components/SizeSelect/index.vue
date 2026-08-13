<template>
  <div>
    <el-dropdown trigger="click" @command="handleSetSize">
      <div class="size-icon-wrapper">
        <el-icon :size="18"><ScaleToOriginal /></el-icon>
      </div>
      <template #dropdown>
        <el-dropdown-menu>
          <el-dropdown-item v-for="item of sizeOptions" :key="item.value" :disabled="size === item.value" :command="item.value">
            {{ item.label }}
          </el-dropdown-item>
        </el-dropdown-menu>
      </template>
    </el-dropdown>
  </div>
</template>

<script setup lang="ts">
import { ScaleToOriginal } from '@element-plus/icons-vue'
import useAppStore from "@/store/modules/app"

interface SizeOption {
  label: string
  value: 'large' | 'default' | 'small'
}

const appStore = useAppStore()
const size = computed(() => appStore.size)
const { proxy } = getCurrentInstance()
const sizeOptions = ref<SizeOption[]>([
  { label: "Grande", value: "large" },
  { label: "Padrão", value: "default" },
  { label: "Pequeno", value: "small" },
])

function handleSetSize(size: 'large' | 'default' | 'small'): void {
  proxy.$modal.loading("Aplicando o tamanho do layout, aguarde...")
  appStore.setSize(size)
  setTimeout(() => {
    window.location.reload()
  }, 1000)
}
</script>

<style lang='scss' scoped>
.size-icon-wrapper {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
}
</style>
