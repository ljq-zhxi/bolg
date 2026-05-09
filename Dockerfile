FROM eclipse-temurin:21-jdk AS source-build

WORKDIR /workspace
RUN apt-get update \
    && apt-get install -y --no-install-recommends nodejs npm \
    && npm install -g pnpm@10.30.3 \
    && rm -rf /var/lib/apt/lists/*
COPY . .
RUN chmod +x gradlew \
    && ./gradlew :application:bootJar -x test --no-daemon

FROM eclipse-temurin:21-jre AS builder

WORKDIR /application
COPY --from=source-build /workspace/application/build/libs/*.jar application.jar
RUN java -Djarmode=tools -jar application.jar extract --layers --destination extracted

FROM eclipse-temurin:21-jre
LABEL maintainer="bolg"
WORKDIR /application
COPY --from=builder /application/extracted/dependencies/ ./
COPY --from=builder /application/extracted/spring-boot-loader/ ./
COPY --from=builder /application/extracted/snapshot-dependencies/ ./
COPY --from=builder /application/extracted/application/ ./

ENV JVM_OPTS="" \
    HALO_WORK_DIR="/root/.bolg" \
    SPRING_CONFIG_LOCATION="optional:classpath:/;optional:file:/root/.bolg/" \
    TZ=Asia/Shanghai

RUN ln -sf /usr/share/zoneinfo/$TZ /etc/localtime \
    && echo $TZ > /etc/timezone

RUN java -XX:ArchiveClassesAtExit=application.jsa -Dspring.context.exit=onRefresh -jar application.jar --halo.work-dir=/tmp/bolg \
    && rm -rf /tmp/bolg

EXPOSE 8090

ENTRYPOINT ["sh", "-c", "exec java ${JVM_OPTS} -XX:SharedArchiveFile=application.jsa -jar application.jar \"$@\"", "--"]
