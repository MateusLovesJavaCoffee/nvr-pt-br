/** rota Informações */
export interface RouterVo {
  /** rota nome */
  name?: string;
  /** Caminho da rota */
  path?: string;
  /** define se Oculto rota ， quando Configurações true essa rota não aparece no menu lateral */
  hidden?: boolean;
  /** redireciona Endereço ， quando Configurações noRedirect essa rota não é clicável no breadcrumb */
  redirect?: string;
  /** componente Endereço */
  component?: string;
  /** Parâmetros da rota ： como {"id": 1, "name": "ry"} */
  query?: string;
  /** quando as rotas abaixo de uma rota children quando há mais de uma rota declarada， automático vai altera torna aninha conjunto modo--como a página do componente */
  alwaysShow?: boolean;
  /** Outros elemento */
  meta?: MetaVo;
  /** rota filha */
  children?: RouterVo[]
}

/** rota Outros elemento Informações */
export interface MetaVo {
  /** define o nome exibido no menu lateral e no breadcrumb */
  title?: string
  /** Configurações O rota Ícone ，caminho correspondente em src/assets/icons/svg */
  icon?: string
  /** Configurações para true， não será <keep-alive>Em cache */
  noCache?: boolean
  /** interno link Endereço （http(s)://começando com ） */
  link?: string
}
