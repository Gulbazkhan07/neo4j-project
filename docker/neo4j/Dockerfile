FROM neo4j:5

USER root
RUN apt-get update \
  && apt-get install -y --no-install-recommends bash \
  && rm -rf /var/lib/apt/lists/*

COPY docker/neo4j/entrypoint.sh /entrypoint-custom.sh
RUN chmod +x /entrypoint-custom.sh

USER neo4j
ENTRYPOINT ["/entrypoint-custom.sh"]
