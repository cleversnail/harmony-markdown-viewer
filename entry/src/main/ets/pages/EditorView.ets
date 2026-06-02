@Component
export struct EditorView {
  @Link content: string;
  @Prop placeholder: string = 'Start writing markdown...';
  @Prop bgColor: string = '#fafafa';
  @Prop textColor: string = '#24292e';
  @Prop placeholderColor: string = '#959da5';

  build() {
    TextArea({ text: $$this.content, placeholder: this.placeholder })
      .fontFamily('monospace')
      .fontSize(15)
      .lineHeight(24)
      .width('100%')
      .height('100%')
      .backgroundColor(this.bgColor)
      .fontColor(this.textColor)
      .placeholderColor(this.placeholderColor)
      .placeholderFont({ family: 'monospace', size: 15 })
      .padding(16)
      .borderRadius(0)
      .barState(BarState.Auto)
  }
}
