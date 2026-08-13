import { ElMessage, ElMessageBox, ElNotification, ElLoading } from 'element-plus'

let loadingInstance: ReturnType<typeof ElLoading.service>

export default {
  // Mensagem Aviso
  msg(content: string) {
    ElMessage.info(content)
  },
  // Erro Mensagem
  msgError(content: string) {
    ElMessage.error(content)
  },
  // Sucesso Mensagem
  msgSuccess(content: string) {
    ElMessage.success(content)
  },
  // Atenção Mensagem
  msgWarning(content: string) {
    ElMessage.warning(content)
  },
  // flutuante sai Aviso
  alert(content: string) {
    ElMessageBox.alert(content, "Aviso do sistema")
  },
  // mensagem de erro
  alertError(content: string) {
    ElMessageBox.alert(content, "Aviso do sistema", { type: 'error' })
  },
  // Sucesso Aviso
  alertSuccess(content: string) {
    ElMessageBox.alert(content, "Aviso do sistema", { type: 'success' })
  },
  // Atenção Aviso
  alertWarning(content: string) {
    ElMessageBox.alert(content, "Aviso do sistema", { type: 'warning' })
  },
  // Notificação Aviso
  notify(content: string) {
    ElNotification.info(content)
  },
  // Erro Notificação
  notifyError(content: string) {
    ElNotification.error(content)
  },
  // Sucesso Notificação
  notifySuccess(content: string) {
    ElNotification.success(content)
  },
  // Atenção Notificação
  notifyWarning(content: string) {
    ElNotification.warning(content)
  },
  // garante reconhece janela corpo
  confirm(content: string) {
    return ElMessageBox.confirm(content, "Aviso do sistema", {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      type: "warning",
    })
  },
  // Enviar Conteúdo
  prompt(content: string) {
    return ElMessageBox.prompt(content, "Aviso do sistema", {
      confirmButtonText: 'Confirmar',
      cancelButtonText: 'Cancelar',
      type: "warning",
    })
  },
  // abre oculta máscara camada
  loading(content: string) {
    loadingInstance = ElLoading.service({
      lock: true,
      text: content,
      background: "rgba(0, 0, 0, 0.7)",
    })
  },
  // Fechar oculta máscara camada
  closeLoading() {
    loadingInstance.close()
  }
}
