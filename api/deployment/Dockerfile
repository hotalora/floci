FROM eclipse-temurin:25-jdk-alpine

VOLUME /tmp

COPY *.jar ScaffoldQuickStart.jar

ENV JAVA_OPTS="-XX:MaxRAMPercentage=70 -Djava.security.egd=file:/dev/./urandom"

RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

USER appuser

ENTRYPOINT ["/bin/sh", "-c", "java $JAVA_OPTS -jar /ScaffoldQuickStart.jar"]