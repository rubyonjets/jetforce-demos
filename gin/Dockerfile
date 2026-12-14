FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY main.go ./
RUN CGO_ENABLED=0 go build -trimpath -o /out/app .

FROM alpine:3.23
COPY --from=build /out/app /app
ENTRYPOINT ["/app"]
