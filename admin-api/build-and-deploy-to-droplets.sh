#!/bin/sh

user=root
jarFile=admin-api-1.0.0-SNAPSHOT.jar
servers=('45.55.49.180')

echo "Build Boot Jar"
mvn clean install
echo "Done"

echo "Starting deploy"
for server in "${servers[@]}"
do
  echo "Stopping remote droplet at $server"
    ssh -oStrictHostKeyChecking=accept-new "$user@$server" 'systemctl stop admin-api'
  echo "Done"

  echo "Uploading jar to remote droplet at $server"
    scp "target/$jarFile" "$user@$server:/opt/admin-api.jar"
  echo "Done"

  echo "Starting service on remote droplet at $server"
    ssh "$user@$server" 'systemctl start admin-api'
  echo "Done"
done
echo "Deploy complete"