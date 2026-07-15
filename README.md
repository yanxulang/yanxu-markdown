# 言章

言章（`yanxu-markdown`）是纯言序的 Markdown 解析与安全 HTML 渲染库，适合文档站、博客和评论预览。它不接受原始 HTML，所有普通文字、代码、属性都经过转义。

## 安装

使用言包添加到当前项目：

```sh
yanbao add 言章 --git https://github.com/yanxulang/yanxu-markdown.git --version '^0.1'
```

支持：

- 一至六级标题、唯一 Unicode 锚点与目录；
- 段落、分隔线、无序/有序列表、引用和围栏代码；
- 粗体、强调、删除线、行内代码、链接与图片；
- HTTPS、HTTP、邮件和相对链接白名单，拒绝脚本与数据协议；
- 结构化块节点，方便上层框架二次处理。

```yanxu
引「包:言章」为 言章；

定 源码 为「# 标题\n\n欢迎使用 **言序**。」；
言 言章.渲染HTML（源码）；
言 言章.目录（源码）；
```

```sh
yanxu 查 src/言章.yx
yanxu 试 tests
yanxu 字节 tests/解析渲染.yx
```

公共接口见 [docs/API.md](docs/API.md)，支持边界见 [docs/语法.md](docs/语法.md)。本项目采用 MIT 许可证。
