import { ThemeManager, ThemeMode } from '../utils/ThemeManager';

@Component
export struct ThemeToggle {
  @StorageLink('themeMode') themeMode: ThemeMode = 'light';
  @StorageLink('effectiveColorMode') effectiveColorMode: 'light' | 'dark' = 'light';
  @Prop iconColor: string = '#586069';
  @Prop iconColorActive: string = '#0366d6';

  build() {
    // 单按钮切换明暗模式
    Button() {
      // 根据当前有效模式显示对应图标
      Text(this.effectiveColorMode === 'light' ? '☀' : '☾')
        .fontSize(18)
    }
    .fontColor(this.iconColor)
    .backgroundColor(Color.Transparent)
    .width(36)
    .height(36)
    .borderRadius(18)
    .onClick(() => this.toggleTheme())
  }

  toggleTheme(): void {
    // 切换明暗模式
    const newMode: ThemeMode = this.effectiveColorMode === 'light' ? 'dark' : 'light';
    ThemeManager.getInstance().setMode(newMode);
  }
}
