FROM ubuntu:24.04 AS builder

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    bison build-essential ca-certificates cmake flex git libbson-dev \
    libcurl4-gnutls-dev libgcrypt20-dev libgnutls28-dev libidn11-dev \
    libmicrohttpd-dev libmongoc-dev libnghttp2-dev libprotobuf-dev \
    libsctp-dev libssl-dev libtalloc-dev libtins-dev libyaml-dev \
    meson netbase ninja-build pkg-config protobuf-compiler python3-setuptools \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .
RUN meson setup build --prefix=/opt/open5gs --libdir=lib \
        -Dtrace=true -Dcpp_std=c++17 --buildtype=release \
    && ninja -C build -j 2 install

FROM ubuntu:24.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates iproute2 libbson-1.0-0t64 libcurl3t64-gnutls libcurl4t64 \
    libgcrypt20 libgnutls30t64 libidn12 libmicrohttpd12t64 libmongoc-1.0-0t64 \
    libnghttp2-14 libprotobuf32t64 libsctp1 libssl3t64 libstdc++6 libtalloc2 \
    libtins4.5 libyaml-0-2 netbase \
    && rm -rf /var/lib/apt/lists/*

ENV APP_ROOT=/opt/open5gs
COPY --from=builder /opt/open5gs/ ${APP_ROOT}/
ENV LD_LIBRARY_PATH=${APP_ROOT}/lib PATH=${APP_ROOT}/bin:${PATH}
WORKDIR ${APP_ROOT}

# Prometheus installs libprom.so in a multiarch subdirectory.
RUN printf '%s\n' "$APP_ROOT"/lib/*-linux-gnu > /etc/ld.so.conf.d/open5gs.conf \
    && ldconfig

# Exercise the dynamic loader in the final image, including OpenTelemetry.
RUN set -e; for daemon in bin/open5gs-*d; do "$daemon" -v; done

CMD ["open5gs-amfd", "-v"]
