# Markdown Viewer

A clean, fast Markdown viewer and editor for HarmonyOS.

## Features

- 🚀 **Instant Preview** — Real-time markdown rendering
- ✏️ **Full Editor** — Write and edit with syntax highlight
- 🌓 **Dark Mode** — Auto / Light / Dark theme support
- 📂 **File Manager** — Open `.md` files from device
- 📱 **HarmonyOS Native** — Built with ArkUI, smooth 120Hz

## Syntax Support

### Headings

# H1 Heading
## H2 Heading
### H3 Heading

### Text Formatting

**Bold text**, *italic text*, ~~strikethrough~~, `inline code`

### Code Block

```typescript
@Entry
@Component
struct Index {
  @State message: string = 'Hello HarmonyOS';

  build() {
    Column() {
      Text(this.message)
        .fontSize(50)
        .fontWeight(FontWeight.Bold)
    }
  }
}
```

### Lists

1. First item
2. Second item
3. Third item

- Unordered item
- Another item
  - Nested item

### Table

| Feature | Status |
|---------|--------|
| Preview | ✅ |
| Editor  | ✅ |
| Export  | 🚧 |

### Blockquote

> "Simplicity is the ultimate sophistication."
> — Leonardo da Vinci

---

**Download now and start writing!**
