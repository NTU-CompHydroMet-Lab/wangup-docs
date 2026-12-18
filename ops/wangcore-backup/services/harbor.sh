# Registry blobs, certificates and Compose configuration are under the Docker tree.
docker inspect -f '{{.State.Running}}' registry | grep -qx true
dump_pg harbor-db
