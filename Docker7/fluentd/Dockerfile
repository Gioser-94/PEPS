FROM fluent/fluentd:v1.17-debian-1
USER root
RUN gem install elasticsearch -v 8.15.0 --no-document \
    && gem install fluent-plugin-elasticsearch --no-document
COPY fluentd/fluent.conf /fluentd/etc/fluent.conf
USER fluent
