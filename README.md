# FileMaker Server System Scripts
by Eric Andersen

## letsEncCFDNSCert.sh

A script to use DNS authentication via Cloudflare to update the certificates on a FileMaker
server running on MacOS or on Ubuntu Linux

**Notes**
- this must be run with root permissions. 
- LetsEncrypt certbot must be installed
- cloudflare dns plugin for certbot must be installed
- cloudflare.ini containing the API token must exist. Change the CF_CREDENTIALS variable to point to the proper file. 
- verify that the permissions on the credentials file are either 400 or 600
- The root user must be enabled with a password assigned so the script can be executed as root. 

Once you have these prerequisites ment, install the letsEncCFDNSCert script: 
1) Copy it to your FileMaker Server Scripts folder. On Mac OS, this should be in /Library/FileMaker Server/Data/Scripts. On Ubuntu Linux, it is in /opt/FileMaker Server/Data/Scripts
2) Make sure fmsadmin owns the script (`sudo chgrp fmsadmin letsEncCFDNSCert.sh`)
3) and they can execute it (`sudo chmod g+x letsEncCFDNSCert.sh`)
4) In your FileMaker Server admin console, go to Configuration and click Schedules, then Create Schedule. 
5) Check the box marked "Use a non-default account" and add root and the root password. 
6) in the parameters, enter a space-separated list of domain names to geet certificates for. Do not use a '\*' for a wildcard certificate, this will cause the script to fail. 
6) Set a frequency. By default, LetsEncrypt certificates are valid for 90 days and certbot will allow you to request a new certificate without complaining as long as there are less than 30 days remaining before renewal. So 75 days seems like a valid time frame. 
7) Pick a time frame that fits for you. The server will restart, so preferably sometime that has low user usage. 