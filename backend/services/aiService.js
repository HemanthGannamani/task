const { GoogleGenAI } = require('@google/genai');
const logger = require('../config/logger');

class AiService {
  constructor() {
    this.apiKey = process.env.GEMINI_API_KEY;
    if (this.apiKey) {
      this.ai = new GoogleGenAI({ apiKey: this.apiKey });
    } else {
      logger.warn('[AI] GEMINI_API_KEY is not set. Using mock responses.');
    }
  }

  /**
   * Generates a structured JSON task from natural language.
   */
  async parseTaskFromText(prompt) {
    if (!this.apiKey) {
      return {
        title: "Parsed Task",
        description: prompt,
        priority: "High",
        estimatedTime: 2,
        type: "Feature"
      };
    }

    try {
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `You are a task management assistant. Extract task details from the following prompt and return ONLY valid JSON.
        Required JSON structure:
        {
          "title": "A short, descriptive title",
          "description": "A detailed description or the raw prompt",
          "priority": "High" | "Medium" | "Low",
          "estimatedTime": number (in hours),
          "type": "Bug" | "Feature" | "Other"
        }
        
        Prompt: "${prompt}"`
      });

      let text = response.text;
      if (text.startsWith('```json')) {
        text = text.replace(/```json/g, '').replace(/```/g, '').trim();
      } else if (text.startsWith('```')) {
        text = text.replace(/```/g, '').trim();
      }

      return JSON.parse(text);
    } catch (error) {
      logger.error(`[AI] Error parsing task: ${error.message}`);
      throw new Error('Failed to parse task with AI.');
    }
  }

  /**
   * Generates a daily report summary.
   */
  async generateDailyReport(tasksCompleted, hoursLogged) {
    if (!this.apiKey) {
      return `Today, I logged ${hoursLogged} hours across ${tasksCompleted.length} tasks. Everything is on track.`;
    }

    try {
      const taskList = tasksCompleted.map(t => t.title).join(', ');
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Write a concise, professional 2-3 sentence daily end-of-day summary for my manager.
        I worked a total of ${hoursLogged} hours today.
        I worked on the following tasks: ${taskList || 'No specific tasks completed'}.
        Keep it professional, polite, and to the point. No fluff.`
      });

