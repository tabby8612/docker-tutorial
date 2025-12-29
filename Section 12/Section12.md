# Section 12 - Kubernetes In Action - Driving Into Core Concept

## Tools Required For Kubernetes

![Kubernetes](https://i.vgy.me/xHzDvP.png)

**Kubectl:** Kubectl is the tool that is required for **sending instructions to the cluster**. You can use it for creating new deployment etc.

**MiniKube:** Minikube is a tool that helps in **making Kubernetes cluster easy**. It uses Kubectl to send intructions into cluster.

## Understanding Objects in Kubernetes

## Imperative Approach

![Kubernetes Objects](https://i.vgy.me/N2Ubwm.png)

**Objects:** Kubernetes **works with objects** and it shows several objects such as Pods, Deployment, Services, Volumes, and many more objects. These objects can be declared **imperatively or declaratively**.

### Pod Object

![Pod Object](https://i.vgy.me/nrjK0i.png)

As mentioned, Pod is the **smallest unit** in Kubernetes that can **hold single or multiple containers** along with their resources (volumes).

Inside Pod, containers and their resources are interconnected using an IP address that can also refer to as **localhost**.

**Ephemeral:** Pod are ephermal that means once they are destroyed **data inside it doesn't persist**. Kubernetes can start, stop, or replace them when needed.

**Controller/Deployment Object:** We can manage Pod object using controller object also known as Deployment Object.

### Deployment Object

![deployment object](https://i.vgy.me/Pu1B4Q.png)

Deployment Object is used to **control single or multiple Pods**.

**Setting State:** Using deployment object, we can set a desire state of Pod and Kubernetes manages on its own.

**Controlling Deployment:** Using this deployment object, we can control Pods, we can paused, delete, or roll them back. 

**Scaling**: Deployment object is also used for scaling, it has auto-scaling feature that helps in managing Pods if they are exceeding resources.

#### Creating Deployment Object

1. First you have to create image from `Dockerfile`
2. Second, you have to create respository in hub.docker.com
3. Third, you need to use **`kubectl`** for creating deployment object with command line 
    - `kubectl create deployment kub-first-app-deploy --image=tabish8612/kub-first-app`
    - **[IMPORTANT]** with `--image` flag you can't pass your local image because kubernetes is **virtual machine** so it **doesn't know about locally build images**, that is why you need to **pass hosted image** on hub.docker.com
4. Use command `kubectl get deployment` to see deployments, you will see something like
    - ![kuberctl get deployment](https://i.vgy.me/tpzLWt.png)
    - Here READY 0/1 means 1 deployment is created but not created successfully
    - To see error run command `kubectl get pods` and you will something like:
        - ![deployment error](https://i.vgy.me/1s9To3.png)
        - ImagePullBackOff is the error because I didn't pushed anything to hosted image `tabish8612/kub-first-app`
        - After pushing and rerunning I got
        - ![successfull first Kuberneties deployment](https://i.vgy.me/OOZL6e.png)

!!! error
    I was getting error: 
    
    failed to create deployment: Post "http://localhost:8080/apis/apps/v1/namespaces/default/deployments?fieldManager=kubectl-create&fieldValidation=Strict": dial tcp 127.0.0.1:8080: connectex: No connection could be made because the target machine actively refused it.

    It was due to Kubernetes not running.

#### Deployment Object (Behind-the-Scene)

![deployment object](https://i.vgy.me/MBHsxh.png)

When deployment creation command `kubectl create deployment --image=...` is executed then it **sends request** to `Master Node` in which `scheduler` analyzes running pods and **find best Worker Node** to create new pod in it.

`Pod` is smallest unit that contains container created with image you have passed. And kubelet manages internal environment of `Pod`.

### Service Object

![service object](https://i.vgy.me/DdcwpI.png)

**Usage:** In order to make `Pod` **intercommunication (communication between container) efficient** and to **make `Pod` communication with outside world possible**, we need to use `Service` Object.

Default Pod IP Address Is Unefficient: Internally, Pod uses private IP address `172.xxx.xxx.xxx` that can be use to communicate with containers internally but that too changes when Pod gets replaced.

**Outside World Communication:** Services creates a **logical group** of Pod by providing **Shared public IP** address that remains static and Pods can **communicate with outside world**. 

#### Creating Service Object and Exposing Deployment

**Getting List of Services:** Use command `kubectl get services` to list available services.

**Creating Service**: It is possible to create services using `kubectl create service ...`

**Exposing Deployment**: Kubectl provide us a command that not only **creates a service** but also **exposes deployment object** to outside world.

Using `kubectl expose deployment my-first-dep --type=LoadBalancer --port=8080` where: 
- **my-first-dep** is deployment name 
- **`--port=8080`** is exposing port as our app exposes to `8080` port
- **`--type=LoadBalancer`** is exposing type
    - `--type=ClusterIP` exposes the Pod only inside the cluster, NOT accessible from browser / outside world. Used for Backend APIs, Databases, and internal microservices.
    - `--type=NodePort` makes accessible from outside the cluster but only good for learning kubertes
    - **`--type=LoadBalancer`** Creates an external load balancer, Gives you a public IP, Routes traffic to Pods. Used in Production and Cloud providers (AWS, GCP, Azure).

#### Scaling

![scaling](https://i.vgy.me/N7H9zP.png)

Scaling is another important feature that means if one Pod crashes/goes down then using `--type=LoadBalance` will forward incoming traffic to other Pods.

Command `kubectl scale deployment/my-first-dep --replicas=3` will scale deployment from one to three pods and if one pod crashes then incoming traffic will redirect to other live pods.

![crashing and rerunning](https://i.vgy.me/jlG1CR.png)

In above example, I access `localhost:8080/error` that crashes the application `process.exit(1)`, and it is observe that when one server goes down, main **site still loads successfully** due to this **`scaling/replica`** feature.

#### Updating Deployment

If you make some changes into your files then changes will not reflect automatically, you need to update your image, push it again to hosted respository at hub.docker.com, and set deployment with new image.

Here are steps:
1. **Rebuild Image With New Label:** After changes in code files, rebuild image but with **new label**. 
2. **Rename Image:** Use `tag` command `docker tag kub-first-app tabish8612/kub-first-app:update_2` to **update hosted image**.
3. **Push Changes:** Push changes with command `docker push tabish8612/kub-first-app:update_2`
4. **Set New Image In Deployment:** Now you need to inform Kuternetes to use updated image so use the below command and ensure you providing label name because Kubernes doesn't fetch new image until new label is provided. 
    - `kubectl set image deployment/my-first-dep kub-first-app=tabish8612/kub-first-app:update_2`
5. **Rollout Changes:** Then run command `kubectl rollout status deployment/my-first-dep` to roll out changes

**Important Commands:**

![history](https://i.vgy.me/hDs91c.png)

**`kubectl rollout history deployment/my-first-dep`** can show you a history of changes that occur in the deployment object. 

**`kubectl rollout undo deployment/my-first-dep --to-revision=1`** will rollback deployment to previous state. This is useful if you want to go back after fetching from wrong image label.

**`kubectl delete service my-first-dep`** will delete the service

**`kubectl delete deployment my-first-dep`** will delete the deployment.

### Imperative Vs. Declarative Approach

![imperative vs. declarative approach](https://i.vgy.me/KnodV2.png)

**Imperative approach** for creating and managing Kubernes is similar to writing `docker run ...` command, means we have to **write each command for each pod** that can be cumbersome in multi-pod environment.

**Declarative Approach** is similar to `docker-compose up ...` commands in which we create `.yaml` file and using `kubectl apply ...` command we can run multiple pods with single command line.

## Declarative Approach

### Creating Deployment Object
Define `deployment.yaml` file in application directory, name of file can be anything.

``` yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: second-app-Deployment
spec:
  selector:
    matchLabels:
      app: second-app
      tier: backend
  replicas: 1
  template:
    metadata:
      labels:
        app: second-app
        tier: backend
    spec:
      containers:
        - name: second-node
          image: tabish8612/kub-first-app:update_2

```

**`apiVersion`** is the version of Kubernes that we want to use

**`kind`** defines the type of object this file is defined for. We can define it for deployment, POD, Service, etc.

**metadata** defines the meta information of the object. In this example we want to name `second-app-deployment` to our deployment.

**`spec`**: Under specification keys we define our `Pods`

**`replicas: 1`**: tells we want only one copy of the Pod object.

**`template`** defines how each pod will look like.

**`metadata > labels > app`** defines the name of pod

**`spec > containers`** defines details of each container in the pod. Containers is array so every element starts with `"-"`

**`spec > containers > image`** defines the image that is being used for creating container.

**`spec > selector`** is the most important key that defines which pod will be controlled by this deployment. That's why under `matchLabel` keys for `app` and `tier` must be exactly same as the labels of `pod` to made it control by deployment object. 

### Creating Service Object

Create `Service.yaml` file in the directory

``` yaml
apiVersion: v1
kind: Service
metadata: 
  name: backend
spec:
  selector:
    app: second-app
  ports:
    - protocol: 'TCP'
      port: 80
      targetPort: 8080
    # - protocol: 'TCP'
    #   port: 443
    #   targetPort: 443
  type: LoadBalancer
```

This time we choose `Service` as type object as this is the file for creating service object. 

**`spec > selector`** is the most important key because again it will be used for right selection of deployment.

In `ports` key we can define different ports. `port` defines on which port we want our deployment to run, and `targetPort` defines which port to target (this port our app run).

`type` key define type of service object, again we choose LoadBalancer here.

### Running deployment.yaml and service.yaml

![running deployment and service](https://i.vgy.me/tnyPfG.png)

Once deployment.yaml and service.yaml is ready, we can run command using:
- `kubectl apply -f deployment.yaml`
- `kubectl apply -f service.yaml`

#### Changes and Deleting


**Updating:** Making changes is easy, all you have to do is change in `deployment.yaml` or `service.yaml` file and re-run `kubectl apply -f ...` command

`kubectl delete -f deployment.yaml -f service.yaml`

**Deleting**: To delete changes, you need to run command `kubectl delete -f=deployment.yaml`, it will not delete `deployment.yaml` file but delete Deployment object created with it.

#### Merging object files

We can easily merge file into one file `master.yaml` but our objects must be seperated by `---`

``` yaml
apiVersion: v1
kind: Service
metadata: 
  name: backend
spec:
  selector:
    app: second-app
  ports:
    - protocol: 'TCP'
      port: 80
      targetPort: 8080
    # - protocol: 'TCP'
    #   port: 443
    #   targetPort: 443
  type: LoadBalancer

---

apiVersion: apps/v1
kind: Deployment
metadata:
  name: second-app-deployment
spec:
  selector:
    matchLabels:
      app: second-app
      tier: backend
  replicas: 1
  template:
    metadata:
      labels:
        app: second-app
        tier: backend
    spec:
      containers:
        - name: second-node
          image: tabish8612/kub-first-app:update_2
```

*It is good practice to keep `Service` object above than `Deployment` object

#### liveness Probe

**Liveness Probe** is used to tell Kubenes **how often** to check the liveness of a container

``` yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: second-app-deployment
  labels:
    group: example
spec:
  selector:
    # matchExpression:
    #   - {key: app, operator: In, values: [second-app, first-app]}
    matchLabels:
      app: second-app
      tier: backend
  replicas: 1
  template:
    metadata:
      labels:
        app: second-app
        tier: backend
    spec:
      containers:
        - name: second-node
          image: tabish8612/kub-first-app:update_2
          imagePullPolicy: Always
          livenessProbe:
            httpGet:
              path: /
              port: 8080
            periodSeconds: 10
            initialDelaySeconds: 5
```

In above example, we are telling Kubernes to check the liveness of a container by sending `GET` request to homepage `"/"` on port `8080` at interval of `10` seconds and wait for initial request for `5` seconds. Additionally, `imagePullPolicy: Always` will pull new image when creating container, previously it can only pull when tag name was different.



