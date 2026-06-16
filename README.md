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
