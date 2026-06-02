import { ThemeManager, ThemeColors } from '../utils/ThemeManager';
import { Toolbar } from '../components/Toolbar';
import { MarkdownPreview } from '../components/MarkdownPreview';
import { EditorView } from './EditorView';

@Entry
@Component
struct MainPage {
  @StorageLink('rawMarkdown') content: string = '';
  @StorageLink('fileName') fileName: string = '';
  @StorageLink('themeMode') themeMode: string = 'auto';
  @StorageLink('effectiveColorMode') effectiveColorMode: string = 'light';
  @State viewMode: string = 'preview';
  private themeManager: ThemeManager = ThemeManager.getInstance();

  build() {
    Column() {
      // Toolbar
      Toolbar({
        title: this.fileName || 'Markdown',
        viewMode: this.viewMode,
        colors: this.getCurrentColors(),
        onModeToggle: () => this.toggleMode(),
      })

      // Content area — 预览全屏或编辑全屏
      if (this.viewMode === 'preview') {
        // 预览模式：预览占全屏
        MarkdownPreview({
          content: this.content,
          effectiveColorMode: this.effectiveColorMode,
        })
          .layoutWeight(1)
      } else {
        // 编辑模式：编辑占全屏
        EditorView({
          content: $content,
          bgColor: this.getCurrentColors().editorBg,
          textColor: this.getCurrentColors().editorText,
          placeholderColor: this.getCurrentColors().placeholderColor,
        })
          .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getCurrentColors().bgColor)
    .expandSafeArea([SafeAreaType.KEYBOARD], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  toggleMode(): void {
    this.viewMode = this.viewMode === 'preview' ? 'edit' : 'preview';
  }

  getCurrentColors(): ThemeColors {
    return this.themeManager.getColors();
  }
}
