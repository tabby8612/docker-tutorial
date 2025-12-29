# Section 11 - Getting Started With Kubernetes

![Kubernetes](https://i.vgy.me/D24dyw.png)

Kubernetes helps in deploying docker containers because manualy deploying containers manually can lead to various issues.

Amazon ECS and other cloud providers can help us by providing managed hosting for containers, but using them we tied to their specific network.

## What is Kubernetes

![kuberetes](https://i.vgy.me/PexIWp.png)

At its core, Kubernetes is an open-source system that **automates deployment**, helps in **scaling and load balancing**, and make **managing containers easier**.

**Kubernetes Config File:** In Kubernetes you can write **configuration file** just like docker compose file, and use this configuration file to **host your docker** in **any cloud service** or **on your host machine**.

![What Kubernetes is Not](https://i.vgy.me/QwtApj.png)

Kubernetes is 
- NOT a cloud service provider, 
- NOT a service by cloud provider
- NOT restricted to any specific cloud service
- NOT just a software
- NOT an alternative to Docker (it works with Docker)
- NOT a paid service

## Kubernetes Architecture

![Kubernetes Architecture](https://i.vgy.me/6204Th.png)

Before working Kubernetes, it is important to understand its core architecture. 

1. **Pod (Containers)**: Pod is the **smallest unit** in Kubernetes that **holds the container**. Pod can also hold multiple containers.
2. **Poxy/Config:** is the **settings** that setup your Pod
3. **Worker Node**: Pod and its configuration file works in an environment that is called Worker Node. This Worker Node **run your containers** as these are your machines or virtual instances. You can **create multiple worker nodes** to scale your application.
4. **Master Node**: is like control panel from which you can control all your Worker Nodes. 
5. **Cluster:** is the environment in which all your `Worker Nodes` and its `Master Node` exist and they are shipped via **`Cluster Provider API`**

## Kubertnes' Work And Your Work

![Kubertnes Work](https://i.vgy.me/VBDIzM.png)

It is important to understand your work and what Kubernetes can do for you.

**Your Work:**
1. **Create Cluster**: You need to create cluster that includes setting up Worker Nodes and Master Node.
2. **API Server**: You also need to setup API Servers or Services to utilize Kubernetes services.
3. **Cloud Provider:** You also need to get cloud Provider and setup services like Filesystems and Load Balancer in cloud provider.

**Kubernetes' Work:**
1. **Create Pod**: Kubernetes will create and manage POD
2. **Monitor Pod**: Kubernetes will monitor pods and re-create them by scaling them.
3. **Apply Configurations**: Kubernetes will apply your configuration/goals file into cloud provider.

## A Closer Look On Worker Nodes

![Worker Nodes](https://i.vgy.me/rEFJAk.png)

**Virtual Machine/Instance:** Think Work Nodes as a virtual machine or instance that can hold multiple `pods` in them.

**Pod** is a smallest unit in Kubernetes that can hold **multiple containers** and **volumes**. These pods are *created and managed by Kubernetes*.

**Kubelet**: is a piece of software that helps to making **communication link** between worker and master nodes.

**Kube-proxy**: is another pieve of software that look after **incoming and outgoing traffic** to ensure security inside worker node.

## A Closer Look On Master Node

![Master Node](https://i.vgy.me/ocpKPy.png)

Master Node contains following components:

**API Server:** is the component that is used for **communicating** with the worker nodes.

**Scheduler:** is the component that **watches** pod performance, replaces dead pods with new ones and run them.

**Kube-Controller-Manager:** is also a component that watches Worker Nodes and ensure **correct number of nodes are working** at the given time.

**Cloud-Controller-Manager:** is also a component that has same functionality as Kube-Controller-Manager but **for Cloud Provider**.

**Cloud Provider API:** Master Node communicate with Cloud Hosting Provider through this **Cloud Provider API**.

## Important Terms

![important terms](https://i.vgy.me/Bjwi8G.png)

**Cluster:** Cluster is a set containing running Worker Nodes and Master Nodes.

**Nodes:** These are physical or virtual machines that host pods and communicate with them.

**Master Node:** is a node responsible for managing Worker Nodes.

**Worker Node:** these type of nodes hold pod and resources required by them to communicate.

**Pod:** these are actual running app containers and resources like volumes.

**Containers:** These are basic docker container

**Service:** is a logical set of pods and containers with unique and independent IP addresses.

# Kubertnes Summary

## What is Kubernetes?

According to their own website, Kubernetes is an

> **open-source system for automating deployment, scaling, and management of  containerized applications.**

This means that Kubernetes is a collection of tools / services and concepts that help you **deploy containerized applications** - typically across multiple hosts (i.e. multiple remote machines).

Kubernetes **simplifies** the deployment and configuration of complex containerized applications and it helps with topics like scaling and load balancing.

Services like `AWS ECS` also help with that but of course you **have to follow the AWS-specific rules**, syntax and logic / concepts for that. To a certain extent, you are "locked in" - if you want to switch to a different provider / host, you have to "translate" all your deployment configs etc.

With Kubernetes, you can set up a configuration (following the Kubernetes rules and concepts) which will **work on any host** that supports Kubernetes - no matter if it's a cloud provider or your own, Kubernetes-configured data center.

## How Does Kubernetes Work?

We'll dive into the specific and concret examples later (in the next section), but generally, you can **run a couple of commands against a Kubernetes Cluster** (a network of machines which are configured to support Kubernetes) to then deploy and start Containers.

Typically, you will write down Kubernetes configuration files which describe your target state 
- with a couple of Kubernetes commands, you can then bring that state to life on your cluster.

Here's an example configuration file (you don't need to understand it yet - we'll dive into that later):

``` yaml
apiVersion: apps/v1
kind: Deployment
metadata:
 name: users-deployment
spec:
 replicas: 2
 selector:
    matchLabels:
        app: users
 template:
    metadata:
        labels:
            app: nginx
 spec:
    containers:
        - name: users
        image: my-repo/users-application
```

## Why Kubernetes?

If your projects and hence your deployments become **more complex** (multiple Containers, scaling, load balancing), you probably don't want to run and monitor all your containers on your remote machines manually.

You might not want to do this for various reasons - also see the "Deployment" section, earlier in the course.

**Kubernetes makes setting up and configuring complex deployments easy**. It will also automatically monitor your containers and restart them if they go down. It makes scaling and load balancing easy (as it's built-in).

Managing data in **volumes** across multiple machines is also easy to set up. And much more.

For all these reasons, you might want to use Kubernetes.

As mentioned above already, you **could also use any other managed Container service** (e.g. AWS ECS) but you would then be kind of **"locked in"**. With Kubernetes, you indeed use a opensource "tool" and you can use your Kubernetes configuration on any machine and any provider which supports Kubernetes.

## What Kubernetes is NOT

It's important to understand that Kubernetes is **NOT** one of the following things:
- a cloud provider
- a cloud provider service (though cloud provider might offer Kubernetes-specific services)
- a tool or service that manages infrastructure - Kubernetes will NOT create and launch any machines or do anything like that (managed Kubernetes services by cloud providers might do that)
- a single tool or software - Kubernetes is a collection of concepts and tools (see below)

## Core Concepts

For visuals, check out the **slides which you also find attached to the course** sections (always on the last lecture of each module).

Kubernetes is a collection of concepts and tools.

Specifically, a **Kubernetes Cluster** is required to run your Containers on. A Kubernetes Cluster is simply **a network of machines**.

These machines are called "**Nodes**" in the Kubernetes world - and there are two kinds of Nodes:

- **The Master Node:** Hosts the "**Control Plane**" - i.e. it's the control center which manages your deployed resources

- **Worker Nodes:** Machines where the actual Containers are running on

The Master Node hosts a couple of "tools" / processes:

- An **API Server**: Responsible for communicating with the Worker Nodes (e.g. to launch a new Container)

- A **Scheduler**: Responsible for managing the Containers, e.g. determine on which Node to launch a new Container

- A couple of other things, also see the official docs

On Worker Nodes, we got the following running "tools" / processes:

- **kubelet service:** The counterpart for the Master Node API Server, communicates with the Control Plane.
- **Container runtime (e.g. Docker)**: Used for actually running and controlling the Containers.
- **kube-proxy service:** Responsible for Container network (and Cluster) communication and access

If you create your own Kubernetes Cluster from scratch, you need to **create all these machines and then install the Kubernetes software** on those machines - of course you also need to manage permissions etc.

Unless you have tons of Linux and server administration experience, you might not want to do that - thankfully, there are tools and managed services which simplify the creation of a Kubernetes Cluster (learn more in the "Kubernetes Deployment" section).

Once the Cluster is up and running, Kubernetes will create, run, stop and manage Containers for you.

It does that in so-called "**Pods**" - which are the smalles unit in the Kubernetes world.

A **Pod** simply contains **one or more Container** (typically one though) and any configuration as well as volumes required by the Container(s).

With Kubernetes, you don't manage Containers but rather Pods which then manage the
Containers - more on that in the next course section.

## Further Resources
Official website & docs: https://kubernetes.io/docs/home/