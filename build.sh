#!/bin/bash
# 将 YTBDownAllGUI 打包为 AppImage
#
# 依赖：python3 + tkinter、PyInstaller、appimagetool（脚本会自动下载）
# 用法：bash build.sh
# 可选：APP_VERSION=1.2.0 bash build.sh

set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="YTBDownAll"
APP_ID="ytbdownall"
APP_VERSION="${APP_VERSION:-1.0.0}"
DIST_DIR="dist"
BUILD_DIR="build"
APPDIR="$BUILD_DIR/${APP_NAME}.AppDir"
ICON_SRC="assets/${APP_ID}.svg"
APPIMAGETOOL_URL="https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage"

info() { echo -e "\033[1;34m==>\033[0m $*"; }
fail() { echo -e "\033[1;31m错误:\033[0m $*" >&2; exit 1; }

# 1. 检查 Python 与 tkinter
command -v python3 >/dev/null 2>&1 || fail "未找到 python3，请先安装 Python 3"
if ! python3 -c "import tkinter" >/dev/null 2>&1; then
    fail "缺少 tkinter，请先安装：
  Debian/Ubuntu: sudo apt install python3-tk
  Fedora:        sudo dnf install python3-tkinter
  Arch:          sudo pacman -S tk"
fi

# 2. 检查 PyInstaller
if ! python3 -m PyInstaller --version >/dev/null 2>&1; then
    info "安装 PyInstaller..."
    python3 -m pip install -U pyinstaller \
        || python3 -m pip install -U pyinstaller --break-system-packages \
        || fail "PyInstaller 安装失败，请手动安装：python3 -m pip install -U pyinstaller"
fi

[ -f "$ICON_SRC" ] || fail "缺少图标文件 $ICON_SRC"

# 3. 清理旧的构建产物
info "清理旧构建..."
rm -rf "$BUILD_DIR" "$APPDIR"
mkdir -p "$DIST_DIR"

# 4. 使用 PyInstaller 生成 onedir 包
info "使用 PyInstaller 打包..."
python3 -m PyInstaller \
    --noconfirm \
    --clean \
    --onedir \
    --windowed \
    --name "$APP_NAME" \
    --hidden-import tkinter \
    --hidden-import tkinter.ttk \
    --hidden-import tkinter.messagebox \
    --hidden-import tkinter.filedialog \
    --hidden-import tkinter.scrolledtext \
    YTBDownAllGUI.py

[ -x "dist/$APP_NAME/$APP_NAME" ] || fail "PyInstaller 打包失败，未生成 dist/$APP_NAME/$APP_NAME"

# 5. 组装 AppDir
info "组装 AppDir..."
mkdir -p "$APPDIR/usr/bin" \
         "$APPDIR/usr/share/applications" \
         "$APPDIR/usr/share/icons/hicolor/scalable/apps" \
         "$APPDIR/usr/share/doc/$APP_ID"

cp -r "dist/$APP_NAME" "$APPDIR/usr/bin/$APP_NAME"

# 图标：AppDir 根目录图标供 appimagetool 使用，同时安装到 hicolor 主题目录
cp "$ICON_SRC" "$APPDIR/$APP_ID.svg"
cp "$ICON_SRC" "$APPDIR/usr/share/icons/hicolor/scalable/apps/$APP_ID.svg"
cp "$ICON_SRC" "$APPDIR/.DirIcon"
cp LICENSE "$APPDIR/usr/share/doc/$APP_ID/LICENSE" 2>/dev/null || true

cat > "$APPDIR/$APP_ID.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$APP_NAME
Name[zh_CN]=YouTube 万能下载器
Comment=GUI downloader based on yt-dlp
Comment[zh_CN]=基于 yt-dlp 的图形化下载工具
Exec=$APP_NAME
Icon=$APP_ID
Categories=Network;AudioVideo;Video;
Terminal=false
StartupNotify=true
EOF
cp "$APPDIR/$APP_ID.desktop" "$APPDIR/usr/share/applications/$APP_ID.desktop"

cat > "$APPDIR/AppRun" <<EOF
#!/bin/sh
HERE="\$(dirname "\$(readlink -f "\$0")")"
exec "\$HERE/usr/bin/$APP_NAME/$APP_NAME" "\$@"
EOF
chmod +x "$APPDIR/AppRun"

# 6. 准备 appimagetool
if command -v appimagetool >/dev/null 2>&1; then
    APPIMAGETOOL="appimagetool"
else
    APPIMAGETOOL="$BUILD_DIR/appimagetool"
    if [ ! -x "$APPIMAGETOOL" ]; then
        info "下载 appimagetool..."
        if command -v curl >/dev/null 2>&1; then
            curl -L --fail -o "$APPIMAGETOOL" "$APPIMAGETOOL_URL" || fail "appimagetool 下载失败"
        elif command -v wget >/dev/null 2>&1; then
            wget -O "$APPIMAGETOOL" "$APPIMAGETOOL_URL" || fail "appimagetool 下载失败"
        else
            fail "未找到 curl/wget，无法下载 appimagetool"
        fi
        chmod +x "$APPIMAGETOOL"
    fi
fi

# 7. 生成 AppImage
OUTPUT="$DIST_DIR/${APP_NAME}-x86_64-${APP_VERSION}.AppImage"
info "生成 AppImage..."
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$APPIMAGETOOL" --no-appstream "$APPDIR" "$OUTPUT"
chmod +x "$OUTPUT"

# 8. 清理中间文件
rm -f "$APP_NAME.spec"

info "构建完成：$OUTPUT"
echo "运行方式：./$OUTPUT"
