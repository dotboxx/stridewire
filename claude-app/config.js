// ============================================================
//  Your Vida Fit settings. Edit this file, then run:
//      node claude-app/build.mjs
//  That writes claude-app/vida-fit.html, which you publish as a
//  Claude artifact (see docs/04-claude.md).
//  Note: the app's interface and coach prompts are in Spanish.
// ============================================================
export default {

  // Daily base targets. The app balances them across the week: if you go
  // over one day, it compensates on the days left (up to ±300 kcal a day).
  goals: {
    kcal: 2200,
    protein: 140,     // g (never adjusted)
    carbs: 250,       // g
    fat: 65,          // g
    waterLiters: 3
  },

  // Range fat may move within when balancing the week (g)
  fatMin: 55,
  fatMax: 75,

  // How much the day's target rises with the Running plan (kcal, all from carbs).
  // The weekly total stays the same: it is taken from rest days (up to 250)
  // and strength days (up to 100). Keys are the plan's session types:
  // largo = long run, calidad = intervals/tempo, rodaje = easy run (x5/3 when 8 km or more).
  // Set everything to 0 to turn this off.
  trainingBoost: {
    largo: 300,
    calidad: 300,
    rodaje: 120,
    otro: 100,
    fuerza: 0,
    descanso: 0
  },

  // Your time zone (decides what "today" is)
  timeZone: "America/Mexico_City",

  // What the food coach should know about you (one or two sentences; Spanish works best)
  foodProfile: "Busca bajar grasa sin perder músculo. Entrena fuerza 3 días y corre 3 días, así que prioriza los carbohidratos alrededor del entrenamiento.",

  // What the running coach should know about you. One idea per line.
  runningProfile: [
    "Corre por salud y quiere que sea un hábito.",
    "Su meta actual es terminar un 10K sin caminar.",
    "Hace fuerza en el gimnasio un par de veces por semana."
  ],

  // EXACT names of your connectors on claude.ai (Settings → Connectors)
  connectors: {
    watch: "Stridewire",   // the one pointing to your bridge on Vercel
    garmin: "Garmin"       // an MCP connector that reads your Garmin data (optional, see docs/04-claude.md)
  }
};
