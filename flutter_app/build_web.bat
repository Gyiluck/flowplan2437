@echo off
echo 正在构建Web版本...

REM 备份当前的pubspec.yaml
copy pubspec.yaml pubspec.yaml.bak

REM 使用Web专用的pubspec文件
copy pubspec_web.yaml pubspec.yaml

REM 获取依赖
flutter pub get

REM 构建Web版本
flutter build web

REM 恢复原始的pubspec.yaml
move pubspec.yaml.bak pubspec.yaml

echo Web版本构建完成！