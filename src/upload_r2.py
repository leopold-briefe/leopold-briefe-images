"""Upload all PNGs in ./compressed to a Cloudflare R2 bucket: uv run --env-file secret.env upload_r2.py"""

import os
from pathlib import Path

import boto3
from botocore.exceptions import ClientError

R2_ACCOUNT_ID = os.environ["R2_ACCOUNT_ID"]
R2_ACCESS_KEY_ID = os.environ["R2_ACCESS_KEY_ID"]
R2_SECRET_ACCESS_KEY = os.environ["R2_SECRET_ACCESS_KEY"]
R2_BUCKET = os.environ["R2_BUCKET"]

s3 = boto3.client(
    "s3",
    endpoint_url=f"https://{R2_ACCOUNT_ID}.r2.cloudflarestorage.com",
    aws_access_key_id=R2_ACCESS_KEY_ID,
    aws_secret_access_key=R2_SECRET_ACCESS_KEY,
    region_name="auto",
)

IMG_DIR = Path("/home/csae8092/Bilder/leopold/oela/jpgs")


def exists(key):
    try:
        s3.head_object(Bucket=R2_BUCKET, Key=key)
        return True
    except ClientError as e:
        if e.response["Error"]["Code"] in ("404", "NoSuchKey", "NotFound"):
            return False
        raise


for f in sorted(IMG_DIR.glob("*.jpg")):
    if exists(f.name):
        print(f"skipping {f.name} (already exists)")
        continue
    print(f"uploading {f.name}")
    s3.upload_file(str(f), R2_BUCKET, f.name, ExtraArgs={"ContentType": "image/jpg"})
