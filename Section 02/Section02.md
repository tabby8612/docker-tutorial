# Section 2 - Docker Core

## Building Custom Image

![img1](https://i.vgy.me/tiFzkc.png)

The workflow to running code will usually be building your code on top of available pre-build images from hub.docker. 

## Creating Docker Image 

1. First you need to create docker image and that file should be name exactly like `Dockerfile`

2. Give instructions for creating a container
``` docker

FROM node

# WORKDIR instructs docker where to work or run code
WORKDIR /app

# COPY command means where your code lives
# first argument tells from where code has to be copied
# second argument tells to which folder code has to be copied
COPY . /app

# Docker will now run this command whenever a container is
# created from an image 
RUN npm install

# Since Docker work outside environment, so we need to 
# bind it to the port. And since our node.js file 
# runs on port 80 so we need to bind it.
EXPOSE 80

# CMD command defines the default command that is executed 
# when a container is started from this image
CMD ["node", "server.js"]

```

3. In terimal, under same directory, run command `docker build .` and then docker will build image and give you image id.

4. Execute `docker run <imageID>` that will create a container from image and runs it.

5. To see which container running write `docker ps`, and to stop container write `docker stop <containerID>`. Once container is stopped you can't see it in `docker ps`, instead you need to run `docker ps -a`

6. The command `docker run -p 80:3000 <ContainerID / ContainerName>` will now make our application to run at port 3000 instead of 80. This is OPTIONAL.


## Code Snapshot

When you create a container from image then a snapshot of your code saves into the container directory, if you try to change your code it will not reflect on website. You need to rebuild the image so that changes will pick up.

## Layer-Based Approach

![Layer Based Approach](https://i.vgy.me/duyrsT.png)

!!! note
    Every instruction is an image creates a cachable layer - layer helps with image re-building and sharing.

Docker images are layer-based architecture because it analyzes and rebuilds only those files that are being changed. All other files comes to its cache that was made on first build. 

For this reason, next following rebuilds are fast.

However, for optimizing, we need to copy package.json file to /app and run npm install, then we need to copy all other code files to app folder. Now only new changed files is being copied.

**Analogy**: Think of the Docker image as a DVD movie (the static blueprint containing the code and environment). If you edit the movie file on your computer (the host), the physical DVD you already burned (the image) doesn't change. You must burn a new DVD (rebuild the image) to share the updated version, and then you must put the new DVD into the player (run a new container) to watch the revised movie.

``` docker
FROM node

# WORKDIR instructs docker where to work or run code
WORKDIR /app

# first we need to copy package.json to app folder
# so that modified code executes everytime 
# and no need to run npm install again and again.
COPY package.json /app

# Docker will now run this command whenever a container is
# created from an image 
RUN npm install

# COPY command means where your code lives
# first argument tells from where code has to be copied
# second argument tells to which folder code has to be copied
COPY . /app

# Since Docker work outside environment, so we need to 
# bind it to the port. And since our node.js file 
# runs on port 80 so we need to bind it.
EXPOSE 80

# CMD command defines the default command that is executed 
# when a container is started from this image
CMD ["node", "server.js"]


```

## Docker Start Vs. Run

`Docker run <image_name>` builds a container based on image and runs it.

`Docker start <container_id>` starts a already exited container. It keeps container running on background.

## Attach and Detach Mode

The **attach mode** and **detach mode** relate to how a Docker container runs relative to your terminal session.

### Attach Mode (Default)

![attach mode](https://i.vgy.me/EgyGxP.png)

When a container is run without specifying the detached flag, it runs in the **attached mode** (the default behavior).

*   In this mode, the container's output, including its logs, is displayed directly in your current terminal session, effectively **blocking the terminal** from being used for other commands.
*   If you use the command to exit the process (such as Ctrl+C), the application stops and the container will exit and stop running.

### Detach Mode

The **detach mode** allows a container to run in the background, freeing up your terminal for other tasks.

*   You enable this mode by adding the flag **`-D`** (which stands for **detached**) to the `docker run` command.
*   When a container starts in detached mode, it outputs the full ID of the container instead of displaying the application logs.
*  Attaching already running container in detach mode by running command `docker attach container_ID / container_name`

***

### What `docker logs` Does

The `docker logs` command is a vital tool for **troubleshooting** and monitoring running or recently exited containers.

*   It is used to **print out the application logs** from inside the container.
*   This command is particularly necessary when a container is started in detached mode, as the logs are not automatically shown in the terminal.
*   To use the command, you specify the container ID or the container name after `docker logs`, for example, to see how a service (like Nginx) started up or if it received requests.

***

### Interaction Mode

If your application required interaction with terminal, like taking input from user in terminal `number = input("Please enter a number")` then you need to run your container in interactive mode by passing `-i` flag, usually, `-t` flag also pass with in interactive mode like `-it` as `-t` provides terminal interaction.

*** 

### Removing Containers and Images

`docker rm <ContainerID>` can remove stopped container. If container is running you need to stop it before removing it. You can also pass multiple container ids/names seperated by a whitespace.

`docker rmi <ImageID>` can remove image. Ensure there is no container in image before removing it. Also multiple image ids/names can be passed seperated by whitespace.

!!! Note
    By creating container with `--rm` flag like `docker run -p 3000:80 -d --rm <ImageID>` docker will create container, runs it, **but when it is exited then also it removes it**.

***

### Inspecting Images

![inspecting images](https://i.vgy.me/Je2WDy.png)

By running command `docker image inspect <ImageID>` you will be able to see a lot of details about images such as its name, id, layers, environment variables, etc.

***


### Copying Files To Container Space, and From Container to Local

![img1](https://i.vgy.me/gDpXcu.png)

With the command `docker cp dummy/. keen_noyce:/test` all files in the dummy folder will be copied to image's test folder.

If we deleted the dummy folder, we can get it from image's data by issusing `docker cp keen_noyce:/test dummy`

***


### Container and Images Names and Tags

#### Building Images With Custom Name

![building image](https://i.vgy.me/oPlUrg.png)

By running the command `docker build -t goals:latest .` you can build image with name and tag. Name and tag of image is seperated by colon `:`

#### Building Container With Custom Name

![custom image containers](https://i.vgy.me/QRX6IT.png)

By running command `docker run --name goalcontainer goals` a new container will be created and run which will have custom name `goalcontainer`

!!! danger Mistake I Did
    Remember you need to pass flag such as `-d`, `--name`, etc. only run creating container using `docker run ...` and not with `docker start ...`

!!! warning Dangling Images
    I was creating images with command `docker build ./` but it was creating `dangling image` that is useless image instead of creating useable image. 

    I came to know the issue was i was creating image without tag that was the problem. So, i run `docker build -t node:latest .` and it worked fine.

    One way to see dangling images in CLI is `docker images -a` and to remove all dangling images run `docker images prune`

***

### Sharing Images

![sharing images](https://i.vgy.me/zNmBDI.png)

There are two ways to share your image:
1. **Dockerfile:** means you can share `Dockerfile` with your teammates they will build image from it and then run containers out of it.

2. **Built Image:** Another way is building image yourself and sharing build images. This is how you will deploy your image.

***

### Hosting and Sharing Images Online

![hosting images](https://i.vgy.me/RWjzSJ.png)

There are two ways to host and share your images with your team members. These are:
1. Docker Hub
2. Private Registry

**Share:** To share an image you need to run command `docker push image_name` and to use the hosted image you need to run command `docker pull image_name`


#### Steps to Push Your Image To Docker Hub

![hosting respository](https://i.vgy.me/dBWOC2.png)

1. Login into the `https://hub.docker.com/`
2. Create a new Repository with name
3. Use command `docker tag mynodeapp:latest tabish8612/demo-node-app` to rename local image as it should match with the name of your online repository.
4. Dockers clones the local respository with the provided name.
5. Use command provided by docker to push local repository to `hub.docker.com`

## Section 2 - Docker Summary

![summary](https://i.vgy.me/d53mHt.png)

## Cheatsheet

### Images
Images are **one of the two core building blocks** Docker is all about (the other one is "Containers").

Images are **blueprints / templates** for containers. They are **read-only** and contain the application as well as the necessary application environment (operating system, runtimes, tools, ...).

Images **do not run themselves**, instead, they can be executed as containers.

Images are **either pre-built** (e.g. official Images you find on DockerHub) or you build **your own** Images by defining a **Dockerfile**.

Dockerfiles contain **instructions** which are executed when an image is built ( `docker build .` ), every instruction then creates a layer in the image. **Layers** are used to **efficiently rebuild** and share images.

The CMD instruction is special: It's **not executed when the image is built** but when a **container is created and started** based on that image.

### Containers

Containers are the **other key building block** Docker is all about.

Containers are **running instances of Images**. When you create a container (via docker run ), a thin **read-write layer** is added on top of the Image.

**Multiple Containers can therefore be started based on one and the same Image**. All Containers run in **isolation**, i.e. they don't share any application state or written data.

You need to create and start a Container to start the application which is inside of a Container. So it's Containers which are in the end executed - both in **development and production**.

### Key Docker Commands

For a full list of all commands, add --help after a command - e.g. `docker --help` , `docker run --help` etc.

Also view the official docs for a full, detailed documentation of ALL commands and features: https://docs.docker.com/engine/reference/run/

Important: This can be overwhelming! You'll only need a fraction of those features and commands in reality!

* **`docker build .`** : Build a Dockerfile and create your own Image based on the file
    - **`-t NAME:TAG:`** Assign a `NAME` and a `TAG` to an image

* **`docker run IMAGE_NAME`** : Create and start a new container based on image `IMAGENAME` (or use the image id)
    - **`--name NAME`** : Assign a `NAME` to the container. The name can be used for stopping and removing etc.
    - **`-d`** : Run the container in **detached** mode - i.e. output printed by the container is not visible, the command prompt / terminal does NOT wait for the container to stop
    - **`-it`** : Run the container in "**interactive**" mode - the container / application is then prepared to receive input via the command prompt / terminal. You can stop the container with `CTRL + C` when using the `-it` flag 
    - **`--rm`**: Automatically **remove** the container when it's stopped 
* **`docker ps`** : **List** all **running containers**
    - **`-a`** : List all containers - including stopped ones
* **`docker images`**: **List** all locally stored images
**`docker rm CONTAINER`** : Remove a container with name CONTAINER (you can also use the container id)
* **`docker rmi IMAGE`**: **Remove** an image by name / id
* **`docker container prune`**: **Remove** all stopped containers
* **`docker image prune`**: **Remove** all dangling images (untagged images)
    - `-a`: Remove all locally stored images

* **`docker push IMAGE` :** **Push** an image **to DockerHub** (or another registry) - the image name/tag must include the repository name/ url
**`docker pull IMAGE`** : **Pull (download)** an image from DockerHub (or another registry) - this is done automatically if you just docker run IMAGE and the image wasn't pulled before
