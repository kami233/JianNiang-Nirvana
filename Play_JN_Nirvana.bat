@echo off
chcp 65001 >nul
echo ==========================================================
echo   舰娘 · 涅槃 (JianNiang-Nirvana) - Godot 4.7.2-stable
echo ==========================================================

if not "%GODOT4%"=="" (
    start "" "%GODOT4%" --path "%~dp0"
    exit /b 0
)
where godot >nul 2>&1
if %errorlevel%==0 (
    start "" godot --path "%~dp0"
    exit /b 0
)
echo [提示] 请先下载 Godot 4.7.2-stable (Standard 标准版):
echo        https://godotengine.org/download/archive/4.7.2-stable/

echo 下载解压后，打开 Godot 4.7.2 - 导入本目录 project.godot - 按 F5 运行即可畅玩！
echo (也可将 Godot_v4.7.2-stable_win64.exe 路径设为环境变量 GODOT4 后双击本脚本启动)
pause
