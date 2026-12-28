# zsh 配置

个人 zsh 配置（Oh My Zsh + Powerlevel10k + 常用插件）。

## 新机器一键安装

```bash
git clone git@github.com:ppxxloving/zsh.git ~/.zsh-config
bash ~/.zsh-config/install.sh
exec zsh
```

脚本会自动：

- 安装 `git`、`zsh`、`eza`（如缺失）
- 安装 Oh My Zsh
- 安装 Powerlevel10k 主题、zsh-autosuggestions、zsh-syntax-highlighting、zsh-autopair 插件
- 备份原有配置并把 `~/.zshrc`、`~/.p10k.zsh`、`~/.zshenv` 链接到仓库
- 将默认 shell 切换为 zsh

## 修改配置

`~/.zshrc` 已链接到 `~/.zsh-config/zshrc`，直接编辑即可同步到仓库：

```bash
cd ~/.zsh-config
git add -A
git commit -m "update zsh config"
git push
```
