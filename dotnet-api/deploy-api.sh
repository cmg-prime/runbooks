#Intended usage:
# $1 = <app-name>
# $2 = <path-to-csproj-file>
#Run script with sudo.

#NB: "$#" expands to the number of positional parameters supplied.
if [ $# -lt 1 ]; then
    echo "$0: Missing <app-name> and <path-to-csproj-file> arguments."
    exit 2
elif [ $# -lt 2 ]; then
    echo "$0: Missing <path-to-csproj-file> argument."
    exit 2
fi

echo "> Deleting stale files..."
#Delete existing files in <app-name> host directory
rm -f /srv/www/$1/*

echo "> Publishing release configuration..."
#Publish app to /srv/www/<app-name>
dotnet publish $2 --configuration Release -o /srv/www/$1

echo "> Restarting $1.service..."
#Restart <app-name> service 
systemctl restart $1.service

echo "\nDeployment complete!"
exit 0