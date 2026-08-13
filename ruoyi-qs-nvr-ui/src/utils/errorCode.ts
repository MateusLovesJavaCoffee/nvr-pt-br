const errorCode: Record<string, string> = {
  '401': 'Falha na autenticação: sem acesso aos recursos do sistema',
  '403': 'Você não tem permissão para esta operação',
  '404': 'Recurso não encontrado',
  'default': 'Erro desconhecido. Informe o administrador.'
}

export default errorCode
