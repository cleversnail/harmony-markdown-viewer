import { webview } from '@kit.ArkWeb';

@Component
export struct MarkdownPreview {
  @Prop @Watch('onContentChange') content: string = '';
  @Prop @Watch('onThemeChange') effectiveColorMode: string = 'light';
  controller: webview.WebviewController = new webview.WebviewController();
  private pageLoaded: boolean = false;

  build() {
    Web({ src: $rawfile('template.html'), controller: this.controller })
      .javaScriptAccess(true)
      .domStorageAccess(true)
      .zoomAccess(false)
      .overviewModeAccess(true)
      .width('100%')
      .height('100%')
      .onPageEnd(() => {
        this.pageLoaded = true;
        this.injectContent();
      })
      .onErrorReceive((event) => {
        if (event) {
          console.error('WebView error:', JSON.stringify(event));
        }
      })
  }

  /**
   * Inject raw markdown content + theme into the WebView.
   */
  injectContent(): void {
    if (!this.pageLoaded) {
      return;
    }

    try {
      // Apply theme
      this.controller.runJavaScript(`setTheme('${this.effectiveColorMode}');`);

      // Inject markdown content (safe via JSON.stringify)
      const escapedContent = JSON.stringify(this.content);
      this.controller.runJavaScript(`renderContent(${escapedContent});`);
    } catch (e) {
      console.error('MarkdownPreview: JS injection failed:', JSON.stringify(e));
    }
  }

  /**
   * Called when @Prop 'content' changes.
   */
  onContentChange(): void {
    this.injectContent();
  }

  /**
   * Called when @Prop 'effectiveColorMode' changes.
   */
  onThemeChange(): void {
    this.injectContent();
  }
}
