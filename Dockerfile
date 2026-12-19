FROM        python:3.15.3-alpine@sha256:13776e2caf0d34b5e76aedb7cec8682d4912b694e2cfda15ec7391124c1d211b

# renovate: datasource=repology depName=alpine_3_25/gcc versioning=loose
ARG         GCC_VERSION="15.2.0-r9"
# renovate: datasource=repology depName=alpine_3_25/libsndfile versioning=loose
ARG         LIBSNDFILE_VERSION="1.2.2-r3"
# renovate: datasource=repology depName=alpine_3_25/llvm22 versioning=loose
ARG         LLVM_VERSION="22.1.8-r1"
# renovate: datasource=repology depName=alpine_3_25/gstreamer versioning=loose
ARG         GSTREAMER_VERSION="1.28.9-r1"
# renovate: datasource=repology depName=alpine_3_25/gst-plugins-base versioning=loose
ARG         GST_PLUGINS_BASE_VERSION="1.28.9-r0"
# renovate: datasource=repology depName=alpine_3_25/gst-plugins-good versioning=loose
ARG         GST_PLUGINS_GOOD_VERSION="1.28.9-r0"
# renovate: datasource=repology depName=alpine_3_25/git versioning=loose
ARG         GIT_VERSION="2.56.1-r0"
# renovate: datasource=repology depName=alpine_3_25/build-base versioning=loose
ARG         BUILD_BASE_VERSION="0.5-r4"
# renovate: datasource=repology depName=alpine_3_25/cairo-dev versioning=loose
ARG         CAIRO_VERSION="1.18.4-r1"
# renovate: datasource=repology depName=alpine_3_25/cmake versioning=loose
ARG         CMAKE_VERSION="4.3.4-r0"
# renovate: datasource=repology depName=alpine_3_25/libffi-dev versioning=loose
ARG         LIBFFI_VERSION="3.8.3-r0"
# renovate: datasource=repology depName=alpine_3_25/libretls-dev versioning=loose
ARG         LIBRETLS_VERSION="3.8.1-r0"

ARG         TARGETPLATFORM
ARG         CXX="g++"

WORKDIR     /app

ADD         requirements.txt .

RUN         --mount=type=cache,sharing=locked,target=/root/.cache,id=home-cache-$TARGETPLATFORM \
            apk add --no-cache \
              libgcc=${GCC_VERSION} \
              libsndfile=${LIBSNDFILE_VERSION} \
              llvm22=${LLVM_VERSION} \
              llvm22-static=${LLVM_VERSION} \
              llvm22-gtest=${LLVM_VERSION} \
              gstreamer=${GSTREAMER_VERSION} \
              gst-plugins-base=${GST_PLUGINS_BASE_VERSION} \
              gst-plugins-good=${GST_PLUGINS_GOOD_VERSION} \
            && \
            apk add --no-cache --virtual .build-deps \
              git=${GIT_VERSION} \
              gcc=${GCC_VERSION} \
              build-base=${BUILD_BASE_VERSION} \
              cairo-dev=${CAIRO_VERSION} \
              cmake=${CMAKE_VERSION} \
              llvm22-dev=${LLVM_VERSION} \
              libffi-dev=${LIBFFI_VERSION} \
              libretls-dev=${LIBRETLS_VERSION} \
            && \
            pip install -r requirements.txt && \
            apk del .build-deps && \
            chown -R nobody:nogroup /app && \
            ln -s /usr/lib/libsndfile.so.1 /usr/lib/libsndfile.so

COPY        --chown=nobody:nogroup . .

USER        nobody

ENV         PYTHONUNBUFFERED=1
ENV         NUMBA_CACHE_DIR=/tmp/numba

STOPSIGNAL  SIGINT

ENTRYPOINT  [ "python", "dedup.py" ]
