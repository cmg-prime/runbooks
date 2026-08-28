Following the guide at: https://learn.microsoft.com/en-us/aspnet/core/host-and-deploy/linux-nginx?view=aspnetcore-10.0&tabs=linux-ubuntu

# Install nginx
1. Install nginx. This entails a series of commands: see https://nginx.org/en/linux_packages.html#Ubuntu.
    - Install prerequisite packages.
        - sudo apt install curl gnupg2 ca-certificates lsb-release ubuntu-keyring
    - Import an official nginx signing key so the Advanced Package Tool can verify nginx package authenticity.
        - curl https://nginx.org/keys/nginx_signing.key | gpg --dearmor | sudo tee /usr/share/keyrings/nginx-archive-keyring.gpg >/dev/null
    - Verify that the downloaded file contains the proper key.
        - gpg --dry-run --quiet --no-keyring --import --import-options import-show /usr/share/keyrings/nginx-archive-keyring.gpg
        - NB: the output should contain the full fingerprint: 573BFD6B3D8FBC641079A6ABABF5BD827BD9BF62. (May also contain other keys.)
    - Set up the APT repository for stable nginx packages.
        - echo "deb [signed-by=/usr/share/keyrings/nginx-archive-keyring.gpg] https://nginx.org/packages/ubuntu `lsb_release -cs` nginx" | sudo tee /etc/apt/sources.list.d/nginx.list
    - Set up repository pinning to prefer nginx' own packages over distro-provided nginx packages.
        - echo -e "Package: *\nPin: origin nginx.org\nPin: release o=nginx\nPin-Priority: 900\n" | sudo tee /etc/apt/preferences.d/99nginx
    - Get package updates.
        - sudo apt update
    - Install nginx.
        - sudo apt install nginx
2. Run nginx as a service. 
    - NB: the installer creates a systemd init srcript that runs nginx as a daemon on startup, so it won't be running yet on install. 
    - sudo service nginx start
    - NB: Verify by navigating to the default nginx landing page at: http://localhost, or by checking the nginx status on the command line.
        - systemctl status nginx
    - NB: anecdotally, 'systemctl' is the modern standard for service management. 'service' is an older, less feature-rich alternative: 'service status nginx' would also work here.

# Configure nginx (deploy-nginx-conf.sh)
1. Ensure your nginx configuration is ready to host sites.
    - NB: as explained in http://stackoverflow.com/questions/17413526/nginx-missing-sites-available-directory, the nginx package itself does not automatically have /etc/nginx/sites-available and /etc/nginx/sites-enabled directories. From within /etc/nginx/, create them yourself:
    - sudo mkdir sites-available sites-enabled
