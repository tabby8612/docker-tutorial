# Section 6 : Docker Compose - Elegent Multi-Container Orchestrationg

!!! tip
    Example compose file at: [Docker Compose Doc](https://docs.docker.com/compose/intro/compose-application-model/)

![Docker Compose](https://i.vgy.me/ooVspN.png)

Previously, we run/manage multiple Docker containers by running each docker command seperately. But, Docker Compose is build to solve this problem.

**Docker Compose** is a tool shipped by docker that has ability to run multiple docker command for building images and running containers.

**What Docker Compose Is Not** 

![Docker Compose is Not](https://i.vgy.me/0tyJAL.png)

1. Docker Compose works with `Dockerfile`, not against it.
2. Docker Compose **doesn't replaces images and containers**.
3. Docker Container is **not used for managing containers on different hosts**.

## Creating Docker Compose File

1. First you need to create `docker-compose.yaml` file.
2. Inside the file there are different keys like `version`, `services` etc.
3. In `services` key you've to define name of containers which are `mongodb`, `frontend`, and `backend` in this project. Intendation is important. Your container must be child of services.

``` yaml
version: '3.8'

services:
  mongodb:
  backend:

  frontend:
```

4. Now we have converted below commands for creating mongodb to **docker compose** file.

``` docker
docker run --name mongodb \
  -e MONGO_INITDB_ROOT_USERNAME=max \
  -e MONGO_INITDB_ROOT_PASSWORD=secret \
  -v data:/data/db \
  --rm \
  -d \
  --network goals-net \
  mongo
```

is converted to

``` yaml

version: '3.8'

services:
  mongodb:
    image: mongo
    volumes:
      - data:/data/db
    # env_file:
    #   - ./env/mongo.env
    environment:
      # - name=value
      MONGO_INITDB_ROOT_USERNAME: max
      MONGO_INITDB_ROOT_PASSWORD: secret
  backend:

  frontend:

volumes:
  data:

```

!!! note Important
    We don't need to add `--rm` and `-d` flags because dockers creates container from yaml file and remove them automatically as default behavior and we can pass `-d` for detach mode when running composer file.

!!! note
    the reason some keys has "-" infront of them and some are not is that if there is single value we pass it with `"-"` and if there are multiple values we pass it as `MONGO_INITDB_ROOT_USERNAME: max` so docker can make it as object.

!!! tip Important
    Althrough you pass volume inside services, but still you need to pass it as child of `volumes` key for named volume 

## Running Docker Compose File

![docker compose up](https://i.vgy.me/IlfD4X.png)

By entering the command `docker compose up`, docker will run all containers mentioned in the `docker-compose.yaml` file.

**Note:** As can be seen in image, docker compose file itself created network and volume command.

## Stopping Docker Compose File

![composer remove](https://i.vgy.me/LSfNsi.png)

`docker-compose ls` is used to show all running composer containers.

`docker-compose down -v` is used to Stop and remove containers, networks. But by passing `-v` flag it can also remove volumes

## Adding Backend Container

Now we transform this command 

```
---------------------
Build Node API Image
---------------------

docker build -t goals-node .

---------------------
Run Node API Container
---------------------

docker run --name goals-backend \
  -e MONGODB_USERNAME=max \
  -e MONGODB_PASSWORD=secret \
  -v logs:/app/logs \
  -v /Users/maximilianschwarzmuller/development/teaching/udemy/docker-complete/backend:/app \
  -v /app/node_modules \
  --rm \
  -d \
  --network goals-net \
  -p 80:80 \
  goals-node

```

into docker composer file.

``` yaml
version: '3.8'

services:
  mongodb:
    image: mongo
    volumes:
      - data:/data/db
    # env_file:
    #   - ./env/mongo.env
    environment:
      # - name=value
      MONGO_INITDB_ROOT_USERNAME: max
      MONGO_INITDB_ROOT_PASSWORD: secret
  
  backend:
    build: ./backend

    environment:
      MONGODB_USERNAME: max
      MONGODB_PASSWORD: secret

    volumes:
      - logs:/app/logs
      - ./backend:/app
      - /app/node_modules

    ports:
      - '80:80'

    depends_on:
      - mongodb

    container_name: react  #we can assign our own name to container

  # frontend:

volumes:
  data:
  logs:

```

!!! tip
    Since our backend will be based on our custom image, so in `build` key we can pass location to `Dockerfile`

    Also, while binding folder for **bind mount**, we can now pass relative path from the `docker-compose.yaml` file.

    If our container depends on other container like backend container needs database container mongodb to up and running we can tell docker composer with `depends_on` key

## Adding Frontend Container

Now we will transform these `frondend` command:

``` 
---------------------
Build React SPA Image
---------------------

docker build -t goals-react .

---------------------
Run React SPA Container
---------------------

docker run --name goals-frontend \
  -v /Users/maximilianschwarzmuller/development/teaching/udemy/docker-complete/frontend/src:/app/src \
  --rm \
  -d \
  -p 3000:3000 \
  -it \
  goals-react
```
to composer file.

``` yaml
  frontend:
    build: ./frontend

    volumes:
      - ./frontend/src:/app/src

    stdin_open: true

    tty: true

    ports:
      - '3000:3000'

    environment:
      - WATCHPACK_POLLING=true

    depends_on:
      - backend
```

!!! tip
    For `-it` flag we have corresponding `studin_open: true` and `tty: true` keys for composer file.

    And for `interactive mode` in windows, we need to enable `CHOWIDAR_POLLING` or `WATCHPACK_POLLING`

# Summary

## Docker Compose
Docker Compose is an **additional tool**, offered by the Docker ecosystem, which helps with **orchestration / management** of multiple Containers. It can also be used for single Containers to simplify building and launching.

### Why?
Consider this example:

``` cmd
docker network create shop
docker build -t shop-node .
docker run -v logs:/app/logs --network shop --name shope-web shop-node
docker build -t shop-database
docker run -v data:/data/db --network shop --name shop-db shop-database
```

This is a very simple (made-up) example - yet you got **quite a lot of commands** to execute and memorize to bring up all Containers required by this application.

And you have to run (most of) these commands whenever you change something in your code or you need to bring up your Containers again for some other reason. 

With Docker Compose, this gets much easier.

You can put your Container configuration into a docker-compose.yaml file and then use just one command to bring up the entire environment: docker-compose up .

### Docker Compose Files

A docker-compose.yaml file looks like this:

``` yaml
version: "3.8" # version of the Docker Compose spec which is being used
services: # "Services" are in the end the Containers that your app needs
 web:
    build: # Define the path to your Dockerfile for the image of this container
    context: .
    dockerfile: Dockerfile-web
    volumes: # Define any required volumes / bind mounts
      - logs:/app/logs
 db:
    build:
    context: ./db
    dockerfile: Dockerfile-web
    volumes:
      - data:/
```

You can conveniently edit this file at any time and you just have a short, simple command which you can use to bring up your Containers:

`docker-compose up`

You can find the full (possibly intimidating - you'll only need a small set of the available options though) **list of configurations** here: https://docs.docker.com/compose/compose-file/

**Important to keep in mind:** When using Docker Compose, you **automatically get a Network for all your Containers** - so you don't need to add your own Network unless you need multiple Networks!

### Docker Compose Key Commands

There are two key commands:
* **`docker-compose up`** Start all containers / services mentioned in the Docker Compose file
    - **`-d`** : Start in detached mode
    **`--build`** : Force Docker Compose to re-evaluate / rebuild all images (otherwise, it only does that if an image is missing)

* **`docker-compose down`** Stop and remove all containers / services
-v : Remove all Volumes used for the Containers - otherwise they stay around, even if the Containers are removed.

Of course, there are more commands. You'll see more commands in other course sections (e.g. the "Utility Containers" and "Laravel Demo" sections) but you can of course also already dive into the official command reference: https://docs.docker.com/compose/reference/