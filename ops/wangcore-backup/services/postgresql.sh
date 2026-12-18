pg=(local_pgdb onlinejudgedeploy-oj-postgres-1 lab-stac-pgstac-1
    stac-authz-poc-pgstac-1 pycon-stac-pgstac-1 cwa-stac-db-pgstac-1)
dump_pg() {
    echo "PostgreSQL $1"
    docker exec "$1" sh -ec 'exec pg_dumpall -w -U "${POSTGRES_USER:-postgres}"' |
        gzip -1 > "$stage/$1.sql.gz"
}
for container in "${pg[@]}"; do dump_pg "$container"; done
