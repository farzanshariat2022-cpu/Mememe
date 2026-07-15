// functions/index.js
//
// Firebase Cloud Functions (2nd Gen, Node.js 20) for "The Architect".
//
// generateBriefing: a callable function that proxies requests to the
// free-tier Google Gemini API. Keeping the Gemini API key server-side
// (as a Cloud Functions secret) means it never ships inside the Android
// APK, which is safer than calling Gemini directly from the client.
//
// SETUP:
//   1. Get a free Gemini API key: https://aistudio.google.com/apikey
//   2. Store it as a secret:
//        firebase functions:secrets:set GEMINI_API_KEY
//      (paste your key when prompted)
//   3. Deploy:
//        firebase deploy --only functions
//
// This all stays within the Firebase Spark (free) plan's Cloud Functions
// quota for a single-user app's typical daily usage. If Spark plan
// blocks outbound network calls in your account tier, you can instead
// skip this function entirely — the Flutter app already has a fallback
// that shows a static, still-motivational briefing if this call fails.

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const fetch = require('node-fetch');

const GEMINI_API_KEY = defineSecret('GEMINI_API_KEY');

exports.generateBriefing = onCall(
  { secrets: [GEMINI_API_KEY], region: 'us-central1' },
  async (request) => {
    // Reject unauthenticated calls — this is a single-user app.
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Sign in required.');
    }

    const {
      personaName = 'The Strategist',
      enemyName = 'Procrastination',
      strategy = 'Take the next small step.',
      level = 1,
      levelTitle = 'Recruit',
    } = request.data || {};

    const prompt = `You are the tactical AI inside a gamified self-improvement app called "The Architect", built for a 22-year-old strategic thinker named Farzan (ENTP, high IQ, working toward becoming a disciplined "Mentalist" and unbeatable strategist). He balances a playful "Cheerful Artist" side and an analytical "Silent Philosopher" side.

Today's assigned persona/mindset: ${personaName}
Today's declared enemy: ${enemyName}
Strategy against the enemy: ${strategy}
Current level: ${level} (${levelTitle})

Write a short, punchy "Daily Mission Briefing" (max 80 words) in a confident, tactical, slightly dramatic tone — like a mission briefing from a spy handler crossed with a wise mentor. Include:
1. One line embodying today's persona.
2. A concrete tactical instruction for defeating today's enemy.
3. One closing line of momentum/motivation.

No markdown, no headers, just flowing text.`;

    try {
      const apiKey = GEMINI_API_KEY.value();
      const response = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${apiKey}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            contents: [{ parts: [{ text: prompt }] }],
            generationConfig: { maxOutputTokens: 200, temperature: 0.9 },
          }),
        }
      );

      if (!response.ok) {
        throw new Error(`Gemini API returned ${response.status}`);
      }

      const data = await response.json();
      const text = data?.candidates?.[0]?.content?.parts?.[0]?.text;

      if (!text) {
        throw new Error('Empty response from Gemini');
      }

      return { briefing: text.trim() };
    } catch (err) {
      console.error('generateBriefing error:', err);
      // Static fallback so the client always gets something useful.
      return {
        briefing: `Channel ${personaName} today. Your target is ${enemyName} — ${strategy} Move with precision, not urgency. Every rep today builds the version of you that doesn't need motivation, only discipline.`,
      };
    }
  }
);
