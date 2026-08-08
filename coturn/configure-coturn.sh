#Intended usage:
# $1 = <coturn-user>
# $2 = <coturn-key>
#Run script with sudo.

if [ $# -lt 1 ]; then
    echo "$0: Missing <coturn-user> and <coturn-key> arguments."
    exit 2
elif [ $# -lt 2 ]; then
    echo "$0: Missing <coturn-key> argument."
    exit 2
fi

echo "> Applying coturn.conf..."
cat << EOF > /etc/turnserver.conf
	realm=TRICERATOPS

	log-file=/var/log/turnserver.log
	verbose

	lt-cred-mech
	user=$1:$2

	no-tlsv1
	no-tlsv1_1
EOF

echo "> Configuring log management..."
cat << EOF > /etc/logrotate.d/coturn
	/var/log/turnserver.log {
		daily
		rotate 14
		compress
		delaycompress
		notifempty
		missingok
		create 0640 root root
		sharedscripts
		postrotate
			systemctl reload coturn
		endscript
	}
EOF

echo "> Starting coturn service..."
sudo systemctl enable coturn
sudo systemctl start coturn