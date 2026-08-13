import { createWebHistory, createRouter } from 'vue-router'
/* Layout */
import Layout from '@/layout/index.vue'

/**
 * Note: rota configuração item(ns)
 *
 * hidden: true                     // quando Configurações true essa rota não aparece no menu lateral como 401，login e páginas semelhantes, ou algumas páginas de edição/edit/1
 * alwaysShow: true                 // quando as rotas abaixo de uma rota children quando há mais de uma rota declarada， automático vai altera torna aninha conjunto modo--como a página do componente
 *                                  // Somente o modo um h ， vai vai aquele rota filha quando faz rota raiz Exibir em menu lateral--como referencia guia Página
 *                                  // se você pretende não gerencia abaixo da rota children declaração número todos Exibir você rota raiz
 *                                  // você pode com Configurações alwaysShow: true， este estilo ele então vai ignora ignora antes define definição regra então ， 1 direto Exibir rota raiz
 * redirect: noRedirect             // quando Configurações noRedirect essa rota não é clicável no breadcrumb
 * name:'router-name'               // define define rota nome ， 1 define precisa preenche escreve não então usa<keep-alive>h vai sai atual cada tipo questão tema
 * query: '{"id": 1, "name": "ry"}' // rota acessada Padrão envia recursivo Parâmetro
 * roles: ['admin', 'common']       // rota acessada permissões do perfil
 * permissions: ['a:a:a', 'b:b:b']  // rota acessada Permissões de menu
 * meta : {
    noCache: true                   // se Configurações para true， não será <keep-alive> Em cache(Padrão false)
    title: 'title'                  // define o nome exibido no menu lateral e no breadcrumb
    icon: 'svg-name'                // Configurações O rota Ícone ，caminho correspondente em src/assets/icons/svg
    breadcrumb: false               // se Configurações para false， então não vai em breadcrumb breadcrumb Exibir
    activeMenu: '/system/user'      // quando rota Configurações O Propriedade ， então vai Alta brilho mútuo correspondente menu lateral 。
  }
 */

// público total rota
export const constantRoutes = [
  {
    path: '/redirect',
    component: Layout,
    hidden: true,
    children: [
      {
        path: '/redirect/:path(.*)',
        component: () => import('@/views/redirect/index.vue')
      }
    ]
  },
  {
    path: '/login',
    component: () => import('@/views/login.vue'),
    hidden: true
  },
  {
    path: '/register',
    component: () => import('@/views/register.vue'),
    hidden: true
  },
  {
    path: "/:pathMatch(.*)*",
    component: () => import('@/views/error/404.vue'),
    hidden: true
  },
  {
    path: '/401',
    component: () => import('@/views/error/401.vue'),
    hidden: true
  },
  {
    path: '',
    component: Layout,
    redirect: '/index',
    children: [
      {
        path: '/index',
        component: () => import('@/views/index.vue'),
        name: 'Index',
        meta: { title: 'Início', icon: 'dashboard', affix: true }
      }
    ]
  },
  {
    path: '/lock',
    component: () => import('@/views/lock.vue'),
    hidden: true,
    meta: { title: 'Bloquear tela' }
  },
  {
    path: '/user',
    component: Layout,
    hidden: true,
    redirect: 'noredirect',
    children: [
      {
        path: 'profile/:activeTab?',
        component: () => import('@/views/system/user/profile/index.vue'),
        name: 'Profile',
        meta: { title: 'Minha conta', icon: 'user' }
      }
    ]
  },
  {
    path: '/easyPlayer',
    hidden: true,
    component: () => import('@/views/components/easyPlayer.vue')
  },
  {
    path: '/dashboard',
    hidden: true,
    children: [
      {
        path: 'index',
        component: () => import('@/views/qs/dashboard/index.vue'),
        name: 'QsDashboard',
        meta: { title: 'Painel de monitoramento', icon: 'monitor' }
      }
    ]
  },
]

// dinâmico rota ， base em Usuário permissão dinâmico remove carrega
export const dynamicRoutes = [
  {
    path: '/system/user-auth',
    component: Layout,
    hidden: true,
    permissions: ['system:user:edit'],
    children: [
      {
        path: 'role/:userId(\\d+)',
        component: () => import('@/views/system/user/authRole.vue'),
        name: 'AuthRole',
        meta: { title: 'Atribuir perfis', activeMenu: '/system/user' }
      }
    ]
  },
  {
    path: '/system/role-auth',
    component: Layout,
    hidden: true,
    permissions: ['system:role:edit'],
    children: [
      {
        path: 'user/:roleId(\\d+)',
        component: () => import('@/views/system/role/authUser.vue'),
        name: 'AuthUser',
        meta: { title: 'Atribuir usuários', activeMenu: '/system/role' }
      }
    ]
  },
  {
    path: '/system/dict-data',
    component: Layout,
    hidden: true,
    permissions: ['system:dict:list'],
    children: [
      {
        path: 'index/:dictId(\\d+)',
        component: () => import('@/views/system/dict/data.vue'),
        name: 'Data',
        meta: { title: 'Itens do dicionário', activeMenu: '/system/dict' }
      }
    ]
  },
  {
    path: '/monitor/job-log',
    component: Layout,
    hidden: true,
    permissions: ['monitor:job:list'],
    children: [
      {
        path: 'index/:jobId(\\d+)',
        component: () => import('@/views/monitor/job/log.vue'),
        name: 'JobLog',
        meta: { title: 'Log de execuções', activeMenu: '/monitor/job' }
      }
    ]
  },
  {
    path: '/tool/gen-edit',
    component: Layout,
    hidden: true,
    permissions: ['tool:gen:edit'],
    children: [
      {
        path: 'index/:tableId(\\d+)',
        component: () => import('@/views/tool/gen/editTable.vue'),
        name: 'GenEdit',
        meta: { title: 'Editar configuração de geração', activeMenu: '/tool/gen' }
      }
    ]
  },

  {
    path: '/mediaServer/addMediaServer',
    component: Layout,
    hidden: true,
    permissions: ['zlm:server:add'],
    children: [
      {
        noCache: true,
        path: 'index',
        component: () => import('@/views/zlm/mediaServer/addMediaServer'),
        name: 'AddMediaServer',
        meta: { title: 'Adicionar servidor de mídia', activeMenu: '/mediaServer' }
      }
    ]
  },
  {
    path: '/mediaServer/updateMediaServer',
    component: Layout,
    hidden: true,
    permissions: ['zlm:server:edit'],
    children: [
      {
        noCache: true,
        path: 'index',
        component: () => import('@/views/zlm/mediaServer/updateMediaServer'),
        name: 'UpdateMediaServer',
        meta: { title: 'Editar servidor de mídia', activeMenu: '/mediaServer' }
      }
    ]
  },
  {
    path: '/zlm/deviceRecordPlayback',
    component: Layout,
    hidden: true,
    permissions: ['zlm:record:playback'],
    children: [
      {
        noCache: false,
        path: 'index',
        component: () => import('@/views/zlm/deviceRecordPlayback/index'),
        name: 'DeviceRecordPlayback',
        meta: { title: 'Reprodução de gravações', activeMenu: '/zlm/deviceRecordPlayback' }
      }
    ]
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes: constantRoutes,
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) {
      return savedPosition
    }
    return { top: 0 }
  },
})

export default router
