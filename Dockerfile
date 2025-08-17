FROM openjdk:17-slim as builder

ARG HOME=/home/unitycatalog
ARG UC_VERSION=v0.2.0

RUN apt-get update && apt-get install -y git curl unzip zip bash python3 python3-pip

# Set up working directory
WORKDIR $HOME

# Clone the Unity Catalog repo
RUN git clone https://github.com/unitycatalog/unitycatalog.git . && \
    git checkout ${UC_VERSION}

# Install sdkman and sbt properly
RUN curl -s "https://get.sdkman.io" | bash && \
    bash -c "source $HOME/.sdkman/bin/sdkman-init.sh && sdk install sbt && sbt -mem 6000 clean assembly"


FROM bitnami/spark:$SPARK_VERSION

# Set env

# === Second stage starts here ===
FROM bitnami/spark:3.5.1
ARG SPARK_VERSION=3.5.1
ARG DELTA_VERSION=3.1.0
ARG HOME=/home/unitycatalog

ENV HOME=$HOME
WORKDIR $HOME

# Copy Unity Catalog jar
COPY --from=builder /home/unitycatalog/target/unitycatalog-assembly-*.jar $HOME/unitycatalog.jar

# Install Python and Delta Lake
USER root
RUN install_packages python3 python3-pip curl git && \
    pip3 install pyspark==${SPARK_VERSION} delta-spark==${DELTA_VERSION} pandas

# Copy sample startup script
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod +x /opt/entrypoint.sh

COPY test_ingest.py /home/unitycatalog/test_ingest.py

#ENTRYPOINT ["/opt/entrypoint.sh"]

