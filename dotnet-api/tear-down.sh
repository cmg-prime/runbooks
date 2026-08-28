#Intended usage:
# $1 = <app-name>
#Run script with sudo.

#NB: "$#" expands to the number of positional parameters supplied.
if [ $# -lt 1 ]; then
    echo "$0: Missing <app-name> argument."
    exit 2
fi

echo "> Removing app-specific nginx configuration..."
#Remove symlink
rm -f /etc/nginx/sites-available/$1.conf
#Remove conf
rm -f /etc/nginx/sites-enabled/$1.conf

echo "> Removing deployed files..."
#Delete existing files in <app-name> host directory
rm -rf /srv/www/$1

echo "> Restarting nginx service..."
systemctl restart nginx.service