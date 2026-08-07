#Intended usage:
# $1 = <app-name>
# $2 = <listen-port>
# #3 = <route-port>
#Run script with sudo.

#NB: "$#" expands to the number of positional parameters supplied.
if [ $# -lt 1 ]; then
    echo "$0: Missing <app-name> argument."
    exit 2
fi

LISTENPORT=${2:-80}
ROUTEPORT=${3:-5000}

#Not all nginx installations come with these directories by default, so create if needed.
#NB: -d checks whether a given directory exists.
if [ ! -d "/etc/nginx/sites-available/" ]; then
    mkdir /etc/nginx/sites-available/
    mkdir /etc/nginx/sites-enabled/
fi

#Deploy nginx reverse proxy configuration.
#NB: this is heredoc syntax with the cat ('concatenate') command. See linuxize.com/post/bash-heredoc.
cat <<- EOF > /etc/nginx/sites-available/$1.conf
	map \$http_connection \$connection_upgrade {
	    "~*Upgrade" \$http_connection;
	    default keep-alive;
	}

	server {
	    listen        $LISTENPORT;
	    server_name   localhost;
	    location / {
	        proxy_pass         http://127.0.0.1:$ROUTEPORT/;
	        proxy_http_version 1.1;
	        proxy_set_header   Upgrade \$http_upgrade;
	        proxy_set_header   Connection \$connection_upgrade;
	        proxy_set_header   Host \$host;
	        proxy_cache_bypass \$http_upgrade;
	        proxy_set_header   X-Forwarded-For \$proxy_add_x_forwarded_for;
	        proxy_set_header   X-Forwarded-Proto \$scheme;
	    }
	}
EOF

#NB: -L checks whether a given file exists and is a symlink.
if [ ! -L "/etc/nginx/sites-enabled/$1.conf" ]; then
    #NB: 'ln -s <one> <two>' = link-name (with 'symbolic' flag). <one> is the file location, <two> is the link location.
    ln -s /etc/nginx/sites-available/$1.conf /etc/nginx/sites-enabled/$1.conf
fi

systemctl restart nginx.service