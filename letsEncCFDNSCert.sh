#!/bin/sh

# ---------------------------------------------------------------------------------
# Purpose:     Get a new LetsEncrypt Certificate via CloudFlare DNS verification
               and install it on FileMaker server
# Created:     06/15/26 by EA
# Parameters:  n/a
# Notes:       must be run as root - certbot commands do not work otherwise. 
# ---------------------------------------------------------------------------------

# ---------------------------------------------------------------------------------
# Variables
# ---------------------------------------------------------------------------------

EMAIL="eric@nesredna.com"
CF_CREDENTIALS="/etc/letsencrypt/cloudflare.ini"
FMS_USERNAME="certbot"
FMS_CREDENTIALS="ea0108"

# Exit immediately if a command exits with a non-zero status
set -e

if [ $# -eq 0 ]; then
    echo "Error: No domains provided."
    echo "Usage: $0 <domain1> [domain2] [domain3] ..."
    echo "Example: $0 example.com *.example.com"
    exit 1
fi

DOMAIN_ARGS=()
for domain in "$@"; do
    DOMAIN_ARGS+=("--domain" "$domain")
done

echo "Starting Certbot Cloudflare setup verification..."

# ---------------------------------------------------------------------------------
# 1. Verify Certbot is Installed
# ---------------------------------------------------------------------------------
if ! command -v certbot &> /dev/null; then
    echo "Error: Certbot is not installed."
    echo "Please install it first (e.g., sudo apt install certbot or snap install --classic certbot)."
    exit 1
fi

# ---------------------------------------------------------------------------------
# 2. Verify Cloudflare DNS Plugin is Installed
# ---------------------------------------------------------------------------------
if ! certbot plugins 2>/dev/null | grep -iq "dns-cloudflare"; then
    echo "Error: The certbot-dns-cloudflare plugin is not installed."
    echo "Please install it (e.g., sudo apt install python3-certbot-dns-cloudflare or snap set certbot trust-plugin-with-root=ok && snap install certbot-dns-cloudflare)."
    exit 1
fi
echo "Cloudflare DNS plugin is installed."

# ---------------------------------------------------------------------------------
# 3. Verify API Key / Credentials Configuration
# ---------------------------------------------------------------------------------
if [ ! -f "$CF_CREDENTIALS" ]; then
    echo "Error: Cloudflare credentials file not found at $CF_CREDENTIALS."
    echo "Please create the file with your Cloudflare API token."
    exit 1
fi

# # Secure the credentials file (Certbot requires restricted permissions)
# PERMS=$(stat -f "%OLp" "$CF_CREDENTIALS")
# if [ "$PERMS" != "600" ] && [ "$PERMS" != "400" ]; then
#     echo "Warning: Credentials file permissions are too open. Setting them to 600..."
#     chmod 600 "$CF_CREDENTIALS"
# fi

# Verify the file actually contains the necessary API token or key directives
if ! grep -qE "^dns_cloudflare_api_token|^dns_cloudflare_api_key|^dns_cloudflare_email" "$CF_CREDENTIALS"; then
    echo "Error: $CF_CREDENTIALS is missing the required API key or token configuration."
    echo "Expected format: dns_cloudflare_api_token = YOUR_TOKEN"
    exit 1
fi
echo "Cloudflare credentials verified."

echo "Requesting certificate for the following domains: $@"

# Temporarily disable exit-on-error so we can catch the certbot exit code gracefully
set +e 

# certbot certonly \
#   --dns-cloudflare \
#   --dns-cloudflare-credentials "$CF_CREDENTIALS" \
#   --dns-cloudflare-propagation-seconds 20 \
#   --email "$EMAIL" \
#   "${DOMAIN_ARGS[@]}" \
#   --agree-tos \
#   --non-interactive

CERTBOT_EXIT_CODE=$?

if [ $CERTBOT_EXIT_CODE -eq 0 ]; then
    echo "Certificate successfully obtained!"
    echo "Certificates are located in /etc/letsencrypt/live/$domain"
else
    echo "Certbot failed to obtain the certificate. Check the output above for details."
    exit 1
fi

# ---------------------------------------------------------------------------------
# Install the certificates in FileMaker server
# ---------------------------------------------------------------------------------

echo "Installing certificates in FileMaker Server..."
echo "Warning - FileMaker Server will shutdown during this process!"
TMPDIR=/tmp/certrenew_`uuidgen | cut -c 1-8`

mkdir -p $TMPDIR  && cp /etc/letsencrypt/live/$domain/*.pem "$_"
chgrp fmsadmin $TMPDIR/*
chmod g+r $TMPDIR/*
fmsadmin -u $FMS_USERNAME -p $FMS_CREDENTIALS certificate import $TMPDIR/fullchain.pem --keyfile $TMPDIR/privkey.pem -y

FMS_EXIT_CODE=$?

rm -r $TMPDIR

if [ $FMS_EXIT_CODE = 0 ]; then
	echo "Certificates installed, restarting FileMaker Server..."
	fmsadmin -u $FMS_USERNAME -p $FMS_CREDENTIALS restart server -y && \
		fmsadmin -u $FMS_USERNAME -p $FMS_CREDENTIALS restart httpserver -y
	FMS_EXIT_CODE=$?
else
	echo "Error installing certificates"
	exit 1
fi

if [ $FMS_EXIT_CODE = 0 ]; then
	echo "Server restarted successfully."
	exit 0
else
	echo "Error restarting FileMaker Server"
	exit 1
fi





