import useTagsViewStore from '@/store/modules/tagsView'
import router from '@/router'

export default {
  // Atualizar Atual tab aba
  refreshPage(obj?: any) {
    const { path, query, matched } = router.currentRoute.value
    // armamento fim em redireciona passou processo novamente copia Atualizar
    if (path.startsWith('/redirect/')) {
      return Promise.resolve()
    }
    if (obj === undefined) {
      matched.forEach((m: any) => {
        if (m.components && m.components.default && m.components.default.name) {
          if (!['Layout', 'ParentView'].includes(m.components.default.name)) {
            obj = { name: m.components.default.name, path: path, query: query }
          }
        }
      })
    }
    return useTagsViewStore().delCachedView(obj).then(() => {
      const { path, query } = obj
      router.replace({
        path: '/redirect' + path,
        query: query
      })
    })
  },
  // Fechar atual tab aba ， abre novo aba
  closeOpenPage(obj?: any) {
    useTagsViewStore().delView(router.currentRoute.value)
    if (obj !== undefined) {
      return router.push(obj)
    }
  },
  // Fechar Específico tab aba
  closePage(obj?: any) {
    if (obj === undefined) {
      return useTagsViewStore().delView(router.currentRoute.value).then(({ visitedViews }: { visitedViews: any[] }) => {
        const latestView = visitedViews.slice(-1)[0]
        if (latestView) {
          return router.push(latestView.fullPath)
        }
        return router.push('/')
      })
    }
    return useTagsViewStore().delView(obj)
  },
  // Fechar todos tab aba
  closeAllPage() {
    return useTagsViewStore().delAllViews()
  },
  // Fechar à esquerda tab aba
  closeLeftPage(obj?: any) {
    return useTagsViewStore().delLeftTags(obj || router.currentRoute.value)
  },
  // Fechar à direita tab aba
  closeRightPage(obj?: any) {
    return useTagsViewStore().delRightTags(obj || router.currentRoute.value)
  },
  // Fechar as outras tab aba
  closeOtherPage(obj?: any) {
    return useTagsViewStore().delOthersViews(obj || router.currentRoute.value)
  },
  // abre tab aba
  openPage(title: string, url: string, params?: any) {
    const obj = { path: url, meta: { title: title } } as any
    useTagsViewStore().addView(obj)
    return router.push({ path: url, query: params })
  },
  // Editar tab aba
  updatePage(obj: any) {
    return useTagsViewStore().updateVisitedView(obj)
  }
}
