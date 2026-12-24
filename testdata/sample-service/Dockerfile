FROM golang:alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -trimpath -o /sample .
FROM alpine:latest
RUN apk upgrade --no-cache
COPY --from=build /sample /sample
USER 65532:65532
EXPOSE 8080
HEALTHCHECK CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
ENTRYPOINT ["/sample"]
