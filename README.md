Yannis MALIE 16 /12/2026

---

# Virtualisation & Conteneurs Docker

## NIVEAU I : Novice

Création du réseau Docker.

```
yannis@MacBook-Pro ~ % docker network create virtualisation-docker
9f914d103fdc9b6d57db7092e709584fbf6a4dbca826ed34579e271d9a8d498d
yannis@MacBook-Pro ~ %
```

Création de mon volume « mysql-data ».

```
yannis@MacBook-Pro ~ % docker volume create mysql-data
mysql-data
```

On lance le container avec le volume dans le réseau « virtualisation-docker » et ça crée l’image « mysql :latest » car elle n’existait pas avant.

```
yannis@MacBook-Pro ~ % docker run -d --name mysql-db --network virtualisation-do
cker -e MYSQL_ROOT_PASSWORD=root -v mysql-data:/var/lib/mysql mysql:latest
Unable to find image 'mysql:latest' locally
latest: Pulling from library/mysql
3cb20f51f2f1: Pull complete
44a76a810cc9: Pull complete
a65606519f61: Pull complete
a41b7be17e17: Pull complete
3814fe2e38db: Pull complete
8f44e3b6829a: Pull complete
e8c1b9ab505f: Pull complete
19e4c118c250: Pull complete
6ac34b1bff8e: Pull complete
aa6c6cde5e0e: Pull complete
0885cf2bdad3: Download complete
b101acf89501: Download complete
Digest: sha256:b2d806b60b499a55279a781a292f057263190c4a769e81cd18af013b31ebee92
Status: Downloaded newer image for mysql:latest
ef5a372225534f1b1d1c16039d7167c1d788dd0fd82ba63e9df318719e44d977
yannis@MacBook-Pro ~ %
```

Voilà le résultat.

```
yannis@MacBook-Pro ~ % docker ps
CONTAINER ID   IMAGE          COMMAND                  CREATED          STATUS
        PORTS                 NAMES
ef5a37222553   mysql:latest   "docker-entrypoint.s…"   11 minutes ago   Up 11 mi
nutes   3306/tcp, 33060/tcp   mysql-db
yannis@MacBook-Pro ~ %
```

On crée le volume de wordpress.

```
yannis@MacBook-Pro ~ % docker volume create wp-data
wp-data
yannis@MacBook-Pro ~ %
```

On lance le docker wordpress avec son port 3000.

```
yannis@MacBook-Pro ~ % docker run -d --name wordpress-app --network virtualisation-docker -p 3000:80 -e WORDPRESS_DB_HOST=mysql-db -e WORDPRESS_DB_USER=root -e WORDPRESS_DB_PASSWORD=root -e WORDPRESS_DB_NAME=w
ress -v wp-data:/var/www/html wordpress:latest
5cea97fc571d4ec5602ca0c973522d4d4955184943c33a9a82a97e11ca948721
yannis@MacBook-Pro ~ %
```

On peut voir que « WP » et « mysql » sont connecté sur le même réseau.

