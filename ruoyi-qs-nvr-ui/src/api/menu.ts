import request from '@/utils/request'
import type { RouterVo, AjaxResult } from '@/types'

// Obter rota
export const getRouters = (): Promise<AjaxResult<RouterVo>> => {
  return request({
    url: '/system/menu/getRouters',
    method: 'get'
  })
}
