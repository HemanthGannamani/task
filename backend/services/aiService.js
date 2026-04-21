/**
 * AI Service for Smart Task Summaries and Suggestions
 * Integration point for Gemini or OpenAI
 */

const generateTaskSummary = async (taskDetails, comments) => {
  try {
    const prompt = `Summarize this task: ${JSON.stringify(taskDetails)} and these comments: ${JSON.stringify(comments)}`;
    
    // Placeholder for AI API Call
    // const response = await gemini.generateText(prompt);
    
    return `AI Summary: Task for "${taskDetails.title}" is currently progressing with ${comments.length} updates. Priority seems appropriate.`;
  } catch (error) {
    console.error('AI Service Error:', error);
    return 'Summary unavailable at this time.';
  }
};

const suggestPriority = async (taskTitle, description) => {
  // Simple heuristic for now, ready for AI integration
  if (description.toLowerCase().includes('urgent') || taskTitle.toLowerCase().includes('asap')) {
    return 'High';
  }
  return 'Medium';
};

module.exports = { generateTaskSummary, suggestPriority };
