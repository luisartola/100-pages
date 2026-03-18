FROM ruby:3.2-alpine

# Install build dependencies, diagram tools, and image processing
RUN apk add --no-cache \
    build-base \
    libffi-dev \
    libxml2-dev \
    libxslt-dev \
    python3 \
    py3-pip \
    graphviz \
    ttf-dejavu \
    openjdk11-jre \
    bash \
    curl \
    fontconfig \
    imagemagick \
    bc \
    optipng

# Install PlantUML
RUN curl -L https://github.com/plantuml/plantuml/releases/download/v1.2024.3/plantuml-1.2024.3.jar \
    -o /usr/local/bin/plantuml.jar && \
    echo '#!/bin/bash' > /usr/local/bin/plantuml && \
    echo 'java -jar /usr/local/bin/plantuml.jar "$@"' >> /usr/local/bin/plantuml && \
    chmod +x /usr/local/bin/plantuml

# Install Ditaa
RUN curl -L https://github.com/stathissideris/ditaa/releases/download/v0.11.0/ditaa-0.11.0-standalone.jar \
    -o /usr/local/bin/ditaa.jar

# Install Mermaid CLI (mmdc)
RUN apk add --no-cache nodejs npm && \
    npm install -g @mermaid-js/mermaid-cli

# Install blockdiag
RUN pip3 install --break-system-packages blockdiag seqdiag actdiag nwdiag

# Set diagram environment variables
ENV DIAGRAM_PLANTUML_CLASSPATH=/usr/local/bin/plantuml.jar
ENV DIAGRAM_DITAA_CLASSPATH=/usr/local/bin/ditaa.jar

# Install AsciiDoctor and extensions
RUN gem install --no-document \
    asciidoctor \
    asciidoctor-pdf \
    asciidoctor-epub3 \
    asciidoctor-bibtex \
    asciidoctor-diagram \
    asciidoctor-diagram-plantuml \
    asciidoctor-diagram-ditaamini \
    asciimath \
    rouge

# Set working directory
WORKDIR /documents

# Default command
CMD ["asciidoctor", "--help"]
