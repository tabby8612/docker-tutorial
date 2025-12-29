FROM node

WORKDIR /app

COPY package.json /app

RUN npm install

COPY . .

ARG DEFAULT_PORT=80

EXPOSE ${DEFAULT_PORT}

# VOLUME [ "/app/feedback" ]  // Anonymous Volume

CMD [ "npm", "start" ]