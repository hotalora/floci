FROM eclipse-temurin:25-jdk-alpine

VOLUME /tmp

COPY *.jar ScaffoldMcpServer.jar

ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=70 -Djava.security.egd=file:/dev/./urandom"

RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

USER appuser

ENTRYPOINT ["/bin/sh", "-c", "/opt/java/openjdk/bin/java $JAVA_OPTS -jar /ScaffoldMcpServer.jar"]