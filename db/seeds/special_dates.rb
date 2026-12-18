# frozen_string_literal: true

puts "Seeding Special Dates catalog..."

ICON_SVG_CHRISTMAS = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M28 10L19 23H24L15 34H22L14 43H42L34 34H41L32 23H37L28 10Z" fill="#6FA384" fill-opacity="0.45" stroke="#2E6347" stroke-width="1.5" stroke-linejoin="round"/><path d="M28 43V48M23 48H33" stroke="#7C5333" stroke-width="1.7" stroke-linecap="round"/><path d="M28 5L29.2 7.8L32 9L29.2 10.2L28 13L26.8 10.2L24 9L26.8 7.8L28 5Z" fill="#E6B245" stroke="#B47C1A" stroke-width="1"/><circle cx="24" cy="27" r="1.8" fill="#C84648"/><circle cx="32" cy="31" r="1.8" fill="#E6B245"/><circle cx="25" cy="38" r="1.8" fill="#E6B245"/><circle cx="33" cy="39" r="1.8" fill="#C84648"/></svg>'
ICON_SVG_NEW_YEARS_DAY = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="28" cy="30" r="13" fill="#F6C86E" fill-opacity="0.45"/><path d="M10 38H46" stroke="#9A6B2F" stroke-width="1.6" stroke-linecap="round"/><path d="M16 38A12 12 0 0 1 40 38" fill="#F5B951" fill-opacity="0.65" stroke="#B46E1E" stroke-width="1.5"/><path d="M28 11V17M15 17L19 21M41 17L37 21M10 29H14M42 29H46" stroke="#D98A2B" stroke-width="1.6" stroke-linecap="round"/><path d="M39 10L40 12.5L42.5 13.5L40 14.5L39 17L38 14.5L35.5 13.5L38 12.5L39 10Z" fill="#8E2818" fill-opacity="0.75"/><path d="M18 43H38" stroke="#B46E1E" stroke-width="1.2" stroke-dasharray="3 3" stroke-linecap="round" opacity="0.6"/></svg>'
ICON_SVG_VALENTINES_DAY = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="9" y="16" width="38" height="25" rx="3" fill="#FCE3E1" stroke="#B9545B" stroke-width="1.5"/><path d="M10.5 17.5L28 30.5L45.5 17.5" stroke="#B9545B" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M28 36.5C28 36.5 21 31.8 21 27.3C21 25 22.8 23.4 24.8 23.4C26.1 23.4 27.2 24.1 28 25.2C28.8 24.1 29.9 23.4 31.2 23.4C33.2 23.4 35 25 35 27.3C35 31.8 28 36.5 28 36.5Z" fill="#C84648" stroke="#8E2818" stroke-width="1.3"/><circle cx="44" cy="12" r="2" fill="#E89296"/><circle cx="13" cy="12" r="1.5" fill="#E89296"/></svg>'
ICON_SVG_MOTHERS_DAY = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M28 46V27" stroke="#4E7A5B" stroke-width="1.7" stroke-linecap="round"/><path d="M28 38C21.5 38 17 34 17 29C22 29 26.5 32.5 28 38Z" fill="#8DB996" fill-opacity="0.65" stroke="#4E7A5B" stroke-width="1.4"/><path d="M28 34C34.5 34 39 30 39 25C34 25 29.5 28.5 28 34Z" fill="#8DB996" fill-opacity="0.65" stroke="#4E7A5B" stroke-width="1.4"/><circle cx="28" cy="15" r="5.5" fill="#F2A7B3" fill-opacity="0.8" stroke="#B65B6E" stroke-width="1.3"/><circle cx="21" cy="20" r="5" fill="#F6C1C8" fill-opacity="0.85" stroke="#B65B6E" stroke-width="1.3"/><circle cx="35" cy="20" r="5" fill="#F6C1C8" fill-opacity="0.85" stroke="#B65B6E" stroke-width="1.3"/><circle cx="28" cy="20" r="3.5" fill="#F2C864" stroke="#B47C24" stroke-width="1.2"/></svg>'
ICON_SVG_GRADUATION_SEASON = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><polygon points="28,13 46,22 28,31 10,22" fill="#4F7396" fill-opacity="0.35" stroke="#2C485E" stroke-width="1.5" stroke-linejoin="round"/><path d="M17 26V36C17 39.2 21.8 41.5 28 41.5C34.2 41.5 39 39.2 39 36V26" fill="#7AA0C4" fill-opacity="0.22" stroke="#2C485E" stroke-width="1.5" stroke-linecap="round"/><path d="M44 23V36" stroke="#C98D32" stroke-width="1.7" stroke-linecap="round"/><circle cx="44" cy="38" r="2.5" fill="#E6AE4C" stroke="#A66E1B" stroke-width="1.2"/><path d="M28 22L44 23" stroke="#C98D32" stroke-width="1.4" stroke-linecap="round"/></svg>'
ICON_SVG_ANNIVERSARY = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="22.5" cy="30" r="10.5" fill="#F6C86E" fill-opacity="0.22" stroke="#B47C1A" stroke-width="1.7"/><circle cx="33.5" cy="30" r="10.5" fill="#F2A7B3" fill-opacity="0.22" stroke="#8E2818" stroke-width="1.7"/><path d="M28 11L29.3 14.2L32.5 15.5L29.3 16.8L28 20L26.7 16.8L23.5 15.5L26.7 14.2L28 11Z" fill="#C84648"/></svg>'
ICON_SVG_BIRTHDAY = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="13" y="29" width="30" height="15" rx="3" fill="#FCE3E1" stroke="#B9545B" stroke-width="1.5"/><path d="M13 35C16 37.2 19 37.2 22 35C25 32.8 28 32.8 31 35C34 37.2 37 37.2 40 35C41.2 34.1 42.1 33.8 43 33.8" stroke="#C84648" stroke-width="1.4" stroke-linecap="round"/><path d="M10 44H46" stroke="#8E2818" stroke-width="1.6" stroke-linecap="round"/><rect x="25.5" y="19" width="5" height="10" rx="1.2" fill="#F6C86E" fill-opacity="0.7" stroke="#B47C1A" stroke-width="1.4"/><path d="M28 11.5C28 11.5 31 14.5 31 16.6C31 18.2 29.7 19.2 28 19.2C26.3 19.2 25 18.2 25 16.6C25 14.5 28 11.5 28 11.5Z" fill="#E6B245" stroke="#B47C1A" stroke-width="1.2"/><circle cx="16" cy="20" r="1.6" fill="#E89296"/><circle cx="40" cy="18" r="1.8" fill="#E6B245"/></svg>'
ICON_SVG_DEFAULT = '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><rect x="11" y="14" width="34" height="30" rx="3" fill="#E8DFCE" stroke="#2C485E" stroke-width="1.5"/><path d="M11 23H45" stroke="#2C485E" stroke-width="1.5"/><path d="M20 10V17M36 10V17" stroke="#8E2818" stroke-width="1.7" stroke-linecap="round"/><circle cx="28" cy="33" r="4" fill="#8E2818" fill-opacity="0.3"/></svg>'

