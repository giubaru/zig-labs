FROM alpine:latest

RUN apk add --no-cache curl xz bash

ARG ZIG_VERSION=0.13.0
ARG ARCH=x86_64

WORKDIR /app

RUN curl -L "https://ziglang.org/download/${ZIG_VERSION}/zig-linux-${ARCH}-${ZIG_VERSION}.tar.xz" -o zig.tar.xz && \
    tar -xf zig.tar.xz && \
    mv zig-linux-${ARCH}-${ZIG_VERSION} /usr/local/zig && \
    rm zig.tar.xz

ENV PATH="/usr/local/zig:${PATH}"

CMD ["/bin/bash"]