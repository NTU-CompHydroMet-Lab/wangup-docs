for container in redis onlinejudgedeploy-oj-redis-1; do
    echo "Redis $container"
    docker exec "$container" sh -ec '
        file=$(mktemp /tmp/wangcore.XXXXXXXX)
        trap "rm -f $file" EXIT
        redis-cli --rdb "$file" >&2
        cat "$file"
    ' > "$stage/$container.rdb"
    [[ $(head -c 5 "$stage/$container.rdb") == REDIS ]] || die "Invalid Redis dump"
done
