FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends build-essential cmake git libpq-dev libssl-dev ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY CMakeLists.txt main.cpp ./
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release -j2
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libpq5 libssl3 ca-certificates && rm -rf /var/lib/apt/lists/* && useradd --system --uid 10001 --create-home appuser
WORKDIR /app
COPY --from=build /src/build/Hogsmeade /app/Hogsmeade
USER appuser
ENV PORT=10000
EXPOSE 10000
CMD ["/app/Hogsmeade"]
