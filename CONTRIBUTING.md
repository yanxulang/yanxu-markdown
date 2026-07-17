# 贡献指南

## 开发环境

- 言序 1.1.12；
- Git；
- 可访问清单中固定的言页依赖；
- 不需要文件、网络运行权限或原生扩展。

在仓库根目录生成并离线验证锁：

```sh
yanxu 包 锁 .
yanxu 包 锁 --离线 .
yanxu 包 锁 examples
yanxu 包 锁 --离线 examples
yanxu 包 锁 benchmarks
yanxu 包 锁 --离线 benchmarks
```

包解析、更新和锁操作应串行执行，避免并发写缓存或锁文件。

## 验证

```sh
find src tests examples benchmarks -type f -name '*.yx' -print | sort
yanxu 查 src/言章.yx
yanxu 试 tests --json
yanxu 字节 examples/渲染文章.yx
yanxu 字节 examples/增量渲染.yx
yanxu 编 . --release -o /tmp/yanxu-markdown.yxb
yanxu 编 examples --release -o /tmp/yanxu-markdown-example.yxb
yanxu 编 benchmarks --release -o /tmp/yanxu-markdown-benchmark.yxb
```

每个 `.yx` 文件还必须满足 `yanxu 格 <文件>`输出与文件内容完全一致，并通过`yanxu 查`。

## 变更要求

- 语法变化同时更新解析、渲染、快照、语法文档和迁移说明；
- 安全变化覆盖大小写、控制字符、危险回退和资源上下界；
- 新公开声明必须出现在机器 API 与 `docs/API.md`；
- 新错误使用稳定 `YANZHANG_*` 代码，调用方不能依赖中文消息；
- 不削弱默认预算、地址策略或言页转义边界；
- `扩展块`必须保持显式，不能成为普通解析输入的隐式出口；
- 示例和基准使用独立清单及锁文件，不使用源码相对导入。

## 提交与评审

每个提交应是一项可独立验证的完整变化。提交前检查格式、静态类型、相关规格、`git diff --check`和暂存差异。不要提交生成制品、缓存、访问令牌或生产数据。

安全相关变化应在公开说明中描述行为和迁移，但漏洞尚未协调披露时不要公开利用细节。
