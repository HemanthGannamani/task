# Task Management & Daily Monitoring API

Node.js + Express + Sequelize (MySQL) backend.

## Setup
1. `cd backend`
2. `npm install`
3. Configure `.env` (MySQL credentials)
4. `node server.js`

## API Endpoints

### Authentication (Mock)
- `POST /api/auth/login` - Login/Register with phone and name.
- `GET /api/auth/me` - Get current user profile.

### Tasks
- `POST /api/tasks` - Create task (Admin/Manager).
- `GET /api/tasks` - List tasks (Filtered by role/status).
- `GET /api/tasks/:id` - Get task details.
- `PUT /api/tasks/:id` - Update task (Full for Admin/Manager, Status for Employee).
- `DELETE /api/tasks/:id` - Delete task.

### Time Tracking
- `POST /api/time-logs/start` - Start timer for a task.
- `PUT /api/time-logs/stop` - Stop active timer.
- `GET /api/time-logs/task/:taskId` - Get logs for a task.

### Daily Work Reports (DWR)
- `GET /api/reports/today` - Get summary of work done today.
- `POST /api/reports` - Submit DWR.

### Attendance
- `POST /api/attendance/punch-in` - Login tracking.
- `POST /api/attendance/punch-out` - Logout tracking.

### Analytics
- `GET /api/analytics/me` - Personal productivity stats.
- `GET /api/analytics/team` - Team performance (Admin/Manager).
