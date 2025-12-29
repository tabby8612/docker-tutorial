FROM node

# WORKDIR instructs docker where to work or run code
WORKDIR /app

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




