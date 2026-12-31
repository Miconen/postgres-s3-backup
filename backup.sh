# Dumps DATABASE_URL and uploads it to an S3-compatible bucket (R2, B2, S3...).
# Runs once and exits, so it suits a cron schedule.
set -eu

: "${DATABASE_URL:?}" "${S3_BUCKET:?}" "${S3_ENDPOINT:?}"
name="${BACKUP_NAME:-backup}-$(date -u +%Y-%m-%d-%H%M).dump"
file="/tmp/$name"

echo "dumping to $name"
pg_dump "$DATABASE_URL" -Fc -f "$file"

echo "uploading $(du -h "$file" | cut -f1)"
aws s3 cp "$file" "s3://$S3_BUCKET/$name" --endpoint-url "$S3_ENDPOINT" --only-show-errors

echo "done: s3://$S3_BUCKET/$name"
