const aiService = require('../services/aiService');
const { successResponse, errorResponse } = require('../utils/responseHandler');

// @desc    Process voice text to identify intent and actions
// @route   POST /api/v1/voice/process
// @access  Private
exports.processVoiceCommand = async (req, res) => {
  try {
    const { text } = req.body;
    if (!text) {
      return errorResponse(res, 'Voice text is required', 400);
    }

    // System instruction for Gemini to extract intents (Multilingual support)
    const prompt = `
      Analyze this user voice command (could be in English, Hindi, Tamil, Telugu, etc.) and map it to one of these actions: 
      - CREATE_TASK (params: title, priority, dueDate)
      - START_TIMER (params: taskId or null)
      - STOP_TIMER
      - OPEN_SCREEN (params: screenName)
      - MARK_TASK_COMPLETE (params: taskId or taskTitle)
      - SET_HABIT (params: habitName)
      - GET_ANALYTICS
      
      User command: "${text}"
      
      Return ONLY valid JSON. 
      IMPORTANT: The "confirmationSpeech" MUST be in the SAME language as the user's input.
      
      Example:
      {
        "action": "ACTION_NAME",
        "params": { ... },
        "confirmationSpeech": "The response in the detected language"
      }
    `;

    // Reusing AiService for generic generation
    const { GoogleGenAI } = require('@google/genai');
    const genAI = new GoogleGenAI(process.env.GEMINI_API_KEY);
    const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" });

    const result = await model.generateContent(prompt);
    let responseText = result.response.text();
    
    // Clean JSON if markdown is returned
    if (responseText.startsWith('```json')) {
      responseText = responseText.replace(/```json/g, '').replace(/```/g, '').trim();
    } else if (responseText.startsWith('```')) {
      responseText = responseText.replace(/```/g, '').trim();
    }

    const intent = JSON.parse(responseText);
    return successResponse(res, intent, 'Voice command processed');
  } catch (error) {
    console.error('[VoiceAI] Error:', error);
    return errorResponse(res, 'Failed to process voice command');
  }
};
