@echo off
echo FlowPlan 构建脚本
echo ==================

:menu
echo.
echo 请选择要构建的平台:
echo 1. Web端 (在线版本)
echo 2. 移动端/PC端 (离线版本)
echo 3. 所有平台
echo 4. 退出
echo.

set /p choice=请输入选项 (1-4): 

if "%choice%"=="1" goto build_web
if "%choice%"=="2" goto build_mobile
if "%choice%"=="3" goto build_all
if "%choice%"=="4" goto exit
echo 无效选项，请重新选择
goto menu

:build_web
echo.
echo 正在构建Web端版本...
call build_web.bat
echo Web端版本构建完成！
goto menu

:build_mobile
echo.
echo 正在构建移动端/PC端版本...
call build_mobile.bat
echo 移动端/PC端版本构建完成！
goto menu

:build_all
echo.
echo 正在构建所有平台版本...
call build_web.bat
call build_mobile.bat
echo 所有平台版本构建完成！
goto menu

:exit
echo.
echo 感谢使用FlowPlan构建脚本！
exit /b 0