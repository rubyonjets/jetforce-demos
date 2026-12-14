import os
import secrets

SECRET_KEY = os.environ.get("DJANGO_SECRET_KEY") or secrets.token_hex(32)
ALLOWED_HOSTS = [".elb.amazonaws.com", "localhost", "127.0.0.1"]
ROOT_URLCONF = "urls"
