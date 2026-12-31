# postgres-s3-backup

Dumps a Postgres database with `pg_dump` and uploads it to S3-compatible storage: Cloudflare R2, Backblaze B2, AWS S3, MinIO. The examples below use R2. It runs once and exits, so it is meant to run as a cron job, for example a Railway service with a cron schedule.

Old backups are deleted by a lifecycle rule on the bucket, not by this script.

## Variables

| Variable | Example | |
| --- | --- | --- |
| `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` | Database to dump. On Railway, a reference to the private URL |
| `S3_BUCKET` | `db-backups` | Bucket name |
| `S3_ENDPOINT` | `https://<account-id>.r2.cloudflarestorage.com` | R2: from the bucket's settings |
| `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` | | R2 API token with Object Read & Write on this bucket only |
| `AWS_DEFAULT_REGION` | `auto` | R2 uses `auto` |
| `AWS_REQUEST_CHECKSUM_CALCULATION` | `when_required` | Avoids a clash between newer AWS CLI versions and R2 |
| `BACKUP_NAME` (optional) | `tectonic` | File name prefix. Defaults to `backup` |
| `PG_VERSION` (optional) | `16` | Postgres major version of the client. Must be the same as the server or newer |

Files are named `<BACKUP_NAME>-YYYY-MM-DD-HHMM.dump` (UTC).

## Railway setup

1. New service from this repo. Railway builds the `Dockerfile`.
2. Set the variables above.
3. Settings → Cron Schedule: `0 3 * * *` (03:00 UTC every night).
4. In R2: bucket → Settings → Object lifecycle rules → delete objects after 7 days.
5. Run it once by hand and check the file appears in the bucket.

## Restore

Download a dump from the bucket, then:

```sh
pg_restore --clean --if-exists --no-owner --no-privileges -d "$TARGET_URL" backup-2026-12-31-0300.dump
```

Safest on Railway: restore into a new Postgres service, check it, then point the app at it. Test a restore once before you need one.
