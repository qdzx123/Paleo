# Paleo 石器时代

本分支基于 [Paleo 意大利语数字版](https://github.com/Tannoiser2/Paleo)，同一个程序支持意大利语和简体中文。游戏由 Peter Rustemeyer 设计，Hans im Glück 出版，供个人非商业使用。

## [打开网页版](https://qdzx123.github.io/Paleo/)

使用支持 WebGL 2 的浏览器。首次打开需要下载游戏资源，建议使用 Wi-Fi。进度保存在当前浏览器的站点数据里，清除数据会删除本地存档。

手机默认使用二维桌面。上下滑动可查看更多设置和行动，点按翻开的卡牌可查看大图和牌文。通过「部落」「营地」「夜晚与日志」切换视图。竖屏时在下方选择行动，横屏时在右侧选择，转屏可以继续当前对局。

电脑保留原有布局和 3D 选项。若自动识别的布局不合适，可直接打开[触屏版](https://qdzx123.github.io/Paleo/?layout=mobile)或[桌面版](https://qdzx123.github.io/Paleo/?layout=desktop)。

## 切换语言

在主菜单右上角的下拉框中选择「简体中文」或「Italiano」。第一次启动时按系统语言选择，未支持的语言使用意大利语。游戏把偏好保存在 `user://lingua.cfg`，与游戏进度分开。可在一种语言下存档，切换语言后继续，也可以与使用另一种语言的玩家联机。

中文内容包括界面、规则、行动、日志、联机提示和全部 222 张卡牌的名称。悬停在卡牌上可以查看放大图、简体牌文和补充说明。图片沿用原版，图上印刷的文字不会自动翻译。

## 可选的本地卡面

Windows 版支持按语言读取自己的 WebP 卡图。关闭游戏，将有权使用的图片按项目卡牌编号命名，放在以下目录，再启动游戏。

```text
%APPDATA%\Godot\app_userdata\Paleo\locales\zh_CN\carte\1.webp
```

可以只替换个别卡面，其余沿用原图。仓库不包含第三方中文卡图。图片不会随联机同步。

## 运行与验证

网页版源码在 `web/mobile` 分支。安装 Godot 4.7、对应的 Web 导出模板、Python 和 fontTools 后，运行 `python tools/build_web.py`。若 Godot 不在 PATH 中，可将环境变量 `GODOT` 指向可执行文件。脚本在临时副本中精简中文字体，输出到 `build/web/`，保留游戏用字和常用汉字，部分生僻人名可能缺字。可运行 `python -m http.server 8000 --bind 127.0.0.1 --directory build/web` 在本机预览。发布时只把该目录内容（包括 `.nojekyll`）提交到 `gh-pages` 根目录。GitHub Pages 使用该分支，与原项目的部署流程分开。

用 Godot 4.7 打开 `project.godot`，按 F5 运行。安装对应的导出模板后，可使用 Web 或 Windows Desktop 预设。命令行示例在项目根目录执行，最后一项字形检查需要 Python 和 fontTools。

```sh
godot --headless --path . --import
godot --headless --path . -s tests/i18n.gd
godot --headless --path . -s tests/zh.gd
godot --headless --path . -s tests/speciali.gd
godot --headless --path . -s tests/ripresa.gd
godot --headless --path . -s tests/sim.gd -- 56
python tools/controlla_glifi.py
```

## 维护翻译

- 在 `locales/index.json` 登记语言代码和显示名，参考 `locales/zh_CN.json` 创建同名语言文件。
- `messaggi` 按意大利语原文查找。翻译右侧的值，保留格式占位符的类型、顺序、换行和必要空格。
- `carte` 和 `spiegazioni` 分别按项目卡号提供牌名和补充说明。`regole` 是包含 BBCode 的规则文本。
- 暂未翻译的条目可以省略以使用意大利语。无需修改规则数据或重新编译卡牌。新文字系统可能需要额外字体。
- 中文字体为 [Noto Sans SC](assets/fonts/OFL-NotoSansSC.txt)，以 SIL OFL 1.1 授权。
