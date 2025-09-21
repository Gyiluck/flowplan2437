@echo off
echo 正在构建移动端/PC端版本...

REM 确保使用正确的pubspec.yaml文件
copy pubspec.yaml pubspec.yaml.bak

REM 恢复原始的pubspec.yaml（如果之前被修改过）
if exist pubspec.yaml.bak (
    move pubspec.yaml.bak pubspec.yaml
)

REM 获取依赖
flutter pub get

REM 构建移动端/PC端版本
flutter build apk --debug
flutter build windows --debug

echo 移动端/PC端版本构建完成！