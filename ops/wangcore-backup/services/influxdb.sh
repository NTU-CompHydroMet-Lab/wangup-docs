echo "InfluxDB"
influx=influxdb-influxdb-1
image=$(docker inspect -f '{{.Image}}' "$influx")
mkdir "$stage/influx"
# Use the installed CLI image and loopback. Keep the token out of argv and Docker metadata.
docker exec "$influx" sh -ec 'printf "%s\n" "${DOCKER_INFLUXDB_INIT_ADMIN_TOKEN:?}"' |
    docker run --rm -i --pull never --network "container:$influx" \
    --mount "type=bind,src=$stage/influx,dst=/out" \
    --entrypoint /bin/sh "$image" -ec '
        read -r INFLUX_TOKEN
        export INFLUX_TOKEN
        exec influx backup --host http://127.0.0.1:8086 /out
    '
compgen -G "$stage/influx/*.manifest" >/dev/null || die "Missing InfluxDB manifest"
