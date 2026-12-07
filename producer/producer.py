import json, uuid, sys
from collections import Counter
from common import get_client

STREAM = sys.argv[1] if len(sys.argv) > 1 else "proyecto-dev-stream"
kinesis = get_client("kinesis")

records = []
for i in range(100):
    user_id = str(uuid.uuid4())          
    records.append({
        "Data": json.dumps({"user_id": user_id, "event": "click", "seq": i}).encode(),
        "PartitionKey": user_id,
    })

resp = kinesis.put_records(StreamName=STREAM, Records=records)
print("Registros fallidos:", resp["FailedRecordCount"])

dist = Counter(r["ShardId"] for r in resp["Records"] if "ShardId" in r)
print("| ShardId | Registros |\n|---|---|")
for shard, n in sorted(dist.items()):
    print(f"| {shard} | {n} |")