import os
import boto3
from datetime import datetime
from zoneinfo import ZoneInfo

s3 = boto3.client("s3")
BUCKET = os.environ.get("BUCKET_NAME")

def lambda_handler(event, context):
    tz = ZoneInfo("America/Sao_Paulo")
    now_local = datetime.now(tz).isoformat(timespec='seconds')
    filename = f"{now_local}.txt"
    content = f"Executed at {now_local}\nEvent: {event}\n"
    s3.put_object(Bucket=BUCKET, Key=filename, Body=content.encode("utf-8"))
    return {"status": "ok", "filename": filename}
