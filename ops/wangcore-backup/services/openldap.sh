for container in openldap stac-authz-poc-ldap-1; do
    echo "LDAP $container"
    docker exec "$container" slapcat -F /bitnami/openldap/slapd.d -n 0 > "$stage/$container-config.ldif"
    docker exec "$container" slapcat -F /bitnami/openldap/slapd.d -b dc=wangup > "$stage/$container.ldif"
    grep -qi '^dn: dc=wangup' "$stage/$container.ldif"
    grep -qi '^dn: cn=config' "$stage/$container-config.ldif"
done
