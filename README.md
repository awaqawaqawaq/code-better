# code-better

个人通用工程规范仓库，包含 AI 协作规范、代码注释规范与系统设计文档规范。

## 文档清单

| 文件 | 用途 | 初始化目标路径 |
| --- | --- | --- |
| `AGENTS.md` | 工程原则、SBCD 代码风格、测试与前端规范（AI 工具自动读取） | `./AGENTS.md` |
| `comment.md` | 函数式符号流代码注释规范 | `./docs/standards/comment.md` |
| `design.md` | `DESIGN.md` 系统设计文档编写规范 | `./docs/standards/design.md` |

## 新项目一键初始化

在目标项目根目录执行：

```sh
curl -fsSL https://raw.githubusercontent.com/awaqawaqawaq/code-better/main/init.sh | sh
```

常用选项：

```sh
# 覆盖已有规范文档（用于同步最新规范）
curl -fsSL https://raw.githubusercontent.com/awaqawaqawaq/code-better/main/init.sh | sh -s -- --force

# 指定版本（tag / branch / commit）
curl -fsSL https://raw.githubusercontent.com/awaqawaqawaq/code-better/v1.0.0/init.sh | CODE_BETTER_REF=v1.0.0 sh
```

### 可选：配成本机短命令

在 `~/.zshrc` 中加入：

```sh
alias init-standards='curl -fsSL https://raw.githubusercontent.com/awaqawaqawaq/code-better/main/init.sh | sh -s --'
```

之后在任意新项目目录只需运行：

```sh
init-standards          # 首次初始化
init-standards --force  # 同步更新
```

## 规范维护建议

1. **单一真相源**：只在 `code-better` 仓库修改规范并提交推送，业务项目按需用 `--force` 同步。
2. **版本管理**：规范有较大改动时打 Git Tag（如 `git tag v1.0.0 && git push --tags`），重要项目可通过 `CODE_BETTER_REF=v1.0.0` 锁定版本。
3. **新增规范文档**：在仓库根目录添加新 `.md` 文件后，在 `init.sh` 中补一行 `fetch_file` 即可纳入一键初始化。
