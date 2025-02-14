# Small tutorial how to create local my sql using docker
# Was written using Linux (Ubuntu)
# For Windows should be same but without "sudo" at the start for each command

# Dowload mysql image
sudo docker pull mysql:latest

# Create db container, name it dbcon
# Set MYSQL_ROOT_PASSWORD to "root"
# Set MYSQL_DATABASE to "smart_fr_db"
# Use 3306 port
sudo docker create --name dbcon -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=smart_fr_db -p 3306:3306 mysql:latest

# Start it
sudo docker start dbcon


### How to Stop / Remove it?

## Stop
# sudo docker stop dbcon

## Remove
# sudo docker rm dbcon

## Remove image
# sudo docker rmi mysql

### To Directly connect to the dababase:
# sudo docker exec -it dbcon mysql -u root -p
# * it will required password from creation step ("root" in this example case)

### Setup tables schema from `db_support/tables.sql`:
# sudo docker cp db_support/tables.sql dbcon:/tables.sql
# sudo docker exec -it dbcon mysql -uroot -proot smart_fr_db
# (inside dbcon shell) > source /tables.sql;