```
yannis@MacBook-Pro ~ % docker network inspect virtualisation-docker
[
    {
        "Name": "virtualisation-docker",
        "Id": "9f914d103fdc9b6d57db7092e709584fbf6a4dbca826ed34579e271d9a8d498d",
        "Created": "2026-12-16T11:44:01.666576464Z",
        "Scope": "local",
        "Driver": "bridge",
        "EnableIPv4": true,
        "EnableIPv6": false,
        "IPAM": {
            "Driver": "default",
            "Options": {},
            "Config": [
                {
                    "Subnet": "172.24.0.0/16",
                    "Gateway": "172.24.0.1"
                }
            ]
        },
        "Internal": false,
        "Attachable": false,
        "Ingress": false,
        "ConfigFrom": {
            "Network": ""
        },
        "ConfigOnly": false,
        "Options": {
            "com.docker.network.enable_ipv4": "true",
            "com.docker.network.enable_ipv6": "false"
        },
        "Labels": {},
        "Containers": {
            "5cea97fc571d4ec5602ca0c973522d4d4955184943c33a9a82a97e11ca948721": {
                "Name": "wordpress-app",
                "EndpointID": "8d5a7368027e2b87226f08f0075462c7cc19c36d9d6644304f44a098191f177f",
                "MacAddress": "b2:13:5d:52:51:c9",
                "IPv4Address": "172.24.0.3/16",
                "IPv6Address": ""
            },
            "ef5a372225534f1b1d1c16039d7167c1d788dd0fd82ba63e9df318719e44d977": {
                "Name": "mysql-db",
                "EndpointID": "744af7cad4066de8a9e656fb8436f6e959d710357fea2a7e19e2f65d16a281bb",
                "MacAddress": "02:87:83:1c:38:70",
                "IPv4Address": "172.24.0.2/16",
                "IPv6Address": ""
            }
        },
        "Status": {
            "IPAM": {
                "Subnets": {
                    "172.24.0.0/16": {
                        "IPsInUse": 5,
                        "DynamicIPsAvailable": 65531
                    }
                }
            }
        }
    }
]
```

En voulant lancer docker nous arrivons sur une erreur.

![capture image8](images/image8.png)

Je vérifie en premier si les deux containers sont bien lancés.

```
yannis@MacBook-Pro ~ % docker ps
CONTAINER ID   IMAGE              COMMAND                  CREATED          STATUS          PORTS                                         NAMES
5cea97fc571d   wordpress:latest   "docker-entrypoint.s…"   17 minutes ago   Up 17 minutes   0.0.0.0:3000->80/tcp, [::]:3000->80/tcp       wordpress-app
ef5a37222553   mysql:latest       "docker-entrypoint.s…"   39 minutes ago   Up 39 minutes   3306/tcp, 33060/tcp                           mysql-db
yannis@MacBook-Pro ~ %
```

J’ai restart le docker wp et bizarrement ça fonctionne…

```
yannis@MacBook-Pro ~ % docker restart wordpress-app
wordpress-app
yannis@MacBook-Pro ~ %
```

![capture image11](images/image11.png)

On réalise un article.

![capture image12](images/image12.png)

On arrête les deux containers.

```
yannis@MacBook-Pro ~ % docker stop wordpress-app mysql-db
wordpress-app
mysql-db
yannis@MacBook-Pro ~ %
```

On les supprime.

```
yannis@MacBook-Pro ~ % docker rm wordpress-app mysql-db
wordpress-app
mysql-db
yannis@MacBook-Pro ~ %
```

On relance les deux containers

```
yannis@MacBook-Pro ~ % docker run -d --name mysql-db --network virtualisation-docker -e MYSQL_ROOT_PASSWORD=root -v mysql-data:/var/lib/mysql mysql:latest
39daa190c3e099ae9d59ac2289a701821e4c9fc8d23bbc583cddf10b7921b7dc
yannis@MacBook-Pro ~ % docker run -d --name wordpress-app --network virtualisation-docker -p 3000:80 -e WORDPRESS_DB_HOST=mysql-db -e WORDPRESS_DB_USER=root -e WORDPRESS_DB_PASSWORD=root -e WORDPRE
ress -v wp-data:/var/www/html wordpress:latest
aa420da1187e7d6979a024943a14240a8f486e722fe65de743b8df9532dead0f
yannis@MacBook-Pro ~ %
```

En revenant dans localhost :3000, la page est toujours là.

![capture image16](images/image16.png)

## NIVEAU II : Engineer

On crée notre Dockerfile.

```
yannis@MacBook-Pro projet-wordpress-docker % ls
Dockerfile
yannis@MacBook-Pro projet-wordpress-docker %
```

On rajout un healthcheck afin de savoir si il est opérationnelle ou non.

