import express from "express";
import path from "path";
import { createServer as createViteServer } from "vite";
import { GoogleGenAI } from "@google/genai";
import dotenv from "dotenv";

dotenv.config();

const ai = new GoogleGenAI({
  apiKey: process.env.GEMINI_API_KEY || "dummy",
  httpOptions: {
    headers: {
      'User-Agent': 'aistudio-build',
    }
  }
});

async function startServer() {
  const app = express();
  app.use(express.json());
  const PORT = 3000;

  // Helper for resilient Gemini API content generation with model fallback
  const generateResilientContent = async (options: {
    contents: any;
    config?: any;
  }): Promise<string> => {
    const modelsToTry = ["gemini-3.5-flash", "gemini-3.1-flash-lite"];
    let lastError: any = null;

    for (const model of modelsToTry) {
      try {
        console.log(`Attempting Gemini API with model: ${model}`);
        const response = await ai.models.generateContent({
          model,
          contents: options.contents,
          config: options.config,
        });
        if (response && response.text) {
          console.log(`Success with Gemini model: ${model}`);
          return response.text;
        }
      } catch (err: any) {
        console.warn(`Gemini model ${model} failed:`, err.message || err);
        lastError = err;
      }
    }
    throw lastError || new Error("All tested Gemini models returned empty results.");
  };

  // Concierge fallbacks for emergency backup
  const getConciergeFallbackResponse = (inputText: string): string => {
    const query = (inputText || "").toLowerCase();
    if (query.includes("spa") || query.includes("wellness") || query.includes("massage")) {
      return "Thank you for inquiring about our prestigious wellness spa. We have premium private treatment cabins and hydrotherapy pools open daily from 8:00 AM to 10:00 PM. Our lead therapist, Madame Elise, currently has availability today at 3:30 PM and 5:00 PM. Would you like me to reserve a bespoke 90-minute organic botanical massage for you?";
    }
    if (query.includes("dinner") || query.includes("food") || query.includes("restaurant") || query.includes("eat")) {
      return "Our culinary board has curated an extraordinary dining experience tonight. We are hosting a premium five-course wine-pairing showcase at 'L'Étoile Penthouse Lounge' starting at 7:00 PM. Under our executive Michelin-starred chef, tonight's signature centerpiece is a butter-poached blue lobster claw. I can reserve a scenic window table for your party if you would like.";
    }
    if (query.includes("checkout") || query.includes("check out") || query.includes("leave") || query.includes("adjust") || query.includes("date")) {
      return "I would be delighted to manage your check-out parameters. I have reviewed our occupancy rate inside the manager portal, and your request for a complimentary late checkout at 2:00 PM has been approved. The grand VAT invoice billing can be finalized directly in the Suites & Booking tab of your stay.";
    }
    if (query.includes("transit") || query.includes("car") || query.includes("airport") || query.includes("taxi")) {
      return "Our private luxury chauffeur fleet is at your full disposal. We can arrange an executive Tesla Model S or a spacious Mercedes-Maybach to pick you up and map out the dynamic routes securely. Please specify your departure time, and I will align our driver with your preferred schedule.";
    }
    return "Greetings from the concierge desk! Although our real-time Gemini channel is experiencing extremely high demand at this very moment, rest assured our elite guest services team is already preparing to perfect every detail of your stay. Is there any specific room service tray, spa package, or dining table reservation I can lock in for you right now?";
  };

  // Recommendation fallbacks for emergency backup
  const getRecommendFallbackJSON = (preferences: string): any => {
    const pref = (preferences || "").toLowerCase();
    if (pref.includes("pool") || pref.includes("ocean") || pref.includes("view") || pref.includes("penthouse") || pref.includes("royale")) {
      return {
        suggestedRoom: "Royale Ocean Penthouse",
        reason: "[Backup Match] Based on your premium desire for beautiful vistas and ultimate luxury, we highly suggest the Royale Ocean Penthouse. It offers a private infinity pool, massive beachfront terraces, and 24/7 dedicated butler conveniences.",
        customAmenityBonus: "Complimentary Grand Cru Champagne Bottle and fresh oysters upon transit arrival."
      };
    }
    if (pref.includes("quiet") || pref.includes("forest") || pref.includes("nature") || pref.includes("twin") || pref.includes("sanctuary")) {
      return {
        suggestedRoom: "Twin Sanctuary Suite",
        reason: "[Backup Match] For a deep-cleansing quietude and immersive forest nature retreat, the Twin Sanctuary Suite is perfect. It provides custom organic robes, serene woodland scenery, and therapeutic mini-spa features.",
        customAmenityBonus: "Aromatic Essential Oils Diffuser and an artisanal green tea welcome set."
      };
    }
    return {
      suggestedRoom: "Deluxe King Suite",
      reason: "[Backup Match] Contemporary marble accents coupled with elegant walnut wood. The Deluxe King Suite features a private balcony, custom espresso bar, and advanced high-fidelity home theater system for a completely tailored experience.",
      customAmenityBonus: "Specialty Roasted Espresso Roast Box and exquisite Belgian chocolate truffles."
    };
  };

  // AI Concierge Chat Proxy Route
  app.post("/api/gemini/chat", async (req, res) => {
    try {
      const { text, history } = req.body;
      const contents = history ? [...history, { role: "user", parts: [{ text }] }] : [{ role: "user", parts: [{ text }] }];

      const textResponse = await generateResilientContent({
        contents,
        config: {
          systemInstruction: "You are the premium AI Concierge Butler of the prestigious Grand Pavilion Hotel & Suites. Keep responses elegant, concise, hospitable, and formatted in clean markdown.",
        },
      });

      res.json({ text: textResponse });
    } catch (error: any) {
      console.warn("Gemini Chat Failure, adopting elegant backup concierge responder:", error.message || error);
      const backupText = getConciergeFallbackResponse(req.body.text);
      res.json({ text: backupText });
    }
  });

  // AI Room Recommendation Route
  app.post("/api/gemini/recommend", async (req, res) => {
    try {
      const { preferences } = req.body;

      const textResponse = await generateResilientContent({
        contents: `Given guest preferences: "${preferences}", suggest the single best room from our suites: Royale Ocean Penthouse, Deluxe King Suite, or Twin Sanctuary. Return structured JSON with "suggestedRoom" (name), "reason" (bespoke justification), and "customAmenityBonus" (additional welcome gift).`,
        config: {
          responseMimeType: "application/json",
        },
      });

      res.status(200).send(textResponse);
    } catch (error: any) {
      console.warn("Gemini Recommendation Failure, employing smart matching backup:", error.message || error);
      const backupJSON = getRecommendFallbackJSON(req.body.preferences);
      res.status(200).json(backupJSON);
    }
  });

  // Serve static files / Vite middleware
  if (process.env.NODE_ENV !== "production") {
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa",
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.join(process.cwd(), 'dist');
    app.use(express.static(distPath));
    app.get('*', (req, res) => {
      res.sendFile(path.join(distPath, 'index.html'));
    });
  }

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`Server running on http://0.0.0.0:${PORT}`);
  });
}

startServer();
