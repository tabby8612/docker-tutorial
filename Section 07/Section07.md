# Working With Docker Utility Container

![utility container](https://i.vgy.me/K9miWh.png)

Utiliy Container is not an official name, instead it is a concept in which we **execute command** inside the container. Basically, these containers don't have your app code, you create project by executing commands.

For example:
**`docker exec -it <CONTAINER_NAME> npm init`** will replace default initial command with `npm init` so that we can generate **package.json** file.

**Use Case:** One use case of using utility container is suppose node is not install in your host machine, with containers you can use the node environment and with utility container you can execute command to inialize node project.

After running the command:
`docker run -it -v "F:\Programming Languages\Docker\Section 07:/app" node:lightweight npm init`

We got questions by npm init and got `package.json` file as this is using bind mount

!!! error
    I've made mistake in correctly putting bind mount folder. In Windows whole `<LOCAL_FOLDER>:<VIRTUAL_FOLDER>` will be in quotes.

## CMD VS. ENTRYPOINT

**Example Command:**
`docker run -it -v "F:\Programming Languages\Docker\Section 07:/app" node:lightweight npm init`

**CMD:** In the above example command, `CMD ["execuable"]` will replace `npm init` and run whatever provided to it in `Dockerfile`.

**ENTRYPOINT**: EntryPoint doesn't replaces the complete command instead it appends or concate the command. 

With Dockerfile:

``` 
FROM node:14-alpine

WORKDIR /app

ENTRYPOINT [ "npm" ]
```

Now Running Only:
`docker run -it -v "F:\Programming Languages\Docker\Section 07:/app" node:apline install express`

will install express.

### Creating Composer File

Ofcourse, we can create `docker-compose.yaml` file as well. 

``` yaml
version: '3.8'

services:
  npm:
    build: ./
    stdin_open: true
    tty: true
    volumes:
      - ./:/app    
```

- **build**: With build we can tell where `Dockerfile` is.
- **stdin_open**: Standard Interactive Input need to use terminal
- **tty**: Terminal is used with `-i` flag
- **volumes**: We use bind mount for it.

**Note:** We don't pass EntryPoint in yaml file, but to run docker-composer file with entry points, we use `run` command: `docker-compose run --rm npm init`

**Note:** docker-composer removes container created with `docker-composer up` command but not with container created with `docker-compose run` command, so if we want to remove it we need to pass --rm flag.




