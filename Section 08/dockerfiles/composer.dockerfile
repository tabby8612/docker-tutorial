FROM composer:latest

WORKDIR /var/www/html

ENTRYPOINT [ "composer", "--ignore-platform-reqs" ]  
# appending composer and ignore requirements warnings in every composer command.
