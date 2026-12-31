FROM rust:1-slim-trixie AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --locked --release --bin metaxy

FROM debian:trixie-slim
RUN groupadd --gid 10001 metaxy && useradd --uid 10001 --gid metaxy --no-create-home metaxy && \
    install -d -o metaxy -g metaxy -m 0700 /var/lib/metaxy/worlds /var/lib/metaxy/activity
COPY --from=build /src/target/release/metaxy /usr/local/bin/metaxy
WORKDIR /srv/metaxy
COPY data ./data
USER metaxy
EXPOSE 4141 443
ENTRYPOINT ["/usr/local/bin/metaxy"]