2. Edit the http block inside /etc/nginx/nginx.conf, adding the line:
    - include /etc/nginx/sites-enabled/*;
    - NB: all the files will actually be in /sites-available. The idea is that you create a symlink (a special type of file comparable to a Windows shortcut) in order to enable or disable a given virtual host easily without actually destroying config files. It's not the only way to manage site configuration - see the SO link above - but it's not yet clear to me why I'd choose an alternative.
3. Populate your app's config file.
4. Add a symlink for your app.
    - sudo ln -s /etc/nginx/sites-available/<app-name>.conf /etc/nginx/sites-enabled/<app-name>.conf
    - NB: 'ln' signifies 'link-name', '-s' is the 'symbolic' flag. The first argument is the file, the second is the link.
    - NB: fun fact, the link appears as a file with an icon next to it: a white arrow on a purple circle (on Ubuntu 24.04).
And then: https://learn.microsoft.com/en-us/aspnet/core/signalr/scale?view=aspnetcore-10.0#linux-with-nginx

# Deploy the .NET API (deploy-api.sh)
1. Publish as a framework-dependent app (meaning you get a smaller, cross-platform executable - but it relies on dotnet runtime the host system has installed).
    - sudo dotnet publish <path-to-csproj-file> --configuration Release -o /srv/www/<app-name>
    - NB: '--configuration' has the alias '-c'.
    - Optionally, also test the app.
        - dotnet <path-to-publishable-dll>
            - NB: the appsettings file is picked up relative to the process root - the location at which you run the dotnet command. So run it from right next to the .dll.
            - NB: if there's environment-specific configuration to test, remember to set an ASPNETCORE_ENVIRONMENT variable before running the command (ASPNETCORE_ENVIRONMENT=<case-sensitive-environment>).
        - http://localhost:<port> to see it in action.
2. Create a service definition file to manage the .NET API's process.
    - sudo cp api-name.service /etc/systemd/system/<app-name>.service
3. Replace placeholders in the servie definition template file used in the copy command above.
    - sudo sed -i 's/APPNAME/<app-name>/g' /etc/systemd/system/<app-name>.service
    - NB: per https://askubuntu.com/questions/20414/find-and-replace-text-within-a-file-using-commands, sed = Stream EDitor, -i = in place, s = substitute, g = global (i.e. replace all instances, not just the first instance).
4. If the user assigned to the service (www-<app-name>) doesn't exist yet, create it.
    - Create the user.
        - sudo useradd -r www-<app-name>
        - NB: -r is an alias for --system, which marks this user as a system user (created to run a specific service, as opposed to being an individual's user account.)
    - Configure the user to own the app's deployed files.
        - sudo chown -R www-<app-name> /srv/www/<app-name>
        - NB: chown = 'change ownership,' -R = recursive (i.e. for this directory and the file hierarchy beneath it).
5. Start the service.
    - sudo systemctl enable <app-name>.service
        - NB: this creates a symlink triggered when the OS boots, which starts the service.
    - sudo systemctl start <app-name>.service
        - NB: this simply starts the service immediately.
6. Verify the operation of the service.
    - sudo systemctl status <app-name>.service
    - NB: since systemd manages the service, all events are logged to a centralized sink: they can be viewed there. Even with command-line filtering!
        - sudo journalctl -fu pastebeside.service
        - sudo journalctl -fu pastebeside.service --since "2026-7-29" --until "2026-9-01"
            - NB: -u = systemd unit, i.e. 'service.' -f = follow new logs; I don't actually know what that means, but I can see that omitting it yields more verbose log output.

# Verify everything connects on your network
1. Allow peer machine to connect via CorsOrigin settings (add the client's IPv4 address).
    - To find a Windows machine's IPv4:
        - ipconfig
    - To find a Linux machine's IPv4:
        - 'hostname -I' 
            - NB: 'hostname' gives you the alias for your machine (e.g. ARCHAEOPTERYX). 'hostname -I' gives you all IPv6 and IPv4 addresses for your machine.
        - 'ip addr'
            - NB: 'ip addr' is the newer, more powerful alternative to 'ifconfig'. 'ifconfig' would also work.
        - NB: 'arp -a' lets you manage the kernel's ARP cache (Address Resolution Protocol) - it only shows you [a potentially incomplete cache of] other machines on the network. It would NOT yield the desired result.
            - The "_gateway" entry in the output is the router.
2. If necessary, restart the relevant service(s).
    - sudo systemctl restart <app-name>.service
    - sudo systemctl restart nginx.service
        - NB: recall that 'systemctl' is the newer alternative to 'service'; 'sudo service nginx restart' would also work.
3. If necessary, ensure the firewall is open on whatever port on which nginx is listening (see api-name.conf - by default, port 80).
    - See https://ubuntu.com/server/docs/how-to/security/firewalls/
4. Send a request from the client to the host (e.g. http://<host-ipv4>/swagger/index.html).

# Clean up the deployment as needed (tear-down.sh)
1. To remove the deployed API:
	- Remove app-specific <app-name>.conf file and its symlink (/etc/nginx/sites-available/<app-name>.conf and /etc/nginx/sites-enabled/<app-name>.conf, respectively).
	- Remove the deployed service files (/srv/www/<app-name> directory).