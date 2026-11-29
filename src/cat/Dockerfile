FROM alpine:3.20

WORKDIR /app

RUN apk add --no-cache build-base make diffutils coreutils

COPY . .

RUN make clean && make

CMD ["sh", "test_cat.sh"]