```
FROM wordpress:latest

WORKDIR /var/www/html

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD curl -f http://localhost:80/ || exit 1
```

```
yannis@MacBook-Pro projet-wordpress-docker % docker ps
CONTAINER ID   IMAGE                   COMMAND                  CREATED          STATUS                    PORTS                                     NAMES
f8323d6ca466   mon-wordpress:latest    "docker-entrypoint.s…"   19 seconds ago   Up 18 seconds (healthy)   0.0.0.0:3000->80/tcp, [::]:3000->80/tcp   wordpress-app
39daa190c3e0   mysql:latest            "docker-entrypoint.s…"   26 minutes ago   Up 26 minutes             3306/tcp, 33060/tcp                       mysql-db
yannis@MacBook-Pro projet-wordpress-docker %
```

On ajoute le restart policy sur les deux containers.

```
yannis@MacBook-Pro projet-wordpress-docker % docker update --restart unless-stopped mysql-db wordpress-app
mysql-db
wordpress-app
yannis@MacBook-Pro projet-wordpress-docker %
```

On limite la mémoire à 512Mo.

```
yannis@MacBook-Pro projet-wordpress-docker % docker update --memory 512m --memory-swap 512m wordpress-app
wordpress-app
yannis@MacBook-Pro projet-wordpress-docker %
```

On inspecte le réseau.

```
yannis@MacBook-Pro projet-wordpress-docker % docker network inspect virtualisation-docker
[
    {
        "Name": "virtualisation-docker",
        "Id": "9f914d103fdc9b6d57db7092e709584fbf6a4dbca826ed34579e271d9a8d498d",
        "Created": "2026-12-16T11:44:01.666576464Z",
        "Scope": "local",
        "Driver": "bridge",
        "EnableIPv4": true,
        "EnableIPv6": false,
        "IPAM": {
            "Driver": "default",
            "Options": {},
            "Config": [
                {
                    "Subnet": "172.24.0.0/16",
                    "Gateway": "172.24.0.1"
                }
            ]
        },
        "Internal": false,
        "Attachable": false,
        "Ingress": false,
        "ConfigFrom": {
            "Network": ""
        },
        "ConfigOnly": false,
        "Options": {
            "com.docker.network.enable_ipv4": "true",
            "com.docker.network.enable_ipv6": "false"
        },
        "Labels": {},
        "Containers": {
            "39daa190c3e099ae9d59ac2289a701821e4c9fc8d23bbc583cddf10b7921b7dc": {
                "Name": "mysql-db",
                "EndpointID": "1ec9e8e483e10c0fe747f0e6828f5ef4d6f62a8f6166c41bb89eda5706c71d1a",
                "MacAddress": "76:3e:65:ae:7a:d1",
                "IPv4Address": "172.24.0.2/16",
                "IPv6Address": ""
            },
            "f8323d6ca466d96d58d424afa7cae7e4387c5c09e079b844904bc8c7b78e2a36": {
                "Name": "wordpress-app",
                "EndpointID": "bb49e592f3848121dd5c999ffc1893bce8a2a84e57d97ab6cd5ffd33c544fcae",
                "MacAddress": "d2:2a:ae:ed:0d:cc",
                "IPv4Address": "172.24.0.3/16",
                "IPv6Address": ""
            }
        },
        "Status": {
            "IPAM": {
                "Subnets": {
                    "172.24.0.0/16": {
                        "IPsInUse": 5,
                        "DynamicIPsAvailable": 65531
                    }
                }
            }
        }
    }
]
yannis@MacBook-Pro projet-wordpress-docker %
```

## NIVEAU III : Architect

On décrit tous la stack dans un fichier « docker-compose.yaml ».