      return response.text.trim();
    } catch (error) {
      logger.error(`[AI] Error generating report: ${error.message}`);
      throw new Error('Failed to generate report with AI.');
    }
  }

  /**
   * Generates a summary of a task
   */
  async generateTaskSummary(taskDetails, comments) {
     if (!this.apiKey) {
       return `AI Summary: Task for "${taskDetails.title}" is currently progressing with ${comments.length} updates.`;
     }
     try {
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Summarize this task: ${JSON.stringify(taskDetails)} and these comments: ${JSON.stringify(comments)} in one brief paragraph.`
      });
      return response.text.trim();
     } catch(e) {
       return `AI Summary: Task for "${taskDetails.title}" is currently progressing with ${comments.length} updates.`;
     }
  }

  /**
   * Generates a revenue forecast based on historical invoice data.
   */
  async predictRevenue(historicalInvoices) {
    if (!this.apiKey) {
      const total = historicalInvoices.reduce((sum, inv) => sum + parseFloat(inv.amount), 0);
      return `Predicted next month: $${(total * 1.1).toFixed(2)} (Estimated based on 10% growth).`;
    }

    try {
      const dataStr = historicalInvoices.map(inv => `[${inv.createdAt}]: $${inv.amount}`).join('\n');
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Analyze these recent organization invoices and predict next month's total revenue. Provide a 2-sentence analysis.
        Historical Data:
        ${dataStr}
        
        Focus on trends and growth. Return ONLY the analysis text.`
      });

      return response.text.trim();
    } catch (error) {
      logger.error(`[AI] Error predicting revenue: ${error.message}`);
      return "Unable to generate AI forecast at this time.";
    }
  }

  /**
   * Generates a personalized morning briefing.
   */
  async generateDailyBriefing(userName, tasks, habits) {
    if (!this.apiKey) {
      return `Good morning ${userName}! You have ${tasks.length} tasks and ${habits.length} habits today. Let's make it a great one!`;
    }

    try {
      const taskStr = tasks.map(t => t.title).join(', ');
      const habitStr = habits.map(h => h.name).join(', ');
      
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Create a warm, motivating morning briefing for ${userName}.
        Tasks for today: ${taskStr || 'No tasks assigned yet.'}
        Habits to complete: ${habitStr || 'No habits set for today.'}
        
        Keep it to 3 sentences. Be encouraging and focus on productivity. No corporate jargon.`
      });

      return response.text.trim();
    } catch (error) {
      return `Good morning ${userName}! Focus on your ${tasks.length} tasks today. You've got this!`;
    }
  }

  /**
   * Analyzes team workload to detect bottlenecks.
   */
  async analyzeWorkload(teamData) {
    if (!this.apiKey) {
      return "Workload analysis requires a valid Gemini API key.";
    }

    try {
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Analyze this team workload data: ${JSON.stringify(teamData)}.
        Identify:
        1. Overloaded members (more than 5 pending tasks).
        2. Suggested reassignments.
        3. Overall team health score (0-100).
        
        Return a concise summary in 3 bullet points.`
      });

      return response.text.trim();
    } catch (error) {
      return "Unable to analyze workload at this time.";
    }
  }

  /**
   * Generates an optimized daily schedule.
   */
  async generateSmartSchedule(tasks) {
    if (!this.apiKey) {
      return tasks.map(t => ({ ...t, startTime: '09:00 AM' }));
    }

    try {
      const taskData = tasks.map(t => ({ id: t.id, title: t.title, priority: t.priority }));
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Act as a productivity expert. Create an optimized daily schedule for these tasks: ${JSON.stringify(taskData)}.
        Assume a workday starting at 9 AM.
        Return ONLY valid JSON:
        [
          { "taskId": "id", "title": "title", "startTime": "HH:MM AM/PM", "duration": "min", "reason": "why this time?" }
        ]`
      });

      let text = response.text;
      if (text.startsWith('```json')) {
        text = text.replace(/```json/g, '').replace(/```/g, '').trim();
      } else if (text.startsWith('```')) {
        text = text.replace(/```/g, '').trim();
      }

      return JSON.parse(text);
    } catch (error) {
      logger.error(`[AI] Error generating schedule: ${error.message}`);
      return tasks.map(t => ({ taskId: t.id, title: t.title, startTime: '09:00 AM', duration: '60', reason: 'Default scheduling' }));
    }
  }

  /**
   * Generates a personalized career growth plan.
   */
  async generateGrowthPlan(userName, productivityData) {
    if (!this.apiKey) {
      return "Focus on completing tasks on time to improve your productivity score.";
    }

    try {
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Act as a senior career mentor for ${userName}. Analyze this productivity data: ${JSON.stringify(productivityData)}.
        Suggest:
        1. Three specific skills to focus on.
        2. A 30-day action plan to improve efficiency.
        3. A "Career Insight" based on their habits.
        
        Keep it professional, deeply encouraging, and concise.`
      });

      return response.text.trim();
    } catch (error) {
      return "Keep pushing forward! Your consistency is your greatest asset.";
    }
  }

  /**
   * Performs semantic search across tasks.
   */
  async semanticSearchTasks(query, tasks) {
    if (!this.apiKey) {
      return tasks.filter(t => t.title.toLowerCase().includes(query.toLowerCase()));
    }

    try {
      const taskData = tasks.map(t => ({ id: t.id, title: t.title, description: t.description }));
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Act as a search engine. Given this query: "${query}", find the most relevant tasks from this list: ${JSON.stringify(taskData)}.
        Return ONLY valid JSON:
        [
          { "taskId": "id", "relevanceScore": 0-100, "reason": "why is this relevant?" }
        ]
        Sort by relevanceScore descending.`
      });

      let text = response.text;
      if (text.startsWith('```json')) {
        text = text.replace(/```json/g, '').replace(/```/g, '').trim();
      } else if (text.startsWith('```')) {
        text = text.replace(/```/g, '').trim();
      }

      return JSON.parse(text);
    } catch (error) {
      return tasks.filter(t => t.title.toLowerCase().includes(query.toLowerCase())).map(t => ({ taskId: t.id, relevanceScore: 80, reason: 'Keyword match' }));
    }
  }

  /**
   * Suggests the best team member to delegate a task to.
   */
  async suggestDelegation(taskTitle, teamWorkload) {
    if (!this.apiKey) {
      return { memberId: teamWorkload[0].id, reason: "Default delegation" };
    }

    try {
      const response = await this.ai.models.generateContent({
        model: 'gemini-2.5-flash',
        contents: `Analyze this team workload: ${JSON.stringify(teamWorkload)}. 
        Suggest the best person to assign this task: "${taskTitle}".
        Consider availability (fewest pending tasks) and assumed expertise.
        Return ONLY valid JSON:
        { "memberId": "id", "memberName": "name", "reason": "why them?" }`
      });

      let text = response.text;
      if (text.startsWith('```json')) {
        text = text.replace(/```json/g, '').replace(/```/g, '').trim();
      } else if (text.startsWith('```')) {
        text = text.replace(/```/g, '').trim();
      }

      return JSON.parse(text);
    } catch (error) {
      return { memberId: teamWorkload[0].id, reason: "Unable to analyze workload." };
    }
  }
}

module.exports = new AiService();
