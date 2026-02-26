// =====================================================
// ThemeColor.ets
// 主题色数据模型，供 ColorSheet 和 BrowserState 共同使用
// =====================================================

// 单个颜色方案
export class ThemeColorItem {
  id: string = '';
  label: string = '';
  hex: string = '';       // 主色 hex（用于 accentColor）
  bgHex: string = '';     // 图标背景浅色（主色透明度 15%）
  isDark: boolean = true; // 该色在白底上是否适合深色对比
}

// 预设颜色表（构造时字面量赋值，ArkTS 安全）
export function buildPresetColors(): ThemeColorItem[] {
  const list: ThemeColorItem[] = [];

  const add = (id: string, label: string, hex: string, bg: string, dark: boolean) => {
    const c = new ThemeColorItem();
    c.id = id; c.label = label; c.hex = hex; c.bgHex = bg; c.isDark = dark;
    list.push(c);
  };

  add('blue',     '蓝调',   '#2B5CE6', '#E8EDFB', true);
  add('sky',      '天蓝',   '#0EA5E9', '#E0F2FE', true);
  add('teal',     '青绿',   '#14B8A6', '#CCFBF1', true);
  add('green',    '森林',   '#22C55E', '#DCFCE7', true);
  add('lime',     '荧光',   '#84CC16', '#ECFCCB', true);
  add('yellow',   '日光',   '#EAB308', '#FEF9C3', true);
  add('orange',   '橙焰',   '#F97316', '#FFEDD5', true);
  add('red',      '热情',   '#EF4444', '#FEE2E2', false);
  add('rose',     '玫瑰',   '#F43F5E', '#FFE4E6', false);
  add('pink',     '粉糖',   '#EC4899', '#FCE7F3', false);
  add('purple',   '紫霞',   '#A855F7', '#F3E8FF', false);
  add('indigo',   '靛蓝',   '#6366F1', '#EEF2FF', true);
  add('slate',    '石板',   '#64748B', '#F1F5F9', true);
  add('neutral',  '深墨',   '#1C1C1E', '#F2F2F7', true);

  return list;
}

export const PRESET_COLORS: ThemeColorItem[] = buildPresetColors();
