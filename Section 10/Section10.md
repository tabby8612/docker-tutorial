# Section 10 - Docker Summary

![section 10](https://i.vgy.me/xRVDeE.png)


Docker is basically two main concepts:
1. **`Images`**: These are **blueprint for containers**, containing **your code + environment** on which they run, they **can't run** as they purpose is to be blueprint for containers only, and they **can be built and shared**.
2. **`Containers`**: These are **isolated** (means multiple containers can run side-by-side), we keep them **single-task focused only**, they are **shareable and reproducible**, and they are **stateless** (means data doesn't persist in them).

## Key Commands

![key commands](https://i.vgy.me/uYvSdT.png)

Four major commands we need are:
1. docker build
2. docker run
3. docker push
4. docker pull

## Containers and Volume

![containers](https://i.vgy.me/oN7jV5.png)

To store the data we need to use volumes and bind mount.

1. **Bind Mount**: is majorly used for connecting folders in local machine to host machine. 
2. **Volumes**: Volumes can be named or anonymous. 
    - **Named Volume**: is used to `persist data` by connecting folder somewhere in host machine to a name. 
    - **Anonymous Volume**: is used to protect data in folder that is being written by `bind mount`.

## Containers and Network

![networks](https://i.vgy.me/He5yaa.png)

**Networks** are used to **connect Containers** and send request to each other.

When it comes to connecting containers, we have two containers:
1. **Option 1**: We can get **IP of container** by inspecting it and use it for connection.
2. **Option 2**: We can **create network** and then use name of network to connect containers.

## Docker and Docker Compose

![docker compose](https://i.vgy.me/wPmfR5.png)

**Docker Compose** is another handy tool that can be used when we are working in multicontainer environment.

Using `docker-compose.yaml` file we can provide containers defination under services. And run composer file with `docker-compose up` and shutdown all containers started with composer using `docker-compose down`.