```yaml
services:
  mysql-db:
    image: mysql:latest
    container_name: mysql-db
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: ${MYSQL_ROOT_PASSWORD}
      MYSQL_DATABASE: ${MYSQL_DATABASE}
    ports:
      - "3306:3306"
    volumes:
      - mysql-data:/var/lib/mysql
    networks:
      - virtualisation-docker
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-u", "root", "-p${MYSQL_ROOT_PASSWORD}"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 20s

  wordpress-app:
    build:
      context: .
      dockerfile: Dockerfile
    image: mon-wordpress:latest
    container_name: wordpress-app
    restart: unless-stopped
    depends_on:
      mysql-db:
        condition: service_healthy
    ports:
      - "3000:80"
    environment:
      WORDPRESS_DB_HOST: ${WORDPRESS_DB_HOST}
      WORDPRESS_DB_USER: ${WORDPRESS_DB_USER}
      WORDPRESS_DB_PASSWORD: ${WORDPRESS_DB_PASSWORD}
      WORDPRESS_DB_NAME: ${WORDPRESS_DB_NAME}
    volumes:
      - wp-data:/var/www/html
    networks:
      - virtualisation-docker
    mem_limit: 512m
    memswap_limit: 512m

volumes:
  mysql-data:
    external: true
  wp-data:
    external: true

networks:
  virtualisation-docker:
    external: true
```

On lance et on arrête les dockers.

```
yannis@MacBook-Pro projet-wordpress-docker % docker compose up -d
[+] up 2/2
 ✔ Container mysql-db      Healthy
 ✔ Container wordpress-app Running
yannis@MacBook-Pro projet-wordpress-docker % docker ps
CONTAINER ID   IMAGE                  COMMAND                  CREATED          STATUS                           PORTS                                         NAMES
7eb00c3d30b1   mon-wordpress:latest   "docker-entrypoint.s…"   About a minute ago   Up About a minute (healthy)   0.0.0.0:3000->80/tcp, [::]:3000->80/tcp       wordpress-app
72f0b057b1ea   mysql:latest           "docker-entrypoint.s…"   About a minute ago   Up About a minute (healthy)   0.0.0.0:3306->3306/tcp, [::]:3306->3306/tcp   mysql-db
yannis@MacBook-Pro projet-wordpress-docker %
```

```
yannis@MacBook-Pro projet-wordpress-docker % docker compose down
[+] down 2/2
 ✔ Container wordpress-app Removed
 ✔ Container mysql-db      Removed
yannis@MacBook-Pro projet-wordpress-docker % docker ps
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
yannis@MacBook-Pro projet-wordpress-docker %
```

On ajoute phpmyadmin sur le port 8081.

```yaml
phpmyadmin:
  image: phpmyadmin:latest
  container_name: phpmyadmin-app
  restart: unless-stopped
  depends_on:
    mysql-db:
      condition: service_healthy
  ports:
    - "8081:80"
  environment:
    PMA_HOST: ${WORDPRESS_DB_HOST}
    PMA_PORT: 3306
  networks:
    - virtualisation-docker
```

![capture image27](images/image27.png)

MySQL sans publication de port sur l’hôte

```
yannis@MacBook-Pro projet-wordpress-docker % docker ps
CONTAINER ID   IMAGE                  COMMAND                  CREATED          STATUS                    PORTS                                         NAMES
3656689e114e   mysql:latest           "docker-entrypoint.s…"   22 seconds ago   Up 19 seconds (healthy)   3306/tcp, 33060/tcp                           mysql-db
04fc9c87c461   phpmyadmin:latest      "/docker-entrypoint.…"   11 minutes ago   Up 11 minutes             0.0.0.0:8081->80/tcp, [::]:8081->80/tcp       phpmyadmin-app
65114f58ff40   mon-wordpress:latest   "docker-entrypoint.s…"   11 minutes ago   Up 11 minutes (healthy)   0.0.0.0:3000->80/tcp, [::]:3000->80/tcp       wordpress-app
yannis@MacBook-Pro projet-wordpress-docker %
```
