FROM amazon/aws-cli:2.31.18 AS awscli

FROM floci/floci:1.7.0

USER root

COPY --from=awscli /usr/local/aws-cli /usr/local/aws-cli
COPY --from=awscli /usr/local/bin /usr/local/bin

RUN /usr/local/bin/aws --version

USER 0