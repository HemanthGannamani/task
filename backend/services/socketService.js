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

    // --- TASK CHAT COLLABORATION ---
    socket.on('join_task_room', (taskId) => {
      socket.join(`task_${taskId}`);
      console.log(`[SOCKET] Socket ${socket.id} joined room task_${taskId}`);
    });

    socket.on('leave_task_room', (taskId) => {
      socket.leave(`task_${taskId}`);
      console.log(`[SOCKET] Socket ${socket.id} left room task_${taskId}`);
    });

    socket.on('typing', (data) => {
      // data: { taskId, userName, isTyping }
      socket.to(`task_${data.taskId}`).emit('user_typing', {
        userName: data.userName,
        isTyping: data.isTyping
      });
    });

    socket.on('send_task_message', async (data) => {
      // data: { taskId, userId, organizationId, content, senderName, senderProfile }
      try {
        const { Message } = require('../models');
        const newMessage = await Message.create({
          task_id: data.taskId,
          user_id: data.userId,
          organization_id: data.organizationId,
          content: data.content
        });

        // Broadcast to everyone in the room
        io.to(`task_${data.taskId}`).emit('new_task_message', {
          id: newMessage.id,
          content: newMessage.content,
          task_id: newMessage.task_id,
          createdAt: newMessage.createdAt,
          sender: {
            id: data.userId,
            name: data.senderName,
            profileImage: data.senderProfile
          }
        });
      } catch (error) {
        console.error('[SOCKET] Error saving message:', error);
      }
    });

    // --- GLOBAL TEAM CHAT ---
    socket.on('join_channel', (channelId) => {
      socket.join(`channel_${channelId}`);
      console.log(`[SOCKET] Socket ${socket.id} joined channel ${channelId}`);
    });

    socket.on('send_channel_message', async (data) => {
      // data: { channelId, userId, content, senderName, senderProfile }
      try {
        const { ChannelMessage } = require('../models');
        const newMessage = await ChannelMessage.create({
          channel_id: data.channelId,
          user_id: data.userId,
          content: data.content
        });

        io.to(`channel_${data.channelId}`).emit('new_channel_message', {
          id: newMessage.id,
          content: newMessage.content,
          channelId: newMessage.channel_id,
          createdAt: newMessage.createdAt,
          sender: {
            id: data.userId,
            name: data.senderName,
            profileImage: data.senderProfile
          }
        });
      } catch (error) {
        console.error('[SOCKET] Error saving channel message:', error);
      }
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
