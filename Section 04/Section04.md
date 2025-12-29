# Networking: (Cross-)Container Communication

![container communication](https://i.vgy.me/QlTSpi.png)

**Best Practice:** It is a best=practice that a container should do one-thing. For example, one container for models, another container for database. *Hint: Cohesiveness*

**Container Communication:** Since Container needs to communication with outside world, three possible cases can be:
1. Communicating to **web API** like weather API from `weather.com`
2. Communicating to **local API** like `localhost:3000/api/get-names`
3. Communicating to **other container** like another `database container`.

## Container To Web API Communication

![container to web API](https://i.vgy.me/NYoTC9.png)

In the example code below, we are communicating **from container to web API** and there is no issue in it. That shows containers can easily communicate to web API without any issue.

``` javascript
app.get('/people', async (req, res) => {
  try {
    const response = await axios.get('https://swapi.dev/api/people');
    res.status(200).json({ people: response.data });
  } catch (error) {
    res.status(500).json({ message: 'Something went wrong.' });
  }
});
```

## Container to Local Machine Communication

![container to local machine](https://i.vgy.me/nkDPYj.png)

``` javascript
mongoose.connect(
  'mongodb://localhost:27017/swfavorites',
  { useNewUrlParser: true },
  (err) => {
    if (err) {
      console.log(err);
    } else {
      app.listen(3000);
    }
  }
); 
```

**Problem:** The above code can crash our application because **docker doesn't understand or solve** localhost to IP address.

**Solution:** The solution is simple, just replace `localhost` or `local IP address` to ``host.docker.internal``. 

Now below code will work fine:

``` javascript
mongoose.connect(
  'mongodb://host.docker.internal:27017/swfavorites',
  { useNewUrlParser: true },
  (err) => {
    if (err) {
      console.log(err);
    } else {
      app.listen(3000);
    }
  }
); 
```

## Container to Container Communication

![mongdb Container](https://i.vgy.me/UAQT5K.png)

In the above example, we have created a new container based on `'mongo'` that was fetched directly from `hub.docker.com`.

**Container-to-Container Communication:** In docker container-to-container communication is done using **special IP address** provided by docker at the time of creating container. 

You can see this special IP address using CLI command `docker container inspect <CONTAINER_NAME>` and in the $ \text{ NetworkSettings } \to \text{ Networks } \to \text{ IPAddress } $ you can see container's IP address that can be used for container-to-container communication.

### Efficient Container-to-Container Communication

![network containers](https://i.vgy.me/GsR7wQ.png)

Using **Network** is an efficient way for container-to-container communication. When containers belong to same network they can communicate efficiently, **we just need to pass name of container that we want to communication.**

1. **Create Network:** Firstly, you need to create network, because unlike `Volumes` dockers don't create network automatically, so, create network with command `docker network create my-network`

2. **Network Container:** Now create containers within this network by passing `--network <NETWORK_NAME>` flag.
    - `docker run -d --name node-container --rm --network my-network app-node`
    - `docker run -d --name mongo-container --rm --network my-network mongo`

3. **Using Container Name:** Now you can use container name in your code to communicate with other container in same network.

``` javascript
mongoose.connect(
  'mongodb://mongo-container:27017/swfavorites',
  { useNewUrlParser: true },
  (err) => {
    if (err) {
      console.log(err);
    } else {
      app.listen(3000);
    }
  }
);
```

!!! note IMPORTANT
    Docker DOESN'T replace container name inside code file with container IP address, instead it is aware of HTTP request and when it see request for container in network it replaces it with its IP address.


## Network Summary

### Networks / Requests

In many application, you'll need more than one container - for **two main reasons**:
1. It's considered a **good practice** to focus each container on **one main task** (e.g. run a web server, run a database, ...)
2. It's **very hard** to configure a Container that **does more than one "main thing"** (e.g. run a web server AND a database)

Multi-Container apps are quite common, especially if you're working on "real applications". 

Often, some of these Containers need to **communicate** though:
- either with **each other**
- or with the **host machine**
- or with the **world wide web**

### Communicating with the World Wide Web (WWW)

Communicating with the WWW (i.e. sending Http request or other kinds of requests to other servers) is thankfully very easy.

Consider this JavaScript example - though it'll always work, no matter which technology you're using:

``` javascript
fetch('https://some-api.com/my-data').then(...)
```

This very basic code snippet tries to send a `GET` request to `some-api.com/my-data`.

This will **work out of the box**, no extra configuration is required! The application, running in a Container, will have no problems sending this request.
    
### Communicating with the Host Machine

Communicating with the Host Machine (e.g. because you have a database running on the Host Machine) is also quite simple, though it **doesn't work without any changes**.

**One important note:** If you deploy a Container onto a server (i.e. another machine), it's very unlikely that you'll need to communicate with that machine. Communicating to the Host Machine typically is a requirement during development - for example because you're running some development database on your machine.

Again, consider this JS example:
``` javascript
fetch('localhost:3000/demo').then(...)
```

This code snippet tries to send a `GET` request to some web server running on the local host machine (i.e. **outside** of the Container but **not** the WWW).

On your local machine, this would work - inside of a Container, it **will fail**. Because `localhost` inside of the Container refers to the Container environment, **not to your local host machine which is running the Container / Docker!**

But Docker has got you covered!

You just need to change this snippet like this:

``` javascript
fetch('host.docker.internal:3000/demo').then(...)
```

`host.docker.internal` is a special address / identifier which is translated to the IP address of the machine hosting the Container by Docker.

**Important:** *"Translated" does **not** mean that Docker goes ahead and changes the source code. Instead, it simply detects the outgoing request and is able to resolve the IP address for that request.*

## Communicating with Other Containers

Communicating with other Containers is also quite straightforward. You have two main options:

1. **Manually find out the IP** of the other Container (it may change though)
2. Use **Docker Networks** and put the communicating Containers into the same Network

Option 1 is not great since you need to search for the IP on your own and it might change over time.

Option 2 is perfect though. With Docker, you can create Networks via `docker network create SOME_NAME` and you can then attach multiple Containers to one and the same Network.

Like this:

``` powershell
docker run --network my-network --name cont1 my-image
docker run --network my-network --name cont2 my-other-image
```

Both `cont1` and `cont2` will be in the same Network.

Now, you can simply **use the Container names** to let them communicate with each other - again,

Docker will resolve the IP for you (see above).

``` javascript
fetch('cont1/my-data').then(...)
```

