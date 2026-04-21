const socketIO = require('socket.io');

let io;
const userSockets = new Map(); // userId -> socketId

const init = (server) => {
  io = socketIO(server, {
    cors: {
      origin: "*",
      methods: ["GET", "POST"]
    }
  });

  io.on('connection', (socket) => {
    console.log(`[SOCKET] User connected: ${socket.id}`);

    socket.on('register', (userId) => {
      userSockets.set(userId.toString(), socket.id);
      console.log(`[SOCKET] Registered user ${userId} to socket ${socket.id}`);
      io.emit('user_online', userId);
    });

    socket.on('disconnect', () => {
      // Find userId for this socket and remove it
      for (const [userId, socketId] of userSockets.entries()) {
        if (socketId === socket.id) {
          userSockets.delete(userId);
          io.emit('user_offline', userId);
          console.log(`[SOCKET] User ${userId} disconnected`);
          break;
        }
      }
    });

    socket.on('task_update', (data) => {
      // Broadcast to all relevant users (e.g., team members)
      // For simplicity, broadcast to all for now or scope by organization later
      socket.broadcast.emit('task_updated', data);
    });
  });

  return io;
};

const getIO = () => {
  if (!io) throw new Error("Socket.io not initialized!");
  return io;
};

const sendToUser = (userId, event, data) => {
  const socketId = userSockets.get(userId.toString());
  if (socketId && io) {
    io.to(socketId).emit(event, data);
    return true;
  }
  return false;
};

module.exports = {
  init,
  getIO,
  sendToUser
};
