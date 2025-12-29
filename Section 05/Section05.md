# Section 05 - Building Multi-Container Application With Docker

## DEMO App

![demo app](https://i.vgy.me/FKePKd.png)

### Step 1: Dockerizing Database (MongoDB) Container

With single line command we can dockerize database container.

`docker run -d --rm --name mongodb-container -p 27017:27017 mongo`

* We need to expose port to **`27017`** because that is what is required to connect to **`Mongodb server`**

### Step 2: Dockerizing Backend (NodeJS) Container

First we need to create `Dockerfile` something like:

``` docker
FROM node

WORKDIR /app

COPY package.json .

RUN npm install

COPY . .

EXPOSE 80

CMD [ "node", "app.js" ]
```

And we created image with it using command `docker build -t goals-node .`

Finally, we created running container with the image: `docker run --name goals-backend --rm -d -p 80:80 goals-node`

### Step 3: Dockerizing Front (React)

First we need to create `Dockerfile` something like:

``` docker
FROM node

WORKDIR /app

COPY package.json .

RUN npm install

COPY . .

EXPOSE 3000

CMD [ "npm", "start" ]
```

then we create image using `docker build -t react .`  

Finally created container using 
` docker run --name goals-frontend --rm -p 3000:3000 -it react`

React app needs interactive flag `--it` as it communicates with terminal.

## Networkizing Containers

First we created network with `docker network create goals-net`

Then create container for database `docker run --name mongodb --rm -d --network goals-net mongo`

Now since we are create container-to-container communication so we don't need to publish port.

But we need to write down name of container on container url. 

``` javascript
mongoose.connect(
  'mongodb://mongodb:27017/course-goals',
  {
    useNewUrlParser: true,
    useUnifiedTopology: true,
  },
  (err) => {
    if (err) {
      console.error('FAILED TO CONNECT TO MONGODB');
      console.error(err);
    } else {
      console.log('CONNECTED TO MONGODB');
      app.listen(80);
    }
  }
);
```

**Backend Network Container:** Now we have made backend container in our `goals-net` as well with command `docker run -d --rm --name goals-backend --network goals-net goals-node`

**Frontend Network Container:** We don't need to change `localhost` to the name of backend network container because **frontend code runs on browser**, and browser understands `localhost` and not name of network container.

This means we need to expose port `80` in backend so that frontend can communicate to endpoints like `goals`. 

So, make backend container with command `docker run -p 80:80 -d --rm --name goals-backend --network goals-net goals-node`

``` javascript
try {
        const response = await fetch('http://localhost/goals');

        const resData = await response.json();

        if (!response.ok) {
          throw new Error(resData.message || 'Fetching the goals failed.');
        }

        setLoadedGoals(resData.goals);
      } catch (err) {
        setError(
          err.message ||
            'Fetching goals failed - the server responsed with an error.'
        );
      }
```

### Protecting Data

Now we want to protect data when container is volume and for that we need to use named volumes. 

Use this command: `docker run --name mongodb -v data:/data/db --rm -d --network goals-net mongo`

### Authorization

To restrict access to database to allow only authorize user to access it, we need to pass environment variables which are `-e MONGO_INITDB_ROOT_USERNAME=max` and `-e MONGO_INITDB_ROOT_PASSWORD=secret`

### Backend Live Updates

With the code `docker run --name goals-backend -v /Users/...:/app -v logs:/app/logs -v /app/nodes_modules --rm -p 80:80 --network goals-net goals-node`

In the above command:
- `-v /Users/...:/app` is the bind mount for live updates
- `-v logs:/app/logs` is the named volume to store in volume
- `-v /app/nodes_modules` is the anynonmous volume to stop copying nodes_modules

*We need to install dependency `nodemon` for live updates to code

### .dockerignore
Using `.dockerignore` file we can stop copying `node_modules` folder, `Dockerfile`, and `.git`. 

### Fronend Live Updates

We can make our frontend to look for live updates using the code 
`docker run -v /User/<FULL_PATH>/src:/app/src --name goals-frontend --rm -p 3000:3000 -it goals-react`


