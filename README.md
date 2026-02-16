# docker-registryui-docker

Docker deployment of Joxit/docker-registry-ui

This docker repo is meant to be used as a git submodule, deployed
use docker-compose orchestration.

## Quickstart

1. Generate `*.pem` SSL keys, store in `./certs`.
1. Go back to docker-compose.yml root directory to trigger `docker compose up`.

## Example SSL keys generation script

In the docker-compose root direcory, run `bash generate-certs.sh`.

```bash
# generate-certs.sh
src_registryui='src-registryui'
certs="$src_registryui/certs/"
mkdir -p $certs
openssl req -newkey rsa:2048 -nodes -keyout "$certs/privkey.pem" -x509 -days 3650 -out "$certs/fullchain.pem"
```

## Example docker-compose.yml

```yml
services:
  dk_registry:
    container_name: ${PROJECT_NAME:-prj}_dk_registry
    build:
      context: ./src-registry
      args:
        url_docker: ${url_docker_index:-docker.io}
    environment:
      - REGISTRY_HTTP_SECRET=${DOCKER_REGISTRY_HTTP_SECRET:-6e271f338b1d9b3bcd58e934463304596a6b6cb5af8ed9b30c1174e0a3a0185c}
      - REGISTRY_STORAGE_DELETE_ENABLED=true
    volumes:
      - data_dkregistry:/var/lib/registry
    networks:
      - appnet

  dk_registryui:
    container_name: ${PROJECT_NAME:-prj}_dk_registry_ui
    build:
      context: ./src-registryui
      args:
        url_docker: ${url_docker_index:-docker.io}
    environment:
      - REGISTRY_TITLE=${DOCKER_REGISTRY_TITLE:-MyDkReg}
      - SINGLE_REGISTRY=true
      - DELETE_IMAGES=true
      - CATALOG_ELEMENTS_LIMIT=1000
      - TAGLIST_PAGE_SIZE=100
      - CATALOG_MAX_BRANCHES=1
      - CATALOG_MIN_BRANCHES=1
      - SHOW_CATALOG_NB_TAGS=true
      - SHOW_CONTENT_DIGEST=true
    volumes:
      - ./src-registryui/certs/fullchain.pem:/etc/nginx/certs/fullchain.pem
      - ./src-registryui/certs/privkey.pem:/etc/nginx/certs/privkey.pem
    ports:
      - "${DOCKER_REGISTRY_PORT:-443}:443"
    depends_on:
      - dk_registry
    networks:
      - appnet

volumes:
  data_dkregistry:
    name: data_dkregistry

networks:
  appnet:

```

## More details

This solution is forked from example `#issue20` from
[jotix/docker-registry-ui](https://github.com/Joxit/docker-registry-ui).
