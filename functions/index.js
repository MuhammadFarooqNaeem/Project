/**
 * Firebase Cloud Functions for Mobile Shop Management App
 *
 * This file contains the implementation for various backend functions, 
 * including secure specification fetching and AI-powered recommendations.
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');
// NOTE: axios dependency is no longer needed as we use the native 'fetch' API.
// It is still kept in package.json for other functions that might use it.

admin.initializeApp();

const db = admin.firestore();

// --- Configuration ---
// BEST PRACTICE: API Key is read securely from environment variables.
// You must set this variable after deployment using the command:
// firebase functions:config:set gemini.api_key="AIzaSyAb0D8LRtEiPtX9bJUT96lR_OmcITWJSTM"
const GEMINI_API_KEY = process.env.GEMINI_API_KEY; 
const GEMINI_API_URL = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-09-2025:generateContent';

/**
 * Fetches device specifications from GSM Arena API (Placeholder)
 * This function acts as a secure proxy to fetch and cache device specs
 */
exports.fetchDeviceSpecs = functions.https.onCall(async (data, context) => {
  const { manufacturer, modelName } = data;

  if (!manufacturer || !modelName) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Manufacturer and model name are required'
    );
  }

  try {
    // Check if specs are already cached
    const deviceRef = db.collection('mobiles')
      .where('manufacturer', '==', manufacturer)
      .where('modelName', '==', modelName)
      .limit(1);

    const snapshot = await deviceRef.get();
    
    if (!snapshot.empty) {
      const deviceDoc = snapshot.docs[0];
      const deviceData = deviceDoc.data();
      
      if (deviceData.specifications) {
        return deviceData.specifications;
      }
    }

    // Fetch from GSM Arena API (placeholder - actual implementation would use real API)
    // For now, return mock data
    const specifications = {
      display: '6.1 inch, 1080x2400 AMOLED',
      camera: '50MP Wide, 12MP Ultra-wide, 10MP Telephoto',
      battery: '4000 mAh, 25W Fast Charging',
      processor: 'Snapdragon 8 Gen 2',
      storage: '256GB / 8GB RAM',
    };
    
    // Optionally update the mobile document with the fetched specs here

    return specifications;
  } catch (error) {
    console.error('Error fetching device specifications:', error);
    throw new functions.https.HttpsError(
      'internal',
      'Failed to fetch device specifications'
    );
  }
});

/**
 * Generates AI recommendations based on user history using the Gemini API.
 * This replaces the previous business-logic recommendation function.
 * @param {object} data - Contains userId (optional) and viewedDevices (list of device IDs/names).
 * @returns {object} - Contains an array of recommended device model names (List<String> in Flutter).
 */
exports.getRecommendations = functions.https.onCall(async (data, context) => {
    // 1. Validate API Key
    if (!GEMINI_API_KEY) {
        // If the key is missing, fall back to the old, simpler recommendation logic
        console.warn('GEMINI_API_KEY not configured. Falling back to business logic recommendations.');
        // Implementation of the simple business logic (top sellers/high stock)
        try {
            const topSellersSnapshot = await db.collection('sales')
              .where('createdAt', '>', new Date(Date.now() - 30 * 24 * 60 * 60 * 1000)) // Last 30 days
              .get();
        
            const deviceCounts = {};
            topSellersSnapshot.forEach(doc => {
              const data = doc.data();
              const deviceModel = data.deviceModel;
              deviceCounts[deviceModel] = (deviceCounts[deviceModel] || 0) + 1;
            });
        
            const topSellers = Object.entries(deviceCounts)
              .sort((a, b) => b[1] - a[1])
              .slice(0, 5)
              .map(([model]) => model);
        
            const highStockSnapshot = await db.collection('mobiles')
              .where('quantity', '>', 10)
              .orderBy('quantity', 'desc')
              .limit(5)
              .get();
        
            const highStockDevices = highStockSnapshot.docs.map(doc => doc.data().modelName);
        
            const recommendations = [...new Set([...topSellers, ...highStockDevices])];
        
            return { recommendations: recommendations.slice(0, 3) }; // Only return 3 for consistency
        } catch (error) {
            console.error('Error during fallback recommendations:', error);
            return { recommendations: ["Samsung Galaxy S24", "iPhone 15", "Google Pixel 8"] }; // Default generic
        }
    }

    // 2. Validate user input for AI request
    const { viewedDevices } = data;
    if (!viewedDevices || viewedDevices.length === 0) {
        // Return a default, generic AI recommendation prompt
        return { recommendations: ["Samsung Galaxy S24 Ultra", "iPhone 16 Pro", "Xiaomi 15 Pro"] }; 
    }

    // 3. Construct the prompt for the Gemini model
    const viewedList = viewedDevices.join(', ');
    const systemPrompt = "You are a mobile device recommendation engine. Based on the user's viewed devices, provide exactly 3 new, relevant mobile device models they might want to purchase. Respond ONLY with a JSON array of strings, where each string is a device model name.";
    
    const userQuery = `The user has viewed the following devices: ${viewedList}. Recommend 3 new, highly relevant mobile models.`;

    // 4. Define the JSON response structure the model MUST follow
    const responseSchema = {
        type: "ARRAY",
        items: { "type": "STRING" },
        description: "A list of 3 recommended mobile device model names.",
    };

    const payload = {
        contents: [{ parts: [{ text: userQuery }] }],
        systemInstruction: { parts: [{ text: systemPrompt }] },
        generationConfig: {
            responseMimeType: "application/json",
            responseSchema: responseSchema,
        }
    };

    try {
        const response = await fetch(`${GEMINI_API_URL}?key=${GEMINI_API_KEY}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload),
        });

        // Handle HTTP errors
        if (!response.ok) {
            const errorText = await response.text();
            functions.logger.error('Gemini API HTTP Error:', response.status, errorText);
            throw new functions.https.HttpsError(
                'unavailable',
                `Gemini API returned an error: ${response.statusText}`
            );
        }

        const result = await response.json();
        
        // Extract JSON string from the response
        const jsonString = result.candidates?.[0]?.content?.parts?.[0]?.text;
        if (!jsonString) {
            throw new functions.https.HttpsError('internal', 'AI failed to return valid JSON.');
        }

        const recommendations = JSON.parse(jsonString);

        if (!Array.isArray(recommendations)) {
             throw new functions.https.HttpsError('internal', 'AI returned incorrect data format.');
        }

        // Return the final result format expected by the Flutter app
        return { recommendations: recommendations };

    } catch (error) {
        functions.logger.error('Error during AI recommendation generation:', error);
        // Ensure that any unknown error is returned as a proper HttpsError
        if (error instanceof functions.https.HttpsError) {
             throw error;
        }
        throw new functions.https.HttpsError('unknown', 'Failed to process AI recommendation.', error.message);
    }
});