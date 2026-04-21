const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const dbPath = path.join(__dirname, 'data', 'database.sqlite');
const db = new sqlite3.Database(dbPath);

console.log('Starting manual database fix at:', dbPath);

db.serialize(() => {
  // Check if columns exist
  db.all("PRAGMA table_info(users)", (err, rows) => {
    if (err) {
      console.error('Error checking table_info:', err);
      return;
    }

    const columns = rows.map(r => r.name);
    console.log('Current columns:', columns);

    const neededColumns = [
      'email_hash',
      'phone_hash',
      'fcm_token',
      'last_latitude',
      'last_longitude',
      'password',
      'mfa_secret',
      'mfa_backup_codes',
      'failed_login_attempts',
      'lockout_until'
    ];

    neededColumns.forEach(col => {
      if (!columns.includes(col)) {
        db.run(`ALTER TABLE users ADD COLUMN ${col} TEXT`, (err) => {
          if (err) {
            if (err.message.includes('duplicate column name')) {
              console.log(`Column ${col} already exists.`);
            } else {
              console.error(`Error adding column ${col}:`, err.message);
            }
          } else {
            console.log(`Successfully added column: ${col}`);
          }
        });
      }
    });
  });
});

db.close();
