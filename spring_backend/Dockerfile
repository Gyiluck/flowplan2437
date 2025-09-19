# 多阶段构建Dockerfile for FlowPlan Spring Boot Backend
# 使用Java 21 LTS优化性能

# 第一阶段：构建阶段
FROM openjdk:21-jdk-slim AS builder

# 设置工作目录
WORKDIR /app

# 复制Gradle构建文件
COPY gradlew .
COPY gradle gradle
COPY build.gradle .
COPY settings.gradle .

# 赋予gradlew执行权限
RUN chmod +x ./gradlew

# 下载依赖（利用Docker缓存层）
RUN ./gradlew dependencies --no-daemon

# 复制源代码
COPY src src

# 构建应用
RUN ./gradlew build --no-daemon -x test

# 第二阶段：运行阶段
FROM openjdk:21-jre-slim

# 安装必要的工具
RUN apt-get update && apt-get install -y \
    curl \
    dumb-init \
    && rm -rf /var/lib/apt/lists/*

# 创建应用用户
RUN groupadd -r flowplan && useradd -r -g flowplan flowplan

# 设置工作目录
WORKDIR /app

# 创建必要的目录
RUN mkdir -p /app/uploads /app/logs && \
    chown -R flowplan:flowplan /app

# 从构建阶段复制JAR文件
COPY --from=builder /app/build/libs/*.jar app.jar

# 复制启动脚本
COPY docker/entrypoint.sh entrypoint.sh
RUN chmod +x entrypoint.sh

# 更改所有者
RUN chown -R flowplan:flowplan /app

# 切换到应用用户
USER flowplan

# 暴露端口
EXPOSE 8080

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8080/api/actuator/health || exit 1

# 设置JVM参数优化Java 21性能
ENV JAVA_OPTS="-Xms512m -Xmx2g -XX:+UseZGC -XX:+UnlockExperimentalVMOptions --enable-preview -XX:+UseContainerSupport"

# 使用dumb-init作为PID 1，处理信号
ENTRYPOINT ["dumb-init", "--", "./entrypoint.sh"]