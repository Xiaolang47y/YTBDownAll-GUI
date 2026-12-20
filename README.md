# YTBDownAll-GUI
基于[YTBDownAllScript](https://github.com/Xiaolang47y/YTBDownAllScript "YTBDownAllScript")制作的GUI版Youtube视频下载工具。

~~（其实不止Youtube能下载，yt-dlp支持的都能下）~~

主要基于yt-dlp ffmpeg pip python3等。

程序使用TRAE AI生成，请不放心使用。

#### 使用方式
下载源代码并运行 `python3 YTBDownAllGUI.py`，或从发行版下载 `YTBDownAll-x86_64-*.AppImage`，赋予执行权限后直接运行。

在上方文本框中填入链接（每行一个），然后点击**解析链接**，程序便会在下方列出所有链接。

选择您想下载的项目，点击**开始下载**，选择目录即可开始下载。

所有配置均可在页面上方**设置**中调整。在**设置 → 环境检测**中可以指定不同版本/路径的 yt-dlp、ffmpeg 与 deno，程序会自动识别版本并按版本支持情况启用对应参数。

字幕会先根据视频元数据匹配实际存在的字幕轨道（手动字幕优先，找不到时回退到自动翻译字幕），并逐个语言下载，以降低 YouTube 字幕接口限流导致失败的概率。

#### 构建
运行 `bash build.sh` 即可自动构建 AppImage，产物位于 `dist/YTBDownAll-x86_64-<版本>.AppImage`。

构建环境需要 `python3` 与 `tkinter`（Debian/Ubuntu: `sudo apt install python3-tk`），脚本会自动安装 PyInstaller 并在需要时下载 appimagetool。

#### 待办事项
- 加入多语言支持

#### 图廊
<img width="900" height="728" alt="图片" src="https://github.com/user-attachments/assets/8a108383-e1db-4850-b096-62840d6d16ca" />
<img width="550" height="678" alt="图片" src="https://github.com/user-attachments/assets/5111c74e-9e76-4d27-8d3f-ad9b33a0fe6c" />
<img width="800" height="628" alt="图片" src="https://github.com/user-attachments/assets/812dc5fc-71b6-4b56-ad22-849e52481344" />
