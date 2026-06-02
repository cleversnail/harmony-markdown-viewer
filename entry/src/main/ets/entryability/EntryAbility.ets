import { AbilityConstant, UIAbility, Want, EnvironmentCallback } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { fileIo } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';
import { ThemeManager } from '../utils/ThemeManager';

const TAG = 'EntryAbility';
const DOMAIN = 0x0001;

const WELCOME_MARKDOWN = `# Markdown

Welcome! 👋

This is a minimal markdown editor for HarmonyOS.

## Features

- **Preview** beautifully rendered Markdown
- **Edit** raw Markdown text
- **Dark mode** support

## Get Started

Open a \`.md\` file from your file manager, or start writing here.`;

export default class EntryAbility extends UIAbility {
  private themeManager: ThemeManager = ThemeManager.getInstance();

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'onCreate');

    // Initialize theme manager
    this.themeManager.init(this.context);

    // Set initial AppStorage defaults
    AppStorage.setOrCreate('rawMarkdown', WELCOME_MARKDOWN);
    AppStorage.setOrCreate('fileName', '');

    // Listen for system color mode changes
    try {
      const self = this;
      let environmentCallback: EnvironmentCallback = {
        onConfigurationUpdated(config) {
          if (config && config.colorMode !== undefined) {
            self.themeManager.onSystemColorModeChange();
          }
        },
        onMemoryLevel(level) {
          // Memory level change not critical for theme
        }
      };
      this.context.getApplicationContext().on('environment', environmentCallback);
    } catch {
      // environment listener not critical
    }

    // Handle file intent from launch
    this.handleFileIntent(want);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'onNewWant');
    this.handleFileIntent(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageCreate');

    windowStage.loadContent('pages/MainPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, `Failed to load content: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(DOMAIN, TAG, 'Content loaded successfully');
    });
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onDestroy');
  }

  /**
   * Handle incoming file intent — extract file URI, read content, store in AppStorage.
   */
  private handleFileIntent(want: Want): void {
    if (!want || !want.uri) {
      hilog.info(DOMAIN, TAG, 'No file URI in want, using default content');
      return;
    }

    const uri = want.uri;
    hilog.info(DOMAIN, TAG, `Opening file: ${uri}`);

    try {
      const content = this.readFileFromUri(uri);
      if (content.length > 0) {
        AppStorage.set('rawMarkdown', content);
        const fileName = this.extractFileName(uri);
        AppStorage.set('fileName', fileName);
        hilog.info(DOMAIN, TAG, `File loaded: ${fileName}, size: ${content.length}`);
      }
    } catch (e) {
      hilog.error(DOMAIN, TAG, `Failed to read file: ${JSON.stringify(e)}`);
      AppStorage.set('rawMarkdown', `# Error\n\nUnable to open file.\n\n> ${e}`);
    }
  }

  /**
   * Read file content from a URI.
   * Uses fileIo APIs — works with file:// and content:// URIs.
   */
  private readFileFromUri(uri: string): string {
    const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
    try {
      const stat = fileIo.statSync(file.fd);
      const bufSize = stat.size > 0 ? stat.size : 4096;
      const buffer = new ArrayBuffer(bufSize);
      const bytesRead = fileIo.readSync(file.fd, buffer);
      const actualBuffer = buffer.slice(0, bytesRead);
      const decoder = new util.TextDecoder('utf-8');
      return decoder.decodeToString(new Uint8Array(actualBuffer));
    } finally {
      fileIo.closeSync(file);
    }
  }

  /**
   * Extract a human-readable file name from a URI.
   */
  private extractFileName(uri: string): string {
    try {
      const decoded = decodeURIComponent(uri);
      const lastSlash = decoded.lastIndexOf('/');
      if (lastSlash >= 0) {
        return decoded.substring(lastSlash + 1);
      }
      return 'Untitled.md';
    } catch {
      return 'Untitled.md';
    }
  }
}
