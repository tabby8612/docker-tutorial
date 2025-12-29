# Section 3 - Working With Data In Containers

**Type of Data**
![type of Data](https://i.vgy.me/VRcvpi.png)

**The Problem**
If a container is stopped and then restarted or completely removed, the **data that was stored inside its virtual file system is lost**. This forces the application, such as a database, to start from a fresh state. This behavior is inconvenient, especially when working with stateful applications like **databases**, which need to save changes across restarts. This problem is solve with **Volumes**

## Data Persistence
**Container Having Own Storage:** Every container works in isolation, that means when you create a container, it **gets its own file system that is used to store files**. If you remove container, then files that you have stored in it **will also be removed**.

## Volumes

![volumes](https://i.vgy.me/SqKuj7.png)

Volumes are basically folders in your host machine and data inside them remains if you shutdown or remove containers. And containers can access them and do read/write operations.

## Types of Volumes

![types of storage](https://i.vgy.me/L6xezP.png)

!!! tip
    Use `docker volume ls` to list all volumes in the local machine.

### Volumes:
There are basically two types of volumes:
1. **Anonymous Volumes:** Anonymous volumes are created when you define a volume by **only referencing the container directory (mount path)** in the `docker run -v command` or using `Volume ["/app/feedback"]` in **Dockerfile**
   - **Referencing:** They are called "anonymous" because you do not provide a reference name for the host directory. Docker automatically generates a unique ID or hash for the host folder where the data is stored,. This host directory is typically created under a default Docker path, such as `/var/lib/docker/volumes` on Linux
   - **Temporary Storage**: Anonymous volumes are generally preferred when you need some type of temporary storage
   - **Removing Anonymous Storage** Use command `docker volume rm VOL_NAME` or `docker volume prune` to remove anonymous storages.


2. **Named Volume:** Named volumes are created by **specifying a name for the folder** on the host file system that is then mounted into the container.
    - **Example:** `docker run -v feedback:/app/feedback feedback-node:volumes`
    - **Referencing:** The name assigned to the volume is **chosen by you** and is used to reference the directory, meaning you do not have to know the exact underlying physical path where Docker stores the data
    - **Usage**: Named volumes are the **most used type** and are **recommended for use in production environments**. They provide additional benefits by letting Docker manage those volume directories on the host.
    - ![creating name volume](https://i.vgy.me/2ljuUh.png)

### Bind Mounts:

![bind mount](https://i.vgy.me/XQEp2B.png)

**Bind Mounts** is one of the types of storage options available, alongside named volumes and anonymous volumes.

1. **Direct Host Reference:** You decide exactly where on the host file system the volume reference is made, unlike other volume types where Docker automatically manages the host location.
2. **[IMPORTANT] Shared Access:** The data path on the host file system is mounted into a directory within the container's virtual file system. This means that when a container writes data to that path, the data is automatically written onto the host file system, and any changes made directly on the host are automatically reflected inside the container.
    - **Example:** When we made changes into the code file then it doesn't reflect because docker takes the snapshot of code when building an image. With bind mount **we can bind an absolute folder** on local host machine (*containing code files*) and changes into it will **reflect directly in virtual machine**.
3. **Creating Bind Mount Storage:** use command `docker run ...OTHER-OPTIONS -v "F:\Programming Languages\Docker\Section 03\data-volumes-01-starting-setup:/app" feedback-node:volumes` is an example command.
    - **named volume part:** `-v feedback:/app/feedback` that means **`<VOLUME_NAME>:<VIRTUAL_PATH_FOLDER>`**
    - **bind mount part** `-v "F:\Programming Languages\Docker\Section 03\data-volumes-01-starting-setup:/app"` that means **`<ABSOLATE_PATH>:<VIRTUAL_PATH>`**
    - **Shortcut:** in Windows use `-v "%cd%":/app` and in MacOS use `-v $(pwd):/app`

### Issue With Bind Mount
![issue with Bind Mount](https://i.vgy.me/0pkJe0.png)

In the above image you can see we created **bind mount** but it crashes our app with error message *cannot find express* because **in local machine there is no *node_modules* folder** that contains all packages and dependencies. That's why **Express** package is not found and we got this error.

#### Solution (Using Anonymous Storage)

![using anonymous storage](https://i.vgy.me/CxaTO0.png)

Using the command `docker run -p 3000:80 -d --name appcontainer-volume -v feedback:/app/feedback -v "F:\Programming Languages\Docker\Section 03\data-volumes-01-starting-setup:/app" -v /app/node_modules feedback-node` we can now see we are **using anonymous storage** with command **`-v /app/node_modules`** to protect *`node_modules`* folder and ensure it is not overwritten.


### Issue With Live Changes (Nodemon and React Changes)

![nodemon issue](https://i.vgy.me/cLLV42.png)

As you can see above nodemon is not restarting server and this is because Windows **doesn't forward filesystem events to WSL**, so nodemon doesn't get notified of file changes happening in Windows. If you modify your server.js file from inside a WSL shell, nodemon should actually pick up on the changes and restart your app.

#### Solution (Chowidar Polling):
We need to activate Chowidar Polling that is also legacy_watch for nodemon script by using script: 

``` json
{
"scripts": { "start": "nodemon -L server.js" }
}
```

Also for React you need to create environment variable while making containing using command: `docker run -e CHOKIDAR_USEPOLLING=true ...other-options <react-image-id>`

Now there's no error:
![no nodemon error](https://i.vgy.me/2Qkwqe.png)

## Volume and Bind Mount Summary

|![types](https://i.vgy.me/9UUTsK.png)|![different types](https://i.vgy.me/HS0FcO.png)|
|:--|:--|


## Read-Only Volume

For efficiency our **bind mount folder should be read-only** because we don't want docker to write in these files (<u>*but we on local host machine can write in it*</u>), and the folders in which **we want docker to write** like temp and feedback folders, we can **explicity mentioned them** using `anonymous` volumes. 

**For example: **

`docker run -p 3000:80 -d --name appcontainer-volume -v feedback:/app/feedback -v "F:\Programming Languages\Docker\Section 03\data-volumes-01-starting-setup:/app:ro" -v /app/temp -v /app/node_modules feedback-node`

In above example, we added `:ro` to `-v "F:\Programming Languages\Docker\Section 03\data-volumes-01-starting-setup:/app:ro` to make it read-only disk, also we explicity added anonymous volume `-v /app/temp` so that docker can read/write in this folder.

## Managing Volumes
1. **Creating Volume:** You can create volume yourself with command `docker volume create <VOLUME_NAME>`.
2. **Listing all Volumes:** You can list all volumes with command `docker volume ls` to list all volumes.
3. **Inspect Volume:** You can inspect any volume with command `docker volume inspect <VOLUME_NAME>`.
4. **Remove Volume:** You can remove any volume with command `docker volume rm <VOLUME_NAME>`.
5. **Remove All Unused Volume:** You can list all unused volumes with command `docker volume prune`.

## COPY VS. Bind Mount

In development we can remove line `COPY . .` from Dockerfile if we are using bind mount `-v v "F:\Programming Languages\Docker\Section 03\data-volumes-01-starting-setup:/app:ro` for creating containers because we are instructing docker to have snapshot of this folder and it might change. 

However, in production we can't do because bind mount storage can change, so keeping `COPY . .` is best bet for future when we deploy our application.

## .dockerignore file

Just like `.gitignore` file, we can also create `.dockerignore` file and keep names of folders and files that we want to ignore such as **`node_modules`** folder because we are already running command `RUN npm install` so copying it doesn't make sense.

## ARGuments and ENVironment Variables

![arguments and environment variables](https://i.vgy.me/as0gf9.png)

### ENVironment Variables

**Environment Variables:** There are three ways to set environment variables.
1. **Using DockerFile:** You can set environment variables using the command in Dockerfile `ENV PORT 80` but to point to variable in the **`Dockerfile`** you need to use **`$PORT`**
2. **Using CLI Command:** While creating container, you can pass `--env PORT=8000` or `-e PORT=8000`
3. **Using .env File:** Docker also accepts CLI command called `envfile` for example `--env-file ./.env` to pick all environment variables from `.env` file

### ARGuments

**Defination:** Arguments are variables we can pass while building an image. Yes, there can be default arguments as well, just like arguments in class constructor.

**Example:** 
``` docker
ARG DEFAULT_PORT=80

EXPOSE ${DEFAULT_PORT}
```

**Explanation:** Above we are defining default argument called **`DEFAULT_PORT`**. And we can pass this argument in CLI while creating an image such as: `docker build -t app-container:args --build-arg DEFAULT_PORT=8000 .`

# Section 3 - Summary

## Data & Volumes
**Images are read-only** - once they're created, they can't change (you have to rebuild them to update them).

**Containers on the other hand can read and write** - they add a thin "**read-write layer**" on top of the image. That means that they can make changes to the files and folders in the image without actually changing the image.

But even with read-write Containers, two big problems occur in many applications using Docker:

1. **Data written in a Container doesn't persist**: If the Container is stopped and removed, all data written in the Container is lost
2. **The container Container can't interact with the host filesystem**: If you change something in your host project folder, those changes are not reflected in the running container. You need to rebuild the image (which copies the folders) and start a new container 

**Problem 1** can be solved with a Docker feature called **`"Volumes"`**. **Problem 2** can be solved by using **`"Bind Mounts"`**.

## Volume
Volumes are folders (and files) managed on your host machine which are connected to folders / files inside of a container.

There are **two types of Volumes**:
* **Anonymous Volumes:** Created via -v /some/path/in/container and **removed
automatically** when a container is removed because of --rm added on the `docker run
command`
**Named Volumes:** Created via -v some-name:/some/path/in/container and **NOT
removed** automatically

With Volumes, **data can be passed into a container** (if the folder on the host machine is not empty) and it can be saved when written by a container (changes made by the container are reflected on your host machine).

**Volumes are created and managed by Docker** - as a developer, you don't necessarily know where exactly the folders are stored on your host machine. Because the data stored in there is **not meant to be viewed or edited by you** - use "Bind Mounts" if you need to do that!

Instead, especially **Named Volumes** can help you with **persisting data**.

Since data is not just written in the container but also on your host machine, the **data survives even if a container is removed** (because the Named Volume isn't removed in that case). Hence you can use Named Volumes to persist container data (e.g. log files, uploaded files, database files etc)-

Anonymous Volumes can be useful for ensuring that some Container-internal folder is **not overwritten** by a "Bind Mount" for example.

By default, **Anonymous Volumes are removed** if the Container was started with the --rm option and was stopped thereafter. They are **not removed** if a Container was started (and then removed) without that option.

**Named Volumes are never removed**, you need to do that manually (via `docker volume rm VOL_NAME` , see reference below).

## Bind Mounts
Bind Mounts are very similiar to Volumes - the key difference is, that you, the developer, **set the path on your host machine** that should be connected to some path inside of a Container.

You do that via `-v /absolute/path/on/your/host/machine:/some/path/inside/of/container`.

The path in front of the `:` (i.e. the path on your host machine, to the folder that should be shared with the container) has to be an absolute path when using -v on the docker run command.

Bind Mounts are very useful for **sharing data with a Container** which might change whilst the container is running - e.g. your source code that you want to share with the Container running your development environment.

**Don't use Bind Mounts if you just want to persist data** - Named Volumes should be used for that (exception: You want to be able to inspect the data written during development).

In general, **Bind Mounts are a great tool during development** - they're not meant to be used in production (since your container should run isolated from it's host machine).

## Key Docker Command

- `docker run -v /path/in/container IMAGE`: Create an **Anonymous Volume** inside a
Container 
- `docker run -v some-name:/path/in/container IMAGE`: Create a **Named Volume** (named some-name ) inside a Container.
- `docker run -v /path/on/your/host/machine:path/in/container IMAGE`: Create a **Bind
Mount** and connect a local path on your host machine to some path in the Container.
- `docker volume ls`: **List all currently active / stored Volumes** (by all Containers)
- `docker volume create VOL_NAME`: **Create a new (Named) Volume** named VOL_NAME . You typically don't need to do that, since Docker creates them automatically for you if they don't exist when running a container.
- `docker volume rm VOL_NAME`: **Remove a Volume** by it's name (or ID)
- `docker volume prune`: **Remove all unused Volumes** (i.e. not connected to a currently running or stopped container).