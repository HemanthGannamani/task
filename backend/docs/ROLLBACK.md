# Enterprise SaaS Rollback & Recovery Strategy

This document outlines the procedures to revert changes in the event of a deployment failure or data integrity issue.

## 1. Database Rollback 🔄

### Sequelize Migrations
To revert the last applied migration:
```bash
npx sequelize-db:migrate:undo
```
To revert to a specific state:
```bash
npx sequelize-db:migrate:undo:all --to YYYYMMDDHHMMSS-migration-name.js
```

### Data Restoration
If the database is corrupted, restore from the latest compressed backup:
```bash
gunzip -c backups/backup-YYYY-MM-DD.sql.gz | mysql -h [host] -u [user] -p [database]
```

---

## 2. Security & Encryption Recovery 🔐

### Emergency Decryption
If the `ENCRYPTION_KEY` is lost, data is permanently unrecoverable. 
**ALWAYS** keep a secure offline backup of the `ENCRYPTION_KEY`.

### Reverting to Plaintext (Emergency Only)
If you must revert a field from encrypted to plaintext:
1. Disable model hooks in `User.js`.
2. Run the `scripts/decrypt-all.js` utility (to be created if needed manually).
3. Update the database schema to remove encryption requirements.

---

## 3. Administrative Access Recovery 🧑‍💻

### Manual Admin Lockout Reset
If an admin is accidentally locked out by the brute-force protection:
```sql
UPDATE users SET failed_login_attempts = 0, lockout_until = NULL WHERE email_hash = '[SHA256_HASH]';
```

### Emergency MFA Bypass
If an admin loses their TOTP device and backup codes:
1. Access the database.
2. Clear the `mfa_secret` and `mfa_backup_codes` fields for that user.
3. This will trigger the setup wizard upon their next login.

---

## 4. Troubleshooting Health Checks 🏥

Check the `/health` endpoint for real-time status:
- `200 OK`: All systems nominal.
- `503 Service Unavailable`: One or more major dependencies (DB, Redis) are down.

Check `backend/logs/combined.log` for structured error context.
