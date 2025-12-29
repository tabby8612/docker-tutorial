# Section 13 - Managing Data & Volume With Kubernetes

![volumes](https://i.vgy.me/vzTF0q.png)

**State** is the data created and used by your application which must not be lost.

This data includes data created by user and data written by container.

## Kubernetes Volumes

![kubernetes volumes](https://i.vgy.me/HdvM41.png)

Kubernetes volumes are much powerful than Docker Volumes.

1. **Drivers**: Kubernetes volumes support different drivers such as local, database, cloud etc. While docker volumes is only local. 

2. **Volume Persistance**: Since Volumes are part of Pod so Kubernetes creates them on Pod creation and remove them on Pod deletion. While in docker Volume, we need to remove volume manaually.

3. **Data Persistance**: In Kubernetes and docker volumes, data survives containers creation and removal.

## Getting Starting With Kubernetes Volume

### Types of Kubernetes Volumes

#### emptyDir
As name suggest `emptyDir` will create an empty folder for each Pod and it is fine strategy if you have only **one pod**.

``` yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: story-deployment
spec:
  replicas: 1
  selector:
    matchLabels:
      app: story
  template:
    metadata:
      labels:
        app: story
    spec:
      containers:
        - name: story
          image: tabish8612/kub-data-demo 
          volumeMounts: 
            - mountPath: /app/story
              name: story-volume
      volumes:
        - name: story-volume
          emptyDir: {}
```

To use Kubernetes volumes, we need to pass name of volume inside the `volumes` key.

`emptyDir: {}` tells each container should start with empty folder

In `volumeMounts` key we need to pass folder in which data will be story locally, and its name should be same as the name of Kubernetes volume.

#### hostPath
`hostPath` driver allow us to **mounts a directory or file from the Kubernetes node (host machine) directly into a Pod**. So the Pod can **read/write files** that exist on the worker node itself.

In below example, we have two replicas

``` yaml

apiVersion: apps/v1
kind: Deployment
metadata:
  name: story-deployment
spec:
  replicas: 2
  selector:
    matchLabels:
      app: story
  template:
    metadata:
      labels:
        app: story
    spec:
      containers:
        - name: story
          image: tabish8612/kub-data-demo 
          volumeMounts: 
            - mountPath: /app/story
              name: story-volume
      volumes:
        - name: story-volume
          hostPath:
            path: /data
            type: DirectoryOrCreate
```

#### CSI driver
CSI (Container Storage Interface) is a **standard plugin system** that lets Kubernetes use **any storage system** in a uniform way.

> CSI driver = translator between Kubernetes and real storage (cloud / network / SAN / NAS).

> CSI driver is the official, production-grade way Kubernetes talks to storage.
> `emptyDir` is temporary, `hostPath` is unsafe, **CSI is the real solution**.

---

### Persistent Volume

![Persistent Volume](https://i.vgy.me/CK06Fm.png)

As well know volumes are something that exist inside Pod, but **Persistent Volume** is a piece of storage in the cluster that **exists independently of Pods**.

> Pods are temporary, Storage often must be permanent, and PV solves this mismatch.

In short, `PersistentVolume` is the actual **durable storage** resource in Kubernetes.

#### Creating Persistent Volume Object

``` yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: host-pv
spec:
  capacity:
    storage: 1Gi
  volumeMode: Filesystem
  accessModes:
    - ReadWriteOnce
  hostPath:
    path: /data
    type: DirectoryOrCreate
```

We can create volume object under which we can define `capacity > storage`, `volumeMode`, and `accessMode`. Also we need to define `hostPath` under which we can define local host folder `path` and `type`. 

#### Creating Persistent Volume Claim

Once Persistent Volume has been created, you need to **create link/connection** between containers and Persistent Volume so that they can use it. And for that we need to create another Kubernetes resource/object called **PersistentVolumeClaim**.

``` yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: host-pvc
spec:
  volumeName: host-pv
  accessModes: 
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
```

Once PersistentVolumeClaim object is created, now we need to tell deployment resource/object to use this persistent volume.

``` yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: story-deployment
spec:
  replicas: 2
  selector:
    matchLabels:
      app: story
  template:
    metadata:
      labels:
        app: story
    spec:
      containers:
        - name: story
          image: tabish8612/kub-data-demo 
          volumeMounts: 
            - mountPath: /app/story
              name: story-volume
      volumes:
        - name: story-volume
          persistentVolumeClaim:
            claimName: host-pvc
```

### Volume Vs. Persistent Volume

![volume vs. persistent volume](https://i.vgy.me/nRQxYM.png)

