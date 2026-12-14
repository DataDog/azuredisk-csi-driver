ARG BASE_IMAGE
ARG BUILDER_IMAGE

FROM $BUILDER_IMAGE as builder
ARG TARGETARCH
ENV ARCH=$TARGETARCH
ENV GOTOOLCHAIN auto
COPY . /src
WORKDIR /src
RUN make azuredisk

FROM $BASE_IMAGE
ARG TARGETARCH
# Install xfsprogs for xfs filesystem support
# user root has UID 0
USER 0
RUN clean-apt install xfsprogs
# user dog has UID 501
USER 501
COPY --from=builder /src/_output/${TARGETARCH}/azurediskplugin /bin/azurediskplugin
ENTRYPOINT ["/bin/azurediskplugin"]
