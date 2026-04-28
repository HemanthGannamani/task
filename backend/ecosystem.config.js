module.exports = {
  apps: [
    {
      name: 'task-management-backend',
      script: './server.js',
      instances: 'max', // Utilizes all available CPU cores
      exec_mode: 'cluster', // Enables clustering for horizontal scaling
      watch: false, // Set to true only in development
      max_memory_restart: '1G', // Restarts the app if it exceeds 1GB memory
      env: {
        NODE_ENV: 'development',
      },
      env_production: {
        NODE_ENV: 'production',
        PORT: 6050,
      },
      log_date_format: 'YYYY-MM-DD HH:mm Z',
      error_file: './logs/error.log',
      out_file: './logs/out.log',
      merge_logs: true, // Merges logs from all instances
      time: true, // Prefix logs with standard format timestamp
    },
    {
      name: 'bull-worker',
      script: './worker.js', // If we separate the BullMQ worker
      instances: 1,
      exec_mode: 'fork',
      watch: false,
      env: {
        NODE_ENV: 'development',
      },
      env_production: {
        NODE_ENV: 'production',
      },
    }
  ],
};
