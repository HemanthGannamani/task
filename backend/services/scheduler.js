const cron = require('node-cron');
const { Task, User, Report } = require('../models');
const { Op } = require('sequelize');
const moment = require('moment');
const { sendPushNotification } = require('./notificationService');

const initScheduler = () => {
  console.log('Scheduler initialized.');

  // 1. Deadline Reminders: Runs every 30 minutes
  cron.schedule('*/30 * * * *', async () => {
    try {
      console.log('Checking for upcoming deadlines...');
      const oneHourFromNow = moment().add(1, 'hour').toDate();
      const now = moment().toDate();

      const upcomingTasks = await Task.findAll({
        where: {
          status: { [Op.ne]: 'Completed' },
          dueDate: {
            [Op.between]: [now, oneHourFromNow]
          }
        },
        include: [{ model: User, as: 'assignee' }]
      });

      for (const task of upcomingTasks) {
        if (task.assignee && task.assignee.fcmToken) {
          await sendPushNotification(
            task.assignee.fcmToken,
            'Deadline Approaching',
            `Task "${task.title}" is due in less than an hour!`,
            { taskId: task.id.toString() }
          );
        }
      }
    } catch (error) {
      console.error('Deadline Scheduler Error:', error);
    }
  });

  // 2. Daily Report Reminders: Runs at 6:00 PM every day (assuming IST/Server Local)
  // Cron: minutes hours day-of-month month day-of-week
  cron.schedule('0 18 * * *', async () => {
    try {
      console.log('Sending daily report reminders...');
      const today = moment().format('YYYY-MM-DD');

      const allEmployees = await User.findAll({ where: { role: 'employee' } });

      for (const employee of allEmployees) {
        // Check if report already submitted
        const report = await Report.findOne({
          where: { userId: employee.id, date: today, isSubmitted: true }
        });

        if (!report && employee.fcmToken) {
          await sendPushNotification(
            employee.fcmToken,
            'Daily Report Reminder',
            'Don\'t forget to submit your Daily Work Report (DWR) before leaving!',
            { screen: '/report-submission' }
          );
        }
      }
    } catch (error) {
      console.error('Report Reminder Error:', error);
    }
  });

  // 3. Final Late Report Reminder: Runs at 9:00 PM
  cron.schedule('0 21 * * *', async () => {
    try {
      console.log('Sending final late report reminders...');
      const today = moment().format('YYYY-MM-DD');

      const allEmployees = await User.findAll({ where: { roleId: { [Op.ne]: 1 } } });

      for (const employee of allEmployees) {
        const report = await Report.findOne({
          where: { userId: employee.id, date: today, isSubmitted: true }
        });

        if (!report && employee.fcmToken) {
          await sendPushNotification(
            employee.fcmToken,
            'CRITICAL: Report Missing',
            'Your Daily Work Report is still pending. Please submit it now to avoid attendance issues.',
            { screen: '/report-submission', priority: 'high' }
          );
        }
      }
    } catch (error) {
      console.error('Late Report Reminder Error:', error);
    }
  });

  // 4. Recurring Tasks Generator: Runs daily at Midnight (00:00)
  cron.schedule('0 0 * * *', async () => {
    try {
      console.log('Processing recurring tasks...');
      const recurringTasks = await Task.findAll({
        where: {
          isRecurring: true,
          status: { [Op.ne]: 'Completed' }
        }
      });

      for (const task of recurringTasks) {
        let shouldDuplicate = false;
        let newDueDate = null;
        const now = moment();

        // Very basic recurring logic - a true enterprise system would track lastRun date
        if (task.recurringPattern === 'Daily') {
          shouldDuplicate = true;
          newDueDate = now.add(1, 'day').toDate();
        } else if (task.recurringPattern === 'Weekly' && now.day() === 1) { // Every Monday
          shouldDuplicate = true;
          newDueDate = now.add(1, 'week').toDate();
        } else if (task.recurringPattern === 'Monthly' && now.date() === 1) { // 1st of every month
          shouldDuplicate = true;
          newDueDate = now.add(1, 'month').toDate();
        }

        if (shouldDuplicate) {
          await Task.create({
            title: task.title,
            description: task.description,
            priority: task.priority,
            type: task.type,
            dueDate: newDueDate,
            estimatedTime: task.estimatedTime,
            status: 'Not Started',
            parentId: task.parentId,
            assignedTo: task.assignedTo,
            createdBy: task.createdBy,
            isRecurring: true,
            recurringPattern: task.recurringPattern,
            organizationId: task.organizationId
          });
          
          // Mark the old one as no longer the active recurring root
          await task.update({ isRecurring: false });
        }
      }
    } catch (error) {
      console.error('Recurring Tasks Scheduler Error:', error);
    }
  });
};

module.exports = { initScheduler };
