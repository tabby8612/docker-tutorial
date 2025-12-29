# Section 09 - Deploying Docker Containers

![Deploying Docker](https://i.vgy.me/R2ss6B.png)

In this section, we will learn how to deploy our docker containers. Here are things to watch out for:

![Watch out](https://i.vgy.me/UbyUqc.png)

## Steps to Deploy In AWS EC2

![deployment to EC2](https://i.vgy.me/rgNAUY.png)

## Bind Mounts In Production

![Bind Mounts](https://i.vgy.me/JPc8zU.png)

In Production, you have to avoid using Bind Mount and instead use `COPY` command.

## Deploy Pre-Build Image On Docker

![pre-build image](https://i.vgy.me/q0sH7g.png)

It is efficient to build image on local machine and then push it to hub.docker.com and then pull it in virtual EC2 machine.

## Steps I Follow To Host Simple Docketized App To AWS

1. Created AWS Account and Used EC2 to create instance
2. Logged into provided EC2 instance using `PUTTY` to install docker in it using provided commands
3. Created public respository into hub.docker.com and push local Dockerized App into it.
4. Then logged in to create and run container from my hosted pre-build image that was pushed.
4. Change `Security Group` to allow all incoming traffic to my instance.
5. Access http://<ipv4-address>:80 to access the app.

## Updating and Managing:
1. If you decide to update code in your local machine then you need to rebuild image that will be efficient(only changed layer will rebuild).
2. Push it to your responsitory in hub.docker.com
3. Stop and remove container running in EC2 hosting
4. Pull your image again that will be efficient (Only changed layers will be pulled)
5. Create and run container with it.

## Self-Hosted Vs. Managed-Service Cloud Servers

![self hosted vs. managed cloud server](https://i.vgy.me/t9G3sk.png)

**AWS EC2**: EC2 is a self-hosted remote machine in which you are responsible for creating, building, updating, and managing traffic. This is great for admin/cloud export.

**AWS ECS**: ECS(Elastic Container Service) is managed-hosted remote machine in which creating, updation, and managing is automatic. However, in it you have to follow their rules and guidelines.

> I didn't practice ECS deployment as it was occuring cost.