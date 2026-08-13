// ECharts Cor do tema ajusta configura ferramenta ferramenta - e Element Plus principal tema mantém mantém 1 causa

/** Obter Atual modo escuro Status e correspondente cor */
export function getChartTheme() {
  const isDark = document.documentElement.classList.contains('dark');

  return {
    // verifica centro cor do tema
    primary: '#409EFF',
    primaryLight: 'rgba(64, 158, 255, 0.12)',
    primaryFade: 'rgba(64, 158, 255, 0.35)',
    primaryGlow: 'rgba(64, 158, 255, 0.4)',

    // texto
    text: isDark ? '#e2e8f0' : '#1f2937',
    subText: isDark ? '#94a3b8' : '#6b7280',

    // eixo linha e grade
    axisLine: isDark ? '#475569' : '#e5e7eb',
    splitLine: isDark ? '#334155' : '#f3f4f6',

    // Tooltip
    tooltipBg: isDark ? 'rgba(15, 23, 42, 0.92)' : 'rgba(255, 255, 255, 0.95)',
    tooltipBorder: isDark ? 'rgba(148, 163, 184, 0.2)' : 'rgba(209, 213, 219, 0.5)',
    tooltipText: isDark ? '#e2e8f0' : '#1f2937',

    // borda (gráficos de pizza e afins precisam de branco/escuro cor borda campo min separa ）
    itemBorder: isDark ? '#0f172a' : '#ffffff',

    isDark
  };
}

/** sistema 1 configura cor painel */
export const chartPalette = [
  '#409EFF', '#36cfc9', '#73d13d', '#ffc53d',
  '#ff4d4f', '#9254de', '#f759ab', '#ff7a45',
  '#597ef7', '#36d3f5'
];

/** Gerar genérico Configuração básica （ fundo cenário transparente claro 、tooltip estilo, cor do texto etc.) */
export function getBaseOption() {
  const t = getChartTheme();
  return {
    backgroundColor: 'transparent',
    textStyle: { color: t.text },
    tooltip: {
      backgroundColor: t.tooltipBg,
      borderColor: t.tooltipBorder,
      borderWidth: 1,
      textStyle: { color: t.tooltipText },
      padding: [10, 14],
      extraCssText: 'box-shadow: 0 4px 12px rgba(0,0,0,0.15); border-radius: 8px;'
    }
  };
}
