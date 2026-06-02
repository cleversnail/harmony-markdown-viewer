import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

const PREF_NAME = 'markdown_viewer_settings';
const KEY_THEME_MODE = 'theme_mode';

export type ThemeMode = 'auto' | 'light' | 'dark';

export class ThemeManager {
  private static instance: ThemeManager | null = null;
  private mode: ThemeMode = 'auto';
  private context: common.Context | null = null;
  private currentEffectiveMode: 'light' | 'dark' = 'light';

  static getInstance(): ThemeManager {
    if (!ThemeManager.instance) {
      ThemeManager.instance = new ThemeManager();
    }
    return ThemeManager.instance;
  }

  async init(context: common.Context): Promise<void> {
    this.context = context;
    // Load saved preference
    try {
      const prefs = await preferences.getPreferences(context, PREF_NAME);
      const saved = prefs.getSync(KEY_THEME_MODE, 'auto') as string;
      this.mode = saved as ThemeMode;
    } catch {
      this.mode = 'auto';
    }
    AppStorage.setOrCreate('themeMode', this.mode);
    await this.resolveEffectiveMode();
  }

  getMode(): ThemeMode {
    return this.mode;
  }

  async setMode(mode: ThemeMode): Promise<void> {
    this.mode = mode;
    AppStorage.set('themeMode', mode);
    await this.resolveEffectiveMode();

    // Persist preference
    if (this.context) {
      try {
        const prefs = await preferences.getPreferences(this.context, PREF_NAME);
        await prefs.put(KEY_THEME_MODE, mode);
        await prefs.flush();
      } catch {
        // ignore persist errors
      }
    }
  }

  async getEffectiveColorMode(): Promise<'light' | 'dark'> {
    if (this.mode === 'light') {
      return 'light';
    }
    if (this.mode === 'dark') {
      return 'dark';
    }
    // 'auto' — follow system
    if (this.context) {
      try {
        const config = this.context.resourceManager.getConfigurationSync();
        // colorMode: 0 = light, 1 = dark
        if (config && config.colorMode === 1) {
          return 'dark';
        }
      } catch {
        // ignore errors
      }
    }
    return 'light';
  }

  private async resolveEffectiveMode(): Promise<void> {
    const mode = await this.getEffectiveColorMode();
    this.currentEffectiveMode = mode;
    AppStorage.setOrCreate('effectiveColorMode', mode);
  }

  /**
   * Call when system color mode changes (e.g. user switches dark mode in settings).
   */
  onSystemColorModeChange(): void {
    if (this.mode === 'auto') {
      this.resolveEffectiveMode();
    }
  }

  /**
   * Get themed colors for native ArkTS components.
   */
  getColors(): ThemeColors {
    const isDark = this.currentEffectiveMode === 'dark';
    return {
      bgColor: isDark ? '#1e1e1e' : '#fefefe',
      textColor: isDark ? '#d4d4d4' : '#24292e',
      toolbarBg: isDark ? '#252526' : '#ffffff',
      toolbarBorder: isDark ? '#3e3e42' : '#e1e4e8',
      toolbarIcon: isDark ? '#cccccc' : '#586069',
      toolbarIconActive: isDark ? '#6db3f8' : '#0366d6',
      editorBg: isDark ? '#1e1e1e' : '#fafafa',
      editorText: isDark ? '#d4d4d4' : '#24292e',
      placeholderColor: isDark ? '#6a6a6a' : '#959da5',
    };
  }
}

export interface ThemeColors {
  bgColor: string;
  textColor: string;
  toolbarBg: string;
  toolbarBorder: string;
  toolbarIcon: string;
  toolbarIconActive: string;
  editorBg: string;
  editorText: string;
  placeholderColor: string;
}
