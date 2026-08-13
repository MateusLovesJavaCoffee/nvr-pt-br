import useUserStore from '@/store/modules/user'

function authPermission(permission: string): boolean {
  const all_permission = "*:*:*"
  const permissions = useUserStore().permissions
  if (permission && permission.length > 0) {
    return permissions.some((v: string) => {
      return all_permission === v || v === permission
    })
  } else {
    return false
  }
}

function authRole(role: string): boolean {
  const super_admin = "admin"
  const roles = useUserStore().roles
  if (role && role.length > 0) {
    return roles.some((v: string) => {
      return super_admin === v || v === role
    })
  } else {
    return false
  }
}

export default {
  // validação Usuário define se ferramenta dispositivo algum permissão
  hasPermi(permission: string): boolean {
    return authPermission(permission)
  },
  // validação Usuário define se contém Específico permissão ， apenas precisa pacote contém seu um
  hasPermiOr(permissions: string[]): boolean {
    return permissions.some(item => {
      return authPermission(item)
    })
  },
  // validação Usuário define se contém Específico permissão ， obrigatório precisa Todos possui
  hasPermiAnd(permissions: string[]): boolean {
    return permissions.every(item => {
      return authPermission(item)
    })
  },
  // validação Usuário define se ferramenta dispositivo algum Perfil
  hasRole(role: string): boolean {
    return authRole(role)
  },
  // validação Usuário define se contém Específico Perfil ， apenas precisa pacote contém seu um
  hasRoleOr(roles: string[]): boolean {
    return roles.some(item => {
      return authRole(item)
    })
  },
  // validação Usuário define se contém Específico Perfil ， obrigatório precisa Todos possui
  hasRoleAnd(roles: string[]): boolean {
    return roles.every(item => {
      return authRole(item)
    })
  }
}
