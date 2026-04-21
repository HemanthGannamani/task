const { exec } = require('child_process');
const path = require('path');
const fs = require('fs');
const logger = require('../config/logger');
require('dotenv').config();

const BACKUP_DIR = path.join(__dirname, '..', 'backups');
const RETENTION_DAYS = 7;

// Ensure backup directory exists
if (!fs.existsSync(BACKUP_DIR)) {
  fs.mkdirSync(BACKUP_DIR, { recursive: true });
}

/**
 * Enterprise Database Backup Utility
 * Generates a timestamped, GZIPPED SQL dump and rotates old backups
 */
const backupDatabase = () => {
  const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
  const filename = `backup-${timestamp}.sql.gz`;
  const backupPath = path.join(BACKUP_DIR, filename);

  // Using gzip for compression to save space
  const command = `mysqldump -h ${process.env.DB_HOST} -u ${process.env.DB_USER} -p${process.env.DB_PASS} ${process.env.DB_NAME} | gzip > ${backupPath}`;

  logger.info(`Starting database backup: ${filename}...`);

  exec(command, (error, stdout, stderr) => {
    if (error) {
      logger.error(`Backup Failed: ${error.message}`);
      return;
    }
    logger.info(`Backup Successful: ${backupPath}`);
    
    // Rotate old backups
    rotateBackups();
  });
};

/**
 * Keep only the last N days of backups
 */
const rotateBackups = () => {
  const files = fs.readdirSync(BACKUP_DIR);
  const now = Date.now();
  const maxAge = RETENTION_DAYS * 24 * 60 * 60 * 1000;

  files.forEach(file => {
    const filePath = path.join(BACKUP_DIR, file);
    const stats = fs.statSync(filePath);
    
    if (now - stats.mtimeMs > maxAge) {
      fs.unlinkSync(filePath);
      logger.info(`Deleted old backup: ${file}`);
    }
  });
};

// If run directly
if (require.main === module) {
  backupDatabase();
}

module.exports = backupDatabase;
