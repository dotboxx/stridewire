// ============================================================
//  Tu configuración de Vida Fit. Edita esto y luego corre:
//      node build.mjs
//  Eso genera vida-fit.html, que publicas como artifact en Claude
//  (ver docs/04-claude.md).
// ============================================================
export default {

  // Metas diarias base. La app las reparte por semana: si un día te pasas,
  // lo compensa en los días que quedan (hasta ±300 kcal por día).
  metas: {
    kcal: 2200,
    proteina: 140,    // g (nunca se ajusta)
    carbos: 250,      // g
    grasa: 65,        // g
    aguaLitros: 3
  },

  // Rango en que la grasa puede moverse al compensar la semana (g)
  grasaMin: 55,
  grasaMax: 75,

  // Cuánto sube la meta del día según el plan de Running (kcal, todo en carbos).
  // La semana suma lo mismo: se resta de los descansos (hasta 250) y de la fuerza (hasta 100).
  // Pon todo en 0 si no quieres este ajuste.
  ajustePorEntreno: {
    largo: 300,       // tirada larga
    calidad: 300,     // series, tempo, fartlek
    rodaje: 120,      // rodaje suave (200 si son 8 km o más)
    otro: 100,
    fuerza: 0,
    descanso: 0
  },

  // Tu zona horaria (para saber qué día es "hoy")
  zonaHoraria: "America/Mexico_City",

  // Lo que el coach de comida debe saber de ti (una o dos frases).
  perfilComida: "Busca bajar grasa sin perder músculo. Entrena fuerza 3 días y corre 3 días, así que prioriza los carbohidratos alrededor del entrenamiento.",

  // Lo que el coach de running debe saber de ti. Una idea por línea.
  perfilRunning: [
    "Corre por salud y quiere que sea un hábito.",
    "Su meta actual es terminar un 10K sin caminar.",
    "Hace fuerza en el gimnasio un par de veces por semana."
  ],

  // Nombres EXACTOS de tus conectores en claude.ai (Configuración → Conectores)
  conectores: {
    reloj: "Puente Reloj",   // el que apunta a tu puente en Vercel
    garmin: "Garmin"         // un conector MCP que lea tus datos de Garmin (opcional, ver docs/04-claude.md)
  }
};