SPECIAL_DATES_CATALOG = [
  {
    slug: "christmas",
    title: { "en" => "Christmas", "es" => "Navidad" },
    description: {
      "en" => "Pause amid the season to capture what home, warmth, and togetherness mean to you right now.",
      "es" => "Haz una pausa en esta temporada para guardar lo que significan hoy el hogar, la calidez y la compañía."
    },
    letter_placeholder: {
      "en" => "Dear future self, this Christmas...\nWho made this season feel like home? What quiet moment, warmth, or tradition do you want to remember when you open this again?",
      "es" => "Querido yo del futuro, esta Navidad...\n¿Quién hizo que esta temporada se sintiera como hogar? ¿Qué instante, calidez o tradición no quieres olvidar cuando vuelvas a abrir esta carta?"
    },
    category: "celebration",
    icon_svg: ICON_SVG_CHRISTMAS,
    default_month: 12,
    default_day: 24,
    questions: [
      {
        slug: "christmas-table",
        question: {
          "en" => "Who is around your table—or in your thoughts—this Christmas?",
          "es" => "¿Quién está alrededor de tu mesa —o en tus pensamientos— esta Navidad?"
        },
        question_type: "text",
        config: {
          "placeholder" => { "en" => "Names, faces, or a quiet memory...", "es" => "Nombres, rostros o un recuerdo cercano..." },
          "max_length" => 140
        }
      },
      {
        slug: "christmas-feeling",
        question: {
          "en" => "Which word best describes how this season feels to you?",
          "es" => "¿Qué palabra describe mejor cómo se siente esta temporada para ti?"
        },
        question_type: "radio",
        options: [
          { "value" => "warm", "label" => { "en" => "Warm & grounded", "es" => "Cálida y serena" } },
          { "value" => "nostalgic", "label" => { "en" => "Nostalgic", "es" => "Nostálgica" } },
          { "value" => "grateful", "label" => { "en" => "Deeply grateful", "es" => "Profundamente agradecida" } },
          { "value" => "quiet", "label" => { "en" => "Quiet & reflective", "es" => "Tranquila y reflexiva" } }
        ]
      },
      {
        slug: "christmas-traditions",
        question: {
          "en" => "Which small traditions do you hope you never outgrow?",
          "es" => "¿Qué pequeñas tradiciones esperas no perder nunca?"
        },
        question_type: "checkbox",
        options: [
          { "value" => "shared-meal", "label" => { "en" => "Cooking or sharing a meal", "es" => "Cocinar o compartir la mesa" } },
          { "value" => "handwritten-notes", "label" => { "en" => "Writing notes to loved ones", "es" => "Escribir notas a quienes quiero" } },
          { "value" => "quiet-morning", "label" => { "en" => "A slow, quiet morning", "es" => "Una mañana lenta y en calma" } },
          { "value" => "giving-time", "label" => { "en" => "Being present without hurry", "es" => "Estar presente sin prisa" } }
        ],
        config: { "max_selections" => 3 }
      },
      {
        slug: "christmas-warmth-scale",
        question: {
          "en" => "How connected do you feel to the people you love right now?",
          "es" => "¿Qué tan conectado/a te sientes hoy con las personas que quieres?"
        },
        question_type: "scale",
        config: {
          "min" => 1,
          "max" => 5,
          "min_label" => { "en" => "Distant", "es" => "Distante" },
          "max_label" => { "en" => "Deeply close", "es" => "Muy cercano/a" }
        }
      },
      {
        slug: "christmas-memory",
        question: {
          "en" => "Describe one quiet moment from this season you never want to forget.",
          "es" => "Describe un instante sencillo de esta temporada que nunca quieras olvidar."
        },
        question_type: "textarea",
        config: {
          "placeholder" => { "en" => "A sound, a conversation, a detail in the room...", "es" => "Un sonido, una conversación, un detalle del lugar..." }
        }
      }
    ]
  },
  {
    slug: "new-years-day",
    title: { "en" => "New Year's Day", "es" => "Año Nuevo" },
    description: {
      "en" => "Set quiet intentions on a fresh page and check back in when the year has unfolded.",
      "es" => "Traza intenciones serenas en una página nueva y vuelve a leerlas cuando el año haya pasado."
    },
    letter_placeholder: {
      "en" => "Dear future self, on this first page of a new year...\nWhat quiet intentions are you setting today? What do you hope feels lighter, braver, or clearer a year from now?",
      "es" => "Querido yo del futuro, en esta primera página del año...\n¿Qué intenciones serenas te propones hoy? ¿Qué esperas que se sienta más ligero, valiente o claro dentro de un año?"
    },
    category: "milestone",
    icon_svg: ICON_SVG_NEW_YEARS_DAY,
    default_month: 1,
    default_day: 1,
    questions: [
      {
        slug: "one-brave-promise",
        question: {
          "en" => "What is one quiet promise you want to keep to yourself this year?",
          "es" => "¿Cuál es una promesa silenciosa que quieres cumplirte este año?"
        },
        question_type: "text",
        config: {
          "placeholder" => { "en" => "Keep it honest and specific...", "es" => "Hazla honesta y concreta..." },
          "max_length" => 140
        }
      },
      {
        slug: "year-pace",
        question: {
          "en" => "What pace do you want this new year to have?",
          "es" => "¿Qué ritmo quieres que tenga este nuevo año?"
        },
        question_type: "radio",
        options: [
          { "value" => "bold", "label" => { "en" => "Bold & ambitious", "es" => "Valiente y ambicioso" } },
          { "value" => "steady", "label" => { "en" => "Steady & sustainable", "es" => "Constante y sostenible" } },
          { "value" => "gentle", "label" => { "en" => "Gentle & restorative", "es" => "Suave y reparador" } },
          { "value" => "curious", "label" => { "en" => "Curious & experimental", "es" => "Curioso y experimental" } }
        ]
      },
      {
        slug: "habits-to-build",
        question: {
          "en" => "Which habits would make your future self thank you?",
          "es" => "¿Qué hábitos harían que tu yo del futuro te diera las gracias?"
        },
        question_type: "checkbox",
        options: [
          { "value" => "reading", "label" => { "en" => "Reading more deeply", "es" => "Leer con más calma" } },
          { "value" => "movement", "label" => { "en" => "Moving my body regularly", "es" => "Mover mi cuerpo con constancia" } },
          { "value" => "boundaries", "label" => { "en" => "Saying no without guilt", "es" => "Decir no sin culpa" } },
          { "value" => "saving", "label" => { "en" => "Saving with intention", "es" => "Ahorrar con intención" } }
        ]
      },
      {
        slug: "letter-to-december",
        question: {
          "en" => "What do you hope has changed by the time next winter arrives?",
          "es" => "¿Qué esperas que haya cambiado cuando vuelva el próximo fin de año?"
        },
        question_type: "textarea",
        config: {
          "placeholder" => { "en" => "Picture yourself twelve months from now...", "es" => "Imagínate dentro de doce meses..." }
        }
      }
    ]
  },
  {
    slug: "valentines-day",
    title: { "en" => "Valentine's Day", "es" => "Día de San Valentín" },
    description: {
      "en" => "Reflect on the love you give, the love you receive, and the way you care for yourself.",
      "es" => "Reflexiona sobre el amor que das, el que recibes y la forma en que cuidas de ti."
    },
    letter_placeholder: {
      "en" => "Dear future self, this Valentine's Day...\nWho makes you feel truly seen right now? What do you want to remember about the love you give, receive, and owe to yourself?",
      "es" => "Querido yo del futuro, en este Día de San Valentín...\n¿Quién te hace sentir verdaderamente visto/a hoy? ¿Qué quieres recordar sobre el amor que das, recibes y te debes a ti mismo/a?"
    },
    category: "celebration",
    icon_svg: ICON_SVG_VALENTINES_DAY,
    default_month: 2,
    default_day: 14,
    questions: [
      {
        slug: "who-makes-you-feel-seen",
        question: {
          "en" => "Who makes you feel most understood right now?",
          "es" => "¿Quién te hace sentir más comprendido/a en este momento?"
        },
        question_type: "text",
        config: {
          "placeholder" => { "en" => "A partner, friend, family member, or yourself...", "es" => "Tu pareja, una amistad, alguien de tu familia o tú mismo/a..." }
        }
      },
      {
        slug: "love-language-season",
        question: {
          "en" => "What form of affection means the most to you in this chapter?",
          "es" => "¿Qué forma de afecto significa más para ti en esta etapa?"
        },
        question_type: "radio",
        options: [
          { "value" => "presence", "label" => { "en" => "Undivided presence", "es" => "Presencia plena" } },
          { "value" => "honesty", "label" => { "en" => "Gentle honesty", "es" => "Honestidad amable" } },
          { "value" => "small-gestures", "label" => { "en" => "Everyday small gestures", "es" => "Pequeños gestos cotidianos" } },
          { "value" => "encouragement", "label" => { "en" => "Encouragement & belief", "es" => "Aliento y confianza" } }
        ]
      },
      {
        slug: "self-kindness",
        question: {
          "en" => "What is something loving you want your future self to never forget about you today?",
          "es" => "¿Qué verdad cariñosa quieres que tu yo del futuro nunca olvide de quien eres hoy?"
        },
        question_type: "textarea"
      }
    ]
  },
  {
    slug: "international-womens-day",
    title: { "en" => "International Women's Day", "es" => "Día Internacional de la Mujer" },
    description: {
      "en" => "Honor the women who shaped your path—and the strength you are still growing into.",
      "es" => "Honra a las mujeres que marcaron tu camino y la fortaleza que sigues construyendo."
    },
    letter_placeholder: {
      "en" => "Dear future self, this International Women's Day...\nWhose courage has stayed with you this year? What voice, boundary, or strength are you growing into that you never want to lose?",
      "es" => "Querido yo del futuro, en este Día Internacional de la Mujer...\n¿El coraje de quién te ha acompañado este año? ¿Qué voz, límite o fortaleza estás construyendo y nunca quieres perder?"
    },
    category: "cultural",
    icon_svg: ICON_SVG_DEFAULT,
    default_month: 3,
    default_day: 8,
    questions: [
      {
        slug: "woman-who-inspired",
        question: {
          "en" => "Which woman's courage or wisdom has stayed with you this year?",
          "es" => "¿El coraje o la sabiduría de qué mujer te ha acompañado este año?"
        },
        question_type: "text"
      },
      {
        slug: "values-to-carry",
        question: {
          "en" => "Which qualities do you want to keep amplifying in your own life?",
          "es" => "¿Qué cualidades quieres seguir cultivando en tu propia vida?"
        },
        question_type: "checkbox",
        options: [
          { "value" => "voice", "label" => { "en" => "Speaking up clearly", "es" => "Alzar la voz con claridad" } },
          { "value" => "empathy", "label" => { "en" => "Fierce empathy", "es" => "Empatía valiente" } },
          { "value" => "independence", "label" => { "en" => "Independence", "es" => "Independencia" } },
          { "value" => "mentorship", "label" => { "en" => "Lifting others up", "es" => "Impulsar a otras personas" } }
        ]
      },
      {
        slug: "letter-of-strength",
        question: {
          "en" => "Write a reminder about a barrier you outgrew or a voice you found.",
          "es" => "Escribe un recordatorio sobre una barrera que superaste o una voz que encontraste."
        },
        question_type: "textarea"
      }
    ]
  },
  {
    slug: "mothers-day",
    title: { "en" => "Mother's Day", "es" => "Día de la Madre" },
    description: {
      "en" => "Preserve gratitude, memories, and unspoken words for the maternal figures who shaped you.",
      "es" => "Guarda gratitud, recuerdos y palabras sinceras para las figuras maternas que te formaron."
    },
    letter_placeholder: {
      "en" => "Dear future self, this Mother's Day...\nWhat memory, lesson, or unspoken gratitude for your mother or maternal figure do you want to preserve before time blurs the details?",
      "es" => "Querido yo del futuro, en este Día de la Madre...\n¿Qué recuerdo, enseñanza o gratitud hacia tu madre o figura materna quieres guardar antes de que el tiempo difumine los detalles?"
    },
    category: "family",
    icon_svg: ICON_SVG_MOTHERS_DAY,
    default_month: 5,
    default_day: 10,
    questions: [
      {
        slug: "lesson-from-mom",
        question: {
          "en" => "What lesson from your mother or maternal figure do you understand better today?",
          "es" => "¿Qué enseñanza de tu madre o figura materna comprendes mejor hoy?"
        },
        question_type: "textarea"
      },
      {
        slug: "favorite-memory-word",
        question: {
          "en" => "A smell, dish, or phrase that instantly reminds you of her:",
          "es" => "Un aroma, plato o frase que te recuerda a ella al instante:"
        },
        question_type: "text"
      },
      {
        slug: "gratitude-scale",
        question: {
          "en" => "How often have you told her what she means to you lately?",
          "es" => "¿Qué tan seguido le has dicho últimamente lo que significa para ti?"
        },
        question_type: "scale",
        config: {
          "min" => 1,
          "max" => 5,
          "min_label" => { "en" => "Not enough", "es" => "No lo suficiente" },
          "max_label" => { "en" => "Often & openly", "es" => "Seguido y con apertura" }
        }
      }
    ]
  },
  {
    slug: "graduation-season",
    title: { "en" => "Graduation Season", "es" => "Temporada de Graduación" },
    description: {
      "en" => "Mark the threshold between who you were as a student and who you are becoming next.",
      "es" => "Marca el umbral entre quien fuiste en esta etapa y la persona en la que te estás convirtiendo."
    },
    letter_placeholder: {
      "en" => "Dear future self, at the close of this chapter...\nWhat did it take to reach this milestone? What do you want to remember about who you are right now before the next chapter begins?",
      "es" => "Querido yo del futuro, al cerrar esta etapa...\n¿Qué te costó llegar hasta este hito? ¿Qué quieres recordar de quien eres hoy antes de que comience el próximo capítulo?"
    },
    category: "seasonal",
    icon_svg: ICON_SVG_GRADUATION_SEASON,
    default_month: 6,
    default_day: 1,
    questions: [
      {
        slug: "chapter-closing",
        question: {
          "en" => "What milestone or chapter are you graduating from?",
          "es" => "¿Qué hito o etapa estás culminando?"
        },
        question_type: "text"
      },
      {
        slug: "next-step-mood",
        question: {
          "en" => "How does the road ahead feel right now?",
          "es" => "¿Cómo se siente el camino que viene ahora mismo?"
        },
        question_type: "radio",
        options: [
          { "value" => "excited", "label" => { "en" => "Wide open & exciting", "es" => "Abierto y emocionante" } },
          { "value" => "bittersweet", "label" => { "en" => "Bittersweet", "es" => "Agridulce" } },
          { "value" => "nervous", "label" => { "en" => "Uncertain, yet hopeful", "es" => "Incierto, pero esperanzador" } }
        ]
      },
      {
        slug: "advice-to-future-grad",
        question: {
          "en" => "What do you want to remind yourself when imposter syndrome or doubt creeps in?",
          "es" => "¿Qué quieres recordarte cuando aparezcan la duda o el síndrome del impostor?"
        },
        question_type: "textarea"
      }
    ]
  },
  {
    slug: "fathers-day",
    title: { "en" => "Father's Day", "es" => "Día del Padre" },
    description: {
      "en" => "Capture the quiet lessons, stories, and gratitude you carry for your father or father figure.",
      "es" => "Guarda las lecciones silenciosas, historias y gratitud hacia tu padre o figura paterna."
    },
    letter_placeholder: {
      "en" => "Dear future self, this Father's Day...\nWhat story, quiet lesson, or moment with your father or father figure do you want to keep close when you read this years from now?",
      "es" => "Querido yo del futuro, en este Día del Padre...\n¿Qué historia, enseñanza silenciosa o momento junto a tu padre o figura paterna quieres conservar cerca cuando leas esto dentro de unos años?"
    },
    category: "family",
    icon_svg: ICON_SVG_DEFAULT,
    default_month: 6,
    default_day: 15,
    questions: [
      {
        slug: "dad-phrase",
        question: {
          "en" => "A piece of advice or saying from him that still echoes in your mind:",
          "es" => "Un consejo o dicho suyo que todavía resuena en tu mente:"
        },
        question_type: "text"
      },
      {
        slug: "dad-memory",
        question: {
          "en" => "What memory with him would you love to revisit years from now?",
          "es" => "¿Qué recuerdo junto a él te encantaría volver a leer dentro de unos años?"
        },
        question_type: "textarea"
      }
    ]
  },
  {
    slug: "anniversary",
    title: { "en" => "Anniversary", "es" => "Aniversario" },
    description: {
      "en" => "Celebrate any milestone date—love, friendship, a move, or a personal turning point—whenever it falls on your calendar.",
      "es" => "Celebra cualquier fecha especial —amor, amistad, una mudanza o un giro personal— en el día del año que sea tuyo."
    },
    letter_placeholder: {
      "en" => "Dear future self, on this anniversary...\nWhat makes this milestone worth marking today? What do you want to remember about who was beside you and how this chapter felt?",
      "es" => "Querido yo del futuro, en este aniversario...\n¿Qué hace que valga la pena marcar esta fecha hoy? ¿Qué quieres recordar sobre quién estuvo a tu lado y cómo se sintió esta etapa?"
    },
    category: "milestone",
    icon_svg: ICON_SVG_ANNIVERSARY,
    default_month: nil,
    default_day: nil,
    questions: [
      {
        slug: "anniversary-milestone",
        question: {
          "en" => "What anniversary or milestone are you marking today?",
          "es" => "¿Qué aniversario o hito estás celebrando hoy?"
        },
        question_type: "text",
        config: {
          "placeholder" => { "en" => "e.g., 3 years together, 1 year in a new city...", "es" => "Ej., 3 años juntos, 1 año en una nueva ciudad..." },
          "max_length" => 140
        }
      },
      {
        slug: "anniversary-feeling",
        question: {
          "en" => "How does this chapter feel right now?",
          "es" => "¿Cómo se siente esta etapa en este momento?"
        },
        question_type: "radio",
        options: [
          { "value" => "grateful", "label" => { "en" => "Deeply grateful", "es" => "Profundamente agradecido/a" } },
          { "value" => "growing", "label" => { "en" => "Still growing together", "es" => "Creciendo juntos" } },
          { "value" => "peaceful", "label" => { "en" => "Steady & peaceful", "es" => "Serena y estable" } },
          { "value" => "excited", "label" => { "en" => "Excited for what's next", "es" => "Ilusionado/a por lo que viene" } }
        ]
      },
      {
        slug: "anniversary-memory",
        question: {
          "en" => "What small detail from this past year do you never want to forget?",
          "es" => "¿Qué pequeño detalle de este último año nunca quieres olvidar?"
        },
        question_type: "textarea"
      }
    ]
  },
  {
    slug: "birthday",
    title: { "en" => "Birthday", "es" => "Cumpleaños" },
    description: {
      "en" => "Pause on your personal new year to capture who you are right now and what you hope to grow into next.",
      "es" => "Haz una pausa en tu año nuevo personal para guardar quién eres hoy y en quién esperas convertirte."
    },
    letter_placeholder: {
      "en" => "Dear future self, on this birthday...\nWhat does this age feel like right now? What are you proud of surviving, learning, or becoming over this past trip around the sun?",
      "es" => "Querido yo del futuro, en este cumpleaños...\n¿Cómo se siente esta edad hoy? ¿De qué te sientes orgulloso/a de haber superado, aprendido o construido en esta última vuelta al sol?"
    },
    category: "celebration",
    icon_svg: ICON_SVG_BIRTHDAY,
    default_month: nil,
    default_day: nil,
    questions: [
      {
        slug: "birthday-age-chapter",
        question: {
          "en" => "If this year of your life had a chapter title, what would it be?",
          "es" => "Si este año de tu vida tuviera el título de un capítulo, ¿cuál sería?"
        },
        question_type: "text",
        config: {
          "placeholder" => { "en" => "e.g., The Year of Starting Over, Finding My Pace...", "es" => "Ej., El año de volver a empezar, Encontrando mi ritmo..." },
          "max_length" => 140
        }
      },
      {
        slug: "birthday-feeling",
        question: {
          "en" => "How does turning this age feel right now?",
          "es" => "¿Cómo se siente cumplir esta edad en este momento?"
        },
        question_type: "radio",
        options: [
          { "value" => "grateful", "label" => { "en" => "Grateful & grounded", "es" => "Agradecido/a y sereno/a" } },
          { "value" => "excited", "label" => { "en" => "Excited for what's ahead", "es" => "Ilusionado/a por lo que viene" } },
          { "value" => "reflective", "label" => { "en" => "Quiet & reflective", "es" => "Tranquilo/a y reflexivo/a" } },
          { "value" => "unsure", "label" => { "en" => "Still figuring it out", "es" => "Aún descifrándolo" } }
        ]
      },
      {
        slug: "birthday-wishes",
        question: {
          "en" => "What do you want more of in the year ahead?",
          "es" => "¿Qué quieres tener más presente en el año que comienza?"
        },
        question_type: "checkbox",
        options: [
          { "value" => "peace", "label" => { "en" => "Peace of mind", "es" => "Paz mental" } },
          { "value" => "adventure", "label" => { "en" => "New experiences & adventure", "es" => "Nuevas experiencias y aventura" } },
          { "value" => "connection", "label" => { "en" => "Deeper relationships", "es" => "Vínculos más profundos" } },
          { "value" => "growth", "label" => { "en" => "Personal & creative growth", "es" => "Crecimiento personal y creativo" } }
        ],
        config: { "max_selections" => 3 }
      },
      {
        slug: "birthday-fulfillment-scale",
        question: {
          "en" => "How true to yourself do you feel as you step into this new age?",
          "es" => "¿Qué tan fiel a ti mismo/a te sientes al entrar en esta nueva edad?"
        },
        question_type: "scale",
        config: {
          "min" => 1,
          "max" => 5,
          "min_label" => { "en" => "Still searching", "es" => "Aún buscando" },
          "max_label" => { "en" => "Deeply aligned", "es" => "Muy alineado/a" }
        }
      },
      {
        slug: "birthday-wish-for-next-year",
        question: {
          "en" => "What is one wish or reminder you want to read on your next birthday?",
          "es" => "¿Cuál es un deseo o recordatorio que quieres leer en tu próximo cumpleaños?"
        },
        question_type: "textarea",
        config: {
          "placeholder" => { "en" => "Write something honest for the person you'll be a year from today...", "es" => "Escribe algo honesto para la persona que serás dentro de un año..." }
        }
      }
    ]
  }
].freeze

