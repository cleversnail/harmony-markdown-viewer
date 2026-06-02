import { ThemeToggle } from './ThemeToggle';
import { ThemeColors } from '../utils/ThemeManager';

@Component
export struct Toolbar {
  @Prop title: string = 'Markdown';
  @Prop viewMode: string = 'preview';
  @Prop colors: ThemeColors = {
    bgColor: '#ffffff',
    textColor: '#24292e',
    toolbarBg: '#ffffff',
    toolbarBorder: '#e1e4e8',
    toolbarIcon: '#586069',
    toolbarIconActive: '#0366d6',
    editorBg: '#fafafa',
    editorText: '#24292e',
    placeholderColor: '#959da5',
  };
  onModeToggle?: () => void;

  build() {
    Row() {
      // Title
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.colors.textColor)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)

      // Theme toggle
      ThemeToggle({
        iconColor: this.colors.toolbarIcon,
        iconColorActive: this.colors.toolbarIconActive,
      })

      // Mode switch button
      Button() {
        Text(this.viewMode === 'preview' ? '✎' : '👁')
          .fontSize(18)
      }
      .fontColor(this.colors.toolbarIcon)
      .backgroundColor(Color.Transparent)
      .width(36)
      .height(36)
      .borderRadius(18)
      .onClick(() => {
        if (this.onModeToggle) {
          this.onModeToggle();
        }
      })
    }
    .width('100%')
    .height(48)
    .padding({ left: 16, right: 8 })
    .backgroundColor(this.colors.toolbarBg)
    .border({
      width: { bottom: 0.5 },
      color: this.colors.toolbarBorder,
    })
  }
}
