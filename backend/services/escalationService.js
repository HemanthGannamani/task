const cron = require('node-cron');
const { Task, Organization, User } = require('../models');
const { Op } = require('sequelize');
const logger = require('../config/logger');

class EscalationService {
  constructor() {
    // Run every hour at minute 0
    this.job = cron.schedule('0 * * * *', () => {
      this.checkSLABreaches();
    });
  }

  async checkSLABreaches() {
    try {
      logger.info('[SLA] Running hourly SLA breach check...');
      
      const now = new Date();
      
      // Find all high/medium priority tasks that are past due but NOT completed
      const breachedTasks = await Task.findAll({
        where: {
          status: { [Op.notIn]: ['Completed', 'Archived', 'Breached'] },
          due_date: { [Op.lt]: now },
          priority: { [Op.in]: ['High', 'Medium'] }
        },
        include: [
          { model: User, as: 'assignee' },
          { model: Organization }
        ]
      });

      if (breachedTasks.length === 0) {
        logger.info('[SLA] No SLA breaches found.');
        return;
      }

      logger.warn(`[SLA] Found ${breachedTasks.length} breached tasks! Initiating escalation protocol.`);

      for (const task of breachedTasks) {
        // Mark as Breached
        task.status = 'Breached';
        await task.save();

        // Check if organization has Slack webhook configured
        const org = task.Organization;
        const integrations = org?.settings?.integrations || {};
        const slack = integrations['slack'];

        if (slack && slack.enabled && slack.webhookUrl) {
          try {
            const axios = require('axios');
            await axios.post(slack.webhookUrl, {
              text: `🚨 *SLA BREACH ALERT* 🚨\nTask: *${task.title}*\nAssignee: ${task.assignee?.name || 'Unassigned'}\nPriority: ${task.priority}\nStatus: Escalated to Management.`
            });
            logger.info(`[SLA] Sent Slack escalation for task ${task.id}`);
          } catch (e) {
            logger.error(`[SLA] Failed to fire Slack webhook for task ${task.id}: ${e.message}`);
          }
        }
      }
    } catch (error) {
      logger.error(`[SLA] Error checking SLAs: ${error.message}`);
    }
  }

  start() {
    this.job.start();
    logger.info('[SLA] Escalation Service started.');
  }
}

module.exports = new EscalationService();