ActiveRecord::Base.transaction do
  SPECIAL_DATES_CATALOG.each_with_index do |attrs, idx|
    sd = SpecialDate.find_or_initialize_by(slug: attrs[:slug])
    sd.assign_attributes(
      title: attrs[:title],
      description: attrs[:description],
      letter_placeholder: attrs[:letter_placeholder],
      category: attrs[:category],
      icon_svg: attrs[:icon_svg],
      default_month: attrs[:default_month],
      default_day: attrs[:default_day],
      country_code: attrs[:country_code],
      position: idx + 1,
      active: true
    )
    sd.save!

    seeded_question_slugs = []
    attrs[:questions].each_with_index do |q_attrs, q_idx|
      seeded_question_slugs << q_attrs[:slug]
      question = sd.questions.find_or_initialize_by(slug: q_attrs[:slug])
      question.assign_attributes(
        question: q_attrs[:question],
        question_type: q_attrs[:question_type],
        options: q_attrs[:options] || [],
        config: q_attrs[:config] || {},
        position: q_idx + 1,
        active: true
      )
      question.save!
    end

    sd.questions.where.not(slug: seeded_question_slugs).update_all(active: false)
  end
end

puts "Seeded #{SpecialDate.count} special dates and #{SpecialDateQuestion.count} questions."
