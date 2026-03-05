const { onCall, HttpsError } = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");
const { GoogleGenerativeAI } = require("@google/generative-ai");

exports.getFlutterLesson = onCall({ secrets: ["GEMINI_API_KEY"] }, async (request) => {
  const data = request.data;
  const topics = data.topics || [];

  if (topics.length === 0) {
    throw new HttpsError('invalid-argument', 'The function must be called with an array of topics.');
  }

  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    logger.error("Missing GEMINI_API_KEY secret.");
    throw new HttpsError('internal', 'The AI service is not configured correctly on the server.');
  }

  try {
    const genAI = new GoogleGenerativeAI(apiKey);
    const model = genAI.getGenerativeModel({ model: "gemini-1.5-flash" });

    const topicsString = topics.join(', ');
    const prompt = `You are a Flutter Expert. The user has selected these topics: \${topicsString}. Provide a concise pro-tip or mini-lesson in 1-3 sentences. No markdown, plain text only.`;

    const result = await model.generateContent(prompt);
    const responseText = result.response.text();

    return {
      lesson: responseText,
    };
  } catch (error) {
    logger.error("Error calling Gemini API:", error);
    throw new HttpsError('internal', 'Failed to generate the lesson. Please try again later.');
  }
});